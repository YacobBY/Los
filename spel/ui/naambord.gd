# SPDX-License-Identifier: GPL-3.0-or-later
class_name NaamBord
extends Node2D
## Het kleine bordje dat in dit dorp aan alles hangt: een plankje aan een touwtje met een woord erop, in kunstpixels van de plek. De plaats is het midden van het plankje.
##   var n := NaamBord.maak("boom"); wereld.toneel().add_child(n); n.position = Vector2(80, 140)      n.zet("boot")      n.schud()
const MAAT := 14
var woord := ""
var _t := randf() * 6.0
var _schud := 0.0
var spat := -1                          ## op deze letter zit een spat soep: dan zie je dat de letters van plaats ruilen, ook al staat er weer hetzelfde
var volgt: Node2D                      ## om de nek van dit dier: loopt het weg, dan gaat het bordje mee ...
var af := Vector2.ZERO                 ## ... zo ver van zijn voet
var op_zijn_kop := 0.0                  ## zo ver gedraaid (PI = helemaal op zijn kop): zo houdt iemand het vast die nog niet kan lezen
var rol := 0.0:                         ## 0 tot 1: de letters rollen over elkaar heen, de laatste komt vooraan en de eerste achteraan
	set(w):
		rol = w
		queue_redraw()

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
	if volgt != null and is_instance_valid(volgt): position = (volgt.voet() + af).round()
	_t += delta
	_schud = maxf(0.0, _schud - delta)
	rotation = op_zijn_kop if Hoofd.rust else op_zijn_kop + sin(_t * 1.6) * 0.03 + sin(_t * 30.0) * 0.12 * _schud
func _draw() -> void:
	var b := breed()
	var r := Rect2(-b * 0.5, -9, b, 18)
	for x: float in [-b * 0.3, b * 0.3]: draw_rect(Rect2(roundf(x), -15, 1, 7), Color("8d6752"))
	draw_rect(r.grow(1.0), Color("7a5b45"))
	draw_rect(r, Color("f1d6aa"))
	draw_rect(Rect2(r.position + Vector2(0, 15), Vector2(b, 3)), Color("d0a87a"))
	if spat < 0:
		draw_string(Stijl.LEES_VET, Vector2(-b * 0.5 + 5, 5), woord, HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT, Stijl.INKT)
		return
	var breed_: Array[float] = []                                # letter voor letter: dan kunnen ze over elkaar rollen
	var x := -b * 0.5 + 5.0
	for i in woord.length():
		breed_.append(x)
		x += Stijl.LEES_VET.get_string_size(woord[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT).x
	var n := woord.length()
	for keer in 2:                                               # eerst de spat, dan alle letters: anders valt de spat van de laatste letter over die ervoor heen (dan stond er "kck")
		for i in n:
			if keer == 0 and i != spat: continue
			var naar := n - 1 - i
			var w := Stijl.LEES_VET.get_string_size(woord[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT).x
			var q := Vector2(lerpf(breed_[i], breed_[naar], rol) + w * 0.5, sin(rol * PI) * (-15.0 if i < naar else 15.0 if i > naar else 0.0))
			draw_set_transform(q, rol * TAU * (1.0 if i <= naar else -1.0))
			if keer == 0:
				for s: Array in [[-1.0, -1.0, 6.5], [4.0, -5.0, 2.6], [-5.5, 4.0, 2.2]]: draw_circle(Vector2(s[0], s[1]), s[2], Color("f0a044"))
				draw_circle(Vector2(-2.0, -2.5), 2.4, Color("fbd58a"))
			else: draw_string(Stijl.LEES_VET, Vector2(-w * 0.5, 5), woord[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MAAT, Stijl.INKT)
	draw_set_transform(Vector2.ZERO)
