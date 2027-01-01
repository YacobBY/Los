#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt een plek uit de kast van de Leesreeks naar Los:   gereedschap/kunst/neem.py dorpstuin [nog een]
De tekening wordt daar gemaakt (kast/plekken/<id>, de bron in gereedschap/kunst/plekken/<id>). Wat Los erbij wil staat hier in spel/plekken/<id>/<id>.json en blijft staan:
"staan": {"vos": [x, z, kant]} zijn extra plaatsen om te staan, "geluid": "water" hoe de plek klinkt, "grond": "sneeuw" hoe een voetstap klinkt, en de punten voor het hoofdstukje (Platen.punten)."""
import json, os, subprocess, sys
LOS = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
REEKS = os.environ.get("LEESREEKS", os.path.expanduser("~/.t3/projects/leesreeks"))
for naam in sys.argv[1:]:
    naar = f"{LOS}/spel/plekken/{naam}"; eigen = f"{naar}/{naam}.json"; os.makedirs(naar, exist_ok=True)
    subprocess.run(["rsync", "-a", f"{REEKS}/kast/plekken/{naam}/", naar + "/"], check=True)
    subprocess.run(["rsync", "-a", "--delete", "--exclude", "*.uid", f"{REEKS}/gereedschap/kunst/plekken/{naam}/", f"{LOS}/gereedschap/kunst/plekken/{naam}/"], check=True)
    plek = json.load(open(f"{naar}/plek.json")); extra = json.load(open(eigen)) if os.path.exists(eigen) else {}
    plek["staan"].update(extra.get("staan", {}))
    plek["uitgangen"] = []                                       # in Los loopt niemand zelf naar een andere plek, dus ook geen pijl
    for wat in ("geluid", "grond"):                              # "grond": hoe een voetstap klinkt (stap_<grond>.ogg)
        if wat in extra: plek[wat] = extra[wat]
    json.dump(plek, open(f"{naar}/plek.json", "w"), ensure_ascii=False, separators=(",", ":")); print(naam, "staan:", plek["staan"], "geluid:", plek["geluid"])
subprocess.run(["node", f"{LOS}/gereedschap/kunst/kern/index.mjs", f"{LOS}/spel/plekken"], check=True)
