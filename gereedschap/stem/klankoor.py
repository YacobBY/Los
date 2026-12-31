#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""klankoor.py <map>: hoe Nederlands klinkt elke poging uit acteur.py? Een klankenherkenner (facebook/wav2vec2-xlsr-53-espeak-cv-ft, Apache-2.0) schrijft op welke klanken hij hoort, en dat gaat naast wat espeak-ng
voor de Nederlandse tekst geeft. Zet in <map>/luister.json: klanken, uitspraak (0 = precies, een gemiste of Engelse r telt zwaar). Nodig: espeak-ng op het PATH. Zelf horen gaat altijd voor.
De eigenaar hoorde op 31 december 2026 dat niemand de r op zijn Nederlands zei: het stemprogramma slikt hem na een klinker in ("botje" voor bordje)."""
import sys, os, re, json, subprocess, unicodedata
import numpy as np, soundfile as sf, torch, librosa
from functools import lru_cache
KLINKER = set("aeiouyɑɔəɛɪɐøœʏæʌʊɜɚɝɨ"); NLR = set("rɾʁʀ"); ENR = set("ɹɚɝɻ")
@lru_cache(None)
def hoort(t):
    p = subprocess.run(["espeak-ng", "-v", "nl", "--ipa", "-q", t], capture_output=True, text=True, check=True).stdout; return kaal(p)
def kaal(p):
    """losse klanken, zonder lengte en klemtoon; ɚ wordt ə + ɹ"""
    p = unicodedata.normalize("NFD", p.replace("ɚ", "əɹ").replace("ɜ", "əɹ").replace("ɝ", "əɹ")); return [c for c in p if c.isalpha() and c not in "ːˈˌ" and not unicodedata.combining(c)]
PAAR = [set("vf"), set("zsʃ"), set("dtð"), set("bp"), set("ɡkɣxχç"), set("ʋwv"), set("hɦ"), set("aɑʌæɐ"), set("ɔoʊ"), set("eɪɛi"), set("uyøœʏə"), set("nŋɲm"), set("əɪɛ")]
def kost(a, b):
    if a == b or (a in NLR and b in NLR): return 0
    if a in NLR: return 2.5 if b in ENR else 3
    if a in KLINKER and b in KLINKER: return .3 if any(a in q and b in q for q in PAAR) else .7
    return .3 if any(a in q and b in q for q in PAAR) else 1.2
def ver(doel, hoor):
    weg = lambda a: 3 if a in NLR else .8; erbij = lambda b: 1.0 if b in KLINKER else 1.5 if b in ENR else 1.0
    D = [0.0]; [D.append(D[-1] + erbij(b)) for b in hoor]
    for a in doel:
        v = D[0]; D[0] += weg(a)
        for j, b in enumerate(hoor, 1): v, D[j] = D[j], min(D[j] + weg(a), D[j - 1] + erbij(b), v + kost(a, b))
    return round(D[-1], 2)
if __name__ == "__main__":
    from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
    S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); T = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; m = Wav2Vec2ForCTC.from_pretrained(S).eval().cuda()
    for map_ in sys.argv[1:]:
        L = json.load(open(map_ + "/luister.json"))
        for q in L:
            x, sr = sf.read(q["pad"], dtype="float32"); x = librosa.resample(x, orig_sr=sr, target_sr=16000); x = np.concatenate([np.zeros(3200, "f4"), x, np.zeros(3200, "f4")]); x = (x - x.mean()) / (x.std() + 1e-7)
            with torch.no_grad(): a = m(torch.tensor(x)[None].cuda()).logits[0].argmax(-1).cpu().numpy()
            g = [int(i) for n, i in enumerate(a) if n == 0 or i != a[n - 1]]; h = " ".join(T[i] for i in g if not T[i].startswith("<") and T[i] != "|"); q["klanken"] = h; q["uitspraak"] = ver(hoort(q["doel"]), kaal(h))
        json.dump(L, open(map_ + "/luister.json", "w"), ensure_ascii=False, indent=1); print(map_, len(L), "op klank nagelopen")
