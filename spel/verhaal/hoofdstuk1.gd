# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 1. De plas: een boom waar een boot hoort. Wat er gebeurt en waarom staat in docs/VERHAAL-1.md.
## Wat het kind leest: kat · ik ben kat. · boom · boot · tak · zak · vos eet kaas. / kat eet kaas. · ik zit in de boot. · haan
const BORD := {"boot": Vector2(82, 146), "boom": Vector2(82, 112), "tak": Vector2(126, 234), "zak": Vector2(126, 214), "haan": Vector2(196, 84)}
const HEMEL := Vector2(196, 46)         ## hier hoort de maan
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_wie_ben_jij, _boom_en_boot, _tak_en_zak, _kaas, _varen, _haan]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij de tak
	if van == 0: await _film()
	await r.begin("plas", {"staplek": "speler"}, _zet_klaar)
	if van > 1: _al_gedaan("boom", "boot")
	if van > 2: _al_gedaan("tak", "zak")
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _al_gedaan(oud: String, nieuw: String) -> void:
	r.wereld.toon_ding(oud, false)
	r.wereld.toon_ding(nieuw, true)
	r.borden[oud].zet(nieuw)
	r.borden[oud].position = BORD[nieuw]
	r.wereld.dier("vos").houding = ""

## Overdag, na de storm: waar de boot en de zak hoorden staan nu een boom en een tak.
func _zet_klaar() -> void:
	for d: String in ["boot", "zak", "kaas"]: r.wereld.toon_ding(d, false)
	r.wereld.zet_dier({"id": "vos", "plaat": "vos", "staplek": "vos", "houding": "sip"})
	r.hang_bordje("boom", "boom", BORD["boom"])
	r.hang_bordje("tak", "tak", BORD["tak"])

# ------------------------------------------------------------------ de film: het waait, en de letters gaan los

func _film() -> void:
	r.stap("film")
	await r.begin("plas", {"avond": true, "speler": "", "maatje": ""}, func() -> void:
		for d: String in ["boom", "tak", "kaas"]: r.wereld.toon_ding(d, false)
		r.paneel.nacht = true
		r.hang_bordje("boot", "boot", BORD["boot"])
		r.hang_bordje("zak", "zak", BORD["zak"]))
	if r.gestopt: return
	await r.pauze(1.3)
	for i in 3:
		r.hoor("windvlaag", -2.0 * (2 - i))
		if r.op_plek(): r.wereld.waai(0.5 + 0.25 * i)
		for b: NaamBord in r.borden.values(): b.schud()
		_letters_langs(3 + i * 3)
		await r.pauze(0.9)
	if not r.op_plek(): return
	r.hoor("plop_los")
	r.borden["boot"].zet("boo")
	r.borden["zak"].zet("ak")
	_letter_weg("t", BORD["boot"])
	_letter_weg("z", BORD["zak"])
	await r.pauze(1.0)
	_letter_komt("m", BORD["boot"] + Vector2(16, 0))
	await _letter_komt("t", BORD["zak"] - Vector2(14, 0))
	if not r.op_plek(): return
	r.borden["boot"].zet("boom")
	r.borden["zak"].zet("tak")
	r.hoor("bord_neer")
	await r.pauze(0.5)
	await r.wordt("boot", "boom")
	if not r.op_plek(): return
	r.borden["boot"].position = BORD["boom"]
	await r.wordt("zak", "tak")
	await r.pauze(1.2)

func _los(k: String, waar: Vector2) -> Label:
	var l := Label.new()
	l.text = k
	l.add_theme_font_override("font", Stijl.LEES_VET)
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color("fff3c4"))
	l.z_index = 950
	l.position = waar - Vector2(6, 12)
	l.pivot_offset = Vector2(6, 12)
	r.wereld.toneel().add_child(l)
	return l

func _letters_langs(n: int) -> void:
	if Hoofd.rust or not r.op_plek(): return
	for i in n:
		var l := _los(["a", "m", "s", "oo", "k", "i", "p", "e", "r", "v", "n", "b"][randi() % 12], Vector2(-20 - randf() * 60, 40 + randf() * 190))
		var t := l.create_tween().set_parallel()
		t.tween_property(l, "position", l.position + Vector2(360, -30 + randf() * 60), 1.3 + randf() * 0.8)
		t.tween_property(l, "rotation", randf_range(-5, 7), 1.8)
		t.chain().tween_callback(l.queue_free)

func _letter_weg(k: String, van: Vector2) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var l := _los(k, van)
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position", van + Vector2(190, -120), 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(l, "rotation", 6.0, 1.0)
	t.chain().tween_callback(l.queue_free)

func _letter_komt(k: String, naar: Vector2) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var l := _los(k, Vector2(-20, naar.y - 90))
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position", naar - Vector2(6, 12), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "rotation", TAU, 0.9)
	await t.finished
	if is_instance_valid(l): l.queue_free()

# ------------------------------------------------------------------ wie ben jij?

func _wie_ben_jij() -> void:
	r.stap("punt")
	await r.zeg("hoi")
	r.doe("maatje", "schrik")
	await r.zeg(["wat_een_wind", "letters_los", "aan_alles_een_bordje", "wat_er_staat"])
	r.stap("kat")
	if r.op_plek(): r.hang_bordje("kat", "kat", Vector2(62, 250)).schud()
	await r.zeg("jij_ook")
	await r.lees_bord("kat", "wie_ben_jij")
	r.sluit_bord()
	await r.zeg("dag_kat")
	r.stap("zin")
	await r.zeg("nu_een_zin")
	await r.lees("ik ben kat.", "", true)
	await r.zeg(["mooi_gelezen", "ik_zit_op_de_punt"])      # het kaartje ligt er nog, en Punt zit op de punt
	if r.op_plek(): r.paneel.weg_met_kaarten()

# ------------------------------------------------------------------ boom -> boot

func _boom_en_boot() -> void:
	r.stap("vos")
	if r.borden.has("kat"): r.borden["kat"].hide()
	await r.zeg(["vos_roept", "wie_roept_daar"])            # hij roept zelf, en zwaait: dan pas heeft Punt het over hem
	await r.tik("vos", ["hint_steiger", "tik_op_vos"], "tik_op_vos")
	r.doe("vos", "schrik")
	await r.zeg(["boot_weg", "lag_hier_nog", "nu_een_boom", "boom_in_water"])
	r.stap("boom")
	await r.zeg("tik_op_de_boom")
	await r.tik("boom", ["hint_water", "tik_op_de_boom"], "tik_op_de_boom")
	await r.lees_bord("boom", "wat_staat_er")
	await r.zeg(["dus_een_boom", "moet_boot_zijn"])
	r.stap("ruil_t")
	await r.wissel_letter(2, "t", ["m", "s", "k"], {"bordje": "boom"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("boot")
	r.borden["boom"].zet("boot")
	await r.wordt("boom", "boot")
	if not r.op_plek(): return
	r.borden["boom"].position = BORD["boot"]
	r.wereld.dier("vos").houding = ""
	r.doe("vos", "juich", 1400)
	await r.zeg(["boom_wordt_boot", "mijn_boot", "letter_gaat_mee", "waar_hij_hoort"])

# ------------------------------------------------------------------ tak -> zak

func _tak_en_zak() -> void:
	r.stap("tak")
	await r.zeg(["waar_is_mijn_zak", "daar_zit_kaas_in", "alleen_een_tak", "tik_op_de_tak"])
	await r.tik("tak", ["hint_naast_vos", "tik_op_de_tak"], "tik_op_de_tak")
	await r.lees_bord("tak", "wat_staat_er")
	r.stap("ruil_z")
	await r.wissel_letter(0, "z", ["n", "k", "m", "h"], {"los": ["letter_hoort_niet", "begin_is_anders"], "vraag": "welke_begin", "vast": ["gevangen"], "bordje": "tak"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("zak")
	r.borden["tak"].zet("zak")
	await r.wordt("tak", "zak")
	if not r.op_plek(): return
	r.borden["tak"].position = BORD["zak"]
	await r.zeg("weer_een_zak")

# ------------------------------------------------------------------ wat je leest, dat gebeurt

func _kaas() -> void:
	r.stap("kaas")
	r.loop("vos", "steiger_punt")
	await r.pauze(0.9)
	if not r.op_plek(): return
	r.borden["tak"].hide()
	r.wereld.toon_ding("zak", false)
	r.wereld.toon_ding("kaas", true)
	r.hoor("plop")
	await r.pauze(0.5)
	await r.zeg(["een_stuk_kaas", "wie_eet_het_op", "wat_je_leest_gebeurt"])
	var wie := await r.kies(["vos eet kaas.", "kat eet kaas."])
	if not r.op_plek(): return
	if wie == 1: await r.loop("speler", "steiger_punt")
	r.hoor("hap")
	r.wereld.deeltjes().strooi("ster", r.wereld.ding_px("kaas") - Vector2(0, 8), 8, 14.0)
	r.wereld.toon_ding("kaas", false)
	r.doe("vos" if wie == 0 else "speler", "blij", 1200)
	await r.zeg("hap_lekker" if wie == 0 else "eet_smakelijk")

# ------------------------------------------------------------------ varen

func _varen() -> void:
	r.stap("varen")
	r.loop("vos", "vos")
	await r.zeg(["ga_je_mee", "lees_wat_je_doet"])
	await r.lees("ik zit in de boot.")
	if not r.op_plek(): return
	await _stap_in()
	r.zeg("daar_gaan_we")
	await _vaar()

## Kat en Vos springen in de boot. Ze zitten er dan echt in: hun plaatje hangt aan de boot, en vaart mee.
var _passagiers: Array[Node2D] = []
func _stap_in() -> void:
	var boot: Dictionary = r.wereld.ding("boot")
	for q: Array in [["speler", Vector2(-12, -14), 0], ["vos", Vector2(12, -8), 0]]:
		if not r.op_plek(): return
		var d: Node2D = r.wereld.dier(q[0])
		if d == null: continue
		var naar: Vector2 = r.wereld.ding_px("boot") + q[1]
		r.hoor("boing")
		if not Hoofd.rust:
			var van: Vector2 = d.position
			var t := d.create_tween()
			t.tween_method(func(g: float) -> void: d.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 34.0), 0.0, 1.0, 0.45)
			await t.finished
		if not r.op_plek(): return
		var s := Sprite2D.new()
		var p := Platen.dier(d.plaat, "zit", q[2])
		s.texture = p.tex
		s.centered = false
		s.offset = p.schuif
		s.position = naar
		s.z_index = boot["s"].z_index + (0 if q[0] == "speler" else 1)
		r.wereld.toneel().add_child(s)
		_passagiers.append(s)
		r.wereld.haal_weg(q[0])
		r.hoor("plonsje")

func _vaar() -> void:
	if not r.op_plek(): return
	r.borden["boom"].hide()
	var boot: Sprite2D = r.wereld.ding("boot")["s"]
	var alle: Array = [boot] + _passagiers
	var begin := alle.map(func(s: Node2D) -> Vector2: return s.position)
	if Hoofd.rust: return
	r.wereld.ding("boot")["bezig"] = true                    # anders zet de wereld hem elk beeld terug
	var t := boot.create_tween()
	t.tween_method(func(g: float) -> void:
		for i in alle.size(): if is_instance_valid(alle[i]): alle[i].position = begin[i] + Vector2(38.0 * sin(g * PI), -26.0 * g + sin(g * 30.0)), 0.0, 1.0, 4.5)
	for i in 4:
		r.hoor("plonsje")
		await r.pauze(1.0)

# ------------------------------------------------------------------ een haan in plaats van de maan

func _haan() -> void:
	if not r.op_plek(): return
	r.stap("avond")
	r.wereld.zet_avond(true)
	r.wereld.kijk_omhoog(true, true)                        # op een tablet staat de lucht anders buiten beeld
	Geluid.sfeer("nacht")
	await r.zeg("het_wordt_donker")
	if not r.op_plek(): return
	# eerst alleen een licht achter de wolken: daar wijst Punt naar. Dan pas zie en hoor je wat het is.
	var h := Node2D.new()
	h.position = HEMEL
	h.z_index = 5
	h.draw.connect(func() -> void:
		for q: Array in [[30.0, 0.16], [23.0, 0.22], [17.0, 0.3]]: h.draw_circle(Vector2(0, -2), q[0], Color(1.0, 0.92, 0.7, q[1])))
	r.wereld.toneel().add_child(h)
	var s := Sprite2D.new()
	s.texture = Platen.plaat("dieren", "haan/rust/0").tex
	s.scale = Vector2(0.8, 0.8)
	h.add_child(s)
	r.hang_bordje("haan", "haan", BORD["haan"]).hide()
	if not Hoofd.rust:
		s.modulate.a = 0.0
		h.modulate.a = 0.0
		h.create_tween().tween_property(h, "modulate:a", 1.0, 0.8)
		await r.pauze(0.6)
		KijkRing.op(r.wereld, HEMEL, 30.0)
	await r.zeg("kijk_de_maan")
	if not r.op_plek(): return
	r.borden["haan"].show()
	r.hoor("haan_kraait", 3.0)
	if not Hoofd.rust: s.create_tween().tween_property(s, "modulate:a", 1.0, 0.5)
	r.doe("maatje", "schrik")
	await r.pauze(1.8)                                       # laat hem uitkraaien
	r.stap("haan")
	await r.zeg(["geen_maan", "wat_hangt_daar"])
	await r.lees_bord("haan")
	r.sluit_bord()
	r.hoor("haan_kraait")
	await r.zeg(["een_haan", "morgen_verder", "welterusten"])
