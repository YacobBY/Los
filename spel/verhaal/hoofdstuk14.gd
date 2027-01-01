# SPDX-License-Identifier: GPL-3.0-or-later
extends Lente
## Hoofdstukje 14. Waar de rails horen ligt een spook, en bij elk wiel zegt het au. Een letter anders, en het is weer een spoor. En op de laatste wagon giechelt iemand.
## Wat het kind leest: spook · het spook zegt au. · spoor · de trein stopt. · ik kijk in de kist. / ik kijk in de zak. · ik hoor je wel.
## In spoor klinkt de oo anders dan in spook: het bord zegt dat woord heel (Klanken.heel), en dan alleen het eind. De punten van de plek staan in plekken/spoorlijn/spoorlijn.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("spoorlijn")
	var delen: Array[Callable] = [_au, _spook, _spoor, _stop, _kist_of_zak, _ik_hoor_je, _op_het_spoor]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=3 begint bij "de trein stopt."
	await r.begin("spoorlijn", {"staplek": "speler"}, _zet_klaar)
	if van > 2 and r.op_plek(): _al_een_spoor()
	await r.speel_delen(delen, van)
	await r.klaar()

func _zet_klaar() -> void:
	_lente(p["weg"])
	for q: String in ["speler", "maatje"]: if _dier(q) != null: _dier(q).zet_neer(_voxel(_punt(q)))
	r.aanwijs["spook"] = _vak("spook")
	r.hang_bordje("spook", "spook", _punt("bord_spook"))
	_spul("vos_loco#0", r.wereld.ding_px("trein"), maxi(r.wereld.ding("treinrijdt")["s"].z_index, r.wereld.ding("stoom")["s"].z_index) + 1, "vosloco")
	r.vondst("fluit", _vak("fluit"), _fluit)
	r.vondst("sein", "sein", func() -> void:                # de arm gaat omhoog en weer omlaag: Vos remt, rijdt, remt
		for i in 3:
			r.hoor("klik")
			if r.op_plek(): r.wereld.zet_beeld("sein", "sein#groen" if i % 2 == 0 else "sein#rood")
			r.hoor("piep", -6.0)
			await r.pauze(0.45)
		await _vos_zegt("kies_eens_wat"))
	r.vondst("wiel", _vak("wiel"), func() -> void: await _spook_zegt("ja_die_ook"))

# ------------------------------------------------------------------ wie hier praten zijn geen dieren op de plek

## Het spook praat: zijn gezicht beweegt mee.
func _spook_zegt(id: String) -> void:
	var af := [false]
	_gezicht(af)
	await r.zeg(id)
	af[0] = true
	if r.op_plek(): r.wereld.zet_beeld("spook", "spook#0")

func _gezicht(af: Array) -> void:
	var i := 0
	while r.op_plek() and not af[0] and not Hoofd.rust:
		i += 1
		r.wereld.zet_beeld("spook", "spook#1" if i % 3 == 0 else "spook#2" if i % 2 == 0 else "spook#0")
		await r.pauze(0.28)

## Vos zit in zijn locomotief, met zijn kop door het dak.
func _vos_zegt(ids: Variant) -> void:
	var af := [false]
	_kop(af)
	await r.zeg(ids)
	af[0] = true
	if r.op_plek(): _beeld(r.eigen.get("vosloco"), "vos_loco#0")      # ging het kind intussen terug, dan is hij er niet meer

func _kop(af: Array) -> void:
	var i := 0
	while r.op_plek() and not af[0] and not Hoofd.rust:
		i += 1
		_beeld(r.eigen.get("vosloco"), "vos_loco#%d" % (i % 2))
		await r.pauze(0.18)

## De fluit: toet, en er komt een rookwolk uit, rond als een o. Hij drijft naar Punt, en blijft om zijn neus hangen.
func _fluit() -> void:
	r.hoor("toeter")
	var s := _spul("rookring#0", Vector2(84, 150), 3150, "ring")
	var naar: Vector2 = _dier("maatje").voet() + Vector2(-10 if _dier("maatje").kijkt in [2, 3] else 10, -10)
	_lus(s, "rookring", 3, 420.0, 1)
	await _vlieg(s, naar, 1.6, 30.0)
	_beeld(s, "rookring#1")
	r.doe("maatje", "schrik", 500)
	await r.pauze(0.9)
	r.haal_weg("ring")

