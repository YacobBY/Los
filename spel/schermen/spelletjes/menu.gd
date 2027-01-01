# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## Het menuutje: een plaatje per spelletje, zonder woorden. Een tik, Punt zegt hoe het heet, en je bent er. Een spelletje dat er (nog) niet is staat er niet bij.
signal gekozen(naam: String)
signal klaar_graag()
const ALLE: Array[String] = ["bord", "trap", "molen", "vissen"]
const KLEUR := {"bord": Color("d3eBac"), "trap": Color("c2e9ee"), "molen": Color("ffe9a8"), "vissen": Color("a4dae8")}
var _knoppen := {}
var _t := 0.0
var _bezig := false

func maak(_g: Dictionary) -> void:
	Geluid.sfeer("wind")
	terug_graag.connect(func() -> void: klaar_graag.emit())
	for n in ALLE:
		if not ResourceLoader.exists("res://spelletjes/%s/%s.gd" % [n, n]): continue
		var b := Button.new()
		b.name = "spel_" + n
		b.focus_mode = Control.FOCUS_NONE
		b.theme_type_variation = "Zacht"
		b.clip_contents = true
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.draw.connect(_teken.bind(b, n))
		b.pressed.connect(_kies.bind(n))
		add_child(b)
		_knoppen[n] = b
	punt = Pop.dier("egel@punt", Vector2(60, 100), 0)
	toneel.add_child(punt)

func leg() -> void:
	var v := veilig()
	var f := size.x / 270.0
	toneel.scale = Vector2(f, f)
	var top := v.position.y + 150.0
	punt.position = Vector2(64, (top - 8.0) / f)
	punt.scale = Vector2(1.5, 1.5)
	var b := minf(v.size.x - 24.0, 620.0)
	var rijen := ceili(_knoppen.size() / 2.0)
	var m := Vector2((b - 12.0) * 0.5, minf((v.end.y - top - 20.0 - 12.0 * (rijen - 1)) / maxf(1.0, rijen), (b - 12.0) * 0.62))
	var i := 0
	for n: String in _knoppen:
		var k: Button = _knoppen[n]
		k.size = m
		k.position = Vector2((size.x - b) * 0.5 + (i % 2) * (m.x + 12.0), top + 8.0 + (i / 2) * (m.y + 12.0))
		i += 1
	queue_redraw()

func verloop() -> void:
	await pauze(0.4)
	await zeg("kies_een_spel")
	while not gestopt:
		await pauze(0.5)
		if stil > 9.0 and not praat() and not _bezig:
			stil = -8.0
			vinger(PackedVector2Array([(_knoppen.values()[0] as Button).get_global_rect().get_center()]), 2, true)
			zeg("kies_een_spel")

func _kies(n: String) -> void:
	if _bezig: return
	_bezig = true
	geen_vinger()
	Geluid.speel("kies")
	punt.doe("juich", 900)
	await zeg("spel_" + n)
	if not gestopt: gekozen.emit(n)

func _process(delta: float) -> void:
	super(delta)
	_t += delta
	Pluisje.werk()
	for b: Button in _knoppen.values(): b.queue_redraw()

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_rect(Rect2(Vector2.ZERO, size), Color("a8d58c"))
	var a := Platen._textuur("res://spelletjes/bord/achter.png")
	var f := maxf(size.x / a.get_width(), size.y / a.get_height())
	draw_texture_rect(a, Rect2(Vector2((size.x - a.get_width() * f) * 0.5, 0), a.get_size() * f), false)

func _plaat(b: Button, p: Platen.Plaat, m: Vector2, s: float, om := false) -> void:
	if p == null: return
	var r := Rect2(m + p.schuif * s, p.maat() * s)
	if om:
		b.draw_set_transform(Vector2(m.x * 2.0, 0), 0.0, Vector2(-1, 1))
		b.draw_texture_rect(p.tex, r, false)
		b.draw_set_transform(Vector2.ZERO)
	else: b.draw_texture_rect(p.tex, r, false)

func _letter(b: Button, k: String, m: Vector2, g: float) -> void:
	b.draw_rect(Rect2(m - Vector2(g, g) * 0.5, Vector2(g, g * 1.12)).grow(2.0), Color("9a7450"))
	b.draw_rect(Rect2(m - Vector2(g, g) * 0.5, Vector2(g, g * 1.12)), Color("fffaf0"))
	var z := int(g * 0.8)
	b.draw_string(Stijl.LEES, Vector2(m.x - Stijl.LEES.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x * 0.5, m.y + g * 0.34), k, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Stijl.INKT)

