#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-1.0.0}"
PKG_NAME="cp0-off"
BUILD_DIR="$(mktemp -d)"
PKG_ROOT="$BUILD_DIR/${PKG_NAME}_${VERSION}_all"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$PKG_ROOT/DEBIAN" \
         "$PKG_ROOT/usr/share/APPLaunch/applications" \
         "$PKG_ROOT/usr/share/APPLaunch/apps/power-off" \
         "$PKG_ROOT/usr/share/APPLaunch/share/images"

cp "$SCRIPT_DIR/power-off.desktop" "$PKG_ROOT/usr/share/APPLaunch/applications/power-off.desktop"
cp "$SCRIPT_DIR/poweroff.sh" "$PKG_ROOT/usr/share/APPLaunch/apps/power-off/poweroff.sh"
cp "$SCRIPT_DIR/power-off.png" "$PKG_ROOT/usr/share/APPLaunch/share/images/power-off.png"

chmod 0644 "$PKG_ROOT/usr/share/APPLaunch/applications/power-off.desktop" \
           "$PKG_ROOT/usr/share/APPLaunch/share/images/power-off.png"
chmod 0755 "$PKG_ROOT/usr/share/APPLaunch/apps/power-off/poweroff.sh"

cat << EOF > "$PKG_ROOT/DEBIAN/control"
Package: $PKG_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: all
Depends: bash
Maintainer: Hyp0t3nu53 <https://github.com/Hyp0t3nu53/CP0-off>
Homepage: https://github.com/Hyp0t3nu53/CP0-off
Description: Zero-GUI instant software shutdown tile for Cardputer Zero
 Adds a Power Off tile to APPLaunch that flushes disk buffers and triggers
 a clean software shutdown without requiring terminal commands.
EOF

chmod 0644 "$PKG_ROOT/DEBIAN/control"

OUT_FILE="$SCRIPT_DIR/${PKG_NAME}_${VERSION}_all.deb"
dpkg-deb --build --root-owner-group "$PKG_ROOT" "$OUT_FILE"
rm -rf "$BUILD_DIR"
echo "Built $OUT_FILE"
