# SPDX-License-Identifier: GPL-3.0-or-later
extends Lente
## Hoofdstukje 12. In de wei staat een boem, en dus doet hij boem. Achter de dikke letter op het bordje zit er nog een verstopt: de l. En van wie is die muts, zo klein als een ei?
## Wat het kind leest: boem · bloem · vos ruikt aan de bloem. / das ruikt aan de bloem. · muts · de muts is van vos. / de muts is van punt.
## De punten van de plek staan in plekken/lentewei/lentewei.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("lentewei")
	var delen: Array[Callable] = [_vos_ruikt, _das_ruikt, _bloem, _wie_ruikt, _muts, _molen]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij de dikke letter
	await r.begin("lentewei", {"staplek": "speler"}, _zet_klaar)
	if van == 2 and r.op_plek():
		_roet("vos")
		_zet("das", "das@roet", _punt("das"), 0)
	if van > 2 and r.op_plek(): _al_een_bloem()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _zet_klaar() -> void:
	_lente(p["weg"])
	_zet("vos", "vos@hoed", _punt("vos"), 0)
	_ga("maatje", _punt("punt"), 3)
	_spul("gieter#0", _punt("gieter"), 0, "gieter")
	r.hang_bordje("boem", "boem", _punt("bord_boem"))
	r.aanwijs["bij"] = Rect2(138, 208, 20, 18)
	r.vondst("gieter", "gieter", _giet)
	r.vondst("sjaal", Rect2(0, 96, 48, 108), _sjaal)

# ------------------------------------------------------------------ kleine dingen om te vinden

## De gieter giet over Punt, en tussen zijn stekels komt een madeliefje op.
func _giet() -> void:
	var g: Sprite2D = r.eigen["gieter"]
	var hier := g.position
	var m := _dier("maatje")
	await _vlieg(g, m.voet() + Vector2(-34, -24), 0.5, 20.0)
	r.hoor("druppel")
	_lus(g, "gieter", 1, 10.0, 1)
	for i in 8:
		_beeld(g, "gieter#%d" % (1 + i % 2))
		if i % 3 == 0: r.hoor("plonsje", -6.0)
		await r.pauze(0.16)
	_beeld(g, "gieter#0")
	await _vlieg(g, hier, 0.5, 20.0)
	if not r.op_plek(): return
	r.hoor("plop")
	Draagt.op(_dier("maatje"), "madelief#0", "rug", Vector2(0, 2), 2, "los_spul3")
	r.doe("maatje", "tril", 500)
	await r.zeg("dat_kriebelt")

## Achter de boom giechelt iemand, en het eind van een lange sjaal glipt weg.
class Sjaal extends Node2D:
	func _draw() -> void:
		for i in 7: draw_rect(Rect2(-28 + i * 7, -4 + roundf(sin(i * 0.9) * 2.0), 7, 8), Color("7fb4de") if i % 2 == 0 else Color("fffaf0"))
		for i in 3: draw_rect(Rect2(21, -4 + i * 3, 4, 2), Color("5d93c4"))

func _sjaal() -> void:
	r.hoor("giechel", 2.0)
	var s := Sjaal.new()
	r.zet_erbij("sjaaltje", s, _punt("sjaal"), Rect2(-28, -6, 56, 12), 1100)
	await r.pauze(0.7)
	r.hoor("zwiep", -6.0)
	await _vlieg(s, _punt("sjaal") - Vector2(60, 0), 0.4, 0.0)
	r.haal_weg("sjaaltje")

# ------------------------------------------------------------------ boem

func _roet(wie: String) -> void:
	var n := _dier(wie)
	if n == null: return
	var hier: Vector2 = n.voet()
	PratendPortret.kleed(wie, wie + "@roet")
	_zet(wie, wie + "@roet", hier, n.kijkt)

## Een wolk bloemblaadjes, en alles trilt.
func _knal(wie: String) -> void:
	r.hoor("dreun", 6.0)
	r.hoor("plof", 4.0)
	if not r.op_plek(): return
	r.wereld.beef(Vector2(2, 2), 0.6)
	r.wereld.toon_ding("knal", true)
	for i in 4:
		if not r.op_plek(): return
		r.wereld.zet_beeld("knal", "knal#%d" % i)
		if i == 1: _roet(wie)
		await r.pauze(0.13)
	if not r.op_plek(): return
	r.wereld.toon_ding("knal", false)
	r.wereld.deeltjes().strooi("blad", Vector2(195, 190), 18, 60.0)
	r.doe("maatje", "schrik", 900)
	r.doe("speler", "schrik", 900)

