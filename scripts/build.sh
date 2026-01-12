#!/usr/bin/env bash
set -e

# Opinionated helper to build BOOTX64.EFI containing the Otter stage-2 loader.
# Edit variables below to match your toolchain and paths.

OTTERC=${OTTERC:-otterc}          # Otter compiler (must be in PATH)
CLANG=${CLANG:-clang}
LD=${LD:-ld.lld}
OBJCOPY=${OBJCOPY:-llvm-objcopy}
BUILD_DIR=build
ISO_DIR=iso
EFI_APP=BOOTX64.EFI

mkdir -p $BUILD_DIR

echo "Building Otter stage-2..."
if command -v $OTTERC >/dev/null 2>&1; then
    # The exact flags depend on otterc; adjust if your compiler uses different flags
    echo "Compiling otter/stage2.ot -> $BUILD_DIR/stage2.o"
    $OTTERC -emit-object -o $BUILD_DIR/stage2.o otter/stage2.ot
else
    echo "Warning: '$OTTERC' not found. Please install the Otter compiler or set OTTERC env var." >&2
    echo "Continuing so you can edit build steps to match your toolchain." >&2
fi

echo "Compiling UEFI stub..."
# This assumes GNU-EFI headers are available (e.g., /usr/include/efi) and clang can target x86_64
$CLANG -c -I/usr/include/efi -I/usr/include/gnu-efi -fshort-wchar -ffreestanding -fno-builtin uefi/efi_stub.c -o $BUILD_DIR/efi_stub.o

# Link into a PE/COFF EFI application. The exact linking flags depend on your linker/toolchain.
# Adjust the linking line below to match your environment (GNU-EFI typically uses 'ld -Bsymbolic -shared -nostdlib' patterns).

echo "Linking EFI application (note: adjust link flags for your toolchain)..."
$LD -entry efi_main -subsystem efi_application -o $BUILD_DIR/$EFI_APP $BUILD_DIR/efi_stub.o $BUILD_DIR/stage2.o || true

# Create a simple FAT image with the EFI app at /EFI/BOOT/BOOTX64.EFI
echo "Creating FAT image..."
rm -rf $ISO_DIR
mkdir -p $ISO_DIR/EFI/BOOT
if [ -f $BUILD_DIR/$EFI_APP ]; then
    cp $BUILD_DIR/$EFI_APP $ISO_DIR/EFI/BOOT/$EFI_APP
else
    echo "Warning: $BUILD_DIR/$EFI_APP not found. Place your EFI binary at that path or fix linking errors." >&2
fi

echo "Build artifacts are in $BUILD_DIR. Edit $BUILD_DIR link commands if linking failed for your toolchain."

echo "Next: use scripts/boot-qemu.sh to boot the image with OVMF (UEFI firmware)."
