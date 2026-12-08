#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/usr/share/APPLaunch/apps/power-off"
DESKTOP_DIR="/usr/share/APPLaunch/applications"
IMG_DIR="/usr/share/APPLaunch/share/images"
SUDOERS_FILE="/etc/sudoers.d/cardputer-poweroff"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_USER="${SUDO_USER:-$USER}"

echo "Installing Power Off app for APPLaunch..."

sudo mkdir -p "$APP_DIR" "$DESKTOP_DIR" "$IMG_DIR"

sudo cp "$SCRIPT_DIR/poweroff.sh" "$APP_DIR/poweroff.sh"
sudo cp "$SCRIPT_DIR/power-off.desktop" "$DESKTOP_DIR/power-off.desktop"
sudo cp "$SCRIPT_DIR/power-off.png" "$IMG_DIR/power-off.png"

sudo chmod 755 "$APP_DIR" "$APP_DIR/poweroff.sh"
sudo chmod 644 "$DESKTOP_DIR/power-off.desktop" "$IMG_DIR/power-off.png"

# Configure passwordless /sbin/poweroff for the current user
TMP_SUDOERS="$(mktemp)"
printf '%s ALL=(ALL) NOPASSWD: /sbin/poweroff\n' "$TARGET_USER" > "$TMP_SUDOERS"
sudo visudo -cf "$TMP_SUDOERS" >/dev/null
sudo install -m 0440 -o root -g root "$TMP_SUDOERS" "$SUDOERS_FILE"
rm -f "$TMP_SUDOERS"

echo "Installed successfully."
echo "Reboot once (sudo reboot) to see the 'Power Off' tile in APPLaunch."
