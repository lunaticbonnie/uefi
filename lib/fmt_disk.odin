package lib
import "core:encoding/uuid"

/* https://uefi.org/specifications */

disk_PartitionType :: enum u8 {
  ProtectiveMBR = 0xEE,
  EFI = 0xEE,
}
@(private="file")
EFI_GUID :: UUIDdata{0xC12A7328, 0xF81F, 0x11D2, 0xBA4B, {0x00, 0xA0, 0xC9, 0x3E, 0xC9, 0x3B}}

@(private="file")
LBA_SIZE :: 512
@(private="file")
bytesToLBAs_alignForward :: proc(size: u64) -> u64 {
  return u64((size + LBA_SIZE-1) / LBA_SIZE)
}

// MBR
disk_MBR :: struct #packed {
  boot_code: [440]byte,
  mbr_signature: u32le,
  reserved: u16le,
  partitions: [4]disk_MBR_partition,
  boot_signature: u16le,
}
#assert(size_of(disk_MBR) == 512)
disk_MBR_partition :: struct #packed {
  bootable: u8,
  start_CHS: [3]byte,
  type: disk_PartitionType,
  end_CHS: [3]byte,
  LBA_start, LBA_count: u32le
}
u24le :: proc(#any_int value: u32) -> [3]byte {
  return [3]byte{byte(value), byte(value >> 8), byte(value >> 16)}
}

// GPT
disk_GPT_revision :: enum u32le {
  OnePointZero = 0x0001_0000,
}
disk_GPT_header :: struct #packed {
  signature: [8]byte,
  revision: disk_GPT_revision,
  header_size, header_crc, _: u32le,
  using _: struct #raw_union {
    v1: disk_GPT_headerV1,
  },
  _: [512-92]byte,
}
disk_GPT_headerV1 :: struct #packed {
  current_LBA, backup_LBA, first_usable_LBA, last_usable_LBA: u64le,
  uuid: UUID,
  partition_table_LBA: u64le,
  entry_count, entry_size, entries_crc: u32le,
}
#assert(size_of(disk_GPT_header) == 512)
disk_randomUUID :: proc() -> (result: UUID) {
  result.UUIDv7 = transmute(UUIDv7)(uuid.generate_v7_basic())
  return
}

disk_writeGPTimage :: proc(image_size: u64) {
  image_LBA_count := bytesToLBAs_alignForward(image_size)
  image, image_err := make([]byte, image_LBA_count*LBA_SIZE)
  assert(image_err == nil)
  // write protective MBR
  MBR := (^disk_MBR)(&image)
  MBR^ = disk_MBR {
    partitions={
      {
        bootable = 0,
        start_CHS = u24le(size_of(disk_MBR)),
        type = .ProtectiveMBR,
        end_CHS = u24le(0xFFFFFF), // TODO: set this properly
        LBA_start = 1,
        LBA_count = u32le(min(image_LBA_count, 0xFFFFFFFF))
      },
      {},
      {},
      {}
    },
    boot_signature = 0xAA55,
  }
  // write primary GPT table
  gpt_table_LBAs := u64(32) // TODO: compute table LBAs
  gpt_header := disk_GPT_header {
    signature = "EFI PART",
    revision = .OnePointZero,
    header_size = size_of(disk_GPT_headerV1),
    header_crc = 0,
    v1 = disk_GPT_headerV1{
      current_LBA = 1,
      backup_LBA = u64le(image_LBA_count - 1),
      first_usable_LBA = u64le(2 + gpt_table_LBAs),
      last_usable_LBA = u64le(image_LBA_count - 2 - gpt_table_LBAs),
      uuid = disk_randomUUID(),
      partition_table_LBA = 2,
      entry_count = 128,
      entry_size = 128,
      entries_crc = 0,
    },
  }
  disk_writeGPTheader()
  disk_writeGPTtable()
  // write data
  disk_writePartition(esp_partition)
  disk_writePartition(data_partition)
  // write backup GPT table
  disk_writeGPTtable()
  disk_writeGPTheader()
}