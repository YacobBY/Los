# SPDX-License-Identifier: GPL-3.0-or-later
extends Lente
## Hoofdstukje 11, het begin van verhaal 3 (lente). Het nest van Kip wordt een hoop mest, want een vlaag met een giechel erin blies er een letter vanaf. En wie heeft er zulke kleine pootjes?
## Wat het kind leest: nest · mest · kip zit op de mest. · nest · ei · kip zit op het ei. / kip zit op de bak. · poot · de poot is klein.
## Het schrijft de N, en zelf een heel woord: EI. De punten van de plek staan in plekken/erf/erf.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("erf")
	var delen: Array[Callable] = [_haan, _mest, _nest, _ei, _zitten, _pootjes, _boem]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=3 begint bij het ei
	await r.begin("erf", {"staplek": "speler"}, _zet_klaar)
	if van == 2 and r.op_plek(): _het_is_mest()
	if van > 4 and r.op_plek(): _er_ligt_een_ei()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _z() -> int: return r.wereld.ding("mest")["s"].z_index

func _zet_klaar() -> void:
	_lente(p["weg"])
	r.wereld.zet_dier({"id": "haan", "plaat": "haan", "staplek": "haan"})
	_spul("nest_leeg", _punt("nest"), _z(), "nest")
	_zet_op("kip", "kip", _punt("kip_nest"), 3, _z() + 1, "zit")
	_spul("mesthoopje_spoor", _punt("hoop"), 0, "mesthoop")
	r.hang_bordje("nest", "nest", _punt("bord_nest"))
	r.hang_bordje("poot", "poot", _punt("bord_poot"))
	r.vondst("zon", "zon", _zon_scheef)
	r.vondst("staldeur", "staldeur", func() -> void:        # de bovenste helft gaat open, er komt een grote natte neus uit, die snuift, en de deur gaat weer dicht
		r.hoor("deur")
		if r.op_plek(): r.wereld.zet_beeld("staldeur", "staldeur#open")
		await r.pauze(0.8)
		r.hoor("snuif", 3.0)
		for i in 2:
			if r.op_plek(): r.wereld._schok(r.wereld.ding("staldeur"))
			await r.pauze(0.55)
		await r.pauze(0.3)
		if r.op_plek(): r.wereld.zet_beeld("staldeur", "staldeur#dicht")
		r.hoor("deur", -5.0))
	r.vondst("haan", "haan", func() -> void:                # hij kraait, en kijkt dan of er iemand boos wordt
		r.doe("haan", "kraait", 1600)
		r.hoor("haan_kraait")
		await r.pauze(2.0)
		for k: int in [3, 0]:
			if _dier("haan") != null: _dier("haan").draai(k)
			await r.pauze(0.6))

var _scheef := false
func _zon_scheef() -> void:
	_scheef = not _scheef
	var s: Sprite2D = r.wereld.ding("zon")["s"]
	r.hoor("boing", -4.0)
	if not Hoofd.rust:
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "rotation", 0.5 if _scheef else 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "position", r.wereld.ding_px("zon") + (Vector2(6, 10) if _scheef else Vector2.ZERO), 0.5)
		await t.finished
	var h := _dier("haan")
	if _scheef and h != null:
		h.rotation = 0.35 if not Hoofd.rust else 0.0
		r.doe("haan", "kraait", 1500)
		r.hoor("haan_kraait", -2.0)
		await r.pauze(1.7)
		if is_instance_valid(h): h.rotation = 0.0

# ------------------------------------------------------------------ Haan kraait, en nu mag het

func _haan() -> void:
	r.stap("haan")
	var z: Dictionary = r.wereld.ding("zon")                 # de zon komt op
	if not Hoofd.rust:
		z["bezig"] = true
		z["s"].position = r.wereld.ding_px("zon") + Vector2(0, 96)
		z["s"].create_tween().tween_property(z["s"], "position", r.wereld.ding_px("zon"), 2.6).set_trans(Tween.TRANS_SINE)
	await r.pauze(0.5)
	r.doe("haan", "kraait", 1900)
	r.hoor("haan_kraait", 2.0)
	await r.pauze(2.1)
	z["bezig"] = false
	await r.zeg(["nu_mag_het_haan", "waar_zit_kip_op"])
	await r.tik("nest", ["hint_onder_kip"], "waar_zit_kip_op")
	await r.lees_bord("nest")
	await r.sluit_bord()

# ------------------------------------------------------------------ een vlaag, en er staat iets anders

func _mest() -> void:
	if not r.op_plek(): return
	r.stap("vlaag")
	_naar_huis()
	await _vlaag(1.0)
	if not r.op_plek(): return
	var b: NaamBord = r.borden["nest"]
	b.schud()
	r.hoor("plop_los")
	b.zet("est")
	_letter("n", b.position - Vector2(14, 0), b.position + Vector2(120, -170))
	await r.pauze(0.7)
	await _letter("m", Vector2(-10, 120), b.position - Vector2(16, 0), 0.8)
	if not r.op_plek(): return
	b.zet("mest")
	r.hoor("plof")
	_het_is_mest()
	r.doe("maatje", "schrik", 900)
	await r.zeg(["zag_je_dat", "niks_aan_de_hand"])
	await r.lees_bord("mest", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg("nu_een_zin")
	await r.lees("kip zit op de mest.")
	await r.zeg("het_is_lekker_warm")
	r.doe("maatje", "sip", 1200)
	await r.zeg(["en_het_ruikt", "een_beetje"])

func _het_is_mest() -> void:
	if not r.op_plek(): return
	r.hoor("poef")
	r.wereld.deeltjes().strooi("stof", _punt("nest") - Vector2(0, 20), 14, 36.0)
	r.eigen["nest"].self_modulate.a = 0.0                    # het nest is er niet, maar wie ernaar wijst wijst er nog naar
	r.wereld.toon_ding("mest", true)
	r.borden["nest"].zet("mest")
	_hop("kip", _punt("kip_mest"), _z() + 1, 6.0, 0.25)
	var v := _spul("vlieg#0", _punt("vlieg"), 3100)
	_lus(v, "vlieg", 2, 70.0)
	_zoem(v)

func _zoem(v: Sprite2D) -> void:
	while is_instance_valid(v) and r.op_plek() and not Hoofd.rust:
		var t := Time.get_ticks_msec() * 0.0026
		v.position = _punt("vlieg") + Vector2(sin(t * 1.3) * 22.0, sin(t * 2.1) * 9.0)
		await r.get_tree().process_frame

# ------------------------------------------------------------------ mest -> nest: de letters hebben zich verstopt

func _nest() -> void:
	if not r.op_plek(): return
	r.stap("ruil_n")
	await r.toon_bord("mest")
	await r.wissel_letter(0, "n", ["k", "z", "h", "j"], {"los": ["letter_hoort_niet", "begin_is_anders"], "vraag": "welke_begin", "vang": ["letters_verstopt", "zie_je_hun_ogen"],
		"schuil": _schuil(), "ander": "kiekeboe", "vast": ["gevangen"], "bordje": "nest", "moet": "nest"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("nest")
	r.hoor("poef")
	r.wereld.deeltjes().strooi("ster", _punt("nest") - Vector2(0, 26), 16, 40.0)
	r.haal_weg("vlieg")
	r.wereld.toon_ding("mest", false)
	r.eigen["nest"].self_modulate.a = 1.0
	r.borden["nest"].zet("nest")
	await _hop("kip", _punt("kip_nest"), _z() + 1, 10.0, 0.3)
	await r.zeg(["zie_je_wel", "je_hebt_geen_hand", "daarom"])

# ------------------------------------------------------------------ een leeg bordje: het eerste woord dat het kind helemaal zelf schrijft

func _ei() -> void:
	if not r.op_plek(): return
	r.stap("leeg")
	if _dier("kip") != null: _dier("kip").houding = ""
	r.doe("kip", "hap", 1400)                                # ze kijkt onder zich, en nog eens
	await r.pauze(1.4)
	await r.zeg("er_ligt_niks_in")
	if not r.op_plek(): return
	r.hang_bordje("bordje_ei", "     ", _punt("bord_ei")).schud()
	r.hoor("bord_neer")
	await r.zeg("schrijf_jij_het")
	r.stap("schrijf_ei")
	await r.schrijf_woord("ei")
	r.sluit_bord()
	if r.gestopt: return
	r.stap("ei")
	await _hop("kip", _punt("kip_rand"), _z() + 1, 12.0, 0.3)
	_er_ligt_een_ei()
	r.hoor("plop", 3.0)
	r.wereld.deeltjes().strooi("ster", _punt("kip_nest") - Vector2(0, 12), 12, 20.0)
	r.doe("kip", "blij", 1000)
	await r.pauze(0.5)
	await r.zeg("kijk_van_mij")

func _er_ligt_een_ei() -> void:
	if not r.op_plek(): return
	_beeld(r.eigen["nest"], "nest_ei")
	r.aanwijs["ei"] = Rect2(_punt("kip_nest") - Vector2(12, 24), Vector2(24, 26))
	r.hang_bordje("bordje_ei", "ei", _punt("bord_ei"))
	if _dier("kip") != null and _dier("kip").position.distance_to(_punt("kip_rand")) > 3.0: _zet_op("kip", "kip", _punt("kip_rand"), 3, _z() + 1)

# ------------------------------------------------------------------ waar gaat Kip zitten?

func _zitten() -> void:
	if not r.op_plek(): return
	r.stap("zitten")
	var waar := 0
	await r.zeg("waar_gaat_kip_zitten")
	waar = await r.kies(["kip zit op het ei.", "kip zit op de bak."])
	if not r.op_plek(): return
	if waar == 0:
		await _hop("kip", _punt("kip_nest"), _z() + 1, 14.0, 0.35)
		r.doe("kip", "broed", 1500)                          # ze zakt, en wordt twee keer zo breed
		r.hoor("zucht", -4.0)
		if _dier("kip") != null: _dier("kip").houding = "broedB"
		await r.pauze(1.5)
		await r.zeg("nu_niet_storen")
		return
	r.hoor("vleugels")
	await _hop("kip", _punt("kip_bak") - Vector2(-20, 16), 3000, 60.0, 0.9)
	await r.pauze(0.35)
	if not r.op_plek(): return
	r.hoor("schuif")
	await _hop("kip", _punt("kip_bak"), r.wereld.ding("drinkbak")["s"].z_index + 1, 2.0, 0.3)      # en ze glijdt erin
	if not r.op_plek(): return
	r.hoor("plons", 4.0)
	var z: int = r.wereld.ding("drinkbak")["s"].z_index
	var bak := _spul("bak_voor#0", r.wereld.ding_px("drinkbak"), z + 2, "bak_voor")
	_lus(bak, "bak_voor", 2, 340.0)
	var s := _spul("spetters#0", Vector2(43, 308), z + 3)
	_lus(s, "spetters", 2, 130.0, 3)
	await r.pauze(0.8)
	r.haal_weg("spetters")
	await r.zeg("niks_aan_de_hand")

# ------------------------------------------------------------------ kleine pootjes, die zomaar ophouden

func _pootjes() -> void:
	if not r.op_plek(): return
	r.stap("pootjes")
	_ga("speler", Vector2(126, 338), 0)                      # Kat maakt plaats: zo zie je Punt snuffelen
	await _ga("maatje", Vector2(162, 330), 0)
	r.doe("maatje", "wijs", 900)
	await r.zeg("hier_loopt_iets")
	await r.tik("mesthoop", ["hint_naast_het_nest", "tik_op_de_hoop"], "tik_op_de_hoop")
	_ga("speler", Vector2(126, 338), 0)
	await r.lees_bord("poot", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg("nu_een_zin")
	await r.lees("de poot is klein.")
	if not r.op_plek(): return
	r.borden["poot"].hide()
	r.dichtbij(_punt("pootjes"))
	await r.pauze(0.9)
	for i in 4:                                              # pootje voor pootje, omhoog; en dan niets meer
		r.hoor("tik", -4.0)
		if r.op_plek(): r.wereld.deeltjes().glans(_punt("pootjes") + Vector2(-8 + i * 5, 10 - i * 6), 0.0)
		await r.pauze(0.3)
	await r.zeg("hier_is_het_op")
	r.dichtbij()
	await r.pauze(0.5)

# ------------------------------------------------------------------ van ver: boem

func _boem() -> void:
	if not r.op_plek(): return
	r.stap("boem")
	r.hoor("giechel", 2.0)
	await r.pauze(1.0)
	r.hoor("dreun", 5.0)
	if not r.op_plek(): return
	r.wereld.beef(Vector2(0, 2), 0.6)
	r.wereld.deeltjes().strooi("blad", r.wereld.ding_px("strooi"), 16, 50.0)
	r.wereld._schok(r.wereld.ding("strooi"))
	for id: String in ["maatje", "speler", "haan"]: r.doe(id, "schrik", 800)
	await r.pauze(0.9)
	await r.zeg(["niks_aan_de_hand", "dat_kwam_uit_de_tuin"])
	await r.pauze(0.4)
