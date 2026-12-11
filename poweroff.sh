#!/usr/bin/env bash
set -euo pipefail

# 1. Elevate to root (passwordless sudo on stock Cardebian)
if [ "$(id -u)" -ne 0 ]; then
  exec sudo -n "$0" "$@" 2>/dev/null || exec sudo "$0" "$@"
fi

# 2. Detach into a new session so closing the launcher never kills this script
if [ "${CP0_DETACHED:-0}" != "1" ]; then
  exec setsid env CP0_DETACHED=1 "$0" "$@" </dev/null >/dev/null 2>&1
fi

# 3. Cap systemd service stop timeout at 3s
if [ ! -f /etc/systemd/system.conf.d/10-fast-shutdown.conf ]; then
  mkdir -p /etc/systemd/system.conf.d
  printf "[Manager]\nDefaultTimeoutStopSec=3s\n" > /etc/systemd/system.conf.d/10-fast-shutdown.conf
  systemctl daemon-reexec >/dev/null 2>&1 || true
fi

# 4. Ask user apps & launcher to close cleanly, then force-kill after 0.25s
USER_PIDS=$(ps -eo uid=,pid= | awk '$1 >= 1000 && $1 < 65534 {print $2}')
[ -n "$USER_PIDS" ] && kill -TERM $USER_PIDS 2>/dev/null || true
pkill -TERM -f "M5CardputerZero|czctl|cz-deck|uxplay|qemu-system" 2>/dev/null || true
systemctl stop --no-block tailscaled wpa_supplicant bluetooth avahi-daemon NetworkManager ModemManager >/dev/null 2>&1 || true

sleep 0.25
USER_PIDS=$(ps -eo uid=,pid= | awk '$1 >= 1000 && $1 < 65534 {print $2}')
[ -n "$USER_PIDS" ] && kill -KILL $USER_PIDS 2>/dev/null || true
pkill -KILL -f "M5CardputerZero|czctl|cz-deck|uxplay|qemu-system" 2>/dev/null || true

# 5. Flush SD card write buffers before triggering hardware poweroff
sync

# 6. Fallback: single --force jumps straight to systemd-shutdown (keeps M5IOE1 power-cut hooks intact)
nohup /bin/sh -c 'sleep 3.5; sync; systemctl poweroff --force' >/dev/null 2>&1 &

# 7. Run clean systemd poweroff so m5ioe1 / powerfail_suo cuts board power
exec systemctl poweroff --no-block
