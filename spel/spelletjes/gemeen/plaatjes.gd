# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Welk plaatje hoort bij een woord? Plaatjes.van("bus") geeft een Pop (spelletjes/gemeen/pop.gd) om neer te zetten, of null. Plaatjes.heeft("bus")   Plaatjes.woorden()
## Hij kijkt in deze volgorde, en alles wat er niet is slaat hij over:
##   1. een dier met een eigen vel in beeld/dieren (DIEREN, en elk dier dat zo heet als het woord: komt er later een geit.png bij, dan werkt "geit" meteen)
##   2. wat groot of levend is op de plekken (EERST): de bus, het bos, de molen die draait
##   3. de vellen met woorden: woorden1.png + .json, woorden1b, woorden2 ... (elke plaat heet zoals het woord), in spel/beeld/ of hier in gemeen/. Komt er een bij, dan doet hij vanzelf mee
##   4. wat er al getekend is op de plekken en in beeld/gemeen (DINGEN)
const Pop := preload("res://spelletjes/gemeen/pop.gd")
const SPUL := "res://spelletjes/gemeen/spullen"
const DIEREN := {"kat": "poes@speler", "poes": "poes@speler", "vos": "vos", "das": "das", "haan": "haan", "punt": "egel@punt", "egel": "egel@punt"}
const EERST: Array[String] = ["bus", "bos", "boom", "boot", "molen", "vuur", "maan"]
const MAPPEN: Array[String] = ["res://beeld/", "res://spelletjes/gemeen/"]
const VELLEN: Array[String] = ["woorden1", "woorden1b", "woorden1c", "woorden2", "woorden2b", "woorden3"]
## woord -> [vel, platen, hoe vaak vergroot (weg = 1)]. Vel: een plek, "gemeen", of "spul" (ons eigen vel).
const DINGEN := {
	"boom": ["plas", ["boom#0", "boom#1", "boom#2", "boom#3"]], "boot": ["plas", ["boot#0"]], "tak": ["plas", ["tak#0"]], "zak": ["plas", ["zak#0"]], "kaas": ["plas", ["kaas#0"]],
	"eend": ["plas", ["eend#0", "eend#0", "eend#0", "eend#1"], 1.5], "bank": ["plas", ["bankje"]], "riet": ["plas", ["lisdodde_voor#0", "lisdodde_voor#1", "lisdodde_voor#2", "lisdodde_voor#3"]],
	"bos": ["weg", ["bos#0"]], "bus": ["weg", ["bus#0", "bus#1", "bus#2", "bus#3"]], "tas": ["weg", ["tas#0"]], "jas": ["weg", ["jas#0"]], "mat": ["weg", ["mat#0"]], "paal": ["weg", ["paal#0"]],
	"kip": ["weg", ["kip#0", "kip#0", "kip#0", "kip#1", "kip#2", "kip#1"], 1.5], "molen": ["weg", ["molen#0", "molen#1", "molen#2", "molen#3", "molen#4", "molen#5"], 1.5],
	"hooi": ["weg", ["schuil2#0"]], "stam": ["weg", ["schuil4#0"]], "vat": ["weg", ["schuil5#0"]], "bes": ["weg", ["schuil1#0"]],
	"pan": ["dashuis", ["pan#0"]], "pen": ["dashuis", ["pen#0"]], "ton": ["dashuis", ["ton#0"]], "klok": ["dashuis", ["klok#0", "klok#1"]], "deur": ["dashuis", ["deur#0"]], "mand": ["dashuis", ["mand#0"]],
	"ketel": ["dashuis", ["ketel#0"]], "tafel": ["dashuis", ["tafel#0"]], "wafel": ["dashuis", ["wafel#0"]], "laars": ["dashuis", ["laarzen#0"]], "vuur": ["gemeen", ["kampvuur#0", "kampvuur#1", "kampvuur#2", "kampvuur#3"]],
	"roos": ["dorpstuin", ["roos#0"]], "doos": ["dorpstuin", ["doos#0"]], "bloem": ["dorpstuin", ["bloem#0"]], "boem": ["dorpstuin", ["boem#0", "boem#1", "boem#2"]], "maan": ["dorpstuin", ["maan#0"]], "muts": ["dorpstuin", ["muts#0"], 2.0],
	"vis": ["spul", ["vis/oranje#0", "vis/oranje#1", "vis/oranje#2", "vis/oranje#3"]], "haak": ["spul", ["haak"]], "wolk": ["spul", ["wolk#0"]], "koffer": ["spul", ["koffer"], 1.5], "wier": ["spul", ["wier/0#0", "wier/0#1", "wier/0#2", "wier/0#3"]],
	"appel": ["gemeen", ["appel"]], "bal": ["gemeen", ["bal"]], "bel": ["gemeen", ["belletje"]], "bril": ["gemeen", ["bril"]], "brood": ["gemeen", ["brood"]], "brief": ["gemeen", ["brief_open"]], "blik": ["gemeen", ["blikje"]], "wol": ["gemeen", ["bolwol"]],
	"doek": ["gemeen", ["doek"]], "draad": ["gemeen", ["draad"]], "emmer": ["gemeen", ["emmer_vol"]], "fluit": ["gemeen", ["fluit"]], "glas": ["gemeen", ["glas"]], "hamer": ["gemeen", ["hamer"]], "hoed": ["gemeen", ["hoed"]],
	"kaars": ["gemeen", ["kaars_aan#0", "kaars_aan#1", "kaars_aan#2"]], "kaart": ["gemeen", ["kaart_heel"]], "koek": ["gemeen", ["koek"]], "knoop": ["gemeen", ["knoop"]], "kroon": ["gemeen", ["kroon"]], "kwast": ["gemeen", ["kwast"]], "lint": ["gemeen", ["lint"], 1.5],
	"meel": ["gemeen", ["meel"]], "net": ["gemeen", ["visnet"]], "parel": ["gemeen", ["parel"]], "pot": ["gemeen", ["verfpot"]], "schelp": ["gemeen", ["schelp"]], "schep": ["gemeen", ["schep"]], "sjaal": ["gemeen", ["sjaal"]],
	"slee": ["gemeen", ["slee"]], "taart": ["gemeen", ["taart"]], "touw": ["gemeen", ["touw"]], "veer": ["gemeen", ["veer"]], "kist": ["gemeen", ["schatkist#0"]], "muis": ["gemeen", ["kop/komma#0", "kop/komma#0", "kop/komma#0", "kop/komma#1"]]}

