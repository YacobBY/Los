# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: de plas in de ochtend, met de naam van het spel op een groot bord, Kat en Punt ervoor, en een plankje per verhaal met vijf knopjes erop. De eerste keer vraagt Punt of hij mag luisteren.
## Is verhaal 1 uit, dan is het hier ook winter: het plein in de sneeuw; na verhaal 2 is het lente, en na verhaal 3 zomer.
var _bord := WoordBord.new()
var _speel := Button.new()
var _ouder := Button.new()
var _rijen: Array[Plank] = []
var _spelletjes := Button.new()
var _vraag := PanelContainer.new()
var _oorknop := Button.new()
var _zonder := Button.new()
var _t := 0.0
var _bezig := false
var _zin := ""

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.sfeer("water")
	_bord.name = "titelbord"
	_bord.zet("los")
	_bord.wiebel(1)
	_bord.getikt.connect(func(i: int) -> void: if i >= 0: _zeg_klank(i))
	add_child(_bord)
	_speel.name = "speel"
	_speel.text = "speel"
	_speel.add_theme_font_size_override("font_size", 34)
	_speel.pressed.connect(func() -> void: _begin_met(_waar()))
	add_child(_speel)
	for i in VERHALEN.size():
		var q := Plank.new()
		q.maak(VERHALEN[i], i * 5 + 1, _waar(), _begin_met)
		_rijen.append(q)
		add_child(q)
	_spelletjes.name = "spelletjes"
	_spelletjes.theme_type_variation = "Zacht"
	_spelletjes.draw.connect(func() -> void:                  # een vis en een wiek: geen woord, want een kind van zes kiest een plaatje
		for q: Array in [["wiel/blauw#1", 0.7, 0.36, 0.44], ["vis/oranje#0", 0.38, 0.62, 0.95]]:
			var p := Platen._plaat("res://spelletjes/gemeen/spullen", q[0])
			if p != null: _spelletjes.draw_texture_rect(p.tex, Rect2(_spelletjes.size * Vector2(q[1], q[2]) - p.maat() * q[3] * 0.5, p.maat() * q[3]), false))
	_spelletjes.pressed.connect(func() -> void: _begin_met(0))
	add_child(_spelletjes)
	_ouder.name = "ouder"
	_ouder.text = "Voor grote mensen"
	_ouder.theme_type_variation = "Zacht"
	_ouder.add_theme_font_size_override("font_size", 14)
	_ouder.pressed.connect(func() -> void: Hoofd.nu.vraag("ouder"))
	add_child(_ouder)
	_maak_vraag()
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	_vier(Hoofd.net_uit)
	Hoofd.net_uit = 0

