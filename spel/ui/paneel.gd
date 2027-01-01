# SPDX-License-Identifier: GPL-3.0-or-later
class_name Paneel
extends Control
## Wat er onder de plek staat: wie er praat met een ballon, en op dezelfde plek wat het kind leest. Twee knoppen: het huisje (naar het beginscherm), en het oor.
## Een tik op het huisje stopt niet meteen: er komen twee grote knoppen, naar huis en verder spelen. Wie hem per ongeluk raakt, of denkt dat hij "verder" betekent, is zo niets kwijt.
##   p.zeg("punt", "blij", "Hoi! Ik ben Punt.")     p.stil()      p.leg(maat_van_het_scherm)
##   p.toon_kaarten(["vos eet kaas.", "kat eet kaas."]) -> [LeesKaart, ...]        p.weg_met_kaarten()
##   p.luistert = true                              Punt spitst zijn oren, en golfjes laten zien hoe hard het klinkt (p.sterkte)
signal getikt(wat: String)              ## "ballon", "terug" of "oor"
const HOOG := 164.0
const LANG := 214.0
var hoofd := PratendPortret.new()
var kaarten: Array[LeesKaart] = []
var luistert := false:
	set(w):
		luistert = w
		hoofd.luistert = w
		queue_redraw()
var sterkte := 0.0
var nacht := false:                     ## de film: alleen een donkere balk
	set(w):
		nacht = w
		for c: Control in [hoofd, _terug, _oor]: c.visible = not w
		_keus.hide()
		_ballon.hide()
		queue_redraw()
var _ballon := PanelContainer.new()
var _tekst := Label.new()
var _terug := Button.new()
var _oor := Button.new()
var _keus := PanelContainer.new()       ## naar huis, of verder spelen?
var _keus_s := 0.0                      ## zo lang blijft die vraag nog staan
var toont := Callable()                 ## f(ding) -> bool: hoort deze letter nu onderin te staan?
var _t := 0.0

func _init() -> void:
	name = "paneel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hoofd)
	hoofd.size = Vector2(PratendPortret.BREED, PratendPortret.HOOG)
	_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_tekst)
	_ballon.gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e): getikt.emit("ballon"))
	add_child(_ballon)
	_ballon.resized.connect(queue_redraw)                        # het puntje hangt eronder
	_tekst.minimum_size_changed.connect(func() -> void: _leg_ballon.call_deferred())      # een Label weet pas een beeld later hoe hoog zijn regels zijn; tot dan is de ballon veel te hoog
	for q: Array in [[_terug, "terug"], [_oor, "oor"]]:
		q[0].name = q[1]
		q[0].theme_type_variation = "Rond"
		q[0].custom_minimum_size = Vector2(48, 48)
		q[0].focus_mode = Control.FOCUS_NONE
		q[0].pressed.connect(func() -> void: _vraag_huis() if q[1] == "terug" else getikt.emit(q[1]))
		q[0].draw.connect(_teken_knop.bind(q[0], q[1]))
		add_child(q[0])
	_ballon.hide()
	var rij := HBoxContainer.new()
	rij.add_theme_constant_override("separation", 12)
	for naam: String in ["naar_huis", "verder"]:
		var b := Button.new()
		b.name = naam
		b.theme_type_variation = "Zacht" if naam == "naar_huis" else "Gekozen"
		b.custom_minimum_size = Vector2(78, 70)
		b.focus_mode = Control.FOCUS_NONE
		b.draw.connect(_teken_knop.bind(b, naam))
		b.pressed.connect(func() -> void:
			_keus.hide()
			if naam == "naar_huis": getikt.emit("terug")
			else: Geluid.speel("kies"))
		rij.add_child(b)
	_keus.add_child(rij)
	_keus.z_index = 20
	_keus.hide()
	add_child(_keus)
	Staat.veranderd.connect(queue_redraw)

func _vraag_huis() -> void:
	Geluid.speel("klop", -4.0)
	_keus.visible = not _keus.visible
	_keus_s = 7.0
	_leg_keus()

func _leg_keus() -> void:
	_keus.reset_size()
	_keus.position = Vector2(size.x - _keus.size.x - 8.0, _terug.position.y - _keus.size.y - 8.0)

