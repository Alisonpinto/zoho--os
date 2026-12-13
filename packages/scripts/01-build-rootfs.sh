#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/workspace"
BASE_TAR="${WORKSPACE}/iso/base/ubuntu-base-26.04.1-base-amd64.tar.gz"
ROOTFS="${WORKSPACE}/iso/work/rootfs"

if [[ ! -f "${BASE_TAR}" ]]; then
    echo "ERROR: Base tarball not found at ${BASE_TAR}"
    exit 1
fi

echo "==> [1/8] Preparing clean rootfs at ${ROOTFS}..."
rm -rf "${ROOTFS}"
mkdir -p "${ROOTFS}"
tar -xzf "${BASE_TAR}" -C "${ROOTFS}"

echo "==> [2/8] Configuring DNS, APT pins (no Firefox/Snap) & ubuntu.sources..."
cp /etc/resolv.conf "${ROOTFS}/etc/resolv.conf"
mkdir -p "${ROOTFS}/etc/apt/preferences.d"
cp "${WORKSPACE}/packages/configurations/apt/99-no-firefox-no-snap" "${ROOTFS}/etc/apt/preferences.d/99-no-firefox-no-snap"

if [[ -f "${ROOTFS}/etc/apt/sources.list.d/ubuntu.sources" ]]; then
    sed -i 's/^Components: main restricted$/Components: main restricted universe multiverse/' "${ROOTFS}/etc/apt/sources.list.d/ubuntu.sources"
else
    cat << 'SOURCES' > "${ROOTFS}/etc/apt/sources.list"
deb http://archive.ubuntu.com/ubuntu resolute main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu resolute-updates main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu resolute-security main restricted universe multiverse
SOURCES
fi

echo "==> [3/8] Mounting virtual filesystems for isolated chroot..."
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

echo "==> [4/8] Installing Kernel, KDE Plasma, Wayland, Calamares & System Packages..."
PACKAGES=$(grep -vE '^\s*#|^\s*$' "${WORKSPACE}/packages/kde-plasma/packages.list" | tr '\n' ' ')
chroot "${ROOTFS}" /usr/bin/env DEBIAN_FRONTEND=noninteractive bash -c "
    apt-get update &&
    apt-get install -y --no-install-recommends ${PACKAGES}
"

echo "==> [5/8] Installing Zoho Ulaa Browser as Default Web Browser..."
chroot "${ROOTFS}" /usr/bin/env DEBIAN_FRONTEND=noninteractive bash -c "
    curl -fsSL https://ulaa.com/release/linux/stable/install-ulaa-browser.sh -o /tmp/install-ulaa.sh &&
    chmod +x /tmp/install-ulaa.sh &&
    yes | bash /tmp/install-ulaa.sh &&
    rm -f /tmp/install-ulaa.sh &&
    apt-get clean &&
    rm -rf /var/lib/apt/lists/*
"

ULAA_DESKTOP=$(find "${ROOTFS}/usr/share/applications" -iname "*ulaa*.desktop" -printf "%f\n" | head -n 1)
ULAA_DESKTOP="${ULAA_DESKTOP:-ulaa-browser.desktop}"

mkdir -p "${ROOTFS}/etc/xdg" "${ROOTFS}/etc/skel/.config"
cat << MIME > "${ROOTFS}/etc/xdg/mimeapps.list"
[Default Applications]
text/html=${ULAA_DESKTOP}
x-scheme-handler/http=${ULAA_DESKTOP}
x-scheme-handler/https=${ULAA_DESKTOP}
x-scheme-handler/about=${ULAA_DESKTOP}
x-scheme-handler/unknown=${ULAA_DESKTOP}
MIME
cp "${ROOTFS}/etc/xdg/mimeapps.list" "${ROOTFS}/etc/skel/.config/mimeapps.list"

echo "==> [6/8] Configuring Zoho OS identity, Wayland SDDM & live user..."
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

echo "==> [7/8] Installing Calamares, Wallpapers & Default Plasma Wallpaper Config..."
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

mkdir -p "${ROOTFS}/usr/share/wallpapers"
cp -r "${WORKSPACE}/artworks/wallpapers/Zoho-"* "${ROOTFS}/usr/share/wallpapers/"
mkdir -p "${ROOTFS}/usr/share/doc/zoho-os"
cp "${WORKSPACE}/artworks/wallpapers/LICENSING.md" "${ROOTFS}/usr/share/doc/zoho-os/WALLPAPER-LICENSING.md"
chmod -R a+rX "${ROOTFS}/usr/share/wallpapers/Zoho-"*

# Override default wallpaper in Breeze Look-and-Feel & Plasma Desktop shell layout
for lnf in org.kde.breeze.desktop org.kde.breezedark.desktop; do
    DEFAULTS_FILE="${ROOTFS}/usr/share/plasma/look-and-feel/${lnf}/contents/defaults"
    if [[ -f "${DEFAULTS_FILE}" ]]; then
        sed -i 's/^Image=.*/Image=Zoho-Dark-ColorLogo/' "${DEFAULTS_FILE}"
    fi
