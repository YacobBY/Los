# SPDX-License-Identifier: GPL-3.0-or-later
class_name Klanken
extends RefCounted
## Een woord in klanken, zoals groep 3 het hakt: "boom" is b - oo - m. Een tweetekenklank (oo, aa, oe, ij) is een klank, en dus een blokje.
## En de regels van AVI-1 (docs/ONTWERP.md, "Wat een kind leest"): `mis()` zegt wat er aan een leeszin niet klopt. De proef tests/leestekst.gd houdt elke leeszin ertegen.
##   Klanken.van("boot")                      ["b", "oo", "t"]
##   Klanken.mis("vos eet kaas.", 2)          []  = goed in hoofdstukje 2; anders ["'hond' is niet klankzuiver", ...]
## Het wordt per verhaal een stapje moeilijker (FASEN): in verhaal 1 mag er niets bij, vanaf hoofdstukje 6 mogen er twee medeklinkers naast elkaar staan.

const TWEE: Array[String] = ["aa", "ee", "oo", "uu", "oe", "eu", "ie", "ui", "ou", "au", "ei", "ij", "ng", "ch"]
const KLINKERS := ["a", "e", "i", "o", "u", "aa", "ee", "oo", "uu", "oe", "eu", "ie", "ui", "ou", "au", "ei", "ij"]
## Deze kleine woorden kent een kind als plaatje: ze staan in elk boekje op AVI-Start, ook al zijn ze niet helemaal klankzuiver.
const VAST := ["de", "een", "het", "je", "we"]
## De volgorde van de letters in de meest gebruikte leesmethode (kern start tot en met 4). Verhaal 1 gebruikt alleen deze.
const TOT_KERN_4: Array[String] = ["i", "k", "m", "s", "p", "aa", "r", "e", "v", "n", "t", "ee", "b", "oo", "d", "oe", "z", "ij", "h", "w", "o", "a", "u", "j"]

## De letters die er in kern 5 en 6 bij komen: dan is een kind aan M3 toe.
const KERN_5_EN_6: Array[String] = ["l", "f", "g", "eu", "ie", "uu", "ui", "ou", "au", "ei"]
## Vanaf welk hoofdstukje wat mag. letters = welke klanken er geweest zijn, vormen = hoe een woord in elkaar zit (m = medeklinker, k = klinker), woorden = hoogstens zoveel in een zin,
## achteraan = hier mag een woord niet op eindigen, want dan klinkt het anders dan het er staat, niet = zulke stukken zijn nog te moeilijk.
##   1   verhaal 1: AVI-Start met een beetje M3
##   6   verhaal 2, M3: een lettergreep, en hoogstens twee medeklinkers naast elkaar, vooraan OF achteraan (stoep, beest)
##   8   en vanaf hier ook allebei (staart)
##   11  en een woord dat uit een klank bestaat (ei, au)
##   13  verhaal 3 is halverwege E3: drie medeklinkers naast elkaar (streep), ch (lacht), en eer, oor, eur (deur, spoor)
##   16  verhaal 4, E3: woorden van twee stukken, maar alleen die uit GREPEN (e-gel, lad-der), en hoogstens acht woorden in een zin. mag = kleine woorden die nu ook gewoon mogen
const FASEN := [
	{"vanaf": 1, "letters": TOT_KERN_4, "vormen": ["mk", "km", "mkm"], "woorden": 5, "achteraan": ["b", "d", "g", "v", "z", "w", "j"], "niet": []},
	{"vanaf": 6, "letters": TOT_KERN_4 + KERN_5_EN_6, "vormen": ["mk", "km", "mkm", "mmk", "kmm", "mmkm", "mkmm"], "woorden": 6, "achteraan": ["b", "d", "v", "z", "w", "j"],
		"niet": ["sch", "ng", "nk", "ch", "eeuw", "ieuw", "uw", "aai", "ooi", "oei"]},
	{"vanaf": 8, "letters": TOT_KERN_4 + KERN_5_EN_6, "vormen": ["mk", "km", "mkm", "mmk", "kmm", "mmkm", "mkmm", "mmkmm"], "woorden": 6, "achteraan": ["b", "d", "v", "z", "w", "j"],
		"niet": ["sch", "ng", "nk", "ch", "eeuw", "ieuw", "uw", "aai", "ooi", "oei"]},
	{"vanaf": 11, "letters": TOT_KERN_4 + KERN_5_EN_6, "vormen": ["k", "mk", "km", "mkm", "mmk", "kmm", "mmkm", "mkmm", "mmkmm"], "woorden": 6, "achteraan": ["b", "d", "v", "z", "w", "j"],
		"niet": ["sch", "ng", "nk", "ch", "eeuw", "ieuw", "uw", "aai", "ooi", "oei"]},
	{"vanaf": 13, "letters": TOT_KERN_4 + KERN_5_EN_6 + ["ch", "ng"], "vormen": ["k", "mk", "km", "mkm", "mmk", "kmm", "mmkm", "mkmm", "mmkmm", "mmmk", "mmmkm", "mkmmm"], "woorden": 7, "achteraan": ["b", "d", "v", "z", "w", "j"],
		"niet": ["sch", "nk", "eeuw", "ieuw", "uw", "aai", "ooi", "oei"], "oor": true},
	{"vanaf": 16, "letters": TOT_KERN_4 + KERN_5_EN_6 + ["ch", "ng"], "vormen": ["k", "mk", "km", "mkm", "mmk", "kmm", "mmkm", "mkmm", "mmkmm", "mmmk", "mmmkm", "mkmmm"], "woorden": 8, "achteraan": ["b", "d", "v", "z", "w", "j"],
		"niet": ["eeuw", "ieuw", "uw", "ooi", "oei"], "oor": true, "mag": ["nu", "aai"]},
]
## Woorden van twee stukken (verhaal 4): zoveel blokjes zitten er in elk stuk. Het bord zet er een boogje onder, en zegt ze stuk voor stuk: stem/woord/tegel_1.ogg en tegel_2.ogg.
const GREPEN := {"egel": [1, 3], "tegel": [2, 3], "zegel": [2, 3], "kegel": [2, 3], "regel": [2, 3], "vlegel": [3, 3], "vogel": [2, 3], "tafel": [2, 3], "wafel": [2, 3], "kamer": [2, 3], "hamer": [2, 3],
	"adder": [2, 3], "ladder": [3, 3], "kermis": [3, 3], "echte": [2, 2]}
