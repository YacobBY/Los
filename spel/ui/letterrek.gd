# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterRek
extends Control
## Alle letters op een rek: het kind kiest er zelf een. Hoofdletters voor de eerste van zijn naam (hoofdstukje 3), en met `klein` kleine letters, voor een woord dat het zelf schrijft. Een tik en de letter gloeit en zegt zijn klank; nog eens tikken op een ander mag.
## Pas met het potlood is het gekozen. Niets is hier fout.
##   var q := LetterRek.new(); add_child(q); q.size = ...      q.geraakt.connect(func(k): ...)      q.gekozen.connect(func(k): ...)
signal geraakt(letter: String)          ## klein geschreven: "m"
signal gekozen(letter: String)
signal af()                             ## het woord is klaar: het vinkje (alleen als mag_klaar)
const ALLE := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const PER_RIJ := 6
var letter := ""
var klein := false                       ## kleine letters: zo schrijft het kind ze ook
var mag_klaar := false                   ## er staat al wat op het bordje: naast het potlood ligt dan een vinkje
var _t := 0.0

func _init() -> void:
	name = "letterrek"
	mouse_filter = Control.MOUSE_FILTER_STOP

func _vak(i: int) -> Rect2:
	var m := Vector2((size.x - 24.0) / PER_RIJ, (size.y - 24.0) / 5.0)
	return Rect2(Vector2(12, 12) + Vector2(i % PER_RIJ, i / PER_RIJ) * m, m).grow(-3.0)
func vak_van(k: String) -> Rect2:
	var v := _vak(ALLE.find(k.to_upper()))
	return Rect2(global_position + v.position, v.size)
## Het potlood ligt rechtsonder, waar de rij ophoudt (na de Z), over vier vakken.
func _potlood() -> Rect2: return _vak(26).merge(_vak(29 if not mag_klaar else 27))
func _vinkje() -> Rect2: return _vak(28).merge(_vak(29))
func vinkje() -> Rect2: return Rect2(global_position + _vinkje().position, _vinkje().size)
func potlood() -> Rect2: return Rect2(global_position + _potlood().position, _potlood().size)

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	var p: Vector2 = e.position
	if letter != "" and _potlood().grow(3.0).has_point(p): return klaar()
	if mag_klaar and _vinkje().grow(3.0).has_point(p):
		af.emit()
		return
	for i in ALLE.length(): if _vak(i).grow(3.0).has_point(p): return kies(ALLE[i].to_lower())

func kies(k: String) -> void:
	letter = k
	queue_redraw()
	geraakt.emit(k)
func klaar() -> void: if letter != "": gekozen.emit(letter)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var rek := StyleBoxFlat.new()
	rek.bg_color = Color("e8c793")
	rek.border_color = Color("7a5b45")
	rek.set_border_width_all(4)
	rek.set_corner_radius_all(12)
	draw_style_box(rek, Rect2(Vector2.ZERO, size))
	var m := int(minf(_vak(0).size.y * 0.72, _vak(0).size.x * 0.8))
	for i in ALLE.length():
		var v := _vak(i)
		var aan := ALLE[i].to_lower() == letter
		if aan:
			v = v.grow(4.0 + sin(_t * 5.0))
			draw_rect(v.grow(5.0), Color(1.0, 0.85, 0.35, 0.8))
		draw_rect(v.grow(1.5), Color("9a7450"))
		draw_rect(v, Color("fffaf0"))
		draw_rect(Rect2(v.position + Vector2(0, v.size.y - 3.0), Vector2(v.size.x, 3.0)), Color("d9b985"))
		var teken := ALLE[i].to_lower() if klein else ALLE[i]
		var b := Stijl.LEES.get_string_size(teken, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
		draw_string(Stijl.LEES, Vector2(v.get_center().x - b * 0.5, v.get_center().y + m * (0.28 if klein else 0.35)), teken, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Stijl.INKT)
	if mag_klaar:
		var w := _vinkje()
		var groen := StyleBoxFlat.new()
		groen.bg_color = Color("6fb56a")
		groen.set_corner_radius_all(10)
		draw_style_box(groen, w.grow(-1.0))
		var h := minf(w.size.y * 0.3, 15.0)
		draw_polyline(PackedVector2Array([w.get_center() + Vector2(-h, 0), w.get_center() + Vector2(-h * 0.2, h * 0.8), w.get_center() + Vector2(h * 1.1, -h * 0.8)]), Color.WHITE, 5.0)
	if letter == "": return
	var p := _potlood()                                          # een knop met een potlood: daarmee ga je schrijven
	var knop := StyleBoxFlat.new()
	knop.bg_color = Stijl.GELEZEN
	knop.set_corner_radius_all(10)
	draw_style_box(knop, p.grow(-1.0))
	var c := p.get_center()
	var s := minf(p.size.y * 0.36, 20.0)
	draw_set_transform(c, -0.5)
	draw_rect(Rect2(-s * 1.5, -s * 0.34, s * 2.3, s * 0.68), Color("ffd45e"))
	draw_colored_polygon(PackedVector2Array([Vector2(s * 0.8, -s * 0.34), Vector2(s * 1.5, 0), Vector2(s * 0.8, s * 0.34)]), Color("fff3dc"))
	draw_colored_polygon(PackedVector2Array([Vector2(s * 1.24, -s * 0.13), Vector2(s * 1.5, 0), Vector2(s * 1.24, s * 0.13)]), Stijl.INKT)
	draw_rect(Rect2(-s * 1.85, -s * 0.34, s * 0.38, s * 0.68), Color("f29c9c"))
	draw_set_transform(Vector2.ZERO)
