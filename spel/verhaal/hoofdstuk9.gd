# SPDX-License-Identifier: GPL-3.0-or-later
extends Winter
## Hoofdstukje 9. Aan de waslijn hangt een vent, boos en bang tegelijk. Een letter anders, en hij is een vest: zo groot dat er drie dieren onder passen. Voor wie is dat?
## Wat het kind leest: vent · ik pak de vent. · vest · ik pak het vest. · het vest is van kat. / het vest is van das. (en om te vinden: sok · muts)
## De punten van de plek staan in plekken/waslijntuin/waslijntuin.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("waslijntuin")
	var delen: Array[Callable] = [_haal_mij_eraf, _vest, _eronder, _van_wie, _boem]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij "ik pak het vest."
	await r.begin("waslijntuin", {"staplek": "speler"}, _zet_klaar)
	if van > 1 and r.op_plek(): _al_een_vest()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _zet_klaar() -> void:
	Geluid.sfeer("wind")
	r.wereld.kijk_omhoog(true, true, 62.0)                   # op een liggend tablet valt het hoofd van de vent anders buiten beeld
	r.wereld.deeltjes().winter = true
	for d: String in p["weg"]: r.wereld.toon_ding(d, false)
	_zet("das", "das", _punt("das"), 3)
	Draagt.op(_dier("das"), "bril", "oog", Vector2(0, 1), 2)
	for n: String in ["rok", "muts"]:
		_plaat(n, _punt(n), r.wereld.ding("vent")["s"].z_index - 1)
		_wieg(r.eigen[n])
	r.hang_bordje("vent", "vent", _punt("bord_vent"))
	r.aanwijs["lijn"] = _vak("lijn")
	r.vondst("sok", "sok", func() -> void: await _lees_aan_de_lijn("sok"), true)
	r.vondst("muts", "muts", func() -> void: await _lees_aan_de_lijn("muts"), true)
	r.vondst("knijper", _vak("knijper"), func() -> void:
		r.hoor("knip")
		r.wereld._schok(r.wereld.ding("vent"))
		await r.pauze(0.25)
		await r.zeg("au_mijn_oor"))

## Het hangt aan de lijn en het waait: het zwaait heen en weer.
func _wieg(s: Node2D) -> void:
	var f := randf() * 5.0
	while is_instance_valid(s) and r.op_plek() and not Hoofd.rust:
		if s.get_meta("los", false): return
		s.rotation = sin(Time.get_ticks_msec() * 0.0022 + f) * 0.07
		await r.get_tree().process_frame

## Een sok of een muts van dichtbij: er staat op wat het is. Uit de sok komt een teen, en de muts valt over Punt heen.
func _lees_aan_de_lijn(wat: String) -> void:
	if wat == "sok": await r.lees_bord("sok")
	else: await r.lees_bord("muts")
	await r.sluit_bord()
	if not r.op_plek(): return
	if wat == "sok":
		var t := Teen.new()
		r.zet_erbij("teen", t, Vector2(46, 168), Rect2(-8, -8, 16, 16), r.wereld.ding("sok")["s"].z_index + 1)
		r.hoor("plop")
		await r.pauze(1.6)
		r.haal_weg("teen")
		r.hoor("zwiep", -6.0)
		return
	r.vondst("muts")
	var m: Node2D = r.eigen["muts"]
	m.set_meta("los", true)
	m.z_index = 3100
	r.hoor("knip")
	var naar := Draagt.waar(_dier("maatje"), "kop") + Vector2(-2, -12)
	await _vlieg(m, naar, 0.8, 20.0)
	r.hoor("plof", -4.0)
	await r.zeg("donker")
	await r.pauze(0.5)
	r.doe("maatje", "blij", 700)
	await _vlieg(m, naar + Vector2(40, 34), 0.5, 26.0, 0.5)

