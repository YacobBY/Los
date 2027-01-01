# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterDier
extends Control
## Een losse letter: een blokje met ogen, dat meewaait. Een tik en hij zegt zijn klank.
##   var l := LetterDier.maak("t", 56.0)     l.kijkt = Vector2(1, 0)     l.gloeit = true     l.praat = true
##   l.sleepbaar = true                       dan kun je hem ook vastpakken en meenemen; laat het kind los, dan komt `losgelaten` in plaats van `getikt`
signal getikt(wie: LetterDier)
signal losgelaten(wie: LetterDier)
var klank := ""
var maat := 56.0
var kijkt := Vector2.ZERO
var gloeit := false
var praat := false
var sleepbaar := false
var sleept := false                     ## het kind heeft hem nu vast
var _pak := Vector2.INF
var _t := randf() * 5.0
var _knipper := randf_range(1.0, 4.0)

static func maak(klank_: String, maat_ := 56.0) -> LetterDier:
	var l := LetterDier.new()
	l.klank = klank_
	l.maat = maat_
	l.name = "letter_" + klank_
	l.size = Vector2(maxf(maat_, Stijl.LEES.get_string_size(klank_, HORIZONTAL_ALIGNMENT_LEFT, -1, int(maat_ * 0.8)).x + 14.0), maat_ * 1.12)
	l.pivot_offset = l.size * 0.5
	l.mouse_filter = Control.MOUSE_FILTER_STOP
	l.add_to_group("tikbaar")
	return l

## Ruim te raken: een vinger van zes jaar is niet zo precies, en de letter waait.
func _has_point(p: Vector2) -> bool: return Rect2(Vector2.ZERO, size).grow(16.0).has_point(p)

func _gui_input(e: InputEvent) -> void:
	if sleepbaar: return _sleep(e)
	if not Scherm.is_tik(e): return
	accept_event()
	getikt.emit(self)

## Vastpakken en meenemen. Een vinger die nauwelijks beweegt is gewoon een tik.
func _sleep(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _pak = e.position
		elif _pak != Vector2.INF:
			var mee := sleept
			_pak = Vector2.INF
			sleept = false
			if mee: losgelaten.emit(self)
			else: getikt.emit(self)
	elif _pak != Vector2.INF and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		accept_event()
		if not sleept and e.position.distance_to(_pak) < 10.0: return
		sleept = true
		position += e.position - _pak

func _process(delta: float) -> void:
	_t += delta
	_knipper -= delta
	if _knipper < -0.12: _knipper = randf_range(1.6, 4.5)
	queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2(0, size.y * 0.14), Vector2(size.x, size.y * 0.8))
	if gloeit: for i in 3: draw_rect(r.grow(5.0 + i * 5.0 + sin(_t * 5.0) * 2.0), Color(1.0, 0.85, 0.35, 0.22 - i * 0.06))
	for x: float in [0.28, 0.72]: draw_rect(Rect2(size.x * x - 3.0, r.end.y, 6.0, size.y * 0.07), Color("9a7450"))      # pootjes
	draw_rect(r.grow(2.5), Color("9a7450"))
	draw_rect(r, Color("fffaf0"))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 4.0), Vector2(r.size.x, 4.0)), Color("d9b985"))
	var m := int(maat * 0.8)
	var b := Stijl.LEES.get_string_size(klank, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
	draw_string(Stijl.LEES, Vector2((size.x - b) * 0.5, r.position.y + r.size.y * 0.5 + m * 0.24), klank, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Stijl.INKT)
	for k: float in [-1.0, 1.0]:                                  # ogen bovenop de rand
		var c := Vector2(size.x * 0.5 + k * maat * 0.17, r.position.y)
		if _knipper < 0.0: draw_rect(Rect2(c - Vector2(5, 1), Vector2(10, 2.5)), Stijl.INKT)
		else:
			draw_circle(c, maat * 0.13, Color("9a7450"))
			draw_circle(c, maat * 0.105, Color.WHITE)
			draw_circle(c + kijkt.limit_length(1.0) * maat * 0.04, maat * 0.055, Stijl.INKT)
	if praat: draw_arc(Vector2(size.x + 5.0, r.get_center().y), 6.0 + fmod(_t * 14.0, 8.0), -0.7, 0.7, 8, Stijl.GELEZEN, 2.5)
