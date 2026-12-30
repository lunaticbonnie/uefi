package main

MBR :: struct #packed {
  boot_code: [440]byte,
  mbr_signature: u32le,
  reserved: u16le,
  partitions: [4]MBR_Partition,
  boot_signature: u16le,
}
#assert(size_of(MBR) == 512)
MBR_Partition :: struct #packed {
  bootable: u8,
  start_CHS: [3]byte,
  os_type: u8,
  end_CHS: [3]byte,
  LBA_start, LBA_count: u32le
}

u24le :: proc(#any_int value: u32) -> [3]byte {
  return [3]byte{byte(value), byte(value >> 8), byte(value >> 16)}
}
LBA_SIZE :: 512
ceil_bytes_to_LBAs :: proc(size: u64) -> u32 {
  return u32((size + LBA_SIZE-1) / LBA_SIZE)
}

write_MBR :: proc(data_size: u64) {
  Mbr := MBR {
    partitions={
      {
        bootable = 0,
        start_CHS = u24le(512),
        os_type = 0xEE,
        end_CHS = u24le(0xFFFFFF), // TODO: set this properly
        LBA_start = 1,
        LBA_count = u32le(min(ceil_bytes_to_LBAs(data_size), 0xFFFFFFFF))
      },
      {},
      {},
      {}
    },
    boot_signature = 0xAA55,
  }
}