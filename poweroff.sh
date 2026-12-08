#!/usr/bin/env bash
set -euo pipefail

# Flush filesystem buffers before halting
sync

# Trigger clean kernel/systemd shutdown without password prompt
exec sudo -n /sbin/poweroff
