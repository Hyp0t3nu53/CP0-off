#!/usr/bin/env bash
# CP0-off 1.2.2 - zero-GUI, SD-safe, fast power off for M5Stack CardputerZero.
# Installed at /usr/share/APPLaunch/apps/power-off/poweroff.sh
#
# Never draws to the display, never SIGKILLs the launcher, never uses
# `poweroff -f` / SysRq-o (the m5ioe1 power cut happens in systemd-shutdown).

export PATH=/usr/sbin:/usr/bin:/sbin:/bin
INSTALLED=/usr/share/APPLaunch/apps/power-off/poweroff.sh
DROPIN_DIR=/etc/systemd/system.conf.d
DROPIN=$DROPIN_DIR/10-fast-shutdown.conf
TAG=cp0-off

log() { logger -t "$TAG" -- "$*" >/dev/null 2>&1 || true; }

# ---------------------------------------------------------------------------
# Stage 1: launched by APPLaunch as a normal user with no TTY -> become root.
# `sudo -n` can never block on a password prompt.
# ---------------------------------------------------------------------------
if [ "$(id -u)" -ne 0 ]; then
    sudo -n "$INSTALLED" </dev/null >/dev/null 2>&1 && exit 0
    # Fallback: logind/polkit lets the active local-session user power off.
    log "sudo -n failed; falling back to polkit poweroff"
    systemctl --no-block poweroff </dev/null >/dev/null 2>&1 && { sleep 30; exit 0; }
    exit 1
fi

# ---------------------------------------------------------------------------
# Stage 2: running as root. Ignore double taps.
# ---------------------------------------------------------------------------
exec 9>/run/cp0-off.lock
flock -n 9 || exit 0
exec </dev/null >/dev/null 2>&1

log "power off requested"

# 1. Cap per-unit stop timeouts so a stuck service can't stall shutdown.
#    (Shipped in the .deb; self-heals here if the file was removed.)
if [ "$(systemctl show -P DefaultTimeoutStopUSec 2>/dev/null)" != "2s" ]; then
    if [ ! -f "$DROPIN" ]; then
        mkdir -p "$DROPIN_DIR"
        printf '[Manager]\nDefaultTimeoutStopSec=2s\n' > "$DROPIN"
    fi
    timeout 5 systemctl daemon-reexec || true
fi

# 2. Ask slow network/radio daemons to stop; never wait for them.
systemctl --no-block stop \
    tailscaled wpa_supplicant bluetooth avahi-daemon \
    NetworkManager ModemManager || true

# 3. Flush write buffers. Bounded so a flaky card can't hang us forever;
#    systemd syncs again during its own shutdown.
timeout 15 sync || true

# 4. Shut down through systemd ONLY (systemd-shutdown triggers the hardware
#    power cut and blanks the LCD/backlight). Fallbacks also go via systemd.
if systemctl --no-block --ignore-inhibitors poweroff \
   || systemctl --no-block poweroff \
   || shutdown -P now; then
    # Keep this process (and so the launcher) parked until systemd takes
    # the system down, so nothing redraws in the meantime.
    sleep 30
    exit 0
fi

log "all poweroff attempts failed"
exit 1
