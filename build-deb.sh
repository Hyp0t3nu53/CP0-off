#!/usr/bin/env bash
set -euo pipefail

APP_ID="power-off"
VERSION="1.2.0"
ARCH="arm64"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$(mktemp -d)"

mkdir -p "${PKG_DIR}/DEBIAN"
mkdir -p "${PKG_DIR}/usr/share/APPLaunch/apps/${APP_ID}"
mkdir -p "${PKG_DIR}/usr/share/APPLaunch/applications"
mkdir -p "${PKG_DIR}/usr/share/APPLaunch/share/images"

cp "${SCRIPT_DIR}/poweroff.sh" "${PKG_DIR}/usr/share/APPLaunch/apps/${APP_ID}/poweroff.sh"
cp "${SCRIPT_DIR}/power-off.desktop" "${PKG_DIR}/usr/share/APPLaunch/applications/power-off.desktop"
cp "${SCRIPT_DIR}/power-off.png" "${PKG_DIR}/usr/share/APPLaunch/share/images/power-off.png"

chmod 0755 "${PKG_DIR}/usr/share/APPLaunch/apps/${APP_ID}/poweroff.sh"

cat << EOF > "${PKG_DIR}/DEBIAN/control"
Package: ${APP_ID}
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: ${ARCH}
Maintainer: Hyp0t3nu53
Description: Fast SD-safe Power Off app for M5Stack CardputerZero
 Renders instant /dev/fb0 feedback, pre-flushes SD buffers, stops network daemons
 in parallel, and caps shutdown time at ~3-4.5 seconds without SD corruption.
EOF

OUT_DEB="${SCRIPT_DIR}/${APP_ID}_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "${PKG_DIR}" "${OUT_DEB}"
rm -rf "${PKG_DIR}"
echo "Built ${OUT_DEB}"
