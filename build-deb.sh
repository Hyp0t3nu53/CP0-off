#!/usr/bin/env bash
# Builds cp0-off_<version>_all.deb for the cardputer.cc store (app "0OFF").
# Package name and architecture MUST stay cp0-off / all so uploads are
# treated as updates to the existing app.
set -euo pipefail

PKG="cp0-off"
ARCH="all"
VERSION="${1:-1.2.2}"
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
    "$STAGE/etc/sudoers.d" "$STAGE/etc/systemd/system.conf.d"

# Payload (strip any CRLF from text files in case they were edited on Windows)
install -m 0755 "$HERE/poweroff.sh"       "$STAGE/$APP/poweroff.sh"
install -m 0644 "$HERE/power-off.desktop" "$STAGE/usr/share/APPLaunch/applications/power-off.desktop"
install -m 0644 "$HERE/power-off.png"     "$STAGE/usr/share/APPLaunch/share/images/power-off.png"
sed -i 's/\r$//' "$STAGE/$APP/poweroff.sh" "$STAGE/usr/share/APPLaunch/applications/power-off.desktop"

# Passwordless sudo for exactly this script (must be 0440)
cat > "$STAGE/etc/sudoers.d/cp0-off" <<'SUDOERS'
ALL ALL=(ALL) NOPASSWD: /usr/share/APPLaunch/apps/power-off/poweroff.sh
SUDOERS
chmod 0440 "$STAGE/etc/sudoers.d/cp0-off"
if command -v visudo >/dev/null; then
    visudo -cf "$STAGE/etc/sudoers.d/cp0-off" >/dev/null
else
    echo "warning: visudo not found, sudoers syntax not checked at build time" >&2
fi

# Fast-shutdown systemd drop-in
cat > "$STAGE/etc/systemd/system.conf.d/10-fast-shutdown.conf" <<'CONF'
[Manager]
DefaultTimeoutStopSec=2s
CONF
chmod 0644 "$STAGE/etc/systemd/system.conf.d/10-fast-shutdown.conf"

# Control files (no conffiles list on purpose: upgrades always overwrite sudoers)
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
 Adds a Power Off tile to M5CardputerZero-APPLaunch that syncs the SD card
 and shuts down through systemd in about two seconds with no UI.
CONTROL

cat > "$STAGE/DEBIAN/postinst" <<'POSTINST'
#!/bin/sh
set -e
if [ "$1" = "configure" ]; then
    chmod 0755 /usr/share/APPLaunch/apps/power-off/poweroff.sh
    chmod 0440 /etc/sudoers.d/cp0-off
    # Never leave a broken sudoers file behind (it would break sudo entirely)
    if command -v visudo >/dev/null 2>&1 && ! visudo -cf /etc/sudoers.d/cp0-off >/dev/null 2>&1; then
        echo "cp0-off: invalid sudoers file, removing it" >&2
        rm -f /etc/sudoers.d/cp0-off
    fi
    # Legacy file from the git install.sh
    rm -f /etc/sudoers.d/cardputer-poweroff
    # Apply the 2s stop timeout now instead of waiting for a reboot
    if [ -d /run/systemd/system ] && \
       [ "$(systemctl show -P DefaultTimeoutStopUSec 2>/dev/null)" != "2s" ]; then
        timeout 5 systemctl daemon-reexec >/dev/null 2>&1 || true
    fi
fi
exit 0
POSTINST
chmod 0755 "$STAGE/DEBIAN/postinst"

rm -f "$OUT"
dpkg-deb --root-owner-group -Zgzip --build "$STAGE" "$OUT" >/dev/null

echo "Built: $OUT"
dpkg-deb -f "$OUT" Package Version Architecture
dpkg-deb -c "$OUT"