static func _stuk(vel: String, naam: String) -> Platen.Plaat:
	if vel == "spul": return Platen._plaat(SPUL, naam) if Platen._atlas(SPUL).has(naam) else null
	if vel == "gemeen": return Platen.plaat("gemeen", naam) if Platen.heeft("gemeen", naam) else null
	if vel in VELLEN:
		for m in MAPPEN: if Platen._atlas(m + vel).has(naam): return Platen._plaat(m + vel, naam)
		return null
	return Platen.ding(vel, naam) if Platen.heeft_ding(vel, naam) else null

static func spul(naam: String) -> Platen.Plaat: return _stuk("spul", naam)

static func dier_van(w: String) -> String:
	var p := str(DIEREN.get(w, w))
	return p if Platen.heeft("dieren", p + "/rust/0") and Platen.heeft("dieren", p + "/praatA/0") else ""

## Woorden waar we geen plaatje bij laten zien, ook al staat er een op een vel: geen mest in de spellen (de eigenaar, 1 januari 2027). Op het lege bord is het dan een beestje zoals elk ander.
const NIET: Array[String] = ["mest", "poep"]
static func _vel_van(w: String) -> String:
	if w in NIET: return ""
	if w in EERST and DINGEN.has(w) and _stuk(DINGEN[w][0], DINGEN[w][1][0]) != null: return ""
	for m in MAPPEN: for v in VELLEN: if Platen._atlas(m + v).has(w): return m + v
	return ""

