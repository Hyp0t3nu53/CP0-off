#!/usr/bin/env bash
set -euo pipefail

echo "Removing Power Off app from APPLaunch..."
sudo rm -rf /usr/share/APPLaunch/apps/power-off
sudo rm -f /usr/share/APPLaunch/applications/power-off.desktop
sudo rm -f /usr/share/APPLaunch/share/images/power-off.png
sudo rm -f /etc/sudoers.d/cardputer-poweroff
echo "Uninstalled."