## Onderaan het scherm: HOOG tot LANG hoog. Wat er op een lange telefoon dan nog over is wordt lucht boven de plek: hij geeft hoeveel kunstpixels (hoogstens `lucht`).
func leg(maat: Vector2, lucht := 0.0) -> float:
	var r := Hoofd.randen
	var px := maat.x / 270.0
	var over := maxf(0.0, maat.y - maat.x * 4.0 / 3.0 - HOOG - r[3])
	var meer := floorf(minf(lucht, maxf(0.0, over - (LANG - HOOG)) / px))
	var hoog := HOOG + r[3] + over - meer * px
	position = Vector2(0, maat.y - hoog)
	size = Vector2(maat.x, hoog)
	var binnen := hoog - r[3]
	hoofd.position = Vector2(6, binnen - PratendPortret.HOOG + 4.0)
	_terug.position = Vector2(size.x - 54, binnen - 54)
	_terug.size = Vector2(48, 48)
	_oor.position = Vector2(size.x - 108, binnen - 54)
	_oor.size = Vector2(48, 48)
	_leg_ballon()
	_leg_kaarten()
	_leg_keus()
	queue_redraw()
	return meer

## Een lange zin maakt de ballon hoger dan hij hoort te zijn; bij de volgende zin begint hij dus weer klein.
func _leg_ballon() -> void:
	_ballon.size = Vector2(size.x - 108, minf(size.y - Hoofd.randen[3] - 72.0, 104.0))
	_ballon.position = Vector2(98, minf(10.0, _terug.position.y - 20.0 - _ballon.size.y))      # op een kort scherm steekt een lange zin liever boven de balk uit dan over de letters en de knoppen

func _breed() -> float: return size.x - 20.0

func zeg(wie: String, gevoel: String, tekst: String) -> void:
	hoofd.zet(wie, gevoel)
	_tekst.text = tekst
	_tekst.add_theme_font_size_override("font_size", 21 if tekst.length() <= 42 or size.y >= 200.0 else 17)      # op een kort scherm ligt een lange zin anders over de knoppen
	_tekst.add_theme_color_override("font_color", Color(Stijl.INKT, 0.78))      # dit hoor je; wat je leest is groter en zwarter
	_ballon.visible = kaarten.is_empty()
	_leg_ballon()
	queue_redraw()

func stil() -> void:
	_ballon.hide()
	queue_redraw()

func toon_kaarten(zinnen: Array) -> Array[LeesKaart]:
	weg_met_kaarten()
	stil()
	for z: String in zinnen:
		var k := LeesKaart.maak(z, _breed(), 40 if zinnen.size() == 1 else 34 if size.y >= 200.0 else 28)      # op een kort scherm mogen de kaartjes niet over de knoppen liggen
		add_child(k)
		kaarten.append(k)
	_leg_kaarten()
	return kaarten

func _leg_kaarten() -> void:
	var som := 0.0
	for k in kaarten: som += k.hoogte() + 6.0
	var y := minf(8.0, _terug.position.y - 4.0 - som)      # op een kort scherm steken twee kaartjes boven de balk uit: zo blijven de knoppen vrij
	for k in kaarten:
		k.position = Vector2(10, y)
		k.size = Vector2(_breed(), k.hoogte())
		y += k.hoogte() + 6.0
	hoofd.modulate.a = 1.0 if y < hoofd.position.y + 22.0 or kaarten.is_empty() else 0.0      # op een korte telefoon gaat lezen voor

func weg_met_kaarten() -> void:
	for k in kaarten: k.queue_free()
	kaarten.clear()
	hoofd.modulate.a = 1.0

