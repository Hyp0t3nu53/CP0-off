# CP0-off

A zero-GUI **Power Off** tile for the **M5Stack CardputerZero** (APPLaunch). It syncs the microSD card and shuts down through systemd in about 2 seconds, with nothing drawn on screen.

## How it works
1. APPLaunch runs `poweroff.sh`, which re-runs itself as root with `sudo -n` (never prompts).
2. It stops slow network/radio daemons without waiting, runs `sync`, then calls `systemctl poweroff`.
3. systemd-shutdown does the hardware power cut, so the screen and backlight turn off with it.

It deliberately never uses `poweroff -f` or SysRq, and never force-kills the launcher.

## Install
Recommended: install `cp0-off` from the cardputer.cc store (app `0OFF`), or from a release:
```bash
sudo apt install -y ./cp0-off_1.2.2_all.deb
```
From source:
```bash
git clone https://github.com/Hyp0t3nu53/CP0-off.git ~/CP0-off
cd ~/CP0-off && bash install.sh
```

## Build the .deb
```bash
bash build-deb.sh 1.2.2     # -> cp0-off_1.2.2_all.deb
```
Package name `cp0-off` and architecture `all` must not change (store compatibility).

## Installed files
- `/usr/share/APPLaunch/apps/power-off/poweroff.sh`
- `/usr/share/APPLaunch/applications/power-off.desktop`
- `/usr/share/APPLaunch/share/images/power-off.png`
- `/etc/sudoers.d/cp0-off` (passwordless sudo for that one script)
- `/etc/systemd/system.conf.d/10-fast-shutdown.conf` (`DefaultTimeoutStopSec=2s`)

## Usage
Tap **Power Off** in APPLaunch. The device turns itself off in about 2 seconds.

## Uninstall
```bash
bash uninstall.sh
```