static func heeft(w: String) -> bool:
	return dier_van(w) != "" or _vel_van(w) != "" or DINGEN.has(w) and _stuk(DINGEN[w][0], DINGEN[w][1][0]) != null

## Het plaatje van een woord, klaar om in een toneel te zetten; null = dat is er niet.
static func van(w: String, waar := Vector2.ZERO) -> Node2D:
	var d := dier_van(w)
	if d != "": return Pop.dier(d, waar, 0)
	var v := _vel_van(w)
	if v != "":
		var p: Node2D = Pop.ding([Platen._plaat(v, w)], waar)
		p.schaduw = false                                # die heeft elk plaatje al bij zich
		return _schaal(p, 1.5)
	if not DINGEN.has(w): return null
	var q: Array = DINGEN[w]
	var platen: Array = q[1].map(func(n: String) -> Platen.Plaat: return _stuk(q[0], n))
	if platen[0] == null: return null
	return _schaal(Pop.ding(platen, waar, 190.0), q[2] if q.size() > 2 else 1.0)

static func _schaal(p: Node2D, s: float) -> Node2D:
	p.scale = Vector2(s, s)
	return p

## Alle woorden met een plaatje.
static func woorden() -> Array:
	var uit := {}
	for w: String in DIEREN: if dier_van(w) != "": uit[w] = true
	for m in MAPPEN: for v in VELLEN: for w: String in Platen._atlas(m + v): if not w in NIET: uit[w] = true
	for w: String in DINGEN: if heeft(w): uit[w] = true
	return uit.keys()

## Wat je hoort als je erop tikt.
const GELUID := {"kat": "miauw", "poes": "miauw", "haan": "haan_kraait", "bus": "toeter", "boot": "plons", "vis": "plonsje", "bel": "belletje", "kaars": "tinkel", "boom": "blaadjes", "bos": "blaadjes", "roos": "blaadjes", "bloem": "blaadjes", "tak": "blaadjes", "eend": "kwak",
	"kip": "vleugels", "klok": "koekoek", "pan": "pruttel", "ketel": "fluitketel", "deur": "deur", "boem": "poef", "maan": "glinster", "kroon": "glinster", "parel": "glinster", "kist": "vondst", "fluit": "noot", "kaas": "hap", "koek": "hap", "taart": "hap", "appel": "hap", "brood": "hap", "wafel": "hap",
	"pen": "pen", "brief": "papier", "kaart": "papier", "doek": "wapper", "jas": "wapper", "bal": "boing", "slee": "zwiep", "molen": "wapper", "muis": "piep", "emmer": "plons", "uil": "uil", "vuur": "blaadjes", "hond": "piep", "rat": "piep", "trein": "toeter", "auto": "toeter", "zee": "plons", "put": "plons", "bad": "plons", "kraan": "plonsje", "soep": "hap", "pap": "hap", "ijs": "hap", "sap": "hap", "banaan": "hap", "peer": "hap", "zon": "glinster", "ster": "glinster", "ring": "glinster", "raket": "windvlaag", "vlieg": "vleugels", "bij": "vleugels", "mug": "vleugels", "duif": "vleugels", "vogel": "vleugels", "mus": "vleugels", "zwaan": "plonsje", "trom": "plof", "stoel": "stap_hout", "trap": "stap_hout", "bed": "gaap", "slot": "klik", "sleutel": "klik", "krant": "papier", "boek": "papier", "spook": "uil", "kikker": "kwaak", "steen": "plof", "tol": "zwiep", "wip": "boing", "slee_": "zwiep"}
static func geluid(w: String) -> String: return GELUID.get(w, "plop")
