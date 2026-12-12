# CP0-off

A zero-GUI **Power Off** tile for the **M5Stack CardputerZero** (APPLaunch, stock Cardebian firmware).
Tap it and the device shuts down through systemd with nothing drawn on screen.

## Firmware support
| Firmware | What the tile does |
|---|---|
| Stock Cardebian / APPLaunch | Powers off: systemd stops services, syncs and unmounts the card, then cuts the power |
| Gh0st OS | Shows a notice and exits. Gh0st OS powers off with the **side switch** only (apps have no root, and a software power off would halt with the power still on) |

## How it works (stock)
1. APPLaunch runs `poweroff.sh`, which re-runs itself as root with `sudo -n` (never prompts).
2. It runs `systemctl poweroff`. systemd-shutdown does the hardware power cut, so the screen and backlight turn off with it.

It deliberately never uses `poweroff -f` or SysRq (that halts the CPU with the LCD and backlight still on), and never force-kills the launcher.

## Install
Recommended: install `cp0-off` from the cardputer.cc store (app `0OFF`), or from a release:
```bash
sudo apt install -y ./cp0-off_1.2.3_all.deb
```
From source:
```bash
git clone https://github.com/Hyp0t3nu53/CP0-off.git ~/CP0-off
cd ~/CP0-off && bash install.sh
```

## Build the .deb
```bash
bash build-deb.sh 1.2.3                  # -> cp0-off_1.2.3_all.deb
```
Package name `cp0-off` and architecture `all` must not change (store compatibility).

## Passwordless sudo
The store does not allow packages to ship sudoers files, so CP0-off relies on the device user already having passwordless `sudo` (the Cardebian default). If `sudo -n true` asks for a password on your device, add this once:
```bash
echo 'ALL ALL=(ALL) NOPASSWD: /usr/share/APPLaunch/apps/power-off/poweroff.sh' | sudo tee /etc/sudoers.d/cp0-off
sudo chmod 0440 /etc/sudoers.d/cp0-off
```

## Installed files
- `/usr/share/APPLaunch/apps/power-off/poweroff.sh`
- `/usr/share/APPLaunch/applications/power-off.desktop`
- `/usr/share/APPLaunch/share/images/power-off.png`

## Uninstall
```bash
bash uninstall.sh
```