## Een blote teen die door het gat in de sok wiebelt.
class Teen extends Node2D:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var q := Vector2(sin(_t * 9.0) * 1.5, 0) if not Hoofd.rust else Vector2.ZERO
		draw_circle(q, 5.5, Color("8a5f58"))
		draw_circle(q, 4.6, Color("fbc8be"))
		draw_rect(Rect2(q + Vector2(-2, -4), Vector2(4, 2)), Color("fff0ea"))

# ------------------------------------------------------------------ de vent

## De vent praat: zijn mond gaat open en dicht zolang de zin klinkt, en bij grote woorden gaat er een arm omhoog.
func _vent_zegt(id: String, arm := false) -> void:
	var af := [false]
	_mond(af, arm)
	await r.zeg(id)
	af[0] = true
	if r.op_plek(): r.wereld.zet_beeld("vent", "vent#0")

func _mond(af: Array, arm: bool) -> void:
	var i := 0
	while r.op_plek() and not af[0] and not Hoofd.rust:
		i += 1
		r.wereld.zet_beeld("vent", "vent#%d" % ((3 if i % 2 else 2) if arm else i % 2))
		await r.pauze(0.16)

func _haal_mij_eraf() -> void:
	r.stap("vent")
	await r.pauze(0.5)
	r.doe("maatje", "schrik", 800)
	await _vent_zegt("haal_mij_eraf", true)
	r.stap("lijn")
	_langs_de_lijn()
	await r.zeg(["sok_rok_muts_vent", "iets_raars_bij"])
	await r.tik("vent", ["hint_aan_de_lijn"], "tik_eens_op_hem")
	await r.lees_bord("vent", "wat_staat_er")
	await r.sluit_bord()
	r.stap("sterk")
	await _vent_zegt("een_sterke_vent", true)
	r.hoor("piep", -6.0)
	await _vent_zegt("dan_vang_ik_het_beest", true)
	await r.zeg("lees_wat_je_doet")
	await r.lees("ik pak de vent.")
	if not r.op_plek(): return
	r.stap("zwaai")
	await _zwaai()
	await _vent_zegt("niet_zo_hard")

## Kat springt, en blijft aan een mouw hangen; en dan slaat de vent een keer helemaal over de lijn, met Kat eraan.
func _zwaai() -> void:
	var k := _dier("speler")
	var v: Sprite2D = r.wereld.ding("vent")["s"]
	if k == null or Hoofd.rust: return
	var hand := Vector2(48, 22)                              # zijn hand, vanaf de lijn
	r.borden["vent"].hide()
	var z := k.z_index
	var van := k.position
	r.hoor("boing")
	k.vast(true)
	k.toon("juichA")
	k.zet_schaduw(false)
	k.z_index = v.z_index + 2
	var af := Vector2(4, 44)                                 # zo hangt Kat: met zijn voorpoten aan de hand
	var t := k.create_tween()
	t.tween_method(func(g: float) -> void: k.position = van.lerp(v.position + hand + af, g) - Vector2(0, sin(g * PI) * 30.0), 0.0, 1.0, 0.5)
	await t.finished
	if not r.op_plek(): return
	r.hoor("piep")
	r.hoor("miauw", -4.0)
	await r.pauze(0.35)
	if not r.op_plek(): return
	var mee := func(h: float) -> void:
		v.rotation = h
		if is_instance_valid(k):
			k.position = v.position + (hand + af).rotated(h)
			k.rotation = h
	var s := v.create_tween()
	s.tween_method(mee, 0.0, 0.45, 0.4).set_trans(Tween.TRANS_SINE)
	s.tween_method(mee, 0.45, -TAU, 1.15).set_trans(Tween.TRANS_QUAD)
	s.tween_method(mee, -TAU, -TAU + 0.25, 0.3).set_trans(Tween.TRANS_SINE)
	s.tween_method(mee, -TAU + 0.25, -TAU, 0.3).set_trans(Tween.TRANS_SINE)
	_later(0.5, func() -> void:
		r.hoor("windvlaag", 2.0)
		r.hoor("zwiep", 2.0))
	await s.finished
	if not r.op_plek(): return
	v.rotation = 0.0
	if not is_instance_valid(k): return
	k.rotation = 0.0
	van = k.position                                         # en dan laat hij los, en ploft in de sneeuw
	var naar := _thuis("speler")
	var q := k.create_tween()
	q.tween_method(func(g: float) -> void: k.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 12.0), 0.0, 1.0, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await q.finished
	if not r.op_plek() or not is_instance_valid(k): return
	r.hoor("plof")
	r.wereld.deeltjes().strooi("sneeuw", naar, 16, 24.0)
	k.z_index = z
	k.vast(false)
	k.zet_schaduw(true)
	k.zet_neer(r.wereld.staplek("speler"))
	r.borden["vent"].show()
	r.doe("speler", "schrik", 700)