## Deze eindigen op een d die als een t klinkt. Ze staan in het hart van verhaal 3: het bord zegt ze heel, hakt ze niet, en niemand rekt ze uit.
const MET_D := ["wind", "kind"]
## Mag het bord dit woord in klanken hakken? Niet als je dan iets anders hoort dan het woord: de oo in spoor is een andere dan die in boot.
static func heel(woord: String) -> bool:
	var w := kaal(woord)
	return w in MET_D + ["rind", "mind", "pind", "zind", "nu", "aai"] or GREPEN.has(w) or w.ends_with("eer") or w.ends_with("oor") or w.ends_with("eur")
static func fase(hoofdstuk: int) -> Dictionary:
	var uit: Dictionary = FASEN[0]
	for f: Dictionary in FASEN: if hoofdstuk >= f["vanaf"]: uit = f
	return uit

static func van(woord: String) -> PackedStringArray:
	var w := kaal(woord)
	var uit := PackedStringArray()
	var i := 0
	while i < w.length():
		var n := 2 if w.substr(i, 2) in TWEE else 1
		uit.append(w.substr(i, n))
		i += n
	return uit

## Zonder leestekens: "kaas." wordt "kaas".
static func kaal(woord: String) -> String:
	var uit := ""
	for t in woord.to_lower(): if t.to_upper() != t.to_lower(): uit += t
	return uit

## Hoofdletters, zoals school ze brengt: eerst een half jaar geen een, en dan op de plek waar ze echt staan (de eigenaar, 2 januari 2027). Tot en met hoofdstukje 15 staat er
## nergens een. Vanaf 16 begint een zin met een hoofdletter en een naam ook (Vos, niet: de vos), en een los woord dat helemaal groot is staat op een bord (SPOOR).
const NAMEN := ["vos", "das", "kat", "punt"]
const LIDWOORD := ["de", "het", "een"]
const GROOT_VANAF := 16
static func _hoofdletters(zin: String, woorden: PackedStringArray, hoofdstuk: int) -> PackedStringArray:
	var uit := PackedStringArray()
	if hoofdstuk < GROOT_VANAF:
		if zin != zin.to_lower(): uit.append("er staat een hoofdletter in '%s'" % zin)
		return uit
	if woorden.size() == 1 and zin == zin.to_upper() and not zin.right(1) in [".", "?", "!"]: return uit      # een bord
	var is_zin := zin.right(1) in [".", "?", "!"]
	var begin := true
	for i in woorden.size():
		var w := woorden[i]
		var naam := kaal(w) in NAMEN and not (i > 0 and kaal(woorden[i - 1]) in LIDWOORD)
		var groot := w.left(1) != w.left(1).to_lower()
		if w.substr(1) != w.substr(1).to_lower(): uit.append("'%s' in '%s' heeft een hoofdletter die niet vooraan staat" % [w, zin])
		if is_zin and (begin or naam) and not groot: uit.append("'%s' in '%s' begint zonder hoofdletter" % [w, zin])
		if groot and not (is_zin and begin) and not naam: uit.append("'%s' in '%s' heeft een hoofdletter, en het is geen naam en niet het begin van een zin" % [w, zin])
		begin = w.right(1) in [".", "?", "!"]
	return uit

static func mis(zin: String, hoofdstuk := 1) -> PackedStringArray:
	var uit := PackedStringArray()
	var f := fase(hoofdstuk)
	var woorden := zin.split(" ", false)
	uit.append_array(_hoofdletters(zin, woorden, hoofdstuk))
	if woorden.size() > f["woorden"]: uit.append("'%s' heeft %d woorden" % [zin, woorden.size()])
	if woorden.size() > 1 and not zin.right(1) in [".", "?", "!"]: uit.append("'%s' heeft geen punt" % zin)
	for w in woorden:
		var k := van(w)
		if kaal(w) in VAST or kaal(w) in f.get("mag", []) or hoofdstuk >= 16 and GREPEN.has(kaal(w)): continue
		for l in k: if not l in f["letters"]: uit.append("de klank '%s' in '%s' is nog niet aan de beurt" % [l, w])
		for stuk: String in f["niet"]: if kaal(w).contains(stuk): uit.append("'%s' in '%s' is nog te moeilijk" % [stuk, w])
		var soort := "".join(Array(k).map(func(l: String) -> String: return "k" if l in KLINKERS else "m"))
		if not soort in f["vormen"]: uit.append("'%s' is %s, en dat mag in hoofdstukje %d nog niet" % [w, soort, hoofdstuk])
		if k[-1] in f["achteraan"] and not (hoofdstuk >= 13 and kaal(w) in MET_D): uit.append("'%s' klinkt achteraan anders dan het er staat" % w)
		if k[-1] in ["a", "o", "u"]: uit.append("'%s' eindigt op een korte klinker die lang klinkt" % w)
		if k[-1] == "r" and k.size() > 1 and k[-2] in ["ee", "oo", "eu"] and not f.get("oor", false): uit.append("in '%s' klinkt de %s anders" % [w, k[-2]])
	return uit
