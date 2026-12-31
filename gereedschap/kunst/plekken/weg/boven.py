#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De lucht boven het beeld (270 x 120), voor een lange telefoon: boven.png en boven_avond.png. Draai dit na `bak.sh weg`; bak.sh zelf laat deze twee met rust.
Naar boven toe twee tinten donkerder, met dezelfde om-en-om-overgang als plekbouw.gd, lucht(). De onderste tint is die van rij 0 van achter.png en avond.png."""
import random
from pathlib import Path
from PIL import Image

PLEK = Path(__file__).resolve().parents[4] / "spel/plekken/weg"
B, H = 270, 120


def rgb(k): return tuple(int(k[i:i + 2], 16) for i in (0, 2, 4))


def maak(uit, onder, tinten, sterren):
    rij = Image.open(PLEK / onder).convert("RGB")
    tel = rij.crop((0, 0, B, 1)).getcolors()
    rijen = [rgb(t) for t in tinten] + [max(tel)[1]]          # de gewone kleur van rij 0; een enkel sterretje telt niet
    im = Image.new("RGB", (B, H))
    for y in range(H):
        t = (y + 5) / 44.0                                     # de overgangen liggen op rij 35 en 79, zoals bij de plas
        i = min(int(t), 2)
        rest = t - i
        for x in range(B):
            j = i
            if i < 2 and ((rest > 0.92 and (x + y) % 2 == 0) or (rest > 0.83 and y % 2 == 0 and x % 4 == (y // 2 % 2) * 2)): j = i + 1
            im.putpixel((x, y), rijen[j])
    if sterren:
        r = random.Random(7)
        for i in range(30):
            x, y, licht = r.randrange(2, B - 2), r.randrange(2, H - 3), 0.9 if i % 3 == 0 else 0.45
            for dx, dy, a in [(0, 0, licht)] + ([(1, 0, .35), (-1, 0, .35), (0, 1, .35), (0, -1, .35)] if i % 11 == 0 else []):
                c = im.getpixel((x + dx, y + dy))
                im.putpixel((x + dx, y + dy), tuple(round(c[k] + (rgb("FFF6D8")[k] - c[k]) * a) for k in range(3)))
    im.save(PLEK / uit, optimize=True)
    assert im.getpixel((9, H - 1)) == rijen[2]


maak("boven.png", "achter.png", ["8AB2E4", "9ABEE9"], False)
maak("boven_avond.png", "avond.png", ["404688", "4E5498"], True)