func _vos_ruikt() -> void:
	r.stap("ruik")
	r.doe("vos", "blij", 1200)
	await r.zeg("ik_ga_ruiken")
	await _ga("vos", _punt("ruik") + Vector2(6, -2), 0)
	r.doe("vos", "snuif", 700)
	await r.pauze(0.8)
	if not r.op_plek(): return
	var h := _spul("hoed#0", _dier("vos").voet() + Vector2(10, -34), 3150, "hoed")
	_knal("vos")
	r.hoor("zwiep", 2.0)
	_lus(h, "hoed", 4, 110.0)
	await _vlieg(h, _dier("maatje").voet() + Vector2(0, -24), 1.2, 120.0)      # zijn hoed vliegt de lucht in, en landt op Punt
	r.haal_weg("hoed")
	if not r.op_plek(): return
	_hoed_op_punt()
	r.hoor("plof")
	await r.zeg("dat_rook_niet_lekker")
	r.stap("boem")
	await r.zeg("tik_van_ver")
	await r.tik("boem", ["hint_bij_de_bloemen"], "tik_van_ver")
	await r.lees_bord("boem", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg("dus_doet_het_boem")

func _hoed_op_punt() -> void:
	if _dier("maatje") == null: return
	_dier("maatje").draai(0)
	Draagt.op(_dier("maatje"), "hoed_punt", "voet", Vector2.ZERO, 3, "los_spul3")

# ------------------------------------------------------------------ en Das wil ook even ruiken

func _das_ruikt() -> void:
	if not r.op_plek(): return
	r.stap("das")
	_ga("speler", _thuis("speler") - Vector2(16, 0), 0)
	_ga("maatje", _punt("punt"), 0)
	r.hoor("deur")
	r.wereld.zet_beeld("hek", "hek#open")
	_zet("das", "das@bril", _punt("das_hek") - Vector2(18, 40), 0)
	await _ga("vos", _punt("vos_opzij"), 0)
	await _ga("das", [_punt("das_hek"), Vector2(138, 262)], 0)
	await r.zeg("laat_mij_eens_ruiken")
	if not r.op_plek(): return
	_dier("vos").houding = "sip"
	r.doe("vos", "schrik", 1400)
	r.doe("maatje", "sip", 1400)
	await _ga("das", _punt("ruik") + Vector2(8, -2), 0)
	await r.pauze(0.7)
	await _knal("das")
	await r.pauze(0.9)
	await r.zeg("nu_weet_ik_het_ook")
	if _dier("vos") != null: _dier("vos").houding = ""
	await _ga("das", _punt("das"), 0)
	if r.op_plek(): r.wereld.zet_beeld("hek", "hek#dicht")

# ------------------------------------------------------------------ de letter die zich achter een ander verstopt

func _bloem() -> void:
	if not r.op_plek(): return
	r.stap("dik")
	await r.toon_bord("boem")
	await r.dikke_letter(0, "l", ["wat_is_die_letter_dik", "tik_er_eens_op"], ["hint_eerste_letter", "tik_er_eens_op"])
	await r.zeg("er_zat_er_een_achter")
	r.stap("zoek_l")
	await r.vul_letter(1, "l", ["k", "s", "n", "t"], {"open": [], "breek": false, "vang": "zie_je_hun_ogen", "schuil": _schuil(), "ander": "kiekeboe", "vast": ["gevangen"], "bordje": "boem", "moet": "bloem"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("bloem")
	r.borden["boem"].zet("bloem")
	r.hoor("tover")
	for i in 3:
		r.wereld.deeltjes().strooi("ster", _punt("bloemhart"), 10, 30.0 + i * 12.0)
		await r.pauze(0.2)
	_al_een_bloem()
	r.hoor("gelukt")
	await r.pauze(0.5)
	await _bij_naar(_punt("bloemhart") + Vector2(6, -6))
	await r.zeg("met_een_bij_erbij")

## De boem is een bloem, de hoed zit weer op Vos, en iedereen is weer schoon.
func _al_een_bloem() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("boem", false)
	r.wereld.toon_ding("bloem", true)
	r.borden["boem"].zet("bloem")
	Draagt.af(_dier("maatje"), "hoed_punt")
	PratendPortret.kleed("vos", "vos@hoed")
	PratendPortret.kleed("das", "das@bril")
	_zet("vos", "vos@hoed", _punt("vos_opzij"), 0)
	_zet("das", "das@bril", _punt("das"), 0)
	r.wereld.deeltjes().strooi("blad", Vector2(90, 250), 12, 50.0)

## De bij vliegt ergens heen, en blijft daar.
func _bij_naar(naar: Vector2) -> void:
	var b: Dictionary = r.wereld.ding("hommel")
	if b.is_empty(): return
	r.hoor("piep", -14.0)
	var af: Vector2 = naar - b["px"]
	if Hoofd.rust:
		r.wereld.schuif_op(b, af)
	else:
		var van: Vector2 = b["s"].position - b["px"]
		var t: Tween = b["s"].create_tween()
		t.tween_method(func(g: float) -> void: r.wereld.schuif_op(b, van.lerp(af, g) + Vector2(sin(g * 14.0) * 9.0 * (1.0 - g), -sin(g * PI) * 22.0)), 0.0, 1.0, 1.3)
		await t.finished
	b["s"].z_index = 3100
	r.aanwijs["bij"] = Rect2(naar - Vector2(10, 9), Vector2(20, 18))

# ------------------------------------------------------------------ wie durft?

func _wie_ruikt() -> void:
	if not r.op_plek(): return
	r.stap("wie_ruikt")
	_ga("das", Vector2(46, 268), 0)
	r.doe("vos", "sip", 900)
	await r.zeg("jij_eerst")
	r.doe("das", "wuif", 900)
	await r.zeg(["na_jou", "wie_ruikt_er"])
	var wie := await r.kies(["vos ruikt aan de bloem.", "das ruikt aan de bloem."])
	if not r.op_plek(): return
	var id := "vos" if wie == 0 else "das"
	await _ga(id, _punt("ruik") + Vector2(6, -2), 0)
	r.doe(id, "snuif" if wie == 0 else "knipper", 1200)
	await r.pauze(1.6)                                       # er gebeurt niets
	if not r.op_plek(): return
	if wie == 0:
		await _bij_naar(Draagt.waar(_dier("vos"), "bek") + Vector2(0, -6))
		_dier("vos").houding = "knipper"
		await r.zeg("ik_beweeg_niet")
		await _bij_naar(_punt("bloemhart") + Vector2(6, -6))
		if _dier("vos") != null: _dier("vos").houding = ""
	else:
		r.hoor("poef", -4.0)
		r.wereld.deeltjes().strooi("ster", _dier("das").voet() - Vector2(-6, 26), 10, 12.0)
		PratendPortret.kleed("das", "das@stof")
		_zet("das", "das@stof", _dier("das").voet(), 0)
		await r.zeg("alles_is_geel")
	await _ga(id, _punt("vos_opzij") if wie == 0 else Vector2(46, 268), 0)

# ------------------------------------------------------------------ een muts zo klein als een ei

func _muts() -> void:
	if not r.op_plek(): return
	r.stap("mutsje")
	r.wereld.toon_ding("mutsje", true)
	_ga("speler", _thuis("speler"), 0)
	await _ga("maatje", Vector2(196, 330), 0)
	r.hoor("plof", -6.0)
	r.doe("maatje", "schrik", 600)
	r.hang_bordje("mutsje", "muts", _punt("bord_muts"))
	r.aanwijs["muts"] = Rect2(r.wereld.ding_px("mutsje") - Vector2(12, 15), Vector2(24, 20))
	await r.zeg("wat_ligt_hier")
	await r.tik("mutsje", ["hint_in_het_gras"], "wat_ligt_hier")
	await r.lees_bord("muts", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg("van_wie_is_het")
	var wie := await r.kies(["de muts is van vos.", "de muts is van punt."])
	if not r.op_plek(): return
	r.borden["mutsje"].hide()
	r.wereld.toon_ding("mutsje", false)
	var q := Platen.ding("lentewei", "mutsje#0")
	var m := Sprite2D.new()
	m.centered = false
	m.texture = q.tex
	m.offset = q.schuif
	r.zet_erbij("mutsje", m, r.wereld.ding_px("mutsje"), Rect2(), 3150)
	var op := _dier("vos") if wie == 0 else _dier("maatje")
	var waar: Vector2 = op.voet() + (Vector2(20, -38) if op.kijkt in [0, 1] else Vector2(-20, -38)) if wie == 0 else Draagt.waar(op, "rug") + Vector2(0, 2)
	r.hoor("boing", -4.0)
	await _vlieg(m, waar, 0.7, 50.0, 1.0)
	r.hoor("plop")
	r.aanwijs["muts"] = Rect2(waar - Vector2(12, 15), Vector2(24, 20))
	r.doe("vos" if wie == 0 else "maatje", "blij", 700)
	await r.zeg(["past_op_een_oor" if wie == 0 else "ik_voel_niks", "iemand_die_heel_klein_is"])

# ------------------------------------------------------------------ de muts waait weg, en in de verte draait de molen

func _molen() -> void:
	if not r.op_plek(): return
	r.stap("molen")
	await _vlaag(1.0)
	var m: Node2D = r.eigen.get("mutsje")
	r.hoor("plop_los")
	if m != null: _vlieg(m, Vector2(100, 70), 1.5, 60.0, 2.0)
	await r.pauze(1.6)
	r.haal_weg("mutsje")
	if not r.op_plek(): return
	for id: String in ["speler", "maatje", "das", "vos"]: if _dier(id) != null: _dier(id).kijk_naar(Vector2(95, 60), true)
	KijkRing.op(r.wereld, Vector2(95, 62), 34.0)
	await r.pauze(0.6)
	r.doe("das", "schrik", 900)
	await r.zeg("ik_was_aan_het_verven")
	await _ga("das", [Vector2(118, 240), _punt("das_hek")], 1)
	await r.pauze(0.3)
