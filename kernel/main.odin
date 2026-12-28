// odin build src -target:uefi_amd64
package main
import "core:sys/uefi"
import "core:fmt"

main :: proc() {
  system_table := uefi.system_table

  system_table.ConOut->SetAttribute(uefi.EFI_TEXT_ATTR(uefi.EFI_YELLOW, uefi.EFI_GREEN))
  system_table.ConOut->ClearScreen()
  system_table.ConOut->OutputString("Hello, world!\r\n\r\n")
  system_table.ConOut->SetAttribute(uefi.EFI_TEXT_ATTR(uefi.EFI_RED, uefi.EFI_BLACK))
  system_table.ConOut->OutputString("Press any key to shutdown...\r\n\r\n")
  key: uefi.EFI_INPUT_KEY
  for {
    system_table.ConIn->ReadKeyStroke(&key)
  }
}