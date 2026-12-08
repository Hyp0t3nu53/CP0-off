# CP0-off

A lightweight, zero-GUI **Power Off** tile for **M5Stack Cardputer Zero (APPLaunch)** that triggers a clean software shutdown (`sudo /sbin/poweroff`) in seconds without opening a terminal or typing a password.

## Why?
The Cardputer Zero runs a full Linux `ext4` filesystem on a microSD card. Flipping the hardware power switch while the OS is still running cuts power mid-write and can corrupt system binaries on the SD card. Launching **Power Off** from APPLaunch flushes disk buffers (`sync`) and cleanly halts the Raspberry Pi Compute Module 0 first.

## Included Files
- `power-off.desktop` — APPLaunch entry installed to `/usr/share/APPLaunch/applications/`
- `poweroff.sh` — Flushes buffers and executes `sudo -n /sbin/poweroff`
- `power-off.png` — 100x100 dark-mode squircle icon with a red power symbol (`share/images/power-off.png`)
- `install.sh` — Installs files into `/usr/share/APPLaunch/` and configures validated `sudoers` rules
- `uninstall.sh` — Removes all installed files and `sudoers` rules
- `generate_icon.py` — Optional Pillow script to regenerate `power-off.png`

## Installation
1. Clone this repository onto your Cardputer Zero over SSH (or copy the `CP0-off` folder to `~/`):
   ```bash
   git clone [https://github.com/Hyp0t3nu53/CP0-off.git](https://github.com/Hyp0t3nu53/CP0-off.git) ~/CP0-off
   ```
2. Run the installer:
   ```bash
   cd ~/CP0-off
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
bash ~/CP0-off/uninstall.sh
```
