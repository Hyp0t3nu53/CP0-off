#!/usr/bin/env bash
# Builds cp0-off_<version>_all.deb for the cardputer.cc store (app "0OFF").
# Package name and architecture MUST stay cp0-off / all so uploads are
# treated as updates to the existing app.
# No maintainer scripts and nothing under /etc: the store rejects both.
set -euo pipefail

PKG="cp0-off"
ARCH="all"
VERSION="${1:-1.2.3}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$HERE/${PKG}_${VERSION}_${ARCH}.deb"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

for f in poweroff.sh power-off.desktop power-off.png; do
    [ -f "$HERE/$f" ] || { echo "missing $f" >&2; exit 1; }
done
command -v dpkg-deb >/dev/null || { echo "dpkg-deb not found" >&2; exit 1; }

APP=usr/share/APPLaunch/apps/power-off
install -d -m 0755 \
    "$STAGE/DEBIAN" "$STAGE/$APP" \
    "$STAGE/usr/share/APPLaunch/applications" \
    "$STAGE/usr/share/APPLaunch/share/images" \
    "$STAGE/usr/share/doc/$PKG"

# Payload (strip any CRLF from text files in case they were edited on Windows)
install -m 0755 "$HERE/poweroff.sh"       "$STAGE/$APP/poweroff.sh"
install -m 0644 "$HERE/power-off.desktop" "$STAGE/usr/share/APPLaunch/applications/power-off.desktop"
install -m 0644 "$HERE/power-off.png"     "$STAGE/usr/share/APPLaunch/share/images/power-off.png"
[ -f "$HERE/LICENSE" ] && install -m 0644 "$HERE/LICENSE" "$STAGE/usr/share/doc/$PKG/copyright"
sed -i 's/\r$//' "$STAGE/$APP/poweroff.sh" "$STAGE/usr/share/APPLaunch/applications/power-off.desktop"

SIZE_KB="$(du -sk --exclude=DEBIAN "$STAGE" | cut -f1)"
cat > "$STAGE/DEBIAN/control" <<CONTROL
Package: $PKG
Version: $VERSION
Architecture: $ARCH
Section: utils
Priority: optional
Maintainer: Hyp0t3nu53 <noreply@users.noreply.github.com>
Depends: sudo, systemd
Installed-Size: $SIZE_KB
Homepage: https://github.com/Hyp0t3nu53/CP0-off
Description: Zero-GUI fast Power Off for M5Stack CardputerZero (0OFF)
 Adds a Power Off tile to M5CardputerZero-APPLaunch that shuts down through
 systemd with no UI. On Gh0st OS it points to the side switch instead
 (Gh0st OS has no software power off).
CONTROL

rm -f "$OUT"
dpkg-deb --root-owner-group -Zgzip --build "$STAGE" "$OUT" >/dev/null

echo "Built: $OUT"
dpkg-deb -f "$OUT" Package Version Architecture
dpkg-deb -c "$OUT"
