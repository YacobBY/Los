#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De losse klanken ("mmm", niet "em"), door Punt: elk een eigen opname tussen twee stiltes. Er wordt niets gerekt.
  klank.py zeg <map> [klank ...]        elke klank een paar keer laten zeggen (acteur.py), en de losse stukjes eruit halen -> <map>/los/<klank>.<poging><hoeveelste>.wav
  klank.py zet <klank> <wav> [van tot]  deze opname wordt de klank -> spel/stem/klank/, en in spel/stem/klanken.json staat waar hij vandaan komt
Wat er op 31 december 2026 uit kwam (keurklank.py en een klankenherkenner luisterden mee, geen mens per klank):
  - Een lange klank vraag je gewoon: "Luister goed. Mmm..." De zuivere nnn is het begin, voor er een klinker achteraan komt. Een r die echt rolt zit in "Rrrraam.", een z die echt zoemt is zeldzaam: vaak wordt hij een s.
  - Een korte klinker wordt los gezegd bijna altijd lang ("aa"). In "Ak." "Ek." "Ik." "Uk." is hij kort: neem hem tot de mond dichtgaat.
  - Een t, k of p los wordt "tuuh". De echte korte zit aan het eind van "Ut!" "Uk!" "Up!": het knalletje na de stilte van de dichte mond.
  - Een b, d, j, w, h, v heeft een heel korte uh nodig, zoals een juf ze zegt."""
import sys, os, json, glob, subprocess
import numpy as np
HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER)
import spreek
LANG = {"m": ("Mmm...", "one long steady hum with closed lips"), "n": ("Nnnnn...", "humming through the nose with the tongue up, no vowel at all, steady"), "s": ("Sss...", "one long steady hissing sound, voiceless, like a snake"),
    "z": ("Zzzzz...", "a loud voiced buzz like a bumblebee, the vocal cords humming all the time, never a hiss"), "r": ("Rrrraam.", "a long rolling Dutch r, the tongue tip rattling like a little motor"), "l": ("Lll...", "one long steady l, the tongue held behind the teeth"),
    "v": ("Vvv...", "one long soft voiced sound, teeth on the lip"), "aa": ("aa...", "one long open vowel, held"), "ee": ("Ee!", "one long bright steady vowel, as in the Dutch word 'zee'"), "oo": ("oo...", "one long round vowel, held, as in the Dutch word 'boot'"),
    "ie": ("Ie!", "one long bright steady vowel, as in the Dutch word 'wie'"), "au": ("Au!", "one vowel gliding, as in the Dutch word 'blauw', friendly, not in pain"), "ch": ("Ch...", "one long soft scraping sound at the back of the throat, voiceless, as at the end of the Dutch word 'lach'"),
    "f": ("Fff...", "one long soft voiceless sound, teeth on the lip, like air leaking from a balloon, never a v"), "g": ("Ggg...", "one long soft scraping Dutch g at the back of the throat, voiceless, no vowel"), "ui": ("Ui!", "one long vowel gliding, as in the Dutch word 'huis'"), "eu": ("Eu...", "one long round vowel, held, as in the Dutch word 'neus'"),
    "uu": ("Uu!", "one long bright steady vowel, as in the Dutch word 'nu', friendly"),
    "oe": ("Oeoe...", "one long dark round vowel, held, like an owl"), "ij": ("IJ!", "one long vowel gliding, as in the Dutch word 'ijs'")}
KORT = {"a": "Ak.", "e": "Ek.", "i": "Ik.", "u": "Uk.", "o": "Ò!", "t": "Ut!", "k": "Uk!", "p": "Up!"}
UH = {"b": "Buh!", "d": "De.", "j": "Je.", "w": "Wuh.", "h": "Huh!"}
def plan(welke):
    W = spreek.lees(HIER + "/wie.json")["punt"]; P = []
    for k in welke:
        if k in LANG: st = [["calm, close and inviting", "Luister goed."], .6, [LANG[k][1], LANG[k][0], 1.3]]
        elif k in KORT: st = [["calm, close and inviting", "Luister goed."], .6, ["one short crisp syllable, a clearly released final consonant", KORT[k], .7]]
        else: st = [["calm, close and inviting", "Luister goed."], .6, ["one tiny quick speech sound with a weak short uh, like the start of a word", UH[k], .5], .6, ["the same tiny quick sound again", UH[k], .5]]
        P.append(spreek.regel(k, spreek.LEES, st, 1.3, f"{HIER}/{W['voorbeeld']}") | {"zaden": [1, 2, 3, 4, 5, 6]})
    return P
def sterk(w, sr): h = sr // 200; return np.array([np.sqrt(np.mean(w[i:i + h] ** 2) + 1e-12) for i in range(0, len(w) - h, h)])      # per 5 ms
def stukjes(w, sr, gat=.2):
    e = sterk(w, sr); I = []
    for a in np.flatnonzero(e > np.percentile(e, 97) * 10 ** (-36 / 20)):
        if I and a - I[-1][1] <= gat * 200: I[-1][1] = a
        else: I.append([a, a])
    return [(a * sr // 200, (b + 1) * sr // 200) for a, b in I if b - a >= 4]
def zeg(m, welke):
    import soundfile as sf
    os.makedirs(m + "/los", exist_ok=True); json.dump(plan(welke), open(m + "/plan.json", "w"), ensure_ascii=False, indent=1); slot = ["flock", os.environ["SLOT"]] if os.environ.get("SLOT") else []
    subprocess.run([*slot, os.environ["HUMANENESS"] + "/venv/bin/python", HIER + "/acteur.py", m + "/plan.json", m], check=True)
    for p in sorted(glob.glob(m + "/*_*.wav")):
        k, z = os.path.basename(p)[:-4].split("_"); w, sr = sf.read(p); I = [q for q in stukjes(w, sr) if q[0] > .9 * sr]                      # na "Luister goed."
        for n, (a, b) in enumerate(I):
            x = w[max(0, a - sr // 80):b + sr // 33]
            if k in KORT and k != "o":                                                                                                        # de klinker tot de dichte mond, of het knalletje erna
                e = 20 * np.log10(sterk(x, sr) / sterk(x, sr).max()); dicht = [i for i in range(12, len(e) - 3) if e[i] < -24]
                if not dicht: continue
                na = [i for i in range(dicht[0] + 3, len(e)) if e[i] > -32]
                if k in "tkp" and not na: continue
                x = x[(na[0] - 1) * sr // 200:(na[-1] + 3) * sr // 200] if k in "tkp" else x[:dicht[0] * sr // 200]
            sf.write(f"{m}/los/{k}.{z}{n}.wav", x, sr)
    print(len(glob.glob(m + "/los/*.wav")), "losse stukjes; meet ze met keurklank.py klank", m + "/los")
def zet(k, wav, van=0.0, tot=None):
    import soundfile as sf
    x, sr = sf.read(wav); x = x[int(van * sr):int(tot * sr) if tot else None].copy(); j = int(min(.07, len(x) / sr * .3) * sr); x[-j:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, j)); y = spreek.even_hard(x, sr, -27 if k == "p" else -24 if k in "tk" else -20)
    spreek.ogg(y, sr, f"{spreek.STEM}/klank/{k}.ogg"); L = spreek.lees(spreek.STEM + "/klanken.json", {}); L[k] = {"gezegd": (LANG[k][0] if k in LANG else (KORT | UH).get(k, "uit een woord")), "opname": os.path.basename(wav)[:-4], "duur": round(len(y) / sr, 2)}
    json.dump({q: L[q] for q in sorted(L)}, open(spreek.STEM + "/klanken.json", "w"), ensure_ascii=False, indent=1); print(k, L[k])
if __name__ == "__main__":
    wat, *a = sys.argv[1:]
    if wat == "zeg": zeg(a[0], a[1:] or [*LANG, *KORT, *UH])
    else: zet(a[0], a[1], *map(float, a[2:]))
