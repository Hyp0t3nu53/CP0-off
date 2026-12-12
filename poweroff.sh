#!/bin/sh
# CP0-off 1.2.3 - Power Off for the M5Stack CardputerZero.
# Installed at /usr/share/APPLaunch/apps/power-off/poweroff.sh
#
# Stock firmware: become root (sudo -n, never prompts) and hand the shutdown
# to systemd. systemd stops services, syncs and unmounts the card, and its
# shutdown step is what cuts the power. Never use `poweroff -f` or SysRq-o.
#
# Gh0st OS: apps run in a sandbox without root, and Gh0st OS only powers off
# with the side switch (a software power off halts with the power still on).
# So say that and exit instead of half-working.

SELF=/usr/share/APPLaunch/apps/power-off/poweroff.sh

if [ -n "${GH0ST_SHELL_FD:-}" ] || [ -x /usr/bin/gh0st ]; then
    dir="${XDG_STATE_HOME:-$HOME/.local/state}/gh0st/notify"
    mkdir -p "$dir" 2>/dev/null
    tmp="$dir/.cp0-off.$$"
    printf 'title=%s\nbody=%s\ntone=info\n' \
        "Use the side switch" \
        "Gh0st OS powers off with the side switch. A software power off would leave the power on." \
        > "$tmp" 2>/dev/null && mv -f "$tmp" "$dir/cp0-off.side-switch" 2>/dev/null
    exit 0
fi

if [ "$(id -u)" -ne 0 ]; then
    sudo -n "$SELF" </dev/null >/dev/null 2>&1 && exit 0
    # sudoers entry missing: logind/polkit may still allow it for this user
    exec systemctl --no-block poweroff
fi

logger -t cp0-off "power off requested" >/dev/null 2>&1
systemctl --no-block --ignore-inhibitors poweroff || exec systemctl --no-block poweroff
