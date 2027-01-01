#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Losse woorden die niet goed klonken nog eens: korter gezegd (de stem rekt een korte klinker uit: hop werd "hoop"), en gekozen op wat een klankenherkenner in het woord zelf hoort.
  woordje.py plan <map> hop hut ...      een lijst voor de stem (motor.py van Vlot, of acteur.py)
  woordje.py kies <map>                  knipt de woorden eruit, luistert, en zet de beste in spel/stem/woord/. In gesproken.json staat hij dan "vast": spreek.py blijft eraf
Nodig: een python met torch, transformers, soundfile en scipy, en espeak-ng (zie klankoor.py)."""
import sys, os, json, glob, re
import numpy as np
HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER); import spreek
ZO = {}      # een andere spelling voor de stem, als dat helpt
def plan(m, woorden):
    W = spreek.lees(HIER + "/wie.json")["punt"]; P = []
    for w in woorden:
        lang = bool(re.search("aa|ee|oo|uu|ie|oe|eu|ui|ij|ei|ou|au", w))
        for n, k in enumerate((.62, .75) if lang else (.36, .46)):
            na = lambda x: re.sub(r"(?<=[aeiou])r(?![aeiou])", x, w)                  # een r na een klinker slikt hij in: een van deze spellingen haalt hem terug
            for v, t in enumerate(dict.fromkeys([ZO.get(w, w), na("р"), na("rr"), na("r'r"), na("ŕ"), na("rĕ")])):
                P.append(spreek.regel(f"w-{w}-{n}{v}", spreek.LEES, [["calm, clear and warm", "Ik lees:"], .5, ["reading one short word aloud, crisp and quick, not stretched, falling tone", t[0].upper() + t[1:] + ".", k]], 1.4, f"{HIER}/{W['voorbeeld']}") | {"zaden": list(range(1, 9 if na("р") == w else 7)), "doel": w})
    os.makedirs(m, exist_ok=True); json.dump(P, open(m + "/plan.json", "w"), ensure_ascii=False, indent=1); print(sum(len(q["zaden"]) for q in P), "opnamen")
MAG = {"a": "aɑʌɐ", "e": "ɛæ", "i": "ɪ", "o": "ɔʊ", "u": "ʏøəʌœɵ"}      # zo klinkt een korte klinker. klankoor.ver() let niet op lang en kort, en daar gaat het hier juist om
def klinker(w, h):
    """Strafpunten: een korte klinker die lang klinkt, of als een andere."""
    m = re.fullmatch(r"[^aeiou]*([aeiou])[^aeiou]+", w)
    if not m: return 0
    v = [x for x in h.split() if x[0] in "aeiouyɑɔəɛɪɐøœʏæʌʊɜɚɝɨɵ"]
    if not v: return .8
    return (0 if v[0][0] in MAG[m[1]] else 1.4) + (.7 if "ː" in v[0] else 0) + .5 * (len(v) - 1)
def kies(m):
    import soundfile as sf, torch, klankoor as K; from scipy.signal import resample_poly; from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
    S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); V = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; M = Wav2Vec2ForCTC.from_pretrained(S).eval(); H = {}
    for p in sorted(glob.glob(m + "/w-*.wav")):
        w = os.path.basename(p).split("-")[1]; x, sr = sf.read(p, dtype="float64"); x = spreek.laatste(x, sr)
        if x is None: continue
        y = spreek.even_hard(x, sr); a = resample_poly(y, 1, sr // 16000).astype("f4"); b = np.concatenate([np.zeros(4800, "f4"), a, np.zeros(4800, "f4")]); b = (b - b.mean()) / (b.std() + 1e-7)
        with torch.no_grad(): g = M(torch.tensor(b)[None]).logits[0].argmax(-1).numpy()
        h = " ".join(V[int(i)] for n, i in enumerate(g) if (n == 0 or i != g[n - 1]) and not V[int(i)].startswith("<") and V[int(i)] != "|"); H.setdefault(w, []).append((K.ver(K.hoort(w), K.kaal(h)) + klinker(w, h), abs(len(y) / sr - (.42 if re.fullmatch(r"[^aeiou]*[aeiou][^aeiou]+", w) else .55)), p, h, y, sr))
    L = spreek.lees(spreek.LOG, {}); U = spreek.alles()
    for w, R in H.items():
        R.sort(key=lambda q: q[:2]); v, _, p, h, y, sr = R[0]; doel = "".join(K.hoort(w)); print(f"{w:8} moet {doel:8} beste {v:.1f} [{h}] {len(y) / sr:.2f}s {os.path.basename(p)[:-4]} | daarna", [f"{q[0]:.1f} [{q[3]}]" for q in R[1:4]])
        if v > (1.6 if not re.search("ij|ei", w) else 2.1): print("   NIET GOED GENOEG, blijft zoals hij was"); continue
        spreek.ogg(y, sr, f"{spreek.STEM}/woord/{w}.ogg"); L["woord/" + w] = {"merk": spreek.merk(U["woord/" + w]) if "woord/" + w in U else "", "poging": os.path.basename(p)[:-4], "gehoord": h, "vast": "woordje.py"}
    json.dump({k: L[k] for k in sorted(L)}, open(spreek.LOG, "w"), ensure_ascii=False, indent=0)
if __name__ == "__main__": plan(sys.argv[2], sys.argv[3:]) if sys.argv[1] == "plan" else kies(sys.argv[2])