## Het bord zegt vest. De vent houdt op met zwaaien; hij heeft het koud, en Punt weet wat.
func _koud() -> void:
	_ril()
	await _vent_zegt("koud_aan_de_lijn")
	await r.zeg("vest_nooit_koud")
	await _vent_zegt("nooit")
	r.hoor("piep", -8.0)
	await r.pauze(0.5)
	await _vent_zegt("ik_vang_wel_het_beest")

## Elk ding aan de lijn licht even op, een voor een.
func _langs_de_lijn() -> void:
	for n: String in ["sok", "rok", "muts", "vent"]:
		if not r.op_plek(): return
		var s: Node2D = r.eigen[n] if r.eigen.has(n) else r.wereld.ding(n)["s"]
		if is_instance_valid(s) and not Hoofd.rust:
			KijkRing.op(r.wereld, r._vlak_px(n).get_center(), 24.0)
			var t := s.create_tween()
			t.tween_property(s, "self_modulate", Color(1.4, 1.32, 1.15), 0.2)
			t.tween_property(s, "self_modulate", Color.WHITE, 0.5)
		await r.pauze(0.95)

func _ril() -> void:
	var v: Dictionary = r.wereld.ding("vent")
	for i in 16:
		if not r.op_plek() or Hoofd.rust: return
		r.wereld.schuif_op(v, Vector2(1 if i % 2 else -1, 0))
		await r.pauze(0.07)
	if r.op_plek(): r.wereld.schuif_op(v)

# ------------------------------------------------------------------ vent -> vest

