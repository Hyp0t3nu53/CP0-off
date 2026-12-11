#!/usr/bin/env bash
# Dev installer: builds the .deb and installs it, so it matches the store package.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
bash ./build-deb.sh
sudo apt install -y --reinstall "./cp0-off_1.2.2_all.deb"
echo "Installed. Reboot once (sudo reboot) if the Power Off tile is not visible."
