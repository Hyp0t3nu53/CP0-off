#!/usr/bin/env bash
set -euo pipefail

# 1. Elevate to root (passwordless sudo on stock Cardebian, interactive prompt on Gh0st OS)
if [ "$(id -u)" -ne 0 ]; then
  exec sudo -n "$0" "$@" 2>/dev/null || exec sudo "$0" "$@"
fi

# 2. Detach into a new session so force-closing the launcher never kills this script
if [ "${CP0_DETACHED:-0}" != "1" ]; then
  exec setsid env CP0_DETACHED=1 "$0" "$@" </dev/null >/dev/null 2>&1
fi

# 3. Keep 3s systemd stop-timeout cap on disk as a fallback for normal reboots/shutdowns
if [ ! -f /etc/systemd/system.conf.d/10-fast-shutdown.conf ]; then
  mkdir -p /etc/systemd/system.conf.d
  printf "[Manager]\nDefaultTimeoutStopSec=3s\n" > /etc/systemd/system.conf.d/10-fast-shutdown.conf
fi

# 4. Ask all user apps & launcher processes to close cleanly (SIGTERM) + stop slow daemons
USER_PIDS=$(ps -eo uid=,pid= | awk '$1 >= 1000 && $1 < 65534 {print $2}')
[ -n "$USER_PIDS" ] && kill -TERM $USER_PIDS 2>/dev/null || true
pkill -TERM -f "M5CardputerZero|czctl|cz-deck|uxplay|qemu-system" 2>/dev/null || true
systemctl stop --no-block tailscaled wpa_supplicant bluetooth avahi-daemon NetworkManager ModemManager >/dev/null 2>&1 || true

# 5. Give apps 0.35s to finish saving, then force-kill (SIGKILL) anything still open
sleep 0.35
USER_PIDS=$(ps -eo uid=,pid= | awk '$1 >= 1000 && $1 < 65534 {print $2}')
[ -n "$USER_PIDS" ] && kill -KILL $USER_PIDS 2>/dev/null || true
pkill -KILL -f "M5CardputerZero|czctl|cz-deck|uxplay|qemu-system" 2>/dev/null || true

# 6. SD card protection: flush write buffers & cleanly remount all partitions read-only (SysRq-s + SysRq-u)
sync
echo 1 > /proc/sys/kernel/sysrq 2>/dev/null || true
echo s > /proc/sysrq-trigger 2>/dev/null || true
sleep 0.15
echo u > /proc/sysrq-trigger 2>/dev/null || true
sync
sleep 0.1

# 7. Cut power immediately (~0.6s total, zero GUI, zero systemd wait)
poweroff -f || echo o > /proc/sysrq-trigger 2>/dev/null || true
