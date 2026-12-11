#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/workspace"
ROOTFS="${WORKSPACE}/iso/work/rootfs"
ISO_DIR="${WORKSPACE}/iso/work/iso_staging"
OUT_ISO="${WORKSPACE}/iso/builds/Zoho-OS-1.0-amd64.iso"

echo "==> [1/4] Installing ISO mastering tools inside container..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools

echo "==> [2/4] Staging ISO directory structure..."
rm -rf "${ISO_DIR}"
mkdir -p "${ISO_DIR}/casper" "${ISO_DIR}/boot/grub"

VMLINUZ=$(ls -1 "${ROOTFS}"/boot/vmlinuz-* | sort -V | tail -n 1)
INITRD=$(ls -1 "${ROOTFS}"/boot/initrd.img-* | sort -V | tail -n 1)

cp "${VMLINUZ}" "${ISO_DIR}/casper/vmlinuz"
cp "${INITRD}" "${ISO_DIR}/casper/initrd"

echo "==> [3/4] Compressing rootfs into filesystem.squashfs..."
mksquashfs "${ROOTFS}" "${ISO_DIR}/casper/filesystem.squashfs" -comp zstd -Xcompression-level 15 -e boot

printf $(du -sx --block-size=1 "${ROOTFS}" | cut -f1) > "${ISO_DIR}/casper/filesystem.size"

cat << 'GRUBCFG' > "${ISO_DIR}/boot/grub/grub.cfg"
set default="0"
set timeout=5

menuentry "Zoho OS 1.0 (KDE Plasma Wayland)" {
    linux /casper/vmlinuz boot=casper quiet splash ---
    initrd /casper/initrd
}

menuentry "Zoho OS 1.0 (Safe Graphics / Debug)" {
    linux /casper/vmlinuz boot=casper nomodeset ---
    initrd /casper/initrd
}
GRUBCFG

echo "==> [4/4] Building hybrid UEFI/BIOS bootable ISO at ${OUT_ISO}..."
grub-mkrescue -o "${OUT_ISO}" "${ISO_DIR}" -- -volid "ZOHO_OS_1_0"

echo "==> ISO successfully generated:"
ls -lh "${OUT_ISO}"
