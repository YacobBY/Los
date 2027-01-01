# SPDX-License-Identifier: GPL-3.0-or-later
class_name SlotFeest
extends Control
## Het hoofdstukje is uit, en dat zie je: zijn eigen knopje van het beginscherm springt groot in beeld, wordt paars, en er dwarrelen snippers. Het kind ziet straks hetzelfde knopje paars op het plankje.
##   _boven.add_child(SlotFeest.maak(6))          SlotFeest.maak(5, true) = zachtjes, want iedereen slaapt: geen snippers
const KLEUREN := [Color("ffd45e"), Color("ff8fb0"), Color("9fd68a"), Color("8cc4f0"), Color("c9b2ec"), Color("fffaf0")]
const PAARS_NA := 0.75                  ## s: dan wordt het knopje paars
var _nr := 1
var _knop := Button.new()
var _zacht := false
var _t := 0.0
var _snip := []                         ## [x 0..1, begin, snelheid, zwaai, kleur, maat]

static func maak(nr: int, zacht := false) -> SlotFeest:
	var s := SlotFeest.new()
	s._nr = nr
	s._zacht = zacht
	s.name = "slotfeest"
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.z_index = 30
	return s

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_knop.text = str(_nr)
	_knop.theme_type_variation = "Zacht"
	_knop.add_theme_font_size_override("font_size", 64)
	_knop.size = Vector2(132, 116)
	_knop.pivot_offset = _knop.size * 0.5
	_knop.focus_mode = Control.FOCUS_NONE
	_knop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_knop)
	for i in 70 if not _zacht else 0: _snip.append([randf(), randf() * 0.9, randf_range(150.0, 260.0), randf() * TAU, KLEUREN[i % KLEUREN.size()], randf_range(5.0, 9.0)])
	if Hoofd.rust: _knop.theme_type_variation = "Gekozen"
	else: _knop.create_tween().tween_property(_knop, "scale", Vector2.ONE, 0.45).from(Vector2(0.1, 0.1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	var was := _t
	_t += delta
	_knop.position = Vector2(size.x * 0.5, size.y * 0.34) - _knop.size * 0.5
	if was < PAARS_NA and _t >= PAARS_NA and not Hoofd.rust:
		_knop.theme_type_variation = "Gekozen"
		Geluid.speel("ster" if not _zacht else "glinster", 0.0 if not _zacht else -8.0)
		var t := _knop.create_tween()
		t.tween_property(_knop, "scale", Vector2(1.18, 1.18), 0.12)
		t.tween_property(_knop, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()

func _draw() -> void:
	var c := _knop.position + _knop.size * 0.5
	var g := clampf(_t / 0.4, 0.0, 1.0)
	for i in 12:                                             # stralen achter het knopje
		var h := i * TAU / 12.0 + (_t * 0.25 if not Hoofd.rust else 0.0)
		var a := Vector2.from_angle(h - 0.11)
		var b := Vector2.from_angle(h + 0.11)
		draw_colored_polygon(PackedVector2Array([c + a * 60.0 * g, c + b * 60.0 * g, c + b * 142.0 * g, c + a * 142.0 * g]), Color("ffe88a", 0.75 if not _zacht else 0.3))
	draw_circle(c, 88.0 * g, Color("fff6c9", 0.85))
	if Hoofd.rust: return
	for q: Array in _snip:
		var s: float = _t - q[1]
		if s < 0.0: continue
		var p := Vector2(q[0] * size.x + sin(s * 3.0 + q[3]) * 16.0, -14.0 + s * q[2])
		if p.y > size.y * 0.78: continue
		draw_set_transform(p, s * 4.0 + q[3], Vector2(1.0, 0.45 + 0.55 * absf(sin(s * 6.0 + q[3]))))
		draw_rect(Rect2(-Vector2.ONE * q[5] * 0.5, Vector2(q[5], q[5] * 0.7)), q[4])
	draw_set_transform(Vector2.ZERO)