## Komt het kind net uit een hoofdstukje, dan springt dat knopje op, en wenkt het volgende.
func _vier(nr: int) -> void:
	if nr == 0 or Hoofd.rust: return
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree(): return
	Geluid.speel("gelukt")
	for q: Array in [[nr, 1, 1.45], [nr + 1, 3, 1.16]]:
		var b: Control = find_child("hoofdstuk%d" % q[0], true, false)
		if b == null: continue
		b.pivot_offset = b.size * 0.5
		var t := b.create_tween().set_loops(q[1])
		t.tween_property(b, "scale", Vector2.ONE * q[2], 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(b, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE)
		await t.finished
		if not is_inside_tree(): return

## Wie er op het plankje van een verhaal staat: een kind dat nog niet kan lezen ziet zo welk verhaal het is. [vel in beeld/dieren, houding, welk stuk ervan (vanaf zijn voetpunt), kleur]
const VERHALEN := [["haan", "rust", Rect2(-15, -44, 30, 30), Color("ffe9a8")], ["beest", "rust", Rect2(-21, -50, 42, 42), Color("cfe3f5")], ["vosje", "rust", Rect2(-10, -32, 30, 30), Color("cfeab8")],
	["krul@post", "rust", Rect2(-12, -32, 34, 34), Color("ffe0b0")]]

## Een plankje met een plaatje en vijf knopjes. Wat uit is, is paars; het knopje dat nu aan de beurt is heeft een gouden rand.
class Plank extends Control:
	var _wie: Array
	var _nu := 0
	var _eerste := 1
	var _knop: Array[Button] = []
	var _t := 0.0
	func maak(wie: Array, eerste: int, nu: int, f: Callable) -> void:
		_wie = wie
		_nu = nu
		_eerste = eerste
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i in 5:
			var nr := eerste + i
			var b := Button.new()
			b.name = "hoofdstuk%d" % nr
			b.text = str(nr)
			b.theme_type_variation = "Gekozen" if Staat.is_uit(nr) else "Zacht"
			b.disabled = not Hoofd.is_er(nr)
			b.pressed.connect(func() -> void: f.call(nr))
			_knop.append(b)
			add_child(b)
	func leg(breed: float, hoog: float) -> void:
		size = Vector2(breed, hoog)
		var x := hoog + 6.0
		var per := (breed - x - 4.0) / 5.0
		for i in 5:
			_knop[i].position = Vector2(x + i * per, 5)
			_knop[i].size = Vector2(per - 6.0, hoog - 10.0)
		queue_redraw()
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var v := StyleBoxFlat.new()
		v.bg_color = Color("d0a87a")
		v.border_color = Color("7a5b45")
		v.set_border_width_all(3)
		v.set_corner_radius_all(10)
		draw_style_box(v, Rect2(Vector2.ZERO, size))
		draw_rect(Rect2(6, 4, size.x - 12, 2), Color("e2c094"))
		var r := Rect2(5, 5, size.y - 10, size.y - 10)
		draw_rect(r, _wie[3])
		var p := Platen.dier(_wie[0], _wie[1], 0)
		if p != null:
			var stuk: Rect2 = _wie[2]
			var uit := Rect2(p.tex.region.position + stuk.position - p.schuif, stuk.size).intersection(p.tex.region)
			var s := r.size.x / stuk.size.x
			draw_texture_rect_region(p.tex.atlas, Rect2(r.position + (uit.position - (p.tex.region.position + stuk.position - p.schuif)) * s, uit.size * s), uit)
		draw_rect(r, Color("7a5b45"), false, 2.0)
		if _nu >= _eerste and _nu < _eerste + 5:
			var k := _knop[_nu - _eerste]
			draw_rect(Rect2(k.position, k.size).grow(2.5 + (sin(_t * 3.0) if not Hoofd.rust else 0.0)), Color("ffd45e"), false, 3.0)

func _waar() -> int:
	for nr in range(1, Hoofd.LAATSTE + 1): if Hoofd.is_er(nr) and not Staat.is_uit(nr): return nr
	return 1

func _zeg_klank(i: int) -> void:
	_bord.licht_op(i)
	Geluid.stem("klank/" + _bord.klanken[i])
	await get_tree().create_timer(0.7).timeout
	_bord.licht_op(-1)

func _leg() -> void:
	var v := veilig()
	var b := minf(v.size.x - 70.0, 380.0)
	_bord.size = Vector2(b, b * 0.48)
	_bord.position = Vector2((size.x - b) * 0.5, v.position.y + v.size.y * (0.11 if v.size.y > 700.0 else 0.085))
	var rij := Vector2(minf(v.size.x - 24.0, 400.0), 54.0 if v.size.y > 700.0 else 46.0)      # op een kort scherm passen er drie als ze wat lager zijn
	var y := v.end.y - 50.0 - _rijen.size() * (rij.y + 5.0)
	for i in _rijen.size():
		_rijen[i].leg(rij.x, rij.y)
		_rijen[i].position = Vector2((size.x - rij.x) * 0.5, y + i * (rij.y + 5.0))
	_speel.reset_size()
	_speel.size = Vector2(170, 62 if v.size.y > 700.0 else 54)
	_speel.position = Vector2((size.x - 170.0) * 0.5, y - _speel.size.y - 9.0)
	_spelletjes.size = Vector2(78, _speel.size.y)           # naast "speel": erboven staan Kat en Punt
	_speel.position.x = (size.x - 170.0 - 10.0 - 78.0) * 0.5
	_spelletjes.position = Vector2(_speel.position.x + 180.0, _speel.position.y)
	_ouder.reset_size()
	_ouder.position = Vector2((size.x - _ouder.size.x) * 0.5, v.end.y - 46.0)
	var breed := minf(v.size.x - 32.0, 380.0)
	_uitleg.custom_minimum_size = Vector2(breed - 30.0, Stijl.LEES.get_multiline_string_size(_uitleg.text, HORIZONTAL_ALIGNMENT_LEFT, breed - 30.0, 14).y)      # een Label dat afbreekt weet zijn hoogte anders pas later, en dan is het vak veel te lang
	_vraag.custom_minimum_size.x = breed
	_vraag.size = Vector2(breed, 0)
	_vraag.position = Vector2((size.x - breed) * 0.5, v.position.y + v.size.y * 0.4)
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

## Kat en Punt staan net boven de knop, op elk scherm.
func _staan() -> float: return (_speel.position.y - 6.0) / maxf(1.0, size.y)

func _draw() -> void:
	var nu := _waar()
	var a := Platen.beeld("plas" if nu <= 5 or not Hoofd.is_er(nu) else "dorpsplein" if nu <= 10 else "lentewei" if nu <= 15 else "zomerstoep")
	if a == null: return
	var f := maxf(size.x / a.get_width(), size.y / a.get_height())
	var waar := Vector2((size.x - a.get_width() * f) * 0.5, minf(0.0, size.y - a.get_height() * f))
	draw_texture_rect(a, Rect2(waar, a.get_size() * f), false)
	for q: Array in [["poes@speler", 0, Vector2(0.25, _staan())], ["egel@punt", 3, Vector2(0.74, _staan() + 0.01)]]:
		var p := Platen.dier(q[0], "knipper" if fmod(_t + q[1], 3.4) < 0.12 and Platen.heeft("dieren", q[0] + "/knipper/0") else "rust", q[1])
		var m := p.maat() * 2.6
		var op := absf(sin(_t * 1.8 + q[1])) * 3.0 if not Hoofd.rust else 0.0
		draw_texture_rect(p.tex, Rect2(Vector2(size.x, size.y) * q[2] - Vector2(m.x * 0.5, m.y * 0.7 + op), m), false)

# ------------------------------------------------------------------ mag Punt luisteren?

## Boven Punt met zijn vraag, dan wat het kind kan antwoorden, en onderaan klein wat een groot mens moet weten.
var _punt := PratendPortret.new()
var _uitleg := Label.new()
func _maak_vraag() -> void:
	_vraag.hide()
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 10)
	var rij := HBoxContainer.new()
	rij.add_theme_constant_override("separation", 10)
	_punt.custom_minimum_size = Vector2(PratendPortret.BREED, 84)
	_punt.zet("punt", "vraag")
	rij.add_child(_punt)
	var t := Label.new()
	t.text = "Mag ik naar je\nluisteren?"
	t.add_theme_font_size_override("font_size", 24)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rij.add_child(t)
	k.add_child(rij)
	_oorknop.name = "mag"
	_oorknop.text = "      Ja, luister naar mij!"      # Punt vraagt "mag ik naar je luisteren?", en op de knop staat wat het kind antwoordt
	_oorknop.draw.connect(func() -> void:                     # Punt zegt "tik op het oor": dan moet er een oor te zien zijn
		var c := Vector2(38, _oorknop.size.y * 0.5)
		_oorknop.draw_arc(c + Vector2(-2, -4), 13.0, -3.6, 0.9, 18, Stijl.INKT, 4.5)
		_oorknop.draw_polyline(PackedVector2Array([c + Vector2(6, 6), c + Vector2(0, 15), c + Vector2(-7, 14)]), Stijl.INKT, 4.5)
		_oorknop.draw_arc(c + Vector2(-2, -4), 5.5, -3.4, 1.2, 12, Stijl.INKT, 3.5))
	_oorknop.custom_minimum_size.y = 64.0
	_oorknop.pressed.connect(_vraag_mic)
	k.add_child(_oorknop)
	_zonder.name = "zonder"
	_zonder.text = "Nee, ik lees met mijn vinger"
	_zonder.theme_type_variation = "Zacht"
	_zonder.pressed.connect(_zonder_mic)
	k.add_child(_zonder)
	_uitleg.text = "Voor een groot mens: tik op het oor en kies in de browser Toestaan. Het geluid blijft op dit toestel."
	_uitleg.add_theme_font_size_override("font_size", 14)
	_uitleg.add_theme_color_override("font_color", Color(Stijl.INKT, 0.75))
	_uitleg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.add_child(_uitleg)
	_vraag.add_child(k)
	add_child(_vraag)

