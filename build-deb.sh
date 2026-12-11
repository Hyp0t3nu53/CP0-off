#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$(mktemp -d)"

mkdir -p "${PKG_DIR}/DEBIAN"
mkdir -p "${PKG_DIR}/usr/share/APPLaunch/apps/power-off"
mkdir -p "${PKG_DIR}/usr/share/APPLaunch/applications"
mkdir -p "${PKG_DIR}/usr/share/APPLaunch/share/images"

cp "${SCRIPT_DIR}/poweroff.sh" "${PKG_DIR}/usr/share/APPLaunch/apps/power-off/poweroff.sh"
cp "${SCRIPT_DIR}/power-off.desktop" "${PKG_DIR}/usr/share/APPLaunch/applications/power-off.desktop"
cp "${SCRIPT_DIR}/power-off.png" "${PKG_DIR}/usr/share/APPLaunch/share/images/power-off.png"

chmod 0755 "${PKG_DIR}/usr/share/APPLaunch/apps/power-off/poweroff.sh"

cat << 'EOF' > "${PKG_DIR}/DEBIAN/control"
Package: cp0-off
Version: 1.2.1
Section: utils
Priority: optional
Architecture: all
Maintainer: Hyp0t3nu53
Description: Instant zero-GUI, SD-safe Power Off app for M5Stack CardputerZero
 Force-closes running apps, flushes SD buffers, remounts filesystems read-only
 via SysRq, and powers off in under 1 second without SD card corruption.
EOF

OUT_DEB="${SCRIPT_DIR}/cp0-off_1.2.1_all.deb"
dpkg-deb --build --root-owner-group "${PKG_DIR}" "${OUT_DEB}"
rm -rf "${PKG_DIR}"
echo "Built ${OUT_DEB}"
