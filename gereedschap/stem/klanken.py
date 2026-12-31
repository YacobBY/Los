#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De klanken ("mmm", niet "em") en de losse leeswoorden, met de stem van Punt.
  klanken.py zeg      spreekt alles een paar keer in: WERK/klanken/ruw/<bron>.<poging>.flac      (videokaart, een paar minuten)
  klanken.py knip [r p]   (met namen: die opnieuw) knipt er de klanken en de woorden uit, laat ze keuren, en zet de beste in spel/stem/klank/ en spel/stem/woord/
Hoe: een klinker komt uit een woord tussen twee ploffers (p-oo-t), een zoemer wordt aangehouden gezegd (Mmmm), een ploffer aan het eind komt van het eind van een woord (boo-t), en b d j w h
met het korte uh erachter dat een juf ook zegt. Keuring: het Nederlandse letteroor (wav2vec2) moet in het geknipte stukje de goede letter het sterkst horen; bij een woord moeten Whisper of tinyasr
het hele woord horen. Er luisterde nog geen mens naar: laat ze horen voor je ze vertrouwt."""
import sys, os, json, glob, subprocess, re
import numpy as np
from tekst import WERK, WORTEL, HIER
RUW = WERK + "/klanken/ruw"; N = int(os.environ.get("KEER", 6))
KLINKERS = {"i": "pit", "e": "pet", "o": "pot", "a": "pat", "u": "put", "aa": "paat", "ee": "peet", "oo": "poot", "oe": "poet", "ij": "pijt"}
ZOEMERS = {"m": "Mmmm.", "n": "Nnnn.", "s": "Sssss.", "z": "Zzzzz.", "v": "Vvvv.", "r": "Rrrr.", "l": "Llll."}
UIT_WOORD = {"m": "maan", "n": "naam", "s": "soep", "z": "zoen", "v": "vaas", "r": "raap", "l": "laat"}      # lukt aanhouden niet: het begin van dit woord, uitgerekt
EIND = {"t": "poot", "k": "pook", "p": "loop"}
ANDERS = {"b2_r": "raam", "b3_r": "roos", "e2_p": "kop", "e3_p": "soep", "e4_p": "stap"}       # waar het eerste woord geen goede klank gaf: nog een paar bronnen
UH = {"b": "begin", "d": "de deur", "j": "je jas", "w": "we weten", "h": "het huis"}
WOORDEN = "kat boom boot tak zak haan ik ben vos eet kaas zit in de een het is los das bos bus tas jas mat van op".split()
def bronnen():
    B = {f"v_{k}": f"Daar staat: {w}." for k, w in KLINKERS.items()} | {f"z_{k}": t for k, t in ZOEMERS.items()} | {f"b_{k}": f"Daar staat: {w}." for k, w in UIT_WOORD.items()}
    return B | {f"e_{k}": f"Daar staat: {w}." for k, w in EIND.items()} | {f"u_{k}": w[0].upper() + w[1:] + "." for k, w in UH.items()} | {n: f"Daar staat: {w}." for n, w in ANDERS.items()} | {f"w_{w}": f"Daar staat: {w}." for w in WOORDEN}
def zeg():
    import soundfile as sf; from stem import Spreker, SR; from tekst import STEM
    os.makedirs(RUW, exist_ok=True); S = Spreker(); anker = f"{WERK}/klad/punt_klank.wav"; w, sr = sf.read(f"{HIER}/ankers/punt-1.flac", dtype="float32"); sf.write(anker, w, SR)
    for naam, tekst in bronnen().items():
        for p in range(N):
            f = f"{RUW}/{naam}.{p}.flac"
            if not os.path.exists(f): sf.write(f, S.zeg(tekst, anker, STEM["punt-1"]["anker"], 11 + p), SR)
        print(naam, flush=True)
def letters_op_tijd(L, a16, woord):
    """Per letter van het woord het moment (s) waarop het letteroor hem het zekerst hoort, op volgorde."""
    x = np.asarray(a16, np.float32); x = (x - x.mean()) / (x.std() + 1e-7); echt = len(x); x = np.pad(x, (0, -echt % 32000))
    with L.torch.no_grad(): e = L.m(L.torch.tensor(x)[None].to(L.ap)).logits[0].float().log_softmax(-1).cpu().numpy()[:max(1, echt // 320)]
    T, K = len(e), [L.v[c] for c in woord]; n = 2 * len(K) + 1; st = np.zeros(n, int); st[1::2] = K; E = e[:, st]; D = np.full(n, -1e9); D[:2] = E[0, :2]; B = np.zeros((T, n), int)
    for t in range(1, T):
        for k in range(n):
            best = [(D[k], 0)] + ([(D[k - 1], 1)] if k else []) + ([(D[k - 2], 2)] if k > 2 and k % 2 and st[k] != st[k - 2] else []); d, j = max(best); B[t, k] = j; best = d; D_nieuw = D if k == 0 and t < 0 else None
            if k == 0: rij = np.full(n, -1e9)
            rij[k] = d + E[t, k]
        D = rij
    k = n - 1 if D[-1] >= D[-2] else n - 2; pad = []
    for t in range(T - 1, -1, -1): pad.append(k); k -= B[t, k]
    pad = pad[::-1]; return [float(np.mean([t for t, q in enumerate(pad) if q == 2 * i + 1])) * .02 + .01 if (2 * i + 1) in pad else None for i in range(len(K))], float(D.max() / T)
def hoort(L, a16, letters):
    """Hoe sterk hoort het letteroor een van deze letters, naast de sterkste andere? > 0 = de goede wint."""
    x = np.concatenate([np.zeros(4800), np.asarray(a16, float), np.zeros(4800)]).astype(np.float32); x = (x - x.mean()) / (x.std() + 1e-7)
    with L.torch.no_grad(): e = L.m(L.torch.tensor(x)[None].to(L.ap)).logits[0].float().cpu().numpy()
    abc = {c: i for c, i in L.v.items() if len(c) == 1 and c.isalpha()}; top = {c: float(e[:, i].max()) for c, i in abc.items()}; wij = max(top[c] for c in letters); zij = max((v, c) for c, v in top.items() if c not in letters); return round(wij - zij[0], 2), zij[1]
def fade(w, sr, a=.012, b=.03):
    w = np.array(w, float); i, j = int(a * sr), int(b * sr); w[:i] *= np.linspace(0, 1, i); w[-j:] *= np.linspace(1, 0, j); return w
def rek(w, sr, naar):
    import librosa
    r = len(w) / sr / naar; return librosa.effects.time_stretch(np.asarray(w, np.float32), rate=max(.4, r)) if r < .95 else w
def knip():
    import soundfile as sf; from stem import Meter, naar16, volume, ogg, SR, sterkte
    M = Meter(); L = M.lijn; K = {}; W = {}; er = lambda n: os.path.exists(f"{WORTEL}/spel/stem/{n}.ogg") and "--alles" not in sys.argv and n.split("/")[1] not in sys.argv[2:]
    def lees(n):                                                                      # het stemprogramma geeft soms een kapotte poging: die telt niet
        for p in sorted(glob.glob(f"{RUW}/{n}.*.flac")):
            w = sf.read(p, dtype="float32")[0]
            if len(w) > .2 * SR and np.isfinite(w).all() and np.abs(w).max() > .02: yield p, w
    def laatste(w):                                                                   # vanaf de rust na "Daar staat:"
        s = sterkte(w) > -38; aan = np.flatnonzero(s); g = [(aan[i + 1] - aan[i], aan[i + 1]) for i in range(len(aan) - 1) if aan[i + 1] - aan[i] > 8 and aan[i] > 25]
        return (w[max(0, int((max(g)[1] * .01 - .03) * SR)):int((aan[-1] * .01 + .05) * SR)] if g else None)
    def kandidaat(k, w, bron, eis):
        if w is None or len(w) < .05 * SR or not np.isfinite(w).all() or np.abs(w).max() < .005: return
        w = volume(fade(w, SR)); m, ander = hoort(L, naar16(w), eis); K.setdefault(k, []).append((m, bron, w, ander))
    for k, woord in KLINKERS.items():
        for p, r in lees(f"v_{k}"):
            w = laatste(r)
            if w is None: continue
            t, _ = letters_op_tijd(L, naar16(w), woord); a = t[1]; b = t[len(woord) - 2]
            if None in (a, b, t[0], t[-1]): continue
            van, tot = max(t[0] + .035, a - .06), min(t[-1] - .05, b + .12)
            if tot - van < .06: continue
            kandidaat(k, rek(w[int(van * SR):int(tot * SR)], SR, .42 if len(k) == 2 else .26), os.path.basename(p), set(k) if k != "ij" else set("ij"))
    for k in ZOEMERS:
        for p, r in lees(f"z_{k}"):
            aan = np.flatnonzero(sterkte(r) > -36)
            if len(aan) < 8: continue
            w = r[int(aan[0] * .01 * SR):int((aan[-1] + 1) * .01 * SR)]
            if len(w) / SR < .9: kandidaat(k, w, os.path.basename(p), {k})
            else: mid = len(w) // 2; kandidaat(k, w[mid - int(.25 * SR):mid + int(.25 * SR)], os.path.basename(p), {k})
        for woord, (p, r) in [(UIT_WOORD[k], q) for q in lees(f"b_{k}")] + [(w, q) for n, w in ANDERS.items() if n[0] == "b" and n.endswith("_" + k) for q in lees(n)]:
            w = laatste(r)
            if w is None: continue
            t, _ = letters_op_tijd(L, naar16(w), woord)
            if t[0] is None or t[1] is None: continue
            kandidaat(k, rek(w[int(max(0, t[0] - .07) * SR):int(max(t[0] + .03, t[1] - .035) * SR)], SR, .4), os.path.basename(p), {k})
    for k, eerste in EIND.items():
        for woord, (p, r) in [(eerste, q) for q in lees(f"e_{k}")] + [(w, q) for n, w in ANDERS.items() if n[0] == "e" and n.endswith("_" + k) for q in lees(n)]:
            w = laatste(r)
            if w is None: continue
            t, _ = letters_op_tijd(L, naar16(w), woord)
            if t[-1] is not None: kandidaat(k, w[int((t[-1] - .035) * SR):int((t[-1] + .16) * SR)], os.path.basename(p), {k})
    for k, zin in UH.items():
        for p, r in lees(f"u_{k}"):
            aan = np.flatnonzero(sterkte(r) > -38); r = r[int(max(0, aan[0] * .01 - .02) * SR):]
            t, _ = letters_op_tijd(L, naar16(r), "".join(zin.split()))
            if t[1] is not None and t[2] is not None: kandidaat(k, r[:int(min(t[1] + .05, t[2] - .03) * SR)], os.path.basename(p), {k})
    os.makedirs(WORTEL + "/spel/stem/klank", exist_ok=True); os.makedirs(WORTEL + "/spel/stem/woord", exist_ok=True); verslag = json.load(open(WORTEL + "/spel/stem/klanken.json"))
    for k in [x for x in [*KLINKERS, *ZOEMERS, *EIND, *UH] if not er("klank/" + x)]:
        C = sorted(K.get(k, []), key=lambda q: -q[0])
        if not C: print("MIST ", k); continue
        m, bron, w, ander = C[0]; ogg(w, f"{WORTEL}/spel/stem/klank/{k}.ogg"); verslag[k] = dict(marge=m, naast=ander, bron=bron, duur=round(len(w) / SR, 2)); print("goed " if m > 0 else "KIJK ", k, verslag[k], flush=True)
    from tekst import fouten
    for woord in [w for w in WOORDEN if not er("woord/" + w)]:
        C = []
        for p, r in lees(f"w_{woord}"):
            w = laatste(r)
            if w is None: continue
            w = volume(fade(w, SR)); a = naar16(w); g = M.versta(np.concatenate([np.zeros(4800, np.float32), a, np.zeros(4800, np.float32)]))[0]; y = M.tiny.versta(a); _, s = letters_op_tijd(L, a, woord)
            goed = (fouten(woord, g) == 0) + (fouten(woord, y) == 0); C.append((goed, s, g, y, os.path.basename(p), w))
        if not C: print("MIST  woord", woord); continue
        goed, s, g, y, bron, w = max(C, key=lambda q: q[:2]); ogg(w, f"{WORTEL}/spel/stem/woord/{woord}.ogg"); verslag["woord/" + woord] = dict(oren=goed, whisper=g, tiny=y, bron=bron, duur=round(len(w) / SR, 2)); print("goed " if goed else "KIJK ", woord, verslag["woord/" + woord], flush=True)
    json.dump(verslag, open(WORTEL + "/spel/stem/klanken.json", "w"), ensure_ascii=False, indent=1)
if __name__ == "__main__": {"zeg": zeg, "knip": knip}[sys.argv[1]]()
