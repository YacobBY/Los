# SPDX-License-Identifier: GPL-3.0-or-later
class_name Blad
extends Node2D
## Het vel papier dat op een aanplakbord hangt, in kunstpixels van de plek. De plaats is het midden van het vel. Van dichtbij is het een WoordBord met zet_blad().
##   var b := Blad.maak(["een beest", "op het", "plein."]); wereld.toneel().add_child(b); b.position = Vector2(41, 256)      b.zet([...])      b.schud()
const MAAT := 11
var regels: Array = []
var open_hoek := 0.0                    ## 0 tot 1: er laat een hoekje los, en dat wappert
var verkreukt := false
var _t := randf() * 6.0
var _schud := 0.0

static func maak(regels_: Array) -> Blad:
	var b := Blad.new()
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	b.zet(regels_)
	return b
func zet(regels_: Array) -> void:
	regels = regels_
	queue_redraw()
func schud() -> void: _schud = 1.0
func maat() -> Vector2: return Vector2(62, regels.size() * 11.5 + 4.0)
func vlak() -> Rect2: return Rect2(position - maat() * 0.5, maat())
func _process(delta: float) -> void:
	_t += delta
	_schud = maxf(0.0, _schud - delta * 1.2)
	rotation = 0.0 if Hoofd.rust else sin(_t * 26.0) * 0.07 * _schud
	if open_hoek > 0.0 or _schud > 0.0: queue_redraw()
func _draw() -> void:
	var m := maat()
	var r := Rect2(-m * 0.5, m)
	draw_rect(Rect2(r.position + Vector2(1.5, 2), m), Color(0.3, 0.25, 0.4, 0.25))
	draw_rect(r.grow(0.8), Color("b9a586"))
	draw_rect(r, Color("fffdf6"))
	draw_rect(Rect2(r.position + Vector2(0, m.y - 2.0), Vector2(m.x, 2.0)), Color("e9dcc2"))
	if verkreukt: for q: Array in [[0.3, 0.0, 0.42, 1.0], [0.72, 0.0, 0.6, 1.0], [0.0, 0.55, 1.0, 0.46]]: draw_line(r.position + m * Vector2(q[0], q[1]), r.position + m * Vector2(q[2], q[3]), Color("e2d3b6"), 1.0)
	for i in regels.size():
		var b := Stijl.LEES_VET.get_string_size(regels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT).x
		draw_string(Stijl.LEES_VET, Vector2(-b * 0.5, r.position.y + 11.0 + i * 11.5), regels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT, Stijl.INKT)
	for x: float in [r.position.x + 4.0, r.end.x - 4.0]: draw_circle(Vector2(x, r.position.y + 2.0), 1.8, Color("de6f62"))
	if open_hoek > 0.0:                                          # de hoek rechtsonder wappert omhoog
		var h := 10.0 * open_hoek * (0.7 + 0.3 * sin(_t * 11.0))
		draw_colored_polygon(PackedVector2Array([r.end, r.end - Vector2(h, 0), r.end - Vector2(0, h)]), Color("c6ab83"))
		draw_colored_polygon(PackedVector2Array([r.end - Vector2(h, 0), r.end - Vector2(0, h), r.end - Vector2(h, h)]), Color("f4e8d0"))
