# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: de plas in de ochtend, met de naam van het spel op een groot bord, Kat en Punt ervoor, en een bordje per hoofdstukje. De eerste keer vraagt Punt of hij mag luisteren.
var _bord := WoordBord.new()
var _speel := Button.new()
var _ouder := Button.new()
var _rij := HBoxContainer.new()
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
	_rij.add_theme_constant_override("separation", 8)
	_rij.alignment = BoxContainer.ALIGNMENT_CENTER
	for nr in range(1, Hoofd.LAATSTE + 1):
		var b := Button.new()
		b.name = "hoofdstuk%d" % nr
		b.text = str(nr)
		b.theme_type_variation = "Gekozen" if Staat.is_uit(nr) else "Zacht"
		b.custom_minimum_size = Vector2(50, 50)
		b.disabled = not Hoofd.is_er(nr)
		b.pressed.connect(func() -> void: _begin_met(nr))
		_rij.add_child(b)
	add_child(_rij)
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
	_bord.position = Vector2((size.x - b) * 0.5, v.position.y + v.size.y * 0.11)
	_speel.reset_size()
	_speel.size = Vector2(170, 66)
	_speel.position = Vector2((size.x - 170.0) * 0.5, v.end.y - 212.0)
	_rij.size = Vector2(size.x, 50)
	_rij.position = Vector2(0, v.end.y - 126.0)
	_ouder.reset_size()
	_ouder.position = Vector2((size.x - _ouder.size.x) * 0.5, v.end.y - 50.0)
	_vraag.size = Vector2(minf(v.size.x - 40.0, 380.0), 0)
	_vraag.position = Vector2((size.x - _vraag.size.x) * 0.5, v.position.y + v.size.y * 0.42)
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var a := Platen.beeld("plas")
	if a == null: return
	var f := maxf(size.x / a.get_width(), size.y / a.get_height())
	var waar := Vector2((size.x - a.get_width() * f) * 0.5, minf(0.0, size.y - a.get_height() * f))
	draw_texture_rect(a, Rect2(waar, a.get_size() * f), false)
	for q: Array in [["poes@speler", 0, Vector2(0.25, 0.6)], ["egel@punt", 3, Vector2(0.74, 0.61)]]:
		var p := Platen.dier(q[0], "knipper" if fmod(_t + q[1], 3.4) < 0.12 and Platen.heeft("dieren", q[0] + "/knipper/0") else "rust", q[1])
		var m := p.maat() * 2.6
		var op := absf(sin(_t * 1.8 + q[1])) * 3.0 if not Hoofd.rust else 0.0
		draw_texture_rect(p.tex, Rect2(Vector2(size.x, size.y) * q[2] - Vector2(m.x * 0.5, m.y * 0.7 + op), m), false)

# ------------------------------------------------------------------ mag Punt luisteren?

func _maak_vraag() -> void:
	_vraag.hide()
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 10)
	var t := Label.new()
	t.text = "Voor een groot mens: het spel luistert mee als je kind voorleest. Het geluid blijft op dit toestel. Tik op het oor, en kies in de browser Toestaan."
	t.add_theme_font_size_override("font_size", 16)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.add_child(t)
	_oorknop.name = "mag"
	_oorknop.text = "Luister mee"
	_oorknop.pressed.connect(_vraag_mic)
	k.add_child(_oorknop)
	_zonder.name = "zonder"
	_zonder.text = "Zonder microfoon"
	_zonder.theme_type_variation = "Zacht"
	_zonder.pressed.connect(_zonder_mic)
	k.add_child(_zonder)
	_vraag.add_child(k)
	add_child(_vraag)

var _nr := 1
func _begin_met(nr: int) -> void:
	if _bezig: return
	_bezig = true
	_nr = nr
	Geluid.speel("kies")
	if not Oor.moet_vragen():
		Hoofd.nu.speel(nr)
		return
	_speel.hide()
	_vraag.show()
	_leg()
	for z: String in ["hoi", "mag_ik_luisteren", "haal_een_groot_mens", "tik_op_het_oor"]:
		_zin = z
		Geluid.stem("nl/" + z)
		var id := "nl/" + z
		while Geluid.praat() and _zin == z:
			await get_tree().process_frame
			if not is_inside_tree() or not _vraag.visible: return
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
		if is_inside_tree(): Hoofd.nu.speel(_nr)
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
	if is_inside_tree(): Hoofd.nu.speel(_nr)

func stand() -> Dictionary: return {"vraag": _vraag.visible}
