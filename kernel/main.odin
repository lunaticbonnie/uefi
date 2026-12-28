// odin build src -target:uefi_amd64
package main
import "core:sys/uefi"
import "core:fmt"

main :: proc() {
  system_table := uefi.system_table
  fmt.printfln("Hello, world!")
}