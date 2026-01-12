#!/usr/bin/env bash
set -e

# Boot helper using QEMU + OVMF. Edit OVMF_PATH to your distribution's OVMF binary.
BUILD_DIR=build
IMG=fat.img
OVMF_PATH=${OVMF_PATH:-/usr/share/ovmf/OVMF_CODE.fd}

if [ ! -f $BUILD_DIR/BOOTX64.EFI ]; then
    echo "EFI binary not found in $BUILD_DIR. Run scripts/build.sh first." >&2
    exit 1
fi

# Create a small FAT image and copy the EFI binary into /EFI/BOOT/BOOTX64.EFI
rm -f $IMG
dd if=/dev/zero of=$IMG bs=1M count=64
mkfs.vfat $IMG
mmd -i $IMG ::/EFI ::/EFI/BOOT
mcopy -i $IMG $BUILD_DIR/BOOTX64.EFI ::/EFI/BOOT/BOOTX64.EFI

# Boot with OVMF
qemu-system-x86_64 -drive file=$IMG,format=raw -bios $OVMF_PATH -m 512
