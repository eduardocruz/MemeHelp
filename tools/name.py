#!/usr/bin/env python3
"""Writes src/name.blood: the word MemeHelp as about 3,400 points.
usage: tools/name.py <Inter Display ExtraBold font file>   (needs Pillow and numpy)"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
font = ImageFont.truetype(sys.argv[1], 400)
left, top, right, bottom = font.getbbox("MemeHelp")
image = Image.new("L", (right - left, bottom - top))
ImageDraw.Draw(image).text((-left, -top), "MemeHelp", font=font, fill=255)
inside = np.array(image) > 128
h, w = inside.shape
random = np.random.default_rng(6529)
step = np.sqrt(inside.sum() / 3400)
points = []
for y in np.arange(0, h, step):
    for x in np.arange(0, w, step):
        px = int(min(w - 1, x + random.random() * step * 0.8))
        py = int(min(h - 1, y + random.random() * step * 0.8))
        if inside[py, px]:
            points.append((px, py))
points = np.array(points)
random.shuffle(points)
numbers = (points / w * 65535).astype(int).flatten()
text = "".join(LETTERS[n >> 10] + LETTERS[(n >> 4) & 63] for n in numbers)
with open("src/name.blood", "w") as out:
    out.write('/// The name as points of light, sampled from the word "MemeHelp" in the Inter typeface. Made by\n'
              '/// tools/name.py; each number is two letters.\nnamespace light\n\nconst NAME: str = "' + text + '"\n')