done

LAYOUT_JS="${ROOTFS}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/layout.js"
cp "${WORKSPACE}/packages/configurations/plasma/zoho-panel-layout.js" "${LAYOUT_JS}"
cp "${WORKSPACE}/packages/configurations/plasma/plasmashellrc" "${ROOTFS}/etc/xdg/plasmashellrc"
cp "${WORKSPACE}/packages/configurations/plasma/plasmanotifyrc" "${ROOTFS}/etc/xdg/plasmanotifyrc"

# Install ZohoOS global keyboard shortcuts, virtual desktops & shortcut guide
cp "${WORKSPACE}/packages/configurations/shortcuts/kwinrc" "${ROOTFS}/etc/xdg/kwinrc"
cp "${WORKSPACE}/packages/configurations/shortcuts/kglobalshortcutsrc" "${ROOTFS}/etc/xdg/kglobalshortcutsrc"

# Configure system-wide default applications & persistent MIME associations
cp "${WORKSPACE}/packages/configurations/mimeapps/mimeapps.list" "${ROOTFS}/etc/xdg/mimeapps.list"
mkdir -p "${ROOTFS}/usr/share/applications"
cp "${WORKSPACE}/packages/configurations/mimeapps/mimeapps.list" "${ROOTFS}/usr/share/applications/kde-mimeapps.list"
chroot "${ROOTFS}" bash -c "
    update-mime-database /usr/share/mime 2>/dev/null || true
    update-desktop-database /usr/share/applications 2>/dev/null || true
"
mkdir -p "${ROOTFS}/usr/share/doc/zoho-os"
cp "${WORKSPACE}/artworks/branding/KEYBOARD-SHORTCUTS.md" "${ROOTFS}/usr/share/doc/zoho-os/KEYBOARD-SHORTCUTS.md"
cp "${WORKSPACE}/docs/ZOHO-WORKPLACE-APPS.md" "${ROOTFS}/usr/share/doc/zoho-os/ZOHO-WORKPLACE-APPS.md"
cp "${WORKSPACE}/docs/ZOHO-WORKDRIVE-INTEGRATION.md" "${ROOTFS}/usr/share/doc/zoho-os/ZOHO-WORKDRIVE-INTEGRATION.md"

# Install Zoho WorkDrive sync wrapper, autostart, Dolphin Places & KIO service menu
install -m 0755 "${WORKSPACE}/packages/configurations/workdrive/zoho-workdrive-sync" "${ROOTFS}/usr/local/bin/zoho-workdrive-sync"
mkdir -p "${ROOTFS}/etc/xdg/autostart" "${ROOTFS}/usr/share/kio/servicemenus" "${ROOTFS}/etc/skel/Zoho WorkDrive" "${ROOTFS}/etc/skel/.local/share"
cp "${WORKSPACE}/packages/configurations/workdrive/zoho-workdrive-sync.desktop" "${ROOTFS}/etc/xdg/autostart/zoho-workdrive-sync.desktop"
cp "${WORKSPACE}/packages/configurations/workdrive/zoho-workdrive-servicemenu.desktop" "${ROOTFS}/usr/share/kio/servicemenus/zoho-workdrive.desktop"
cp "${WORKSPACE}/packages/configurations/workdrive/skel/.local/share/user-places.xbel" "${ROOTFS}/etc/skel/.local/share/user-places.xbel"
cat << 'DIRENTRY' > "${ROOTFS}/etc/skel/Zoho WorkDrive/.directory"
[Desktop Entry]
Icon=folder-cloud
DIRENTRY

# Install ZohoOS Application Launcher icon, Kickoff favorites & Zoho Suite menu category
mkdir -p "${ROOTFS}/usr/share/icons/hicolor/256x256/apps"
cp "${WORKSPACE}/artworks/icons/AppLauncher.png" "${ROOTFS}/usr/share/icons/hicolor/256x256/apps/zoho-start.png"
mkdir -p "${ROOTFS}/usr/share/icons/hicolor/256x256/places" "${ROOTFS}/usr/share/pixmaps"
cp "${WORKSPACE}/artworks/icons/AppLauncher.png" "${ROOTFS}/usr/share/pixmaps/zoho-start.png"
cp "${WORKSPACE}/artworks/icons/AppLauncher.png" "${ROOTFS}/usr/share/icons/hicolor/256x256/places/start-here-kde.png"
cp "${WORKSPACE}/artworks/icons/AppLauncher.png" "${ROOTFS}/usr/share/icons/hicolor/256x256/places/start-here-kde-symbolic.png"
mkdir -p "${ROOTFS}/usr/share/desktop-directories" "${ROOTFS}/etc/xdg/menus/applications-merged"
cp "${WORKSPACE}/packages/configurations/launcher/zoho-suite.directory" "${ROOTFS}/usr/share/desktop-directories/zoho-suite.directory"
cp "${WORKSPACE}/packages/configurations/launcher/zoho-suite.menu" "${ROOTFS}/etc/xdg/menus/applications-merged/zoho-suite.menu"
cp "${WORKSPACE}/packages/configurations/launcher/kickoffrc" "${ROOTFS}/etc/xdg/kickoffrc"