func _vest() -> void:
	if not r.op_plek(): return
	r.stap("ruil_s")
	await r.toon_bord("vent")
	await r.wissel_letter(2, "s", ["k", "p", "f", "m"], {"los": "letter_hoort_niet", "vraag": "welke_klank_hoort_daar", "vast": ["gevangen"], "bordje": "vent", "tussen": _koud, "moet": "vest"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("vest")
	r.borden["vent"].zet("vest")
	await r.wordt("vent", "vest")
	_al_een_vest()
	r.hoor("wapper")
	await r.pauze(0.9)
	r.doe("das", "wuif", 1000)
	await r.zeg("dag_meneer")

func _al_een_vest() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("vent", false)
	r.wereld.toon_ding("vest", true)
	r.vondst("knijper")
	if r.borden.has("vent"): r.borden["vent"].zet("vest")

# ------------------------------------------------------------------ het vest valt over iedereen heen

## Van binnen: rood breiwerk, bijna donker, en drie bulten die bewegen.
class Eronder extends Node2D:
	var _t := 0.0
	var _vel: ImageTexture
	func _ready() -> void:
		z_index = 3300
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		var i := Image.create_empty(8, 14, false, Image.FORMAT_RGBA8)
		for y in 14: for x in 8:                                 # rechte steken: kleine v's onder elkaar
			var v := (y + absi(x - 4)) % 7
			i.set_pixel(x, y, Color("5d2a38") if v < 2 else Color("7d3a46") if v < 5 else Color("8f4650"))
		_vel = ImageTexture.create_from_image(i)
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		draw_texture_rect(_vel, Rect2(0, -126, 272, 490), true)
		for i in 3:
			var c := Vector2(70 + i * 66 + sin(_t * 1.6 + i * 2.0) * 12.0, 262 + [8, -14, 20][i] - absf(sin(_t * 3.4 + i * 1.3)) * 7.0)
			for q: Array in [[40.0, 0.18, Color("2f1622")], [33.0, 0.5, Color("a5525a")], [24.0, 0.5, Color("c06a6c")], [13.0, 0.45, Color("dc8d86")]]:
				draw_set_transform(c + Vector2(4.0 if q[0] < 40.0 else -3.0, -6.0 if q[0] < 40.0 else 7.0) * (1.0 - q[0] / 60.0), 0.0, Vector2(1.0, 0.82))
				draw_circle(Vector2.ZERO, q[0], Color(q[2], q[1]))
		draw_set_transform(Vector2.ZERO)

func _eronder() -> void:
	if not r.op_plek(): return
	r.stap("pak")
	await r.zeg("lees_wat_je_doet")
	await r.lees("ik pak het vest.")
	if not r.op_plek(): return
	r.borden["vent"].hide()
	for i in 2:
		r.hoor("knip", 2.0)
		await r.pauze(0.25)
	var v: Dictionary = r.wereld.ding("vest")
	if not Hoofd.rust:
		v["bezig"] = true
		r.hoor("doek")
		var t: Tween = v["s"].create_tween().set_parallel()
		t.tween_property(v["s"], "position", Vector2(135, 170), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(v["s"], "scale", Vector2(3.2, 3.2), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		v["s"].z_index = 3200
		await t.finished
	if not r.op_plek(): return
	r.wereld.toon_ding("vest", false)
	r.wereld.toon_ding("knijpers", false)
	v["s"].scale = Vector2.ONE
	r.zet_erbij("eronder", Eronder.new(), Vector2.ZERO, Rect2(0, 0, 270, 360), 3300)
	for q: Array in [["speler", "speler"], ["maatje", "maatje"]]:      # je ziet toch niets: iedereen staat straks weer waar hij hoort
		if _dier(q[0]) != null: _dier(q[0]).zet_neer(r.wereld.staplek(q[1]))
	r.hoor("plof", 2.0)
	await r.pauze(0.9)
	await r.zeg("ben_jij_die_bult")
	await r.pauze(0.7)
	r.haal_weg("eronder")
	r.hoor("zwiep")
	_leg_vest(_punt("vest_ligt"))
	for id: String in ["speler", "maatje", "das"]: r.doe(id, "blij", 700)

## Het vest, los van de lijn: een plaatje dat we zelf verschuiven.
func _leg_vest(px: Vector2, z := 0) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	var q := Platen.ding("waslijntuin", "vest#0")
	s.texture = q.tex
	s.offset = Vector2(-62, -92)
	return r.zet_erbij("vest", s, px, Rect2(-62, -92, 124, 95), z) as Sprite2D

# ------------------------------------------------------------------ van wie is het?

func _van_wie() -> void:
	if not r.op_plek(): return
	r.stap("van_wie")
	if not r.eigen.has("vest"):
		r.wereld.toon_ding("vest", false)
		r.wereld.toon_ding("knijpers", false)
		_leg_vest(_punt("vest_ligt"))
		r.borden["vent"].hide()
	await r.zeg("van_wie_is_het")
	var wie := await r.kies(["het vest is van kat.", "het vest is van das."])
	if not r.op_plek(): return
	if wie == 0:                                             # een tent met poten, die door de sneeuw loopt
		await _trek_aan("speler", Vector2(0, -7))
		_loopt_eronder("speler", Vector2(0, -7))
		_ga("speler", [Vector2(200, 322), Vector2(110, 300), Vector2(150, 326)], 0)
		await r.zeg("ik_zie_een_vest_lopen")
		await r.tot(func() -> bool: return _dier("speler") == null or not _dier("speler").loopt(), 4.0)
	else:                                                    # Das zoekt de weg naar buiten, en zijn kop komt uit een mouw
		await _trek_aan("das", Vector2(2, -6))
		for i in 4:
			if not r.op_plek(): return
			r.eigen["vest"].position.x += 5.0 if i % 2 else -5.0
			r.hoor("doek", -6.0)
			await r.pauze(0.3)
		if not r.op_plek(): return
		r.eigen["vest"].position = _dier("das").voet() + Vector2(-46, 12)
		r.eigen["vest"].z_index = _dier("das").z_index - 1
		r.hoor("plop")
		r.doe("das", "schrik", 700)
		await r.zeg("dit_is_een_mouw")
	await r.pauze(0.4)
	if not r.op_plek(): return
	_loopt = false
	_leg_vest(_punt("vest_ligt"), 0)
	r.hoor("zwiep", -4.0)
	r.hoor("plof", -4.0)
	await r.zeg(["veel_te_groot", "voor_wie_is_dit_dan"])

func _trek_aan(id: String, af: Vector2) -> void:
	r.hoor("doek")
	var v: Sprite2D = r.eigen["vest"]
	v.z_index = _dier(id).z_index + 2
	await _vlieg(v, _dier(id).voet() + af, 0.5, 30.0)

var _loopt := false
func _loopt_eronder(id: String, af: Vector2) -> void:
	_loopt = true
	while _loopt and r.op_plek() and not Hoofd.rust and r.eigen.has("vest") and _dier(id) != null:
		r.eigen["vest"].position = _dier(id).voet() + af - Vector2(0, absf(sin(Time.get_ticks_msec() * 0.012)) * 3.0 if _dier(id).loopt() else 0.0)
		r.eigen["vest"].z_index = _dier(id).z_index + 2
		await r.get_tree().process_frame

# ------------------------------------------------------------------ boem

func _boem() -> void:
	if not r.op_plek(): return
	r.stap("boem")
	for i in 2:
		r.hoor("dreun", 4.0)
		if not r.op_plek(): return
		r.wereld.beef(Vector2(0, 2), 0.5)
		if i == 0: r.wereld._schok(r.wereld.ding("sok"))
		else:
			r.hoor("sneeuwbal", 2.0)
			for q: Vector2 in [Vector2(190, 92), Vector2(226, 110), Vector2(250, 120)]: r.wereld.deeltjes().strooi("sneeuw", q, 12, 24.0)
		for id: String in ["maatje", "das", "speler"]: r.doe(id, "schrik", 700)
		await r.pauze(1.1)
	await r.zeg("dat_komt_van_het_plein")
	if not r.op_plek(): return
	_mouw_wijst()
	r.hoor("doek", -4.0)
	KijkRing.op(r.wereld, _vak("toren").get_center(), 32.0)
	for id: String in ["maatje", "das", "speler"]: if _dier(id) != null: _dier(id).kijk_naar(_vak("toren").get_center(), true)
	await r.pauze(1.9)

## Een mouw van het vest gaat langzaam omhoog, en wijst naar de toren. Het is zijn eigen mouw, uit het plaatje geknipt, die om zijn schouder draait.
func _mouw_wijst() -> void:
	var v: Sprite2D = r.eigen["vest"]
	var q := Platen.ding("waslijntuin", "vest#0")
	const MOUW := Rect2(0, 0, 25, 70)
	const SCHOUDER := Vector2(25, 13)
	var m := Sprite2D.new()
	m.centered = false
	for d: Array in [[v, Rect2(MOUW.size.x, 0, q.tex.region.size.x - MOUW.size.x, q.tex.region.size.y), Vector2(-62 + MOUW.size.x, -92)], [m, MOUW, -SCHOUDER]]:
		var a := AtlasTexture.new()
		a.atlas = q.tex.atlas
		a.region = Rect2(q.tex.region.position + (d[1] as Rect2).position, (d[1] as Rect2).size)
		a.filter_clip = true
		d[0].texture = a
		d[0].offset = d[2]
	r.zet_erbij("mouw", m, v.position + Vector2(-62, -92) + SCHOUDER, Rect2(-40, -60, 60, 70), v.z_index + 1)
	if Hoofd.rust: return
	var t := m.create_tween()
	t.tween_property(m, "rotation", 2.15, 1.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "rotation", 1.95, 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(m, "rotation", 2.1, 0.4).set_trans(Tween.TRANS_SINE)
