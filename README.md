# CP0-off

A lightweight, zero-GUI **Power Off** tile for **M5Stack Cardputer Zero (APPLaunch)** that triggers a clean software shutdown in seconds without opening a terminal or typing a password.

## Why?
The Cardputer Zero runs a full Linux `ext4` filesystem on a microSD card. Flipping the hardware power switch while the OS is still running cuts power mid-write and can corrupt system binaries on the SD card. Launching **Power Off** from APPLaunch flushes disk buffers (`sync`) and cleanly halts the Raspberry Pi Compute Module 0 first.

## Included Files
- `power-off.desktop` — APPLaunch entry installed to `/usr/share/APPLaunch/applications/`
- `poweroff.sh` — Flushes disk buffers (`sync`) and triggers a clean shutdown via `sudo -n /sbin/poweroff` (with `systemctl` and `loginctl` fallbacks)
- `power-off.png` — 100x100 dark-mode squircle icon with a red power symbol (`share/images/power-off.png`)
- `install.sh` — Installs files into `/usr/share/APPLaunch/` and configures validated `sudoers` rules
- `uninstall.sh` — Removes all installed files and `sudoers` rules
- `build-deb.sh` — Builds a Store-compatible `.deb` package (`cp0-off_<version>_all.deb`)
- `generate_icon.py` — Optional Pillow script to regenerate `power-off.png`

## Installation

### Option 1: App Store / `.deb` Package
Install directly from the **Cardputer Zero App Store**, or download the `.deb` from [Releases](https://github.com/Hyp0t3nu53/CP0-off/releases) and run:
```bash
sudo dpkg -i cp0-off_1.0.0_all.deb
```

### Option 2: Install from Source
1. Clone this repository onto your Cardputer Zero over SSH:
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
If installed via `.deb` / App Store:
```bash
sudo dpkg -r cp0-off
```

If installed via `install.sh`:
```bash
bash ~/CP0-off/uninstall.sh
```
