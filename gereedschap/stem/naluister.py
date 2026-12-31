#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""naluister.py <map>: verstaat elke poging uit acteur.py (Whisper large-v3-turbo) naast de tekst, en meet de toon en de randen -> <map>/luister.json. Of het echt klinkt hoort alleen een mens."""
import sys, os, re, json, hashlib
import numpy as np, soundfile as sf, parselmouth
from concurrent.futures import ProcessPoolExecutor
def kaal(t): return re.sub(r"\bs+t\b", "sst", re.sub(r"\boh\b", "o", re.sub(r"[^a-z0-9 ]+", " ", t.lower().replace("é", "e").replace("dankjewel", "dank je wel")))).split()
def fout(a, b):
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        v, d[0] = d[0], i
        for j, y in enumerate(b, 1): v, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, v + (x != y))
    return d[-1] / max(1, len(a))
def maat(pad):
    x, sr = sf.read(pad, dtype="float64", always_2d=True); x = x.mean(1); s = parselmouth.Sound(x, sr); f = s.to_pitch_ac(0.01, 75, pitch_ceiling=600).selected_array["frequency"]; f = f[f > 0]
    st = 12 * np.log2(f / np.median(f)) if len(f) > 5 else np.zeros(1); hard = np.sqrt(np.mean(x ** 2))
    return s.resample(16000).values[0].astype("float32"), {"duur": round(len(x) / sr, 2), "f0": int(np.median(f)) if len(f) else 0, "spreiding": round(float(np.std(st)), 1), "afgekapt": bool(np.sqrt(np.mean(x[-int(sr * .03):] ** 2)) > hard * .5)}
if __name__ == "__main__":
    from faster_whisper import WhisperModel
    m = sys.argv[1]; L = json.load(open(m + "/log.json")); P = {q["naam"]: q for q in json.load(open(m + "/plan.json"))}; W = WhisperModel("large-v3-turbo", device="cuda", compute_type="float16"); U = []
    merk = lambda q: hashlib.sha256(json.dumps([q[k] for k in ("tekst", "regie", "sec", "cfg")] + [os.path.basename(q["ref"])]).encode()).hexdigest()[:12]
    with ProcessPoolExecutor(8) as e: M = list(e.map(maat, [q["pad"] for q in L]))
    for q, (a, d) in zip(L, M):
        s = list(W.transcribe(a, language="nl", beam_size=5, condition_on_previous_text=False)[0]); t = " ".join(x.text.strip() for x in s)
        U.append({"naam": q["naam"], "zaad": q["zaad"], "pad": q["pad"], "merk": q.get("merk") or merk(P[q["naam"]]), "doel": q["tekst"], "tekst": t, "wer": round(fout(kaal(q["tekst"]), kaal(t)), 2), "lp": round(sum(x.avg_logprob for x in s) / max(1, len(s)), 2) if s else -3, "klaar": q["klaar"], **d})
    json.dump(U, open(m + "/luister.json", "w"), ensure_ascii=False, indent=1); print(len(U), "nageluisterd,", sum(q["wer"] == 0 for q in U), "helemaal goed")
