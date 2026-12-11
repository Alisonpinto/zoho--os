#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/workspace"
BASE_TAR="${WORKSPACE}/iso/base/ubuntu-base-26.04.1-base-amd64.tar.gz"
ROOTFS="${WORKSPACE}/iso/work/rootfs"

if [[ ! -f "${BASE_TAR}" ]]; then
    echo "ERROR: Base tarball not found at ${BASE_TAR}"
    exit 1
fi

echo "==> [1/7] Preparing clean rootfs at ${ROOTFS}..."
rm -rf "${ROOTFS}"
mkdir -p "${ROOTFS}"
tar -xzf "${BASE_TAR}" -C "${ROOTFS}"

echo "==> [2/7] Configuring DNS and enabling universe/multiverse in ubuntu.sources..."
cp /etc/resolv.conf "${ROOTFS}/etc/resolv.conf"
if [[ -f "${ROOTFS}/etc/apt/sources.list.d/ubuntu.sources" ]]; then
    sed -i 's/^Components: main restricted$/Components: main restricted universe multiverse/' "${ROOTFS}/etc/apt/sources.list.d/ubuntu.sources"
else
    cat << 'SOURCES' > "${ROOTFS}/etc/apt/sources.list"
deb http://archive.ubuntu.com/ubuntu resolute main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu resolute-updates main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu resolute-security main restricted universe multiverse
SOURCES
fi

echo "==> [3/7] Mounting virtual filesystems for isolated chroot..."
mount --bind /dev "${ROOTFS}/dev"
mount --bind /dev/pts "${ROOTFS}/dev/pts"
mount -t proc proc "${ROOTFS}/proc"
mount -t sysfs sysfs "${ROOTFS}/sys"

cleanup() {
    umount -lf "${ROOTFS}/dev/pts" 2>/dev/null || true
    umount -lf "${ROOTFS}/dev" 2>/dev/null || true
    umount -lf "${ROOTFS}/proc" 2>/dev/null || true
    umount -lf "${ROOTFS}/sys" 2>/dev/null || true
}
trap cleanup EXIT

echo "==> [4/7] Installing Kernel, KDE Plasma, Wayland, Calamares & System Packages..."
PACKAGES=$(grep -vE '^\s*#|^\s*$' "${WORKSPACE}/packages/kde-plasma/packages.list" | tr '\n' ' ')
chroot "${ROOTFS}" /usr/bin/env DEBIAN_FRONTEND=noninteractive bash -c "
    apt-get update &&
    apt-get install -y --no-install-recommends ${PACKAGES} &&
    apt-get clean &&
    rm -rf /var/lib/apt/lists/*
"

echo "==> [5/7] Configuring Zoho OS identity, Wayland SDDM & live user..."
cat << 'OSREL' > "${ROOTFS}/etc/os-release"
PRETTY_NAME="Zoho OS 1.0 (Resolute)"
NAME="Zoho OS"
VERSION_ID="1.0"
VERSION="1.0 (Resolute)"
ID=zohoos
ID_LIKE=ubuntu
HOME_URL="https://github.com/Alisonpinto/zoho--os"
UBUNTU_CODENAME=resolute
OSREL

echo "zoho-os" > "${ROOTFS}/etc/hostname"

mkdir -p "${ROOTFS}/etc/sddm.conf.d"
cp "${WORKSPACE}/packages/configurations/sddm/10-wayland.conf" "${ROOTFS}/etc/sddm.conf.d/10-wayland.conf"

chroot "${ROOTFS}" bash -c "
    locale-gen en_US.UTF-8 &&
    update-locale LANG=en_US.UTF-8 &&
    id -u zoho &>/dev/null || useradd -m -s /bin/bash -G sudo,adm,video,audio,plugdev zoho &&
    echo 'zoho:zoho' | chpasswd && passwd -u zoho &&
    echo 'zoho ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/zoho-live &&
    chmod 440 /etc/sudoers.d/zoho-live &&
    systemctl enable sddm NetworkManager
"

echo "==> [6/7] Installing Calamares configurations & Desktop installer shortcut..."
mkdir -p "${ROOTFS}/etc/calamares/modules"
cp "${WORKSPACE}/packages/calamares/settings.conf" "${ROOTFS}/etc/calamares/settings.conf"
cp "${WORKSPACE}/packages/calamares/modules/"*.conf "${ROOTFS}/etc/calamares/modules/"

mkdir -p "${ROOTFS}/home/zoho/Desktop"
cat << 'DESKTOP' > "${ROOTFS}/home/zoho/Desktop/install-zoho-os.desktop"
[Desktop Entry]
Type=Application
Version=1.0
Name=Install Zoho OS
GenericName=System Installer
Comment=Install Zoho OS to disk
Exec=sudo -E calamares
Icon=calamares
Terminal=false
Categories=Qt;System;
DESKTOP
chmod +x "${ROOTFS}/home/zoho/Desktop/install-zoho-os.desktop"
chroot "${ROOTFS}" chown -R zoho:zoho /home/zoho/Desktop

echo "==> [7/7] Updating initramfs & cleaning temporary chroot files..."
chroot "${ROOTFS}" update-initramfs -u -k all
rm -f "${ROOTFS}/etc/resolv.conf"
ln -sf /run/systemd/resolve/stub-resolv.conf "${ROOTFS}/etc/resolv.conf"

echo "==> RootFS build complete!"
