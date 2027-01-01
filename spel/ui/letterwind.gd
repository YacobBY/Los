# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterWind
extends Control
## Letters vangen: losse letters waaien over de plek. Het kind zoekt de klank die het net hoorde. Een andere letter zegt zijn eigen klank, zwaait en waait verder: niets is fout.
##   var w := LetterWind.maak("t", ["m", "s", "p"]); add_child(w); w.size = ...
##   w.getikt.connect(func(l, goed): ...)       w.wijs()  = de goede gloeit en waait langzamer        w.vang(l, naar) = hij vliegt daarheen, en de rest waait weg
signal getikt(l: LetterDier, goed: bool)
var wil := ""
var letters: Array[LetterDier] = []
var stil := false                       ## een letter zegt net iets: dan hangt alles even, en telt een tik niet. Zo helpt wild tikken niet, en luisteren wel
var _baan := {}                         ## letter -> [fase, hoogte, snelheid, kant]
var _t := 0.0
var _weg := false

static func maak(klank: String, anderen: Array) -> LetterWind:
	var w := LetterWind.new()
	w.wil = klank
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alle := anderen.duplicate()
	alle.insert(randi() % (alle.size() + 1), klank)
	for i in alle.size():
		var l := LetterDier.maak(alle[i], 58.0)
		w.letters.append(l)
		w._baan[l] = [float(i) / alle.size(), 0.16 + 0.62 * fmod(i * 0.618 + 0.13, 1.0), randf_range(0.055, 0.075), 1.0]
		l.getikt.connect(func(q: LetterDier) -> void: if not w._weg and not w.stil: w.getikt.emit(q, q.klank == w.wil))
		w.add_child(l)
	return w

func wijs() -> void: for l in letters: if l.klank == wil: l.gloeit = true

func _process(delta: float) -> void:
	if _weg: return
	if not stil: _t += delta
	for l in letters:
		var b: Array = _baan[l]
		var g := fposmod(b[0] + _t * b[2] * (0.45 if l.gloeit else 1.0), 1.0)
		var breed := size.x + 160.0
		l.position = Vector2(-80.0 + g * breed, size.y * b[1] + sin(g * TAU * 2.0 + b[0] * 9.0) * size.y * 0.09)
		if Hoofd.rust: l.position = Vector2(12.0 + letters.find(l) * (size.x - 70.0) / letters.size(), size.y * b[1])
		l.rotation = 0.0 if Hoofd.rust else sin(_t * 2.2 + b[0] * 20.0) * 0.16
		l.kijkt = Vector2(1, cos(g * TAU * 2.0))

## Deze is gevangen: hij vliegt naar `naar` (het midden, op het scherm), en de anderen waaien weg.
func vang(l: LetterDier, naar: Vector2) -> void:
	_weg = true
	l.gloeit = true
	if Hoofd.rust: return
	var t := create_tween().set_parallel()
	for q in letters:
		if q == l: continue
		t.tween_property(q, "position", q.position + Vector2(size.x * 0.9, -size.y * 0.5 - randf() * 60.0), 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_property(q, "rotation", 3.0, 0.7)
	t.tween_property(l, "global_position", naar - l.size * 0.5, 0.55).set_trans(Tween.TRANS_BACK)
	t.tween_property(l, "rotation", 0.0, 0.4)
	await t.finished
