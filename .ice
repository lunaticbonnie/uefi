// https://github.com/Patrolin/justice
BUILD_DIR :: "dist"
MAKE_SSD :: "qemu-img create -f raw ssd.img 100M"
BUILD_EFI :: "odin build kernel -target:uefi_amd64 -out:$$BUILD_DIR/BOOTX64.EFI"
if (OS_WINDOWS) QEMU_DIR :: "C:/Program Files/qemu/share"
if (!OS_WINDOWS) QEMU_DIR :: "/usr/share/ovmf"
OVMF_DRIVE :: "'if=pflash,format=raw,unit=0,file=$$QEMU_DIR/edk2-x86_64-code.fd,readonly=on'"

run-uefi-shell: // UEFI shell should report EDK II
  qemu-system-x86_64 -drive $$OVMF_DRIVE -net none
build-raw:
  odin build kernel -out:BOOTX64.EFI -target:windows_amd64 -extra-linker-flags:"-subsystem:efi_application -no-entry-point -entry:efi_main -nodefaultlib
build: // Requires Odin 2026-12-25 or higher
  ? mkdir $$BUILD_DIR
  $$BUILD_EFI
run:
  ? mkdir $$BUILD_DIR
  $$BUILD_EFI
  //$$MAKE_SSD
  // TODO: how to convert .efi to .iso???
  Run_vm :: "qemu-system-x86_64 -machine q35 -m 32 `
    -net none `
    -drive $$OVMF_DRIVE `
    -drive format=raw,file=fat:rw:dist"
  // -drive format=raw,file=ssd.img `
  $$Run_vm
run-arch:
  Run_vm :: "qemu-system-x86_64 -machine q35 -m 4096
    -net none
    -drive $$OVMF_DRIVE
    -cdrom archlinux-x86_64.iso"
  $$Run_vm
check-iso:
  //wsl -c "sgdisk -O tmp/OS.iso"
  // sgdisk -p?