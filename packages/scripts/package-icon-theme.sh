#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PKG_DIR="${WORKSPACE}/iso/work/zoho-os-icon-theme-pkg"
OUT_DEB="${WORKSPACE}/iso/work/zoho-os-icon-theme_1.0.0_all.deb"

rm -rf "${PKG_DIR}"
mkdir -p "${PKG_DIR}/DEBIAN" "${PKG_DIR}/usr/share/icons/ZohoOS"
cp -r "${WORKSPACE}/artworks/icons/ZohoOS/"* "${PKG_DIR}/usr/share/icons/ZohoOS/"

cat << 'CTRL' > "${PKG_DIR}/DEBIAN/control"
Package: zoho-os-icon-theme
Version: 1.0.0
Section: x11
Priority: optional
Architecture: all
Depends: papirus-icon-theme, breeze-icon-theme
Maintainer: Alison Pinto <alison@zoho-os.local>
Description: Official ZohoOS Desktop Icon Theme
 Custom rounded SVG folder and Zoho Suite application icons inheriting Papirus-Dark and Breeze-Dark.
CTRL

dpkg-deb --build --root-owner-group "${PKG_DIR}" "${OUT_DEB}"
echo "Packaged: ${OUT_DEB}"
