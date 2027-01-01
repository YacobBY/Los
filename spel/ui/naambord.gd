# SPDX-License-Identifier: GPL-3.0-or-later
class_name NaamBord
extends Node2D
## Het kleine bordje dat in dit dorp aan alles hangt: een plankje aan een touwtje met een woord erop, in kunstpixels van de plek. De plaats is het midden van het plankje.
##   var n := NaamBord.maak("boom"); wereld.toneel().add_child(n); n.position = Vector2(80, 140)      n.zet("boot")      n.schud()
const MAAT := 14
var woord := ""
var _t := randf() * 6.0
var _schud := 0.0
var draai := 0.0                        ## het hele plankje draait rond om zijn midden (0 tot TAU): de letters rollen over elkaar

static func maak(woord_: String) -> NaamBord:
	var n := NaamBord.new()
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	n.z_index = 3000
	n.zet(woord_)
	return n
func zet(woord_: String) -> void:
	woord = woord_
	queue_redraw()
func schud() -> void: _schud = 1.0
func breed() -> float: return Stijl.LEES_VET.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT).x + 10.0
func vlak() -> Rect2: return Rect2(position - Vector2(breed() * 0.5, 9), Vector2(breed(), 18))
func _process(delta: float) -> void:
	_t += delta
	_schud = maxf(0.0, _schud - delta)
	rotation = draai if Hoofd.rust else draai + sin(_t * 1.6) * 0.03 + sin(_t * 30.0) * 0.12 * _schud
func _draw() -> void:
	var b := breed()
	var r := Rect2(-b * 0.5, -9, b, 18)
	for x: float in [-b * 0.3, b * 0.3]: draw_rect(Rect2(roundf(x), -15, 1, 7), Color("8d6752"))
	draw_rect(r.grow(1.0), Color("7a5b45"))
	draw_rect(r, Color("f1d6aa"))
	draw_rect(Rect2(r.position + Vector2(0, 15), Vector2(b, 3)), Color("d0a87a"))
	draw_string(Stijl.LEES_VET, Vector2(-b * 0.5 + 5, 5), woord, HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT, Stijl.INKT)