# ------------------------------------------------------------------ bij elk wiel: au

## De trein rijdt: zijn wielen draaien, en hij schuift over de rails van `van` naar `tot` (kunstpixels opzij; de rails lopen schuin omhoog). `hobbelt` = hij rijdt over het spook.
func _rijd(van: float, tot: float, s: float, hobbelt := false) -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("trein", false)
	r.wereld.toon_ding("treinrijdt", true)
	var wat: Array = ["treinrijdt", "stoom", "wagon", "kist", "zak"].filter(func(n: String) -> bool: return not r.wereld.ding(n).is_empty())
	var v: Node2D = r.eigen.get("vosloco")
	var thuis: Vector2 = r.wereld.ding_px("trein")
	var stel := func(x: float) -> void:
		var af := Vector2(x, -x * 0.5)
		var hop := Vector2(0, -absf(sin(x * 0.9)) * 3.0) if hobbelt else Vector2.ZERO
		if not r.op_plek(): return
		for n: String in wat: r.wereld.schuif_op(r.wereld.ding(n), (af + hop * (1.0 if n == "treinrijdt" else 0.6)).round())
		if is_instance_valid(v): v.position = (thuis + af + hop * 1.4).round()
	if Hoofd.rust:
		stel.call(tot)
		return
	var t := r.create_tween()
	t.tween_method(stel, van, tot, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await t.finished

func _staat_stil() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("treinrijdt", false)
	r.wereld.toon_ding("trein", true)

func _au() -> void:
	r.stap("au")
	_rijd(70.0, 0.0, 5.2, true)
	for i in 4:
		await r.pauze(0.45)
		r.hoor("klok_tik", 2.0)
		if not r.op_plek(): return
		r.wereld.zet_beeld("spook", "spook#1")
		await _oe("au", Vector2(62, 226), "tik")
		if r.op_plek(): r.wereld.zet_beeld("spook", "spook#0")
	await r.pauze(0.4)
	_staat_stil()
	await _spook_zegt("let_maar_niet_op_mij")
	await _vos_zegt("mijn_trein_hobbelt")

func _spook() -> void:
	if not r.op_plek(): return
	r.stap("spook")
	await r.zeg("tik_op_dat_witte")
	await r.tik("spook", ["hint_onder_de_trein", "tik_op_dat_witte"], "tik_op_dat_witte")
	await r.lees_bord("spook", "wat_staat_er")
	await r.sluit_bord()
	await _spook_zegt("ik_lig_hier_maar")
	await r.zeg("nu_een_zin")
	await r.lees("het spook zegt au.")
	if r.op_plek(): r.wereld.zet_beeld("spook", "spook#1")
	await r.zeg("au")
	await _spook_zegt("dat_klopt")
	r.hoor("zucht")
	await _spook_zegt("ik_was_een_spoor")
	await _vos_zegt("dat_zoek_ik")

# ------------------------------------------------------------------ spook -> spoor

func _spoor() -> void:
	if not r.op_plek(): return
	r.stap("ruil_r")
	for q: String in ["speler", "maatje"]: _ga(q, _punt(q), 0 if q == "speler" else 3)
	await r.toon_bord("spook")
	await r.wissel_letter(3, "r", ["m", "n", "s", "p"], {"los": ["letter_hoort_niet", "eind_is_anders"], "vraag": "welke_eind", "vang": ["letters_verstopt", "zie_je_hun_ogen"],
		"schuil": _schuil(), "ander": "kiekeboe", "vast": ["gevangen"], "bordje": "spook", "moet": "spoor"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("spoor")
	r.borden["spook"].zet("spoor")
	r.wereld.toon_ding("spoor", true)
	var s: Dictionary = r.wereld.ding("spook")
	if not Hoofd.rust: s["s"].create_tween().tween_property(s["s"], "modulate:a", 0.0, 2.2)      # het wordt dun en glad: twee blinkende rails
	r.hoor("zucht", 2.0)
	r.wereld.deeltjes().strooi("ster", Vector2(60, 250), 12, 40.0)
	await r.zeg("aaah_dag")
	_al_een_spoor()
	r.hoor("glinster")
	_tikken()
	await _rijd(0.0, -14.0, 1.2)
	await _rijd(-14.0, 0.0, 1.6)
	await _vos_zegt("hoor_je_dat_niks")

func _al_een_spoor() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("spook", false)
	r.wereld.ding("spook")["s"].modulate.a = 1.0
	r.wereld.toon_ding("spoor", true)
	r.borden["spook"].zet("spoor")
	r.aanwijs.erase("spook")
	r.vondst("wiel")

## De wielen over de rails: tik, tik, tik.
func _tikken() -> void:
	for i in 7:
		if not r.op_plek(): return
		r.hoor("klok_tik", -3.0)
		await r.pauze(0.4)

# ------------------------------------------------------------------ tik, tik, hihi, tik

func _stop() -> void:
	if not r.op_plek(): return
	r.stap("hihi")
	_rijd(0.0, -10.0, 1.6)
	r.hoor("klok_tik")
	await r.pauze(0.4)
	r.hoor("klok_tik")
	await r.pauze(0.4)
	r.hoor("giechel", 3.0)
	r.wereld._schok(r.wereld.ding("wagon"))
	await r.pauze(0.8)
	r.hoor("klok_tik")
	await r.zeg("wie_lacht_daar")
	await _vos_zegt("doet_mijn_trein_nooit")
	await r.zeg("wat_je_leest_gebeurt")
	await r.lees("de trein stopt.")
	if not r.op_plek(): return
	r.hoor("piep", 4.0)
	r.hoor("knars")
	await _rijd(-10.0, 0.0, 0.7)
	_staat_stil()
	r.wereld.beef(Vector2(1, 0), 0.3)
	r.borden["spook"].hide()
	for i in 3:                                              # de wagon schudt van het giechelen
		await r.pauze(0.35)
		if r.op_plek(): r.wereld._schok(r.wereld.ding("wagon"))
		if i == 0: r.hoor("giechel", 2.0)

# ------------------------------------------------------------------ hij zit altijd in de andere

func _kist_of_zak() -> void:
	if not r.op_plek(): return
	r.stap("kijken")
	r.aanwijs["wagon"] = Rect2(190, 134, 62, 50)
	await _ga("speler", _punt("bij_wagon"), 1)
	await r.zeg("waar_kijkt_kat")
	var waar := await r.kies(["ik kijk in de kist.", "ik kijk in de zak."])
	if not r.op_plek(): return
	r.doe("speler", "juich", 700)
	r.hoor("knars" if waar == 0 else "ritsel")
	if waar == 0:
		r.wereld.zet_beeld("kist", "kist#1")                 # er ligt alleen een heel kleine muts in
		var q := Platen.ding("lentewei", "mutsje#0")
		if q != null:
			var m := Sprite2D.new()
			m.centered = false
			m.texture = q.tex
			m.offset = q.schuif
			m.scale = Vector2(0.75, 0.75)
			r.zet_erbij("mutsje", m, _punt("mutsje"), Rect2(-8, -11, 16, 12), r.wereld.ding("kist")["s"].z_index + 1)
			_vlieg(m, _punt("mutsje") - Vector2(0, 12), 0.4, 4.0)
	else:
		r.wereld.zet_beeld("zak", "zak#1")
		var h := Plukje.new()                                # een warm kuiltje, en een pluisje oranje haar
		r.zet_erbij("plukje", h, _punt("haar"), Rect2(-6, -6, 12, 12), r.wereld.ding("zak")["s"].z_index + 1)
		_vlieg(h, _punt("haar") - Vector2(0, 14), 0.9, 6.0, 0.5)
	await r.pauze(1.1)
	var ander := "zak" if waar == 0 else "kist"
	for i in 5:
		if not r.op_plek(): return
		if i % 2 == 0: r.hoor("giechel" if i == 0 else "klop", 2.0 if i == 0 else -6.0)
		if ander == "kist": r.wereld.zet_beeld("kist", "kist#%d" % [2, 0, 2, 0, 2][i])      # de deksel klappert
		else: r.wereld.zet_beeld("zak", "zak#%d" % [1, 2, 1, 2, 0][i])
		r.wereld._schok(r.wereld.ding(ander))
		await r.pauze(0.3)
	if not r.op_plek(): return
	r.wereld.zet_beeld(ander, ander + "#0")
	await r.zeg("hij_zit_in_de_andere")

## Een pluisje oranje haar.
class Plukje extends Node2D:
	func _draw() -> void:
		for q: Array in [[Vector2(-4, 2), Vector2(-1, -4)], [Vector2(-1, 3), Vector2(1, -5)], [Vector2(2, 2), Vector2(4, -3)]]:
			draw_line(q[0], q[1], Color("b9562a"), 3.0)
			draw_line(q[0], q[1], Color("ef9055"), 1.6)

# ------------------------------------------------------------------ de wagon schiet los

func _ik_hoor_je() -> void:
	if not r.op_plek(): return
	r.stap("hoor")
	await r.zeg("zeg_het_maar_hard")
	await r.lees("ik hoor je wel.")
	if not r.op_plek(): return
	Geluid.sfeer("")
	await r.pauze(2.4)                                       # het is stil. heel lang
	r.hoor("giechel", -7.0)
	await r.pauze(1.2)
	if not r.op_plek(): return
	Geluid.sfeer("wind")
	for n: String in ["mutsje", "plukje"]: r.haal_weg(n)
	r.hoor("windvlaag", 4.0)
	r.hoor("plop_los", 3.0)
	r.wereld.waai(1.0)
	r.wereld.toon_ding("sjaaltje", true)
	_ga("speler", _punt("speler"), 1)
	_rolt_weg()
	await r.pauze(0.9)
	await _vos_zegt("mijn_wagon")
	await r.pauze(0.5)

## De wagon rolt weg over het spoor, met de kist en de zak, en een lange sjaal erachteraan.
func _rolt_weg() -> void:
	var w: Dictionary = r.wereld.ding("wagon")
	r.hoor("kar_kraakt")
	r.wereld.zet_beeld("wagon", "wagonrijdt", true)
	var wat: Array = ["wagon", "kist", "zak", "sjaaltje"].filter(func(n: String) -> bool: return not r.wereld.ding(n).is_empty())
	if not Hoofd.rust:
		var t := r.create_tween()
		t.tween_method(func(x: float) -> void: if r.op_plek(): for n: String in wat: r.wereld.schuif_op(r.wereld.ding(n), Vector2(x, -x * 0.5).round()), 0.0, 210.0, 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	if r.op_plek(): for n: String in wat: r.wereld.toon_ding(n, false)
	if not w.is_empty(): w["bezig"] = false

# ------------------------------------------------------------------ we zijn hem op het spoor

func _op_het_spoor() -> void:
	if not r.op_plek(): return
	r.stap("op_het_spoor")
	if not r.wereld.ding("wagon").get("weg", false) and Hoofd.rust: for n: String in ["wagon", "kist", "zak", "sjaaltje"]: r.wereld.toon_ding(n, false)
	r.aanwijs["wagon"] = Rect2(214, 96, 50, 40)
	r.doe("maatje", "blij", 900)
	await r.zeg("op_het_spoor")
	r.aanwijs["spoor"] = Rect2(4, 236, 80, 50)
	await _vos_zegt("wij_staan_ernaast")
	if not r.op_plek(): return
	r.aanwijs["molen"] = _vak("molen")
	r.dichtbij(_vak("molen").get_center() + Vector2(0, 20))
	var b := r.hang_bordje("molen", "wind", Vector2(167, 100))      # het bordje bij de molen wappert, heel ver weg
	b.scale = Vector2(0.5, 0.5)
	for i in 4:
		b.schud()
		if i % 2 == 0: r.hoor("wapper", -6.0)
		await r.pauze(0.5)
	await r.zeg("hij_rijdt_naar_de_molen")
	await r.pauze(0.7)
