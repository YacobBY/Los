#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Spreekt in wat er in het spel klinkt: de zinnen, de leeswoorden en de losse klanken. De stem is Humaneness (acteur.py); hoe elke zin gespeeld wordt staat in regie.json, wie welke stem heeft in wie.json.
  spreek.py              alles waarvan de tekst, de regie of de stem veranderde: zeggen, naluisteren, en de beste poging -> spel/stem/
  spreek.py over         ook nog een paar pogingen voor wat niet helemaal te verstaan was
  spreek.py r            alles met een r na een klinker 24 keer, in zes spellingen
  spreek.py kies         alleen opnieuw kiezen uit wat er al ingesproken is (na een verandering in keus.json, of met andere maten)
keus.json: {"nl/hoi": 3} = een mens koos met zijn oren poging 3; dat gaat altijd voor.
Nodig: HUMANENESS (zie acteur.py) en OOR = een python met faster-whisper en praat-parselmouth. SLOT = een bestand om de videokaart mee te delen (mag leeg). ACTEUR = een ander programma dat hetzelfde plan leest en dezelfde bestanden schrijft (motor.py van de Leesreeks doet er veel tegelijk)."""
import sys, os, re, json, glob, hashlib, subprocess
import numpy as np
HIER = os.path.dirname(os.path.abspath(__file__)); WORTEL = os.path.abspath(HIER + "/../.."); STEM = WORTEL + "/spel/stem"; LOG = HIER + "/gesproken.json"; RUW = os.environ.get("RUW", WORTEL + "/tmp/stem-ruw")
lees = lambda p, anders=None: json.load(open(p)) if os.path.exists(p) else anders
WOORDEN = "kat boom boot tak zak haan ik ben vos eet kaas zit in de een het is los das bos bus tas jas mat van op pen pan vis doos roos maan aan moe ook boek toe beest plein soep kok met uit stoep bil bril zet poot groot wil mee weg klok tikt vlok mijn neus staart trek klim vent vest pak sok muts dag feest dat was best nest kip ei bak klein boem bloem ruikt punt kast kwast maakt streep deur geel groen wie blaast daar spook zegt au spoor trein stopt kijk kist hoor wel wind kind hij lees fijn heel rind mind pind zind je plakt niet vlug naar kermis wij gaan langs slaat kamer aai en rij nu weer echte egel jij bent fles gaat voor jou niks".split()
LEES = "A young, bright, warm female voice in an audio book for young children who learn to read, showing them how words and speech sounds are said: very clear, friendly, close by. Native Dutch from the Netherlands. Clean close-mic studio recording, no music."
def lang(t, f=1.0):
    """Zo lang duurt een stukje ongeveer: het programma wil het van tevoren weten."""
    n = max(1, len(re.findall(r"aai|ooi|oei|eeu|ieu|ij|ei|au|ou|ui|oe|ie|eu|aa|ee|oo|[aeiouyé]", t.lower()))); return round((.85 if n == 1 else .62 + .235 * n) * f, 1)
def regel(naam, wie, stukken, cfg, ref):
    """stukken: [regie, woorden, keer zo lang (mag weg)], of een getal = stilte"""
    st = [s if isinstance(s, (int, float)) else (s[0], lang(s[1], *s[2:3]), s[1]) for s in stukken] + [.5]      # zonder rust aan het eind valt het laatste woord eraf
    vel = lambda f: "\n".join(f"[{s:.1f} seconds pause]" if isinstance(s, (int, float)) else f"({s[0] if f else 'Natural clear speech.'}) [{s[1]:.1f} seconds duration] {s[2]}" for s in st)
    return {"naam": naam, "tekst": " ".join(s[2] for s in st if not isinstance(s, (int, float))), "sec": round(sum(s if isinstance(s, (int, float)) else s[1] for s in st), 1), "cfg": cfg, "zaden": [1, 2, 3, 4], "ref": ref,
        "regie": f"GENERAL: {wie}\nSCRIPT:\n{vel(True)}", "neutraal": f"GENERAL: One speaker, clear close-mic speech, no music.\nSCRIPT:\n{vel(False)}"}
def alles():
    """Alles wat er moet zijn: naam in spel/stem/ -> wat de stem te horen krijgt."""
    Z, R, W = lees(WORTEL + "/spel/verhaal/zinnen.json")["zinnen"], lees(HIER + "/regie.json"), lees(HIER + "/wie.json"); U = {}
    for i, z in Z.items():
        w = z["wie"]; st = R[w].get(i, [["friendly, natural", z["tekst"]]]); assert " ".join(s[1] for s in st) == z["tekst"], f"regie.json en zinnen.json zeggen iets anders bij {i}"
        if w in W and W[w].get("toon"): st = [[f"{W[w]['toon']}; {s[0]}", *s[1:]] if isinstance(s, list) else s for s in st]
        if w in W: U["nl/" + i] = regel("nl-" + i, W[w]["wie"], st, W[w]["cfg"], f"{HIER}/{W[w]['voorbeeld']}")
        else: print("nog geen stem voor", w, ":", i)
    L = lees(WORTEL + "/spel/spelletjes/zinnen.json", {})              # de losse spelletjes: hun zinnen hebben een regie in een stuk
    for i, z in L.get("zinnen", {}).items():
        if z["wie"] in W: U["nl/" + i] = regel("nl-" + i, W[z["wie"]]["wie"], [[z["regie"], z["tekst"]]], W[z["wie"]]["cfg"], f"{HIER}/{W[z['wie']]['voorbeeld']}")
    for w in dict.fromkeys(WOORDEN + L.get("woorden_eerst", []) + L.get("woorden", [])): U["woord/" + w] = regel("woord-" + w, LEES, [["calm, clear and warm, announcing", "Daar staat:"], .5, ["reading one short word aloud, natural and crisp, falling tone", w[0].upper() + w[1:] + ".", .8 if re.search("aa|ee|oo", w) else .65]], 1.4, f"{HIER}/{W['punt']['voorbeeld']}")
    return U
def spellingen(u):
    """Hetzelfde, op een paar manieren geschreven: het stemprogramma slikt een r na een klinker in, en een van deze spellingen haalt hem meestal terug. Welke verschilt per zin; klankoor.py hoort welke het best is."""
    na = lambda f: lambda t: re.sub(r"(?<=[aeiouéj])r(?![aeiouéj])", f, t); kort = lambda t: re.sub(r"(?<![aeiou])([aeo])r(?=[bcdfghklmnpstvwz])", r"\1rre", t); U = []
    for n, f in enumerate((lambda t: t, na("р"), na("r'r"), na("ŕ"), na("rĕ"), lambda t: na("р")(kort(t)))):      # na("р"): een Russische er
        v = {k: f(u[k]) if k == "tekst" else re.sub(r"(?<=seconds duration\] )(.*)", lambda m: f(m[1]), u[k]) if k in ("regie", "neutraal") else u[k] for k in u}
        if n == 0 or v["tekst"] != u["tekst"] and v["tekst"] not in [q["tekst"] for q in U]: U.append(v | {"doel": u["tekst"], "merk": merk(u), "zaden": [100 * n + 20 + i for i in range(1, 5)]})
    return U
merk = lambda q: hashlib.sha256(json.dumps([q[k] for k in ("tekst", "regie", "sec", "cfg")] + [os.path.basename(q["ref"])]).encode()).hexdigest()[:12]
def even_hard(w, sr, doel=-20.0):
    """Even hard (het gemiddelde van waar er gepraat wordt), en nooit te hoog. Met een heel korte aanloop en uitloop."""
    h = sr // 100; e = np.array([np.sqrt(np.mean(w[i:i + h] ** 2)) for i in range(0, max(1, len(w) - h), h)]); aan = np.flatnonzero(e > e.max() * 10 ** (-40 / 20))
    w = w[max(0, aan[0] * h - 2 * h):(aan[-1] + 9) * h].copy(); f = sr // 120; w[:f] *= np.linspace(0, 1, f); w[-3 * f:] *= np.linspace(1, 0, len(w[-3 * f:]))
    w *= 10 ** (doel / 20) / np.sqrt(np.mean(e[e > e.max() * .1] ** 2)); p = np.abs(w).max(); return w if p < .9 else np.tanh(w / p * 1.2) / np.tanh(1.2) * .9
def laatste(w, sr, rust=.12):
    """Het woord na "Daar staat:" ... Een woord alleen rekt de stem uit ("daas"), in een zin zegt ze het gewoon. We knippen in de langste stilte die op de aankondiging volgt (die duurt een tel, de stilte een halve).
    Eerst was het de laatste stilte: bij kop, tak en kat is dat de stilte voor de p, de k of de t, en dan bleef alleen dat tikje over (de eigenaar hoorde "ka", 1 januari 2027)."""
    h = sr // 100; e = np.array([np.sqrt(np.mean(w[i:i + h] ** 2)) for i in range(0, len(w) - h, h)]); aan = np.flatnonzero(e > e.max() * 10 ** (-38 / 20))
    g = [(b - a, b) for a, b in zip(aan, aan[1:]) if b - a > rust * 100 and 50 <= a - aan[0] <= 190]      # de stilte begint een halve tot twee tellen na het begin
    return w[max(0, max(g)[1] - 4) * h:] if g else None
def ogg(w, sr, pad):
    os.makedirs(os.path.dirname(pad), exist_ok=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", pad], input=np.asarray(w, "<f4").tobytes(), check=True)
def cijfer(q, midden):
    """Hoe goed is een poging: eerst elk woord goed en niet afgekapt, dan hoe zeker Whisper is en hoe Nederlands het klinkt (vooral de r), dan hoeveel de stem beweegt, en blijft het dezelfde stem."""
    ver = abs(12 * np.log2(q["f0"] / midden)) if q["f0"] else 12
    return (-6 - 4 * min(1, q["wer"]) if q["wer"] else 0) - .35 * q.get("uitspraak", 0) + q["lp"] - (1.5 if q["afgekapt"] else 0) - (.5 if not q["klaar"] else 0) + .06 * min(q["spreiding"], 7) - .12 * max(0, ver - 5)
def kies(U):
    import soundfile as sf
    H = {}; [H.setdefault(q["naam"], []).append(q) for p in glob.glob(RUW + "/*/luister.json") for q in lees(p)]; K = lees(HIER + "/keus.json", {}); L = lees(LOG, {}); mis = []
    toon = {w: float(np.median([q["f0"] for u in U.values() if u["ref"] == w for q in H.get(u["naam"], []) if q["f0"]] or [250])) for w in {u["ref"] for u in U.values()}}
    for n, u in U.items():
        if L.get(n, {}).get("vast") and L[n]["merk"] == merk(u) and os.path.exists(f"{STEM}/{n}.ogg"): continue      # met woordje.py gekozen
        R = [q for q in H.get(u["naam"], []) if q["merk"] == merk(u)]
        if not R: mis.append(n); continue
        R.sort(key=lambda q: (q["zaad"] != K.get(n), -cijfer(q, toon[u["ref"]]))); w = None
        for best in R:                                       # de beste; bij een woord de beste waar een stilte voor zit, want daar knippen we
            w, sr = sf.read(best["pad"], dtype="float64"); w = laatste(w, sr) if n.startswith("woord/") else w
            if w is not None: break
        if w is None: print("KIJK", n, "geen stilte voor het woord"); continue
        ogg(even_hard(w, sr), sr, f"{STEM}/{n}.ogg")
        L[n] = {"merk": merk(u), "poging": best["zaad"], "gehoord": best["tekst"]} | ({"wer": best["wer"]} if best["wer"] else {}) | ({"mens": True} if n in K else {})
        if best["wer"]: print("KIJK", n, "|", best["doel"], "|", best["tekst"])
    [os.remove(p) for m in ("nl", "woord") for p in glob.glob(f"{STEM}/{m}/*.ogg") if f"{m}/{os.path.basename(p)[:-4]}" not in U and not re.search(r"_\d$", os.path.basename(p)[:-4]) and os.path.basename(p)[:-4] not in lees(WORTEL + "/spel/verhaal/zinnen.json")["zinnen"]]      # weg met wat niemand meer zegt
    json.dump({k: L[k] for k in sorted(L) if k in U}, open(LOG, "w"), ensure_ascii=False, indent=0); print(len(U) - len(mis), "goed gezet;", len(mis), "nog in te spreken")
def main():
    U = alles(); L = lees(LOG, {}); werk = [u for n, u in U.items() if L.get(n, {}).get("merk") != merk(u) or not os.path.exists(f"{STEM}/{n}.ogg")]
    werk = [v for u in werk for v in (spellingen(u) if re.search("[aeiouéj]r(?![aeiouéj])", u["tekst"].removeprefix("Daar staat:")) else [u])]      # een nieuwe zin met een r na een klinker: meteen in alle spellingen
    if sys.argv[1:2] == ["over"]:
        H = [q for p in glob.glob(RUW + "/*/luister.json") for q in lees(p)]; al = lambda u: max([q["zaad"] for q in H if q["naam"] == u["naam"] and q["merk"] == merk(u)] or [0])
        werk += [u | {"zaden": [al(u) + i for i in range(1, 9)]} for n, u in U.items() if u not in werk and L[n].get("wer") and not L[n].get("mens")]
    if sys.argv[1:2] == ["r"]: werk = [v for n, u in U.items() if n.startswith("nl/") and re.search("[aeiouéj]r(?![aeiouéj])", u["tekst"]) for v in spellingen(u)]
    if sys.argv[1:2] != ["kies"] and werk:
        m = f"{RUW}/{hashlib.sha256(json.dumps(werk).encode()).hexdigest()[:8]}"; os.makedirs(m, exist_ok=True); json.dump(werk, open(m + "/plan.json", "w"), ensure_ascii=False, indent=1); slot = ["flock", os.environ["SLOT"]] if os.environ.get("SLOT") else []
        subprocess.run([*([] if os.environ.get("ACTEUR_ELDERS") else slot), os.environ["HUMANENESS"] + "/venv/bin/python", os.environ.get("ACTEUR", HIER + "/acteur.py"), m + "/plan.json", m], check=True); subprocess.run([*slot, os.environ["OOR"], HIER + "/naluister.py", m], check=True); subprocess.run([*slot, os.environ.get("KLANKOOR", os.environ["HUMANENESS"] + "/venv/bin/python"), HIER + "/klankoor.py", m], check=True)
    kies(U)
if __name__ == "__main__": main()
