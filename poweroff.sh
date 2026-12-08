#!/usr/bin/env bash
set -euo pipefail

# Flush filesystem buffers before halting
sync

# Trigger clean shutdown without needing custom sudoers edits:
# 1. Passwordless sudo (standard on Raspberry Pi OS / Cardputer Zero)
# 2. systemd / logind polkit poweroff (allowed for active local console sessions)
if sudo -n /sbin/poweroff 2>/dev/null; then
    exit 0
elif command -v systemctl >/dev/null 2>&1 && systemctl poweroff 2>/dev/null; then
    exit 0
elif command -v loginctl >/dev/null 2>&1 && loginctl poweroff 2>/dev/null; then
    exit 0
else
    exec /sbin/poweroff
fi
