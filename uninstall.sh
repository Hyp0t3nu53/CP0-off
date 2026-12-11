#!/usr/bin/env bash
set -euo pipefail
sudo apt remove -y cp0-off || true
# Leftovers from the old non-deb installer
sudo rm -rf /usr/share/APPLaunch/apps/power-off
sudo rm -f /usr/share/APPLaunch/applications/power-off.desktop \
           /usr/share/APPLaunch/share/images/power-off.png \
           /etc/sudoers.d/cardputer-poweroff /etc/sudoers.d/cp0-off
echo "Uninstalled."