func _teken(b: Button, n: String) -> void:
	var v := Rect2(Vector2.ZERO, b.size).grow(-7.0)
	var s := b.size.x / 168.0
	var c := v.get_center()
	b.draw_rect(v, KLEUR[n])
	match n:
		"bord":
			b.draw_rect(Rect2(v.position.x, c.y + 16.0 * s, v.size.x, v.end.y - c.y - 16.0 * s), Color("abd48c"))
			for x: float in [-42.0, 42.0]: b.draw_rect(Rect2(c.x + x * s - 3.0, c.y - 6.0 * s, 6.0 * s, 48.0 * s), Color("7a5b45"))
			b.draw_rect(Rect2(c.x - 62.0 * s, c.y - 30.0 * s, 124.0 * s, 42.0 * s).grow(3.0), Color("7a5b45"))
			b.draw_rect(Rect2(c.x - 62.0 * s, c.y - 30.0 * s, 124.0 * s, 42.0 * s), Color("d0a87a"))
			for i in 3: _letter(b, ["p", "oe", "f"][i], Vector2(c.x + (i - 1) * 36.0 * s, c.y - 11.0 * s + sin(_t * 3.0 + i) * 3.0 * s), 29.0 * s)
			var q: Texture2D = Pluisje.plaat("zoot", "blij" if fmod(_t, 2.4) < 1.2 else "staan", int(_t * 4.0) % 2 if fmod(_t, 2.4) < 1.2 else 0)
			var z := 1.15 * s
			if q != null: b.draw_texture_rect(q, Rect2(Vector2(c.x + 42.0 * s, v.end.y - 8.0 * s) - Vector2(Pluisje.Recept.VOET) * z, Vector2(Pluisje.Recept.VAK) * z), false)
		"trap":
			var pl: Array[Vector2] = [Vector2(c.x - 30.0 * s, v.end.y - 16.0 * s), Vector2(c.x + 30.0 * s, v.end.y - 50.0 * s), Vector2(c.x - 26.0 * s, v.end.y - 86.0 * s)]
			_plaat(b, Plaatjes.spul("wolk#1"), Vector2(v.end.x - 26.0 * s, v.position.y + 18.0 * s), 0.7 * s)
			for i in 3: _plaat(b, Plaatjes.spul(["tree/gras", "tree/hout", "tree/wolk"][i]), pl[i], 0.56 * s)
			var stap := int(_t * 0.7) % 3                       # Kat hupt van tree naar tree
			var g := fmod(_t * 0.7, 1.0)
			var q := pl[stap].lerp(pl[(stap + 1) % 3], smoothstep(0.72, 1.0, g)) - Vector2(0, sin(smoothstep(0.72, 1.0, g) * PI) * 16.0 * s)
			_plaat(b, Platen.dier("poes@speler", "juichA" if g > 0.72 else "rust", 0), q, 0.9 * s)
			for i in 2: _letter(b, ["b", "m"][i], Vector2(c.x + [-60.0, 62.0][i] * s, v.position.y + (26.0 + 6.0 * sin(_t * 2.0 + i * 2.0)) * s), 24.0 * s)
		"molen":
			b.draw_rect(Rect2(v.position.x, v.end.y - 26.0 * s, v.size.x, 26.0 * s), Color("abd48c"))
			var taart := Platen.plaat("gemeen", "taart")
			_plaat(b, taart, Vector2(c.x, v.end.y - 8.0 * s), 1.05 * s)
			_plaat(b, Platen.dier("vos", "slaaptA" if fmod(_t, 2.0) < 1.0 else "slaaptB", 0), Vector2(c.x, v.end.y - 30.0 * s), 0.85 * s)
			for i in 3: _plaat(b, Plaatjes.spul("wiel/%s#%d" % [["roze", "geel", "blauw"][i], int(_t * (9.0 - i * 2.0)) % 12]), Vector2(c.x + (i - 1) * 48.0 * s, v.position.y + [30.0, 26.0, 30.0][i] * s), 0.46 * s)
		"vissen":
			b.draw_rect(Rect2(v.position.x, v.end.y - 16.0 * s, v.size.x, 16.0 * s), Color("efd5a6"))
			for i in 2:
				var x := fposmod(_t * (22.0 + i * 9.0) + i * 90.0, v.size.x + 70.0 * s) - 35.0 * s
				var m := Vector2(v.position.x + x, c.y + [-22.0, 20.0][i] * s)
				_plaat(b, Plaatjes.spul("vis/%s#%d" % [["oranje", "roze"][i], int(_t * 6.0) % 4]), m, 1.1 * s)
				b.draw_string(Stijl.LEES, m + Vector2(-9.0, 7.0) * s, ["o", "i"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, int(24.0 * s), Stijl.INKT)
			_plaat(b, Plaatjes.spul("haak"), Vector2(c.x + 40.0 * s, c.y - 24.0 * s + sin(_t * 1.5) * 5.0), 1.0 * s)
			b.draw_line(Vector2(c.x + 40.0 * s, v.position.y), Vector2(c.x + 40.0 * s, c.y - 30.0 * s + sin(_t * 1.5) * 5.0), Color("fffaf0"), 1.5)
	for q: Rect2 in [Rect2(Vector2.ZERO, Vector2(b.size.x, 7)), Rect2(Vector2(0, b.size.y - 7), Vector2(b.size.x, 7)), Rect2(Vector2.ZERO, Vector2(7, b.size.y)), Rect2(Vector2(b.size.x - 7, 0), Vector2(7, b.size.y))]: b.draw_rect(q.grow(-2.0), Stijl.RAND if b.button_pressed else Color("fffaf0"))
