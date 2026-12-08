# Cardputer Zero Power Off (APPLaunch)

A lightweight, zero-GUI **Power Off** tile for **M5Stack Cardputer Zero (Cardebian)** that triggers a clean software shutdown (`sudo /sbin/poweroff`) in seconds without opening a terminal or typing a password.

## Why?
Cardebian runs a full Linux `ext4` filesystem on a microSD card. Flipping the hardware power switch while the OS is still running cuts power mid-write and can corrupt system binaries on the SD card. Launching **Power Off** from APPLaunch flushes disk buffers (`sync`) and cleanly halts the Raspberry Pi Compute Module 0 first.

## Included Files
- `power-off.desktop` — APPLaunch entry installed to `/usr/share/APPLaunch/applications/`
- `poweroff.sh` — Flushes buffers and executes `sudo -n /sbin/poweroff`
- `power-off.png` — 100x100 dark-mode squircle icon with a red power symbol (`share/images/power-off.png`)
- `install.sh` — Installs files into `/usr/share/APPLaunch/` and configures validated `sudoers` rules
- `uninstall.sh` — Removes all installed files and `sudoers` rules
- `generate_icon.py` — Optional Pillow script to regenerate `power-off.png`

## Installation
1. Copy the folder to your Cardputer Zero (or clone this repo on the device):
   ```bash
   scp -r cardputer-zero-poweroff <user>@<cardputer-ip>:~/
   ```
2. Run the installer over SSH:
   ```bash
   cd ~/cardputer-zero-poweroff
   chmod +x install.sh uninstall.sh poweroff.sh
   bash install.sh
   ```
3. Reboot once (`sudo reboot`) so APPLaunch loads the new **Power Off** tile.

## Usage
1. Select **Power Off** in APPLaunch.
2. Wait ~10 seconds after the screen goes dark for the CM0 and SD card to finish halting.
3. Flip the physical power switch off to disconnect battery power.

## Uninstall
```bash
bash ~/cardputer-zero-poweroff/uninstall.sh
```
