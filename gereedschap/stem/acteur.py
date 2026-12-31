#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De stem: Humaneness Voice Large 1.7 (LAION, CC-BY-4.0), een programma dat gemaakt is om te acteren. Je geeft de woorden, en per stukje in het Engels hoe ze gespeeld worden.
  acteur.py <plan.json> <uitmap>      een keer laden, alles een paar keer zeggen: <uitmap>/<naam>_<poging>.wav en <uitmap>/log.json
plan.json: [{"naam", "tekst", "regie", "neutraal": hetzelfde zonder gevoel, "sec", "cfg": hoe sterk het de regie volgt, "zaden": [1, 2, 3, 4], "ref": de stem}]
Rekent op een videokaart met 16 GB (het neemt er 13,6), een paar tellen per zin. HUMANENESS = de map met venv/ en hf/ (25 GB, buiten git). Klaarzetten:
  uv venv --python 3.12 venv; uv pip install torch==2.11.0 transformers==5.14.1 accelerate==1.14.0 soundfile scipy librosa      (torch voor cu128)
  HF_HOME=$PWD/hf hf download laion/Humaneness-Voice-Large-1.7-GP-DPO-6k --exclude "adapters/*"; HF_HOME=$PWD/hf hf download OpenMOSS-Team/MOSS-Audio-Tokenizer-v2"""
import sys, os, glob, json, time, importlib.util
from pathlib import Path
import torch, soundfile as sf
MAP = Path(os.environ["HUMANENESS"]); snap = Path(glob.glob(f"{MAP}/hf/hub/models--laion--Humaneness-Voice-Large-1.7-GP-DPO-6k/snapshots/*")[0]); codec = glob.glob(f"{MAP}/hf/hub/models--OpenMOSS-Team--MOSS-Audio-Tokenizer-v2/snapshots/*")[0]
def mod(naam, pad): s = importlib.util.spec_from_file_location(naam, pad); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
infer, stuur = mod("infer", snap / "infer.py"), mod("stuur", snap / "runtime/native_cfg.py")
GELUID, STOP = 0.75, 0.25                                      # hoe vrij het speelt; en streng met stoppen, anders kapt het een zin af
_trek = stuur.draw; stuur.draw = lambda model, l, gens, top_p: _trek(model, l.float() / (STOP if top_p == 1. else GELUID), gens, top_p)
if __name__ == "__main__":
    regels, uit = json.load(open(sys.argv[1])), Path(sys.argv[2]); uit.mkdir(parents=True, exist_ok=True); t0 = time.time(); model, proc, api = infer.load(snap)
    from transformers import AutoModel
    c = AutoModel.from_pretrained(codec, trust_remote_code=True, codec_weight_dtype="bf16"); hasattr(c, "set_compute_dtype") and c.set_compute_dtype("bf16"); proc.audio_tokenizer = c.to("cuda:0").eval(); print("geladen in", round(time.time() - t0), "s", flush=True)
    refs, log = {}, []
    for r in regels:
        if r["ref"] not in refs: refs[r["ref"]] = infer.reference_codes(proc, Path(r["ref"]))
        f = round(r["sec"] * 12.5); zelfde = "Use the same speaker as the reference audio. Preserve that speaker's voice identity. "
        vraag = lambda p: api.build_user(proc, text=r["tekst"], prompt=p.replace("GENERAL: ", "GENERAL: " + zelfde, 1), frames=f, language="nl", reference=refs[r["ref"]])
        t = time.time(); cs, info = stuur.generate(model, proc, vraag(r["regie"]), vraag(r["neutraal"]), r["zaden"], r["cfg"], f + 45)
        for zaad, k, klaar in zip(r["zaden"], cs, info["ended"]):
            if len(k) < 2: continue
            w, sr = api.decode(proc, k); p = uit / f"{r['naam']}_{zaad}.wav"; sf.write(p, w, sr, subtype="PCM_16"); log.append({"naam": r["naam"], "zaad": zaad, "pad": str(p), "klaar": bool(klaar), "tekst": r.get("doel", r["tekst"])} | ({"merk": r["merk"]} if "merk" in r else {}))
        print(r["naam"], round(time.time() - t, 1), "s", flush=True)
        json.dump(log, open(uit / "log.json", "w"), ensure_ascii=False, indent=1)
