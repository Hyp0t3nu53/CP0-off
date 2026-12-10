#!/usr/bin/env bash
set -euo pipefail

# Elevate to root (passwordless sudo on stock Cardebian, interactive prompt on Gh0st OS)
if [ "$(id -u)" -ne 0 ]; then
  exec sudo -n "$0" "$@" 2>/dev/null || exec sudo "$0" "$@"
fi

# 1. Instant visual feedback on the 320x170 LCD (/dev/fb0) using Python stdlib only
python3 - <<'PY' >/dev/null 2>&1 || true
import os, struct

fb_path = "/dev/fb_lcd" if os.path.exists("/dev/fb_lcd") else "/dev/fb0"
if not os.path.exists(fb_path):
    raise SystemExit(0)

try:
    with open("/sys/class/graphics/fb0/virtual_size") as f:
        w, h = map(int, f.read().strip().split(","))
    with open("/sys/class/graphics/fb0/bits_per_pixel") as f:
        bpp = int(f.read().strip())
    with open("/sys/class/graphics/fb0/stride") as f:
        stride = int(f.read().strip())
except Exception:
    w, h, bpp, stride = 320, 170, 16, 640

FONT = {
    " ": (0x00,0x00,0x00,0x00,0x00), ".": (0x00,0x00,0x00,0x00,0x18),
    "A": (0x0C,0x12,0x21,0x3F,0x21), "C": (0x1E,0x21,0x20,0x21,0x1E),
    "D": (0x3C,0x22,0x21,0x22,0x3C), "E": (0x3F,0x20,0x3C,0x20,0x3F),
    "F": (0x3F,0x20,0x3C,0x20,0x20), "G": (0x1E,0x20,0x27,0x21,0x1E),
    "I": (0x1F,0x04,0x04,0x04,0x1F), "L": (0x20,0x20,0x20,0x20,0x3F),
    "N": (0x21,0x31,0x29,0x25,0x21), "O": (0x1E,0x21,0x21,0x21,0x1E),
    "P": (0x3E,0x21,0x3E,0x20,0x20), "R": (0x3E,0x21,0x3E,0x24,0x23),
    "S": (0x1F,0x20,0x1E,0x01,0x3E), "T": (0x3F,0x04,0x04,0x04,0x04),
    "W": (0x21,0x21,0x2D,0x33,0x21), "Y": (0x21,0x12,0x0C,0x04,0x04),
}

bytes_pp = 4 if bpp == 32 else 2
px = (lambda r, g, b: struct.pack("<BBBB", b, g, r, 0xFF)) if bpp == 32 else (
    lambda r, g, b: struct.pack("<H", ((r & 0xF8) << 8) | ((g & 0xFC) << 3) | (b >> 3))
)

bg, card, accent, fg, dim = px(10,14,20), px(20,27,38), px(51,224,106), px(255,255,255), px(167,176,187)
buf = bytearray(bg * (stride // bytes_pp) * h)

def rect(x0, y0, rw, rh, c):
    row = c * max(0, min(w, x0 + rw) - x0)
    for yy in range(max(0, y0), min(h, y0 + rh)):
        off = yy * stride + x0 * bytes_pp
        buf[off:off + len(row)] = row

def text(x, y, s, c, sc):
    for ch in s:
        for ri, bits in enumerate(FONT.get(ch, FONT[" "])):
            for ci in range(6):
                if bits & (1 << (5 - ci)):
                    rect(x + ci * sc, y + ri * sc, sc, sc, c)
        x += 7 * sc

rect(12, 24, w - 24, h - 48, card)
rect(12, 24, w - 24, 4, accent)
text(26, 48, "POWERING OFF...", fg, 2)
text(26, 86, "SYNCING SD CARD...", dim, 2)
text(26, 118, "WAIT FOR GREEN LED", accent, 1)

with open(fb_path, "wb") as fb:
    fb.write(buf)
PY

# 2. Cap systemd service stop timeout at 3s so daemons never hang shutdown for 90s
if [ ! -f /etc/systemd/system.conf.d/10-fast-shutdown.conf ]; then
  mkdir -p /etc/systemd/system.conf.d
  printf "[Manager]\nDefaultTimeoutStopSec=3s\n" > /etc/systemd/system.conf.d/10-fast-shutdown.conf
  systemctl daemon-reexec >/dev/null 2>&1 || true
fi

# 3. Pre-flush SD card buffers while I/O is idle
sync

# 4. Stop slow network/radio daemons in parallel without blocking
systemctl stop --no-block tailscaled wpa_supplicant bluetooth avahi-daemon NetworkManager ModemManager >/dev/null 2>&1 || true
sleep 0.15
sync

# 5. Arm 4.5s SD-safe watchdog (sync -> read-only remount via SysRq-u -> poweroff -f)
nohup /bin/sh -c 'sleep 4.5; sync; echo 1 > /proc/sys/kernel/sysrq 2>/dev/null || true; echo u > /proc/sysrq-trigger 2>/dev/null || true; sleep 0.2; sync; poweroff -f || echo o > /proc/sysrq-trigger 2>/dev/null || true' >/dev/null 2>&1 &

# 6. Trigger clean systemd poweroff immediately
exec systemctl poweroff --no-block
