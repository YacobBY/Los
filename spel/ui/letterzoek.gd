# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterZoek
extends LetterWind
## Letters zoeken: ze hebben zich verstopt achter dingen van de plek, en je ziet alleen hun ogen. Een tik, en hij komt overeind en zegt zijn klank. Is het de goede, dan is hij gevonden; een
## ander duikt weer weg. Voor de regie werkt het net als LetterWind (getikt, wijs, vang, stil).
##   var w := LetterZoek.verstop("u", ["a", "i", "e", "o"], [Vector2(40, 200), ...], wereld)      de punten: midden op de bovenrand van elk ding, in kunstpixels van de plek
const OP_S := 0.22
const DIEP := 0.36                      ## zoveel van de letter steekt er boven het ding uit: zijn ogen, en net niet wat er op hem staat
var _wereld: Scherm
var _gat := {}                          ## letter -> het vakje waar hij in zit (daar tik je op)
var _punt := {}                         ## letter -> kunstpixel
var _op := {}                           ## letter -> 0 verstopt, 1 overeind

static func verstop(klank: String, anderen: Array, plekken: Array, wereld: Scherm) -> LetterZoek:
	var w := LetterZoek.new()
	w.wil = klank
	w._wereld = wereld
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alle := anderen.slice(0, plekken.size() - 1)
	alle.insert(randi() % (alle.size() + 1), klank)
	for i in alle.size():
		var l := LetterDier.maak(alle[i], 52.0)
		l.remove_from_group("tikbaar")
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tik := Control.new()                         # ruimer dan de letter: ook wie op de struik zelf tikt vindt hem
		tik.name = "letter_" + alle[i]
		tik.size = Vector2(l.size.x + 20.0, l.size.y + 46.0)
		tik.add_to_group("tikbaar")
		tik.gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e) and not w._weg and not w.stil: w._kom_op(l))
		var gat := Control.new()
		gat.clip_contents = true
		gat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gat.position = Vector2(10, 0)
		gat.size = Vector2(l.size.x, l.size.y)
		gat.add_child(l)
		tik.add_child(gat)
		w.add_child(tik)
		w.letters.append(l)
		w._gat[l] = tik
		w._punt[l] = plekken[i]
		w._op[l] = 0.0
	return w

## Overeind, en dan pas zegt hij iets. De regie luistert naar getikt.
func _kom_op(l: LetterDier) -> void:
	Geluid.speel("plop")
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_method(func(g: float) -> void: _op[l] = g, _op[l], 1.0, OP_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else: _op[l] = 1.0
	getikt.emit(l, l.klank == wil)
	if l.klank == wil or Hoofd.rust: return
	await get_tree().create_timer(1.5).timeout               # even kijken, en dan duikt hij weer weg
	if _weg or not is_instance_valid(l): return
	create_tween().tween_method(func(g: float) -> void: _op[l] = g, 1.0, 0.0, OP_S)

func _process(delta: float) -> void:
	_t += delta
	if _wereld == null or not is_instance_valid(_wereld): return
	for l in letters:
		var tik: Control = _gat[l]
		if not is_instance_valid(tik) or _weg: continue
		var p: Vector2 = _wereld.op_scherm(_punt[l]) - global_position
		tik.position = Vector2(p.x - tik.size.x * 0.5, p.y - l.size.y)
		var zie := lerpf(DIEP, 1.0, _op[l]) + (sin(_t * 1.7 + _punt[l].x) * 0.03 if not Hoofd.rust else 0.0)
		l.position = Vector2(0, l.size.y * (1.0 - zie))
		l.kijkt = Vector2(sin(_t * 0.9 + _punt[l].x), -0.2)

func vang(l: LetterDier, naar: Vector2) -> void:
	_weg = true
	if Hoofd.rust: return
	var hier := l.global_position
	l.get_parent().remove_child(l)
	add_child(l)
	l.global_position = hier
	var t := create_tween().set_parallel()
	for q in letters: if q != l: t.tween_property(_gat[q], "modulate:a", 0.0, 0.3)
	t.tween_property(l, "global_position", naar - l.size * 0.5, 0.6).set_trans(Tween.TRANS_BACK)
	await t.finished
