# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterZak
extends LetterWind
## De zak gaat open: de letters die het kind onderweg bewaarde liggen naast elkaar en wiebelen zacht. Een tik, en een letter zegt zijn klank; de goede vliegt naar het bord.
## Het kind mag hem ook vastpakken en naar het bord slepen. Een andere letter gaat vanzelf weer terug in de zak.
## Voor de regie werkt het net als LetterWind (getikt, wijs, vang, stil).
##   var w := LetterZak.open("m", ["t", "o"])
signal gemist()                         ## een tik in de kist waar geen letter ligt
const VAK := Vector2(82, 88)
var kist := false:                      ## geen zak maar de kist van het vosje
	set(w):
		kist = w
		mouse_filter = Control.MOUSE_FILTER_STOP if w else Control.MOUSE_FILTER_IGNORE
var _uit := 0.0                         ## 0 = nog dicht, 1 = helemaal open

static func open(klank: String, anderen: Array) -> LetterZak:
	var w := LetterZak.new()
	w.wil = klank
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alle := anderen.slice(0, 5)
	alle.insert(randi() % (alle.size() + 1), klank)
	for k: String in alle:
		var l := LetterDier.maak(k, 58.0)
		w.letters.append(l)
		l.sleepbaar = true
		for teken: Signal in [l.getikt, l.losgelaten]: teken.connect(func(q: LetterDier) -> void: if not w._weg and not w.stil: w.getikt.emit(q, q.klank == w.wil))
		w.add_child(l)
	return w

func _has_point(q: Vector2) -> bool: return kist and _zak().has_point(q)
func _gui_input(e: InputEvent) -> void: if kist and Scherm.is_tik(e) and not _weg: gemist.emit()

func _rijen() -> int: return ceili(letters.size() / 3.0)
func _zak() -> Rect2:
	var m := Vector2(minf(size.x - 28.0, 3.0 * VAK.x + 60.0), minf(size.y - 24.0, _rijen() * VAK.y + 74.0))
	return Rect2(Vector2((size.x - m.x) * 0.5, maxf(12.0, (size.y - m.y) * 0.55)), m)

func _process(delta: float) -> void:
	if not stil: _t += delta
	_uit = 1.0 if Hoofd.rust else minf(1.0, _uit + delta * 2.6)
	queue_redraw()
	if _weg: return
	var z := _zak()
	var open_ := 1.0 - pow(1.0 - _uit, 3.0)
	for i in letters.size():
		var l := letters[i]
		var rij := i / 3
		var in_rij := mini(3, letters.size() - rij * 3)
		var midden := Vector2(z.get_center().x + (i % 3 - (in_rij - 1) * 0.5) * VAK.x, z.position.y + 52.0 + (rij + 0.5) * VAK.y)
		l.z_index = 1 if l.sleept else 0
		if l.sleept: continue
		var naar := Vector2(z.get_center().x, z.end.y - 30.0).lerp(midden, open_) - l.size * 0.5 + Vector2(0, 0.0 if Hoofd.rust else sin(_t * 2.0 + i * 1.7) * 3.0)
		l.position = naar if _uit < 1.0 or l.position.distance_to(naar) < 4.0 or Hoofd.rust else l.position.lerp(naar, minf(1.0, delta * 11.0))
		l.rotation = 0.0 if Hoofd.rust else sin(_t * 1.6 + i * 2.1) * 0.06
		l.kijkt = Vector2(sin(_t * 0.8 + i), -0.4)

## Een zak van stof met een koord, van voren: de rand staat open en je kijkt erin.
func _draw() -> void:
	if _weg: return
	var z := _zak()
	if kist: return _teken_kist(z)
	var stof := StyleBoxFlat.new()
	stof.bg_color = Color("c89b63")
	stof.border_color = Color("7a5b45")
	stof.set_border_width_all(4)
	stof.set_corner_radius_all(34)
	draw_style_box(stof, z)
	var binnen := StyleBoxFlat.new()
	binnen.bg_color = Color("a87a4c")
	binnen.set_corner_radius_all(24)
	draw_style_box(binnen, Rect2(z.position + Vector2(16, 40), z.size - Vector2(32, 56)))
	for i in 9:                                                  # plooien bij het koord
		var x := z.position.x + 26.0 + i * (z.size.x - 52.0) / 8.0
		draw_line(Vector2(x, z.position.y + 9.0), Vector2(x + (4.0 if i % 2 else -4.0), z.position.y + 25.0), Color("8d6752"), 3.0)
	draw_line(z.position + Vector2(14, 30), Vector2(z.end.x - 14.0, z.position.y + 30.0), Color("f1d6aa"), 5.0)
	for k: float in [-1.0, 1.0]: draw_line(Vector2(z.get_center().x, z.position.y + 30.0), Vector2(z.get_center().x + k * 22.0, z.position.y + 46.0 + sin(_t * 2.0) * 2.0), Color("f1d6aa"), 5.0)

## Een houten kist met ijzeren hoeken, en het deksel staat open.
func _teken_kist(z: Rect2) -> void:
	draw_rect(Rect2(z.position + Vector2(8, -26), Vector2(z.size.x - 16, 40)), Color("7a5038"))
	draw_rect(Rect2(z.position + Vector2(14, -20), Vector2(z.size.x - 28, 34)), Color("9a6a48"))
	draw_rect(z.grow(3.0), Color("5f3d2c"))
	draw_rect(z, Color("b57f56"))
	draw_rect(Rect2(z.position + Vector2(12, 34), z.size - Vector2(24, 48)), Color("6b4433"))
	for i in 3: draw_rect(Rect2(z.position.x, z.position.y + 8.0 + i * 8.0, z.size.x, 2.0), Color("9a6a48"))
	for x: float in [z.position.x + 22.0, z.end.x - 34.0]: draw_rect(Rect2(x, z.position.y, 12, 32), Color("8a8fb0"))
	draw_rect(Rect2(z.get_center().x - 13.0, z.position.y + 6.0, 26, 24), Color("edb952"))
	draw_rect(Rect2(z.get_center().x - 3.0, z.position.y + 14.0, 6, 10), Color("7a5038"))

func vang(l: LetterDier, naar: Vector2) -> void:
	_weg = true
	l.gloeit = true
	if Hoofd.rust: return
	var t := create_tween().set_parallel()
	for q in letters: if q != l: t.tween_property(q, "modulate:a", 0.0, 0.3)
	t.tween_property(l, "global_position", naar - l.size * 0.5, 0.6).set_trans(Tween.TRANS_BACK)
	t.tween_property(l, "rotation", 0.0, 0.4)
	await t.finished
