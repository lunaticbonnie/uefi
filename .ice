BUILD_DIR :: "dist/EFI/BOOT"
BUILD_EFI :: "odin build kernel -target:uefi_amd64 -out:$$BUILD_DIR/kernel.efi"
QEMU_DIR :: "C:/Program Files/qemu/share" // /usr/share/ovmf on linux
OVMF_DRIVE :: "'if=pflash,format=raw,unit=0,file=$$QEMU_DIR/edk2-x86_64-code.fd,readonly=on'"

run-uefi-shell: // UEFI shell should report EDK II
  qemu-system-x86_64 -drive $$OVMF_DRIVE -net none
build-raw:
  odin build kernel -target:windows_amd64 -extra-linker-flags:"-subsystem:efi_application -no-entry-point -entry:efi_main -out:BOOTX64.EFI -nodefaultlib
build: // Requires Odin 2026-12-25 or higher
  ? mkdir $$BUILD_DIR
  $$BUILD_EFI
run:
  ? mkdir $$BUILD_DIR
  $$BUILD_EFI
  // TODO: https://github.com/manie-grobler/qemu-on-windows
  qemu-img create -f raw ssd.img 100M
  run_vm := "qemu-system-x86_64 -cpu qemu64 -m 32 `
    -net none `
    -drive $$OVMF_DRIVE `
    -drive format=raw,file=fat:rw:dist `
    -device qemu-xhci -device usb-tablet"
  // -drive format=raw,file=ssd.img `
  // -vga virtio -display gtk `
  $$run_vm