## Nummer 0 is het menuutje met de losse spelletjes.
func _start(nr: int) -> void:
	if nr == 0: Hoofd.nu.ga("spelletjes")
	else: Hoofd.nu.speel(nr)

var _nr := 1
func _begin_met(nr: int) -> void:
	if _bezig: return
	_bezig = true
	_nr = nr
	Geluid.speel("kies")
	if not Oor.moet_vragen():
		_start(nr)
		return
	_speel.hide()
	_spelletjes.hide()
	_vraag.show()
	_leg()
	get_tree().process_frame.connect(_leg, CONNECT_ONE_SHOT)      # nu weet elke regel hoe hoog hij is
	for z: String in ["hoi", "mag_ik_luisteren", "haal_een_groot_mens", "tik_op_het_oor"]:
		_zin = z
		Geluid.stem("nl/" + z)
		_punt.praat = true
		var id := "nl/" + z
		while Geluid.praat() and _zin == z:
			await get_tree().process_frame
			if not is_inside_tree() or not _vraag.visible: return
		_punt.praat = false
		if _zin != z or not is_inside_tree(): return
		await get_tree().create_timer(0.25).timeout
		if not is_inside_tree() or not _vraag.visible or id == "": return

func _vraag_mic() -> void:
	_zin = "vraagt"
	_oorknop.disabled = true
	Geluid.zwijg()
	Oor.vraag_microfoon()
	var stand := "vraagt"
	while stand == "vraagt" and is_inside_tree(): stand = await Oor.microfoon
	if not is_inside_tree(): return
	_vraag.hide()
	if stand == "mag":
		await _zeg_eens_hoi()
		if is_inside_tree(): _start(_nr)
	else: _zonder_mic()

