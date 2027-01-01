package lib
import "base:intrinsics"
import "base:runtime"

// alignment
CACHE_LINE_SIZE :: 256
PAGE_SIZE :: 4096
KIBI_BYTE :: 1024
MEBI_BYTE :: 1024 * KIBI_BYTE
GIBI_BYTE :: 1024 * MEBI_BYTE

align_forward :: #force_inline proc(ptr: $T, alignment: T) -> T {
  return (ptr + alignment - 1) & ~(alignment - 1)
}

// mem copy
slice_cast :: proc {
  slice_cast_fixed,
  slice_cast_remainder,
}
slice_cast_fixed :: #force_inline proc($A: typeid/[]$V, #any_int count: int, data: []$S, loc := #caller_location) -> A {
  size := len(data) * size_of(S)
  assert(count * size_of(V) <= size, loc = loc)
  return ([^]V)(raw_data(data))[:count]
}
slice_cast_remainder :: #force_inline proc($A: typeid/[]$V, data: []$S) -> A {
  size := len(data) * size_of(S)
  count := uint(size) / size_of(V)
  return ([^]V)(raw_data(data))[:count]
}
mem_equals :: proc(a, b: []$T) -> bool {
  a_bytes := slice_cast([]byte, a)
  b_bytes := slice_cast([]byte, b)
  return mem_equals_byte(a_bytes, b_bytes)
}
mem_equals_byte :: proc(a, b: []byte) -> bool #no_bounds_check {
  if len(a) != len(b) {return false}
  a_u32 := slice_cast([]u32, a)
  b_u32 := slice_cast([]u32, b)
  for i in 0 ..< len(a_u32) {
    if a_u32[i] != b_u32[i] {return false}
  }
  for i in len(a_u32) * size_of(u32) ..< len(a) {
    if a[i] != b[i] {return false}
  }
  return true
}
copy_to_cstring :: proc(str: string, allocator: runtime.Allocator) -> cstring {
  cstr, cstr_err := make([]u8, len(str) + 1, allocator)
  assert(cstr_err == nil)
  copy(cstr, str[:])
  return cstring(raw_data(cstr))
}
cstring_to_string :: proc(cstr: cstring) -> string {
  return string(cstr)
}

// index
str_starts_with :: proc(a, b: string) -> bool #no_bounds_check {
  if len(b) > len(a) {return false}
  return a[:len(b)] == b
}
str_ends_with :: proc(a, b: string) -> bool #no_bounds_check {
  if len(b) > len(a) {return false}
  return a[len(a) - len(b):] == b
}
str_last_index :: proc(a, b: string, start: int) -> int #no_bounds_check {
  for i := len(a) - len(b); i >= start; i -= 1 {
    if a[i:i + len(b)] == b {return i}
  }
  return len(a)
}
str_index :: proc(a, b: string, start: int) -> int #no_bounds_check {
  for i in start ..= len(a) - len(b) {
    if a[i:i + len(b)] == b {return i}
  }
  return len(a)
}
str_index_after :: proc(a, b: string, start: int) -> int #no_bounds_check {
  for i in start ..= len(a) - len(b) {
    if a[i:i + len(b)] == b {return i + len(b)}
  }
  return 0
}

// memory ordering
pull_memory_writes :: #force_inline proc() {
  /*   On x64: nothing
     On ARMv8: `dmb ishld` */
  intrinsics.atomic_thread_fence(.Acquire)
}
push_memory_writes :: #force_inline proc() {
  /*   On x64: nothing
     On ARMv8: `dmb ish` (we would prefer `dmb ishst`) */
  intrinsics.atomic_thread_fence(.Release)
}
//sync_memory :: #force_inline proc() {
//  /*   On x64: nothing
//     On ARMv8: `dmb ish` */
//  intrinsics.atomic_thread_fence(.Acq_Rel)
//}

// atomic operations
cpu_relax :: intrinsics.cpu_relax
atomic_store :: #force_inline proc "contextless" (ptr: ^$T, value: T) {
  intrinsics.atomic_store_explicit(ptr, value, .Release)
}
atomic_load :: #force_inline proc "contextless" (ptr: ^$T) -> T {
  return intrinsics.atomic_load_explicit(ptr, .Acquire)
}
atomic_load_relaxed :: #force_inline proc "contextless" (ptr: ^$T) -> T {
  return intrinsics.atomic_load_explicit(ptr, .Relaxed)
}
atomic_add :: #force_inline proc "contextless" (ptr: ^$T, offset: T) -> T {
  return intrinsics.atomic_add_explicit(ptr, offset, .Acq_Rel)
}
atomic_sub :: #force_inline proc "contextless" (ptr: ^$T, offset: T) -> T {
  return intrinsics.atomic_sub_explicit(ptr, offset, .Acq_Rel)
}
atomic_compare_exchange :: #force_inline proc "contextless" (ptr: ^$T, from, to: T) -> (old_value: T, ok: bool) {
  return intrinsics.atomic_compare_exchange_weak_explicit(ptr, from, to, .Acq_Rel, .Acquire)
}

// RFC 9562: UUIDs
UUID :: struct #raw_union {
  UUIDdata: UUIDdata,
  UUIDv4: UUIDv4,
  UUIDv7: UUIDv7,
}
UUIDdata :: struct {
  A: u32le,
  B: u16le,
  version_and_C: u16le, // top 4 bits = version
  variant_and_D: u16le, // top 2 bits = variant
  E: [6]byte,
}
#assert(size_of(UUIDdata) == 16)
UUIDv4 :: struct #packed {
  rand_a: [6]byte,
  version_and_rand_b: u16le,
  variant_and_rand_c: [8]byte,
}
#assert(size_of(UUIDv4) == 16)
#assert(offset_of(UUIDv4, version_and_rand_b) == offset_of(UUIDdata, version_and_C))
UUIDv7 :: struct #packed {
  unix_ms_high: u32le,
  unix_ms_low: u16le,
  version_and_ms_fraction: u16le,
  variant_and_rand_b: u64le,
}
#assert(size_of(UUIDv7) == 16)
#assert(offset_of(UUIDv7, version_and_ms_fraction) == offset_of(UUIDdata, version_and_C))
// TODO: generate UUIDs