# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 5, het slot van verhaal 1. Het dak: de haan wordt de maan. De goede letter, de m van boom uit hoofdstukje 1, zat de hele tijd in de zak van het kind. Dan leest het iedereen in slaap.
## Wat het kind leest: haan · maan · de maan is aan. · de haan is moe. · ik ben het ook. · het boek is toe.
## De punten van de plek staan in plekken/nachtdak/nachtdak.json.
var r: Regie
var p := {}

func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("nachtdak")
	Staat.pak("letter/m")                                   # wie hoofdstukje 1 oversloeg heeft hem toch
	var delen: Array[Callable] = [_haan_en_maan, _stil, _slapen]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij het versje
	await r.begin("nachtdak", {"staplek": "speler"}, _zet_klaar)
	if van > 0 and r.op_plek(): _al_een_maan()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _punt(naam: String) -> Vector2: return Vector2(p[naam][0], p[naam][1])

func _zet_klaar() -> void:
	Geluid.sfeer("nacht")
	for d: String in p.get("weg", []): r.wereld.toon_ding(d, false)
	r.wereld.zet_dier({"id": "das", "plaat": "das", "staplek": "das", "houding": "sip"})
	r.hang_bordje("haan", "haan", _punt("bord_haan"))
	r.wereld.kijk_omhoog(true, true, 16.0)                  # op een tablet: de haan in de lucht en wie er op het dak staat, allebei in beeld

func _al_een_maan() -> void:
	r.wereld.toon_ding("haan", false)
	r.wereld.toon_ding("maan", true)
	r.borden["haan"].hide()
	_haan_op_de_schoorsteen()

func _haan_op_de_schoorsteen() -> void:
	r.wereld.toon_ding("rook", false)                       # hij zit erop, dus er komt even geen rook uit
	r.wereld.zet_dier({"id": "haan", "plaat": "haan", "staplek": "schoorsteen"})

## Wat er nog meer in de zak zit, zonder de goede: hoogstens vijf, en altijd genoeg om te moeten luisteren.
func _in_de_zak(goed: String) -> Array:
	var uit: Array = []
	for d: String in Staat.gegevens["tas"] + ["letter/t", "letter/o", "letter/e", "letter/i"]:
		var k := d.get_file()
		if d.begins_with("letter/") and k != goed and k != "h" and not k in uit and uit.size() < 5: uit.append(k)
	return uit

# ------------------------------------------------------------------ haan -> maan

func _haan_en_maan() -> void:
	r.stap("haan")
	await r.zeg("het_is_hier_hoog")
	r.hoor("haan_kraait", 3.0)
	await r.pauze(1.6)
	await r.zeg("het_is_nacht_haan")
	await r.tik("haan", ["hint_in_de_lucht", "tik_op_de_haan"], "tik_op_de_haan")
	await r.lees_bord("haan", "wat_staat_er")
	r.stap("ruil_m")
	await r.wissel_letter(0, "m", _in_de_zak("m"), {"los": ["letter_hoort_niet", "wat_hoort_daar"], "vraag": "welke_begin", "vang": ["letter_in_je_zak", "pak_hem_maar"], "zak": true,
		"ander": "luister_nog_eens", "vast": ["letter_van_de_boom"], "bordje": "haan"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("maan")
	r.borden["haan"].zet("maan")
	await r.wordt("haan", "maan")
	if not r.op_plek(): return
	r.hoor("tover")
	_haan_op_de_schoorsteen()
	r.wereld.deeltjes().strooi("ster", _punt("maan"), 24, 50.0)
	await r.zeg("haan_wordt_maan")
	r.doe("haan", "blij", 1200)
	await r.zeg("haan_heeft_hoogtevrees")
	if r.op_plek(): r.borden["haan"].hide()

# ------------------------------------------------------------------ stilte, en dan pas zie je hoeveel letters er nog waaien

func _stil() -> void:
	if not r.op_plek(): return
	r.stap("stil")
	Geluid.sfeer("")
	await r.pauze(1.4)
	await r.zeg("zo_stil")
	if not r.op_plek(): return
	r.wereld.toon_ding("letters", true)
	r.hoor("glinster")
	await r.zeg("nog_meer_letters")
	if not r.op_plek(): return
	r.wereld.toon_ding("sneeuw", true)
	Geluid.sfeer("sneeuw")
	r.doe("das", "blij", 1200)
	await r.zeg("het_sneeuwt")

# ------------------------------------------------------------------ het kind leest iedereen in slaap

func _slapen() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("letters", true)
	r.wereld.toon_ding("sneeuw", true)
	r.stap("slapen")
	r.hoor("gaap")
	await r.zeg("lees_jij_ons_voor")
	await r.lees("de maan is aan.")
	_valt_in_slaap("haan")
	await r.lees("de haan is moe.")
	_valt_in_slaap("das")
	await r.lees("ik ben het ook.")
	_valt_in_slaap("speler")
	await r.lees("het boek is toe.")
	_valt_in_slaap("maatje")
	r.hoor("snurk", -6.0)
	await r.pauze(0.8)
	await r.zeg("slaap_zacht")
	await r.pauze(1.0)

func _valt_in_slaap(wie: String) -> void:
	if not r.op_plek() or r.wereld.dier(wie) == null: return
	r.hoor("gaap", -4.0)
	r.wereld.dier(wie).houding = "slaapt"