## Even proberen: het kind zegt hoi, en Punt zegt dat hij het hoort. Is het oor nog niet binnen, of blijft het stil, dan gaat het spel gewoon door.
func _zeg_eens_hoi() -> void:
	Geluid.speel("gelukt")
	if not Oor.kan(): return
	await _zeg("zeg_eens_hoi")
	if not is_inside_tree() or not Oor.kan(): return
	var hoort := [false]
	var f := func(s: Dictionary) -> void: if s["praat"]: hoort[0] = true
	Oor.tussenstand.connect(f)
	Oor.luister(["hoi"], {"stilteS": 1.2, "maxS": 5.0})
	var tot := Time.get_ticks_msec() + 7000                    # wat er ook met de microfoon is: het spel begint
	while Oor.bezig() and not hoort[0] and is_inside_tree() and Time.get_ticks_msec() < tot: await get_tree().process_frame
	Oor.stop()
	Oor.tussenstand.disconnect(f)
	if hoort[0] and is_inside_tree(): await _zeg("ik_hoor_je")

func _zeg(id: String) -> void:
	if Hoofd.vlug: return
	Geluid.stem("nl/" + id)
	while Geluid.praat() and is_inside_tree(): await get_tree().process_frame

func _zonder_mic() -> void:
	_zin = "zonder"
	_vraag.hide()
	if not Oor.mag: Oor.geef_op("geweigerd")
	Geluid.stem("nl/geeft_niks")
	while Geluid.praat() and is_inside_tree(): await get_tree().process_frame
	if is_inside_tree(): _start(_nr)

func stand() -> Dictionary: return {"vraag": _vraag.visible}