mkdir -p "${ROOTFS}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates"
cp "${WORKSPACE}/packages/configurations/plasma/set-default-wallpaper.js" \
   "${ROOTFS}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/01-zoho-default-wallpaper.js"

echo "==> [7b/8] Installing Zoho Suite Launchers, SDDM Wallpaper & Dark Theme Defaults..."
# Install all Zoho application components directly into target rootfs.
bash "${WORKSPACE}/packages/configurations/zoho-apps/create-zoho-apps.sh" "${ROOTFS}"

# Fail the build if the required launcher is missing.
if [[ ! -x "${ROOTFS}/usr/local/bin/zoho-app-launcher" ]]; then
    echo "ERROR: Zoho application launcher missing from rootfs." >&2
    exit 1
fi

cp "${WORKSPACE}/packages/configurations/branding/kcm-about-distrorc" "${ROOTFS}/etc/xdg/kcm-about-distrorc"

mkdir -p "${ROOTFS}/usr/share/sddm/themes/breeze"
cat << 'SDDMTHEME' > "${ROOTFS}/usr/share/sddm/themes/breeze/theme.conf.user"
[General]
background=/usr/share/wallpapers/Zoho-Dark-ColorLogo/contents/images/1920x1080.png
type=image
blur=true
SDDMTHEME
cp "${WORKSPACE}/packages/configurations/sddm/20-zoho-theme.conf" "${ROOTFS}/etc/sddm.conf.d/20-zoho-theme.conf"

mkdir -p "${ROOTFS}/usr/share/icons/ZohoOS"
cp -r "${WORKSPACE}/artworks/icons/ZohoOS/"* "${ROOTFS}/usr/share/icons/ZohoOS/"
chmod -R a+rX "${ROOTFS}/usr/share/icons/ZohoOS"
chroot "${ROOTFS}" gtk-update-icon-cache -f /usr/share/icons/ZohoOS 2>/dev/null || true
chroot "${ROOTFS}" gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true

mkdir -p "${ROOTFS}/usr/share/color-schemes" "${ROOTFS}/usr/share/plasma/look-and-feel"
cp "${WORKSPACE}/artworks/themes/color-schemes/"*.colors "${ROOTFS}/usr/share/color-schemes/"
cp -r "${WORKSPACE}/artworks/themes/look-and-feel/"* "${ROOTFS}/usr/share/plasma/look-and-feel/"
chmod -R a+rX "${ROOTFS}/usr/share/color-schemes" "${ROOTFS}/usr/share/plasma/look-and-feel/org.zohoos."*
cp "${WORKSPACE}/packages/configurations/themes/breezerc" "${ROOTFS}/etc/xdg/breezerc"
cp "${WORKSPACE}/packages/configurations/themes/zoho-theme" "${ROOTFS}/usr/local/bin/zoho-theme"
chmod +x "${ROOTFS}/usr/local/bin/zoho-theme"

cat << 'KDEGLOBALS' > "${ROOTFS}/etc/xdg/kdeglobals"
[General]
BrowserApplication=ulaa-browser.desktop
ColorScheme=ZohoOSDark
Name=ZohoOS Dark

[KDE]
LookAndFeelPackage=org.zohoos.dark.desktop
widgetStyle=Breeze

[Icons]
Theme=ZohoOS
KDEGLOBALS

echo "==> [8/8] Updating initramfs & cleaning temporary chroot files..."
# Install & activate ZohoOS Plymouth boot splash theme before building initramfs
mkdir -p "${ROOTFS}/usr/share/plymouth/themes/zoho-os"
cp -r "${WORKSPACE}/artworks/plymouth/zoho-os/"* "${ROOTFS}/usr/share/plymouth/themes/zoho-os/"
chmod -R a+rX "${ROOTFS}/usr/share/plymouth/themes/zoho-os"
mkdir -p "${ROOTFS}/etc/plymouth"
cat << 'PLYCONF' > "${ROOTFS}/etc/plymouth/plymouthd.conf"
[Daemon]
Theme=zoho-os
ShowDelay=0
DeviceTimeout=8
PLYCONF
chroot "${ROOTFS}" bash -c "
    update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth /usr/share/plymouth/themes/zoho-os/zoho-os.plymouth 200 &&
    update-alternatives --set default.plymouth /usr/share/plymouth/themes/zoho-os/zoho-os.plymouth
"

chroot "${ROOTFS}" update-initramfs -u -k all
rm -f "${ROOTFS}/etc/resolv.conf"
ln -sf /run/systemd/resolve/stub-resolv.conf "${ROOTFS}/etc/resolv.conf"

echo "==> RootFS build complete!"
