#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zoekt in elk beeldje van een dier waar zijn kop is gebleven, zodat een koksmuts of een bril met hem meebeweegt (spel/los/draagt.gd):   python3 gereedschap/kunst/meetkop.py
Een stukje van zijn gezicht in rust (`vak`, vanaf zijn voetpunt) wordt in elk ander beeldje teruggezocht. De punten hieronder gelden als hij naar rechts kijkt; naar links is het spiegelbeeld.
Schrijft spel/beeld/koppen.json. Draai dit opnieuw als er een dier anders getekend is."""
import json, os
import numpy as np
from PIL import Image
WORTEL = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
DIEREN = {  # vak: [links, boven, rechts, onder] in rust; dan de punten
    "das": {"vak": [-12, -44, 14, -14], "kop": [0, -42], "oog": [5, -25], "bek": [9, -17]},
    "koe": {"vak": [6, -42, 32, -12], "kop": [20, -38], "oog": [19, -26], "bek": [27, -14]},
    "vos": {"vak": [0, -36, 24, -8], "kop": [11, -32], "oog": [13, -17], "bek": [18, -9], "oor": [19, -33]},
    "poes@speler": {"vak": [2, -34, 24, -10], "kop": [11, -29], "oog": [15, -17], "bek": [17, -11]},
    "egel@punt": {"vak": [0, -20, 20, -2], "kop": [6, -24], "oog": [11, -8], "bek": [16, -3], "rug": [-8, -27]},
}
uit = {}
for dier, d in DIEREN.items():
    p = f"{WORTEL}/spel/beeld/dieren/{dier}"; A = json.load(open(p + ".json"))["platen"]; im = np.asarray(Image.open(p + ".png").convert("RGBA")).astype(float); R = 90
    def doek(q):                                                     # het beeldje op een vel waar het voetpunt in het midden ligt
        v = np.zeros((2 * R, 2 * R, 4)); x, y = R + int(q["dx"]), R + int(q["dy"]); v[y:y + q["h"], x:x + q["b"]] = im[q["y"]:q["y"] + q["h"], q["x"]:q["x"] + q["b"]]; return v
    l, b, r, o = d["vak"]; rust = doek(A[f"{dier}/rust/0"])[R + b:R + o, R + l:R + r]; weg = {}
    for naam, q in A.items():
        _, houding, kant = naam.split("/")
        if kant != "0": continue
        v = doek(q); best = None
        for dy in range(-16, 24):
            for dx in range(-16, 17):
                s = v[R + b + dy:R + o + dy, R + l + dx:R + r + dx]
                if s.shape != rust.shape: continue
                f = np.abs(s[..., :3] * s[..., 3:] / 255 - rust[..., :3] * rust[..., 3:] / 255).mean() + np.abs(s[..., 3] - rust[..., 3]).mean() + .15 * (abs(dx) + abs(dy))
                if best is None or f < best[0]: best = (f, dx, dy)
        if best[1] or best[2]: weg[houding] = [best[1], best[2]]
    uit[dier] = {k: w for k, w in d.items() if k != "vak"} | {"weg": weg}; print(dier, len(weg), "beeldjes anders;", {k: weg[k] for k in list(weg)[:6]})
json.dump(uit, open(f"{WORTEL}/spel/beeld/koppen.json", "w"), ensure_ascii=False, separators=(",", ":"))
