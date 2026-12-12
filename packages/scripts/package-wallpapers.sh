#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PKG_DIR="${WORKSPACE}/iso/work/zoho-os-wallpapers-pkg"
OUT_DEB="${WORKSPACE}/iso/work/zoho-os-wallpapers_1.0.0_all.deb"

rm -rf "${PKG_DIR}"
mkdir -p "${PKG_DIR}/DEBIAN" "${PKG_DIR}/usr/share/wallpapers" "${PKG_DIR}/usr/share/doc/zoho-os-wallpapers"
cp -r "${WORKSPACE}/artworks/wallpapers/Zoho-"* "${PKG_DIR}/usr/share/wallpapers/"
cp "${WORKSPACE}/artworks/wallpapers/LICENSING.md" "${PKG_DIR}/usr/share/doc/zoho-os-wallpapers/LICENSING.md"

cat << 'CTRL' > "${PKG_DIR}/DEBIAN/control"
Package: zoho-os-wallpapers
Version: 1.0.0
Section: x11
Priority: optional
Architecture: all
Maintainer: Alison Pinto <alison@zoho-os.local>
Description: Official ZohoOS Multi-Resolution Wallpaper Collection
 Includes 6 dark and light KDE Plasma wallpapers in 1080p, 1440p, and 4K resolutions.
CTRL

dpkg-deb --build --root-owner-group "${PKG_DIR}" "${OUT_DEB}"
echo "Packaged: ${OUT_DEB}"
