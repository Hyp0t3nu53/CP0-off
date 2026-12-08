#!/usr/bin/env python3
"""Regenerate the 100x100 APPLaunch red power symbol icon (power-off.png)."""
import math
from PIL import Image, ImageDraw

SIZE = 100
SCALE = 4
W = H = SIZE * SCALE

base = Image.new("RGBA", (W, H), (0, 0, 0, 0))
draw = ImageDraw.Draw(base)

pad = 8 * SCALE
radius = 22 * SCALE
draw.rounded_rectangle(
    [pad, pad, W - pad, H - pad],
    radius=radius,
    fill=(18, 18, 22, 255),
    outline=(48, 48, 58, 255),
    width=2 * SCALE,
)

glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
glow_draw = ImageDraw.Draw(glow_layer)
cx, cy = W // 2, H // 2 + 2 * SCALE
glow_r = 30 * SCALE
glow_draw.ellipse([cx - glow_r, cy - glow_r, cx + glow_r, cy + glow_r], fill=(255, 59, 48, 32))
img = Image.alpha_composite(base, glow_layer)
draw = ImageDraw.Draw(img)

red = (255, 59, 48, 255)
ring_r = 24 * SCALE
stroke = 6 * SCALE

bbox = [cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r]
draw.arc(bbox, start=304, end=596, fill=red, width=stroke)

for deg in (304, 596):
    rad = math.radians(deg)
    mid_r = ring_r - stroke / 2.0
    ex = cx + mid_r * math.cos(rad)
    ey = cy + mid_r * math.sin(rad)
    cap_r = stroke / 2.0
    draw.ellipse([ex - cap_r, ey - cap_r, ex + cap_r, ey + cap_r], fill=red)

stem_top = cy - ring_r - 5 * SCALE
stem_bottom = cy - 2 * SCALE
half_w = stroke / 2.0
draw.rounded_rectangle([cx - half_w, stem_top, cx + half_w, stem_bottom], radius=half_w, fill=red)

img.resize((SIZE, SIZE), resample=Image.Resampling.LANCZOS).save("power-off.png", "PNG")
print("Saved power-off.png (100x100)")
