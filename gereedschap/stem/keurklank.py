#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet losse opnames.   keurklank.py zin <map>      per <stem>_<nr>.wav: hoe natuurlijk (mos) en of elk woord te verstaan is
                         keurklank.py klank <map>    per <klank>.<nr>.wav: hoort het Nederlandse letteroor die klank het sterkst (marge > 0), en hoe lang duurt hij -> <map>/marge.json"""
import sys, os, json, glob, numpy as np, soundfile as sf
from stem import Meter, naar16, sterkte, SR; from klanken import hoort
def lees(p):
    import librosa
    w, sr = sf.read(p, dtype="float32"); return librosa.resample(w, orig_sr=sr, target_sr=SR) if sr != SR else w
def kort(w):
    aan = np.flatnonzero(sterkte(w) > -40); return w[int(max(0, aan[0] * .01 - .015) * SR):int((aan[-1] * .01 + .05) * SR)] if len(aan) else w[:0]
if __name__ == "__main__":
    wat, m = sys.argv[1:3]; M = Meter(); U = {}
    if wat == "zin":
        G = {}
        for p in sorted(glob.glob(m + "/*_[0-9].wav")): w = lees(p); a = naar16(w); G.setdefault(os.path.basename(p)[:-6], []).append((round(M.natuurlijk(a), 2), M.versta(a)[0]))
        for n, R in sorted(G.items(), key=lambda q: -np.mean([x for x, _ in q[1]])): print(f"{n:10} natuurlijk {np.mean([x for x, _ in R]):.2f}  ", " | ".join(t for _, t in R))
    else:
        for p in sorted(glob.glob(m + "/*.wav")):
            n = os.path.basename(p)[:-4]; k = n.split(".")[0]; w = kort(lees(p))
            if len(w) < .05 * SR: continue
            g, ander = hoort(M.lijn, naar16(w), set(k)); U.setdefault(k, []).append(dict(n=n, marge=float(g), naast=ander, duur=round(len(w) / SR, 2), hoe=json.load(open(p[:-4] + ".json")) if os.path.exists(p[:-4] + ".json") else None))
        for k in U: U[k].sort(key=lambda q: -q["marge"]); print(k, *[f"{q['n'].split('.')[1]}:{q['marge']:.1f}/{q['duur']}s/{q['hoe'][0] if q['hoe'] else ''}" for q in U[k][:4]])
        json.dump(U, open(m + "/marge.json", "w"), ensure_ascii=False, indent=1)
