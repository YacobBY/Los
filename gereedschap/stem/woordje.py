#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Losse woorden die niet goed klonken nog eens: korter gezegd (de stem rekt een korte klinker uit: hop werd "hoop"), en gekozen op wat een klankenherkenner in het woord zelf hoort.
  woordje.py plan <map> hop hut ...      een lijst voor de stem (motor.py van Vlot, of acteur.py)
  woordje.py kies <map> [woord ...]      knipt de woorden eruit, luistert, en zet de beste in spel/stem/woord/. <map> = ruw: uit wat spreek.py al insprak (WOORDJE_RUW=1: die doen er ook bij mee). In gesproken.json staat hij dan "vast": spreek.py blijft eraf
Nodig: een python met torch, transformers, soundfile en scipy, en espeak-ng (zie klankoor.py)."""
import sys, os, json, glob, re
import numpy as np
HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER); import spreek
ZO = {"een": ["un", "'n", "uhn"]}      # andere spellingen voor de stem, als dat helpt
KLINKT = {"een": list("ən")}      # zo moet het klinken, als espeak het anders leest: een is hier het lidwoord, niet het getal (de eigenaar, 1 januari 2027)
ZAAD = int(os.environ.get("WOORDJE_ZAAD", 0))      # WOORDJE_ZAAD=20: andere pogingen dan de vorige keer
def plan(m, woorden):
    W = spreek.lees(HIER + "/wie.json")["punt"]; P = []
    for w in woorden:
        lang = bool(re.search("aa|ee|oo|uu|ie|oe|eu|ui|ij|ei|ou|au", w))
        for n, k in enumerate((.62, .75) if lang else (.36, .46)):
            na = lambda x: re.sub(r"(?<=[aeiou])r(?![aeiou])", x, w)                  # een r na een klinker slikt hij in: een van deze spellingen haalt hem terug
            for v, t in enumerate(dict.fromkeys([*ZO.get(w, [w]), na("р"), na("rr"), na("r'r"), na("ŕ"), na("rĕ")] if w not in ZO else ZO[w])):
                P.append(spreek.regel(f"w-{w}-{n}{v}", spreek.LEES, [["calm, clear and warm", "Ik lees:"], .5, ["reading one short word aloud, crisp and quick, not stretched, falling tone", t[0].upper() + t[1:] + ".", k]], 1.4, f"{HIER}/{W['voorbeeld']}") | {"zaden": [ZAAD + z for z in range(1, 9 if na("р") == w else 7)], "doel": w})
    os.makedirs(m, exist_ok=True); json.dump(P, open(m + "/plan.json", "w"), ensure_ascii=False, indent=1); print(sum(len(q["zaden"]) for q in P), "opnamen")
MAG = {"a": "aɑʌɐ", "e": "ɛæ", "i": "ɪ", "o": "ɔʊ", "u": "ʏøəʌœɵ"}      # zo klinkt een korte klinker. klankoor.ver() let niet op lang en kort, en daar gaat het hier juist om
def klinker(w, h):
    """Strafpunten: een korte klinker die lang klinkt, of als een andere."""
    m = re.fullmatch(r"[^aeiou]*([aeiou])[^aeiou]+", w)
    if not m: return 0
    v = [x for x in h.split() if x[0] in "aeiouyɑɔəɛɪɐøœʏæʌʊɜɚɝɨɵ"]
    if not v: return .8
    return (0 if v[0][0] in MAG[m[1]] else 1.4) + (.7 if "ː" in v[0] else 0) + .5 * (len(v) - 1)
def doel(w, K): return KLINKT.get(w) or K.hoort(w)
def begin(w, h, K):
    """Strafpunten: de eerste medeklinker hoor je niet (ket voor raket), of er staat iets voor (tman voor maan)."""
    d, g = doel(w, K), K.kaal(h)
    if not d or not g: return 1.5
    if d[0] in K.KLINKER: return 0 if g[0] in K.KLINKER else .8
    return 0 if d[0] in K.NLR or K.kost(d[0], g[0]) < .5 else 1.5
def eind(w, h, K):
    """Strafpunten: de laatste medeklinker hoor je niet (laar voor laars, ka voor kat). De r telt al zwaar in klankoor."""
    d, g = doel(w, K), K.kaal(h)
    return 0 if not d or d[-1] in K.KLINKER or d[-1] in K.NLR or any(K.kost(d[-1], x) < .5 for x in g[-2:]) else 1.5
def lang(t):
    """Heeft het woord een lange klinker, zoals espeak het leest? Verstaat de tweede luisteraar "man" waar maan staat, dan is de klinker te kort gezegd (en "koop" voor kop te lang)."""
    import subprocess; return "ː" in subprocess.run(["espeak-ng", "-v", "nl", "--ipa", "-q", t], capture_output=True, text=True).stdout
def tweede(H, K, n=int(os.environ.get("WOORDJE_N", 40))):
    """Een tweede luisteraar (Whisper, die hele woorden hoort) bij de beste van elk woord: verstaat hij precies het woord, dan telt dat het zwaarst (een r voor een medeklinker is in het Nederlands zacht, en "taret" is erger). de klankenherkenner vond "laar" voor laars niet erg. Zijn woord gaat naast het goede, klank voor klank. WOORDJE_OP=cpu kan ook, maar dat duurt lang."""
    from faster_whisper import WhisperModel; from faster_whisper.audio import pad_or_trim; from faster_whisper.tokenizer import Tokenizer; from scipy.signal import resample_poly
    op = os.environ.get("WOORDJE_OP", "cuda"); d = os.path.expanduser("~/.cache/huggingface/hub/models--mobiuslabsgmbh--faster-whisper-large-v3-turbo/snapshots/"); W = WhisperModel(d + os.listdir(d)[0], device=op, compute_type="int8_float16" if op == "cuda" else "int8", cpu_threads=8)
    T = Tokenizer(W.hf_tokenizer, W.model.is_multilingual, task="transcribe", language="nl"); A = [(w, i) for w, R in H.items() for i in range(len(R)) if i < n or R[i][2] == "NU"]
    for b in range(0, len(A), 16):
        stuk = A[b:b + 16]; E = []
        for w, i in stuk: y, sr = H[w][i][4:6]; E.append(pad_or_trim(W.feature_extractor(np.concatenate([np.zeros(4800, "f4"), resample_poly(y, 1, sr // 16000).astype("f4"), np.zeros(8000, "f4")]))))
        uit = W.model.generate(W.encode(np.stack(E)), [T.sot_sequence + [T.no_timestamps]] * len(stuk), beam_size=5, max_length=40, suppress_blank=True, suppress_tokens=[-1])
        for (w, i), r in zip(stuk, uit):
            t = T.decode([x for x in r.sequences_ids[0] if x < T.eot]).strip(); s = re.sub(r"[^a-zA-Zëéèïöü ]", "", t).lower(); q = list(H[w][i]); q[0] = .35 * q[0] if s.strip() == w else q[0] + (.6 * min(4, K.ver(doel(w, K), K.hoort(s))) + (1.5 if lang(w) != lang(s) else 0) if s.strip() else 2.4); q[3] += f" / {t}"; H[w][i] = tuple(q)
    for w in H: H[w] = [q for i, q in enumerate(H[w]) if (w, i) in set(A)]
def kies(m, alleen=()):
    import soundfile as sf, torch, klankoor as K; from scipy.signal import resample_poly; from transformers import Wav2Vec2ForCTC; from huggingface_hub import snapshot_download
    S = snapshot_download("facebook/wav2vec2-xlsr-53-espeak-cv-ft", allow_patterns=["*.json", "pytorch_model.bin", "*.txt"]); V = {i: c for c, i in json.load(open(S + "/vocab.json")).items()}; OP = os.environ.get("WOORDJE_OP", "cuda"); M = Wav2Vec2ForCTC.from_pretrained(S).eval().to(OP); H = {}
    def hoor1(y, sr):
        a = resample_poly(y, 1, sr // 16000).astype("f4"); b = np.concatenate([np.zeros(4800, "f4"), a, np.zeros(4800, "f4")]); b = (b - b.mean()) / (b.std() + 1e-7)
        with torch.no_grad(): g = M(torch.tensor(b)[None].to(OP)).logits[0].argmax(-1).cpu().numpy()
        return " ".join(V[int(i)] for n, i in enumerate(g) if (n == 0 or i != g[n - 1]) and not V[int(i)].startswith("<") and V[int(i)] != "|")
    P = [(os.path.basename(p).split("-")[1], p) for p in sorted(glob.glob(m + "/w-*.wav"))]
    if os.path.basename(m.rstrip("/")) == "ruw" or os.environ.get("WOORDJE_RUW"): P += [(q["naam"][6:], q["pad"]) for r in sorted(glob.glob(spreek.RUW + "/*/luister.json")) for q in spreek.lees(r) if q["naam"].startswith("woord-") and os.path.exists(q["pad"]) and "woord/" + q["naam"][6:] in spreek.alles()]      # alleen woorden die er nu nog zijn: mest en poep kwamen zo een keer terug uit de oude opnamen      # wat spreek.py al insprak ("Daar staat: kat."), opnieuw geknipt
    for w, p in P:
        if alleen and w not in alleen: continue
        x, sr = sf.read(p, dtype="float64"); x = x if os.path.basename(p).startswith("w-") and "-heel" in p else spreek.laatste(x, sr)      # -heel in de naam: het woord is al uitgeknipt
        if x is None: continue
        y = spreek.even_hard(x, sr); h = hoor1(y, sr); H.setdefault(w, []).append((K.ver(doel(w, K), K.kaal(h)) + klinker(w, h) + eind(w, h, K) + begin(w, h, K), abs(len(y) / sr - (.42 if re.fullmatch(r"[^aeiou]*[aeiou][^aeiou]+", w) else .55)), p, h, y, sr))
    L = spreek.lees(spreek.LOG, {}); U = spreek.alles()
    for w, R in H.items():                                                            # wat er nu staat doet mee: een nieuwe moet beter zijn
        q = f"{spreek.STEM}/woord/{w}.ogg"
        if os.path.exists(q): x, sr = sf.read(q, dtype="float64", always_2d=True); x = x.mean(1); h = hoor1(x, sr); R.append((K.ver(doel(w, K), K.kaal(h)) + klinker(w, h) + eind(w, h, K) + begin(w, h, K), 0.0, "NU", h, x, sr))
        R.sort(key=lambda q: q[:2])
    del M; torch.cuda.empty_cache() if OP == "cuda" else None; tweede(H, K)
    if os.environ.get("WOORDJE_KAND"):                                                # niet kiezen maar voorleggen: de eigenaar hoorde dat de gekozene raar klinkt. Vier verschillende, de beste eerst
        d = os.environ["WOORDJE_KAND"]; os.makedirs(d, exist_ok=True); uit = spreek.lees(d + "/kand.json", {})
        for w, R in H.items():
            nu = L.get("woord/" + w, {}).get("poging", ""); nl_w = lambda q: w[0] == "w" and q[3].split(" /")[0][:1] in ("ʋ", "v"); R = sorted([q for q in R if q[2] != "NU" and os.path.basename(os.path.dirname(q[2]))[:8] + "/" + os.path.basename(q[2])[:-4] != nu], key=lambda q: (q[0] - (1.2 if nl_w(q) else 0), q[1])); G = []
            for q in R:
                if len(G) < int(os.environ.get("WOORDJE_KAND_N", 4)) and not any(g[3].split(" /")[0] == q[3].split(" /")[0] and abs(len(g[4]) / g[5] - len(q[4]) / q[5]) < .05 for g in G): G.append(q)
            for i, q in enumerate(G, 1): spreek.ogg(q[4], q[5], f"{d}/{w}-{i}.ogg")
            uit[w] = [{"nr": i, "van": q[2], "hoort": q[3], "cijfer": round(q[0], 2), "duur": round(len(q[4]) / q[5], 2)} for i, q in enumerate(G, 1)]; print(w, [(x["hoort"], x["duur"]) for x in uit[w]])
        json.dump(uit, open(d + "/kand.json", "w"), ensure_ascii=False, indent=1); return
    for w, R in H.items():
        R.sort(key=lambda q: (q[0] - (.3 if q[2] == "NU" else 0), q[1])); v, _, p, h, y, sr = R[0]; doel_ = "".join(doel(w, K))
        if p == "NU": print(f"{w:8} moet {doel_:8} blijft zoals hij was {v:.1f} [{h}] | daarna", [f"{q[0]:.1f} [{q[3]}]" for q in R[1:4]]); continue
        print(f"{w:8} moet {doel_:8} beste {v:.1f} [{h}] {len(y) / sr:.2f}s {os.path.basename(os.path.dirname(p))[:4]}/{os.path.basename(p)[:-4]} | daarna", [f"{q[0]:.1f} [{q[3]}]" for q in R[1:4]])
        if v > (2.2 if not re.search("ij|ei", w) else 2.7): print("   NIET GOED GENOEG, blijft zoals hij was"); continue
        spreek.ogg(y, sr, f"{spreek.STEM}/woord/{w}.ogg"); L["woord/" + w] = {"merk": spreek.merk(U["woord/" + w]) if "woord/" + w in U else "", "poging": os.path.basename(os.path.dirname(p))[:8] + "/" + os.path.basename(p)[:-4], "gehoord": h, "vast": "woordje.py"}
    json.dump({k: L[k] for k in sorted(L)}, open(spreek.LOG, "w"), ensure_ascii=False, indent=0)
if __name__ == "__main__": plan(sys.argv[2], sys.argv[3:]) if sys.argv[1] == "plan" else kies(sys.argv[2], sys.argv[3:])