func _process(delta: float) -> void:
	_t += delta
	if _keus.visible:
		_keus_s -= delta
		if _keus_s <= 0.0: _keus.hide()
	if luistert:
		queue_redraw()
		_oor.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.ROOM if not nacht else Color("2f3a5e"))
	draw_rect(Rect2(0, 0, size.x, PixelVak.PX * 2.0), Stijl.RAND)
	if _ballon.visible:                                          # het puntje van de ballon, naar wie er praat
		var q := _ballon.position + Vector2(0, _ballon.size.y - 3.0)
		draw_colored_polygon(PackedVector2Array([q + Vector2(12, 0), q + Vector2(38, 0), q + Vector2(2, 17)]), Stijl.RAND)
		draw_colored_polygon(PackedVector2Array([q + Vector2(16, -1), q + Vector2(32, -1), q + Vector2(8, 11)]), Stijl.PAPIER)
	_teken_letters()
	if luistert and hoofd.modulate.a > 0.5:                     # golfjes naast zijn kop: hoe harder je leest, hoe meer
		var c := hoofd.position + Vector2(86, 44)
		for i in 3:
			var a := clampf(sterkte * 4.0 - i * 0.6, 0.15, 1.0)
			draw_arc(c, 10.0 + i * 9.0 + sin(_t * 6.0 + i) * 1.5, -0.8, 0.8, 10, Color(Stijl.GELEZEN, a), 3.0)

## De letters die het kind al bij zich heeft: ze kijken uit een zakje naast Punt.
func _teken_letters() -> void:
	if nacht or hoofd.modulate.a < 0.5: return
	var wie: Array = Staat.gegevens["tas"].filter(func(d: String) -> bool: return d.begins_with("letter/") and (not toont.is_valid() or toont.call(d)))
	wie = wie.slice(0, maxi(0, int((_oor.position.x - 120.0) / 31.0)))
	if wie.is_empty(): return
	var y := _oor.position.y + 1.0
	var x := 110.0
	for d: String in wie:
		var r := Rect2(x, y, 27, 32)
		draw_rect(r.grow(2.0), Color("9a7450"))
		draw_rect(r, Color("fffaf0"))
		var b := Stijl.LEES.get_string_size(d.get_file(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_string(Stijl.LEES, Vector2(r.get_center().x - b * 0.5, y + 21.0), d.get_file(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Stijl.INKT)
		x += 31.0
	var zak := StyleBoxFlat.new()
	zak.bg_color = Color("c4915c")
	zak.border_color = Color("7a5b45")
	zak.set_border_width_all(2)
	zak.corner_radius_bottom_left = 12
	zak.corner_radius_bottom_right = 12
	zak.corner_radius_top_left = 4
	zak.corner_radius_top_right = 4
	var z := Rect2(102, y + 27.0, wie.size() * 31.0 + 12.0, 20)
	draw_style_box(zak, z)
	for q in range(int(z.position.x) + 6, int(z.end.x) - 6, 8): draw_rect(Rect2(q, z.position.y + 5.0, 5, 2), Color("f3dfb8"))      # het koord

func _teken_knop(b: Button, wat: String) -> void:
	var c := b.size * 0.5
	if wat in ["terug", "naar_huis"]:                            # een huisje
		var s := 1.0 if wat == "terug" else 1.75
		b.draw_rect(Rect2(c + Vector2(5, -12) * s, Vector2(4, 8) * s), Stijl.RAND)
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 1) * s, c + Vector2(0, -13) * s, c + Vector2(15, 1) * s]), Stijl.RAND)
		b.draw_rect(Rect2(c + Vector2(-10, 1) * s, Vector2(20, 12) * s), Stijl.RAND)
		b.draw_rect(Rect2(c + Vector2(-3, 4) * s, Vector2(6, 9) * s), Stijl.PAPIER)
		return
	if wat == "verder":                                          # spelen
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -19), c + Vector2(20, 0), c + Vector2(-14, 19)]), Stijl.RAND)
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -12), c + Vector2(11, 0), c + Vector2(-9, 12)]), Stijl.PAPIER)
		return
	var kan := Oor.kan()
	var kleur := Stijl.GELEZEN if luistert else Stijl.RAND if kan else Color(Stijl.RAND, 0.45)
	b.draw_arc(c + Vector2(-2, -3), 10.0, -3.6, 0.9, 16, kleur, 4.0)          # een oor
	b.draw_polyline(PackedVector2Array([c + Vector2(4, 5), c + Vector2(-1, 12), c + Vector2(-7, 11)]), kleur, 4.0)
	b.draw_arc(c + Vector2(-2, -3), 4.0, -3.4, 1.2, 10, kleur, 3.0)
	if not kan: b.draw_line(c + Vector2(-13, 13), c + Vector2(13, -13), Color("b3245f", 0.8), 3.5)
