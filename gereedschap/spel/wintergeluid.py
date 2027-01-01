#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De geluiden die verhaal 2 erbij kreeg, uit code gemaakt (geen opname van iets of iemand):   python3 gereedschap/spel/wintergeluid.py
  sfeer/windgat    de wind die door het gat in een bordje fluit, een lus van zes tellen
  bong             de grote klok van de toren      tingting   alle kleine klokjes die antwoord geven      tikken   een handvol klokjes die door elkaar tikken, een lus
  oe               het beest, zacht en laag: een klank, geen woord (zolang er geen stem voor is)            pfft, bromtoon, slurp
Schrijft spel/geluid/*.ogg en zet ze in lijst.json. Nodig: numpy en ffmpeg."""
import json, os, subprocess, sys
import numpy as np
SR = 32000; WORTEL = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")); UIT = WORTEL + "/spel/geluid"; R = np.random.default_rng(7)
T = lambda s: np.arange(int(s * SR)) / SR
def band(x, laag, hoog):
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x); m = np.clip((f - laag * .8) / (laag * .2 + 1), 0, 1) * np.clip((hoog * 1.2 - f) / (hoog * .2), 0, 1); return np.fft.irfft(X * m, len(x))
def rand(x, in_=.004, uit=.02):
    a, b = int(in_ * SR), int(uit * SR); x = x.copy(); x[:a] *= np.linspace(0, 1, a); x[-b:] *= np.linspace(1, 0, b); return x
def windgat():
    s, over = 6.0, 1.0; t = T(s + over); n = len(t); uit = np.zeros(n)                       # een fluittoon die op en neer glijdt, met lucht eromheen
    for k, (f0, sterk) in enumerate([(820, 1.0), (1240, .45), (1650, .2)]):
        f = f0 * (1 + .10 * np.sin(2 * np.pi * t / s * 1 + k) + .05 * np.sin(2 * np.pi * t / s * 3 + 2 * k)); fase = 2 * np.pi * np.cumsum(f) / SR; adem = np.interp(np.arange(n), np.arange(0, n, 1600), R.random(len(range(0, n, 1600))) * .5 + .5)
        uit += sterk * np.sin(fase + 2.2 * band(R.standard_normal(n), 4, 30) / .05 * .05) * adem * (.55 + .45 * np.sin(2 * np.pi * t / s * 2 + k))
    uit = .5 * uit + 1.6 * band(R.standard_normal(n), 500, 2300) * (.6 + .4 * np.sin(2 * np.pi * t / s * 2 + .6)) + .8 * band(R.standard_normal(n), 120, 420)
    m = int(over * SR); q = np.linspace(0, 1, m); lus = uit[:int(s * SR)].copy(); lus[:m] = lus[:m] * np.sqrt(q) + uit[int(s * SR):int(s * SR) + m] * np.sqrt(1 - q); return lus
def klok(f0, s, tonen, tik=.25):
    t = T(s); return rand(sum(a * np.sin(2 * np.pi * f0 * k * t + i) * np.exp(-t * d) for i, (k, a, d) in enumerate(tonen)) + tik * band(R.standard_normal(len(t)), 800, 4000) * np.exp(-t * 60), .002, .2)
def bong(): return klok(98, 3.4, [(.5, .7, 1.0), (1, 1, 1.3), (1.19, .6, 1.8), (1.5, .45, 2.2), (2.0, .55, 2.4), (2.74, .35, 3.4), (3.76, .22, 4.6), (5.4, .12, 7)], .5)
def tingting():
    uit = np.zeros(int(1.7 * SR))
    for i, f in enumerate([1760, 2093, 1976, 2349, 1865, 2217, 2093, 2637, 1760, 2349]):
        k = klok(f, .5, [(1, 1, 9), (2.76, .4, 16), (5.4, .2, 26)], .1); a = int((.05 + .11 * i + .03 * R.random()) * SR); uit[a:a + len(k)] += k * (.5 + .5 * R.random())
    return uit
def tikje(f, s=.03): t = T(s); return rand(np.sin(2 * np.pi * f * t) * np.exp(-t * 220) + .6 * band(R.standard_normal(len(t)), 1800, 6000) * np.exp(-t * 260), .0006, .006)
def tikken():                                                                          # een lus van vier tellen: zeven klokjes, elk met een eigen maat die precies past
    n = int(4 * SR); uit = np.zeros(n)
    for f, per, hard in [(1500, 8, 1), (1900, 10, .7), (2400, 12, .6), (1250, 7, .8), (2900, 16, .4), (1700, 9, .6), (2150, 11, .5)]:
        for i in range(per * 1):
            for h, q in ((0, 1.0), (.5, .7)):
                a = int((i + h + .07 * f / 1000) / per * n) % n; k = tikje(f * (1 if h == 0 else .82)) * hard * q; e = min(n, a + len(k)); uit[a:e] += k[:e - a]
    return uit
def oe():
    t = T(1.05); f = 118 * (1 + .10 * np.sin(np.pi * t / 1.05) + .10 * np.clip(t - .55, 0, 1)); g = 2 * np.pi * np.cumsum(f) / SR; x = sum((1 / k ** 1.25) * np.sin(k * g) for k in range(1, 24)); f_ = np.fft.rfftfreq(len(t), 1 / SR)
    v = np.exp(-((f_ - 290) / 95) ** 2) + .32 * np.exp(-((f_ - 680) / 110) ** 2) + .03 * np.exp(-((f_ - 2300) / 260) ** 2) + .02; x = np.fft.irfft(np.fft.rfft(x + .05 * R.standard_normal(len(t))) * v, len(t)); return rand(x * np.sin(np.pi * np.clip(t / 1.05, 0, 1)) ** .6, .05, .18)
def pfft(): t = T(.75); return rand(band(R.standard_normal(len(t)), 300, 2600) * (.6 + .4 * np.sign(np.sin(2 * np.pi * (46 - 20 * t) * t))) * np.exp(-t * 2.6), .01, .2)
def slurp(): t = T(1.3); x = band(R.standard_normal(len(t)), 500, 3400) * (.35 + .65 * (np.sin(2 * np.pi * (17 + 9 * t) * t) > -.2)); return rand(x * np.linspace(.35, 1, len(t)) ** 1.4, .05, .05)
def dreun(): t = T(1.2); return rand(np.sin(2 * np.pi * (58 * t - 14 * t ** 2)) * np.exp(-t * 4.2) + .5 * band(R.standard_normal(len(t)), 40, 260) * np.exp(-t * 7), .003, .3)
def krakt():
    uit = np.zeros(int(.7 * SR))
    for i in range(16): k = tikje(700 + 900 * R.random(), .05) * (1 - i / 22); a = int((.02 + .55 * (i / 16) ** 1.5) * SR); uit[a:a + len(k)] += k
    return uit + .25 * np.pad(dreun()[:int(.3 * SR)], (0, int(.4 * SR)))[:len(uit)]
def snuif():                                                                           # een grote natte neus: kort, en dan lang
    uit = np.zeros(int(1.05 * SR))
    for begin, s in ((.0, .3), (.42, .55)): t = T(s); a = int(begin * SR); uit[a:a + len(t)] += band(R.standard_normal(len(t)), 420, 2300) * np.sin(np.pi * t / s) ** .7 * (.68 + .32 * np.sin(2 * np.pi * (24 + 12 * t) * t)) + .02 * np.sin(2 * np.pi * (140 + 90 * t / s) * t) * np.sin(np.pi * t / s)
    return uit
ALLES = {"sfeer/windgat": (windgat, -25, "sfeer"), "sfeer/tikken": (tikken, -27, "sfeer"), "bong": (bong, -22, "ding"), "tingting": (tingting, -27, "ding"), "oe": (oe, -23, "dier"), "pfft": (pfft, -27, "grap"), "slurp": (slurp, -27, "ding"), "dreun": (dreun, -22, "ding"), "krak": (krakt, -26, "ding"), "snuif": (snuif, -25, "dier")}
if __name__ == "__main__":
    lijst = json.load(open(UIT + "/lijst.json"))
    for naam, (f, db, soort) in ALLES.items():
        if sys.argv[1:] and naam.split("/")[-1] not in sys.argv[1:]: continue
        x = f(); x = x * 10 ** (db / 20) / max(1e-9, np.sqrt(np.mean(x ** 2))) if soort == "sfeer" else x / max(1e-9, np.sqrt(np.mean(x[np.abs(x) > np.abs(x).max() * .05] ** 2))) * 10 ** (db / 20); x = np.clip(x, -.97, .97)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", "-map_metadata", "-1", f"{UIT}/{naam}.ogg"], input=x.astype("<f4").tobytes(), check=True)
        if soort == "sfeer": lijst["sfeer"][naam.split("/")[-1]] = round(len(x) / SR, 2)
        else: lijst["geluiden"][naam] = [soort, 1]
        print(naam, round(len(x) / SR, 2), "s", os.path.getsize(f"{UIT}/{naam}.ogg") // 1024, "kB")
    json.dump(lijst, open(UIT + "/lijst.json", "w"), ensure_ascii=False, indent=1)
