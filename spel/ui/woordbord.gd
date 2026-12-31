# SPDX-License-Identifier: GPL-3.0-or-later
class_name WoordBord
extends Control
## Een houten bord met een woord in losse blokjes, een per klank (b - oo - m). Van dichtbij, om te lezen, en om een letter los te halen en een nieuwe vast te zetten.
##   var b := WoordBord.new(); add_child(b); b.size = Vector2(320, 150); b.zet("boom")
##   b.licht_op(1)            dit blokje licht op (-1 = geen)      await b.golf()       alle blokjes een voor een, en dan samen
##   b.wiebel(2)              dit blokje zit los                    b.haal_weg(2)        weg: er blijft een gat
##   b.vak(2)                 waar het zit, op het scherm           b.zet_vast(2, "t")   hier zit nu een gouden t
##   b.wijs = 0.0 .. 1.0      zo ver is het kind met zijn vinger (vingerlezen); b.gelezen = true: het hele woord is blauw
signal getikt(blokje: int)
signal uitgeveegd()                     ## vingerlezen: de vinger ging van het eerste blokje naar het laatste

const HOUT := Color("d0a87a")
const HOUT_LICHT := Color("e2c094")
const HOUT_DIEP := Color("9a7450")
const NERF := Color("b98f62")
const BLOK := Color("fffaf0")
const BLOK_AAN := Color("ffe28f")
const GAT := Color("7a5b45")
const GOUD := Color("e08a1e")

var woord := ""
var klanken := PackedStringArray()
var stand: Array[String] = []           ## per blokje: "vast", "los", "gat" of "goud"
var aan := -1
var gelezen := false:
	set(w):
		gelezen = w
		queue_redraw()
var wijs := 0.0:
	set(w):
		wijs = clampf(w, 0.0, 1.0)
		queue_redraw()
var tikbaar := true
var _t := 0.0
var _groot := -1                       ## dit blokje laat nog even de hoofdletter zien
var _krimp := 0.0:
	set(w):
		_krimp = w
		queue_redraw()
var _hup: Array[float] = []             ## per blokje: zo hoog hupt het nu

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func zet(woord_: String) -> void:
	woord = woord_
	klanken = Klanken.van(woord_)
	stand.clear()
	_hup.clear()
	for k in klanken:
		stand.append("vast")
		_hup.append(0.0)
	aan = -1
	gelezen = false
	wijs = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	if "los" in stand or "gat" in stand: queue_redraw()

func maat() -> int: return int(minf(size.y * 0.62, (size.x - 44.0) / maxf(1.6, 0.62 * woord.length() + 0.18 * klanken.size())))

## De blokjes, in dit vlak: elk zo breed als zijn letters.
func _blokken() -> Array[Rect2]:
	var m := maat()
	var breed: Array[float] = []
	var som := 0.0
	for k in klanken:
		var b := maxf(m * 0.62, Stijl.LEES.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x + m * 0.22)
		breed.append(b)
		som += b
	var tussen := m * 0.08
	som += tussen * (klanken.size() - 1)
	var x := (size.x - som) * 0.5
	var hoog := m * 1.22
	var uit: Array[Rect2] = []
	for b in breed:
		uit.append(Rect2(x, (size.y - hoog) * 0.5 + 3.0, b, hoog))
		x += b + tussen
	return uit

func vak(i: int) -> Rect2:
	var r := _blokken()[i]
	return get_global_transform() * r

func licht_op(i: int) -> void:
	aan = i
	if i >= 0 and i < _hup.size() and not Hoofd.rust:
		var t := create_tween()
		t.tween_method(_zet_hup.bind(i), 0.0, 1.0, 0.1)
		t.tween_method(_zet_hup.bind(i), 1.0, 0.0, 0.16)
	queue_redraw()
func _zet_hup(w: float, i: int) -> void:
	if i < _hup.size(): _hup[i] = w
	queue_redraw()

func wiebel(i: int) -> void:
	stand[i] = "los"
	queue_redraw()
func haal_weg(i: int) -> void:
	stand[i] = "gat"
	queue_redraw()
## `eerst_groot`: het kind schreef hem als hoofdletter. Die staat er even, en krimpt dan tot de kleine letter die je leest.
func zet_vast(i: int, klank: String, eerst_groot := false) -> void:
	if eerst_groot and not Hoofd.rust:
		_groot = i
		var t := create_tween()
		t.tween_interval(0.7)
		t.tween_property(self, "_krimp", 1.0, 0.3).from(0.0)
		t.tween_callback(func() -> void: _groot = -1)
	klanken[i] = klank
	woord = "".join(klanken)
	stand[i] = "goud"
	licht_op(i)

## Een tik is hulp. Met `veegt` leest het kind met zijn vinger: van het eerste blokje naar het laatste, en elk blokje licht op als de vinger er is.
var veegt := false
var _vinger := false
var _begin := Vector2.ZERO
func _gui_input(e: InputEvent) -> void:
	if not tikbaar or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed:
			_vinger = true
			_begin = e.position
		elif _vinger:
			_vinger = false
			if _begin.distance_to(e.position) < 14.0: getikt.emit(_welk(e.position))
	elif _vinger and veegt and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		accept_event()
		var i := _welk(e.position)
		var klaar_tot := int(wijs * klanken.size() + 0.01)
		if i != klaar_tot or _begin.distance_to(e.position) < 14.0: return
		wijs = float(i + 1) / klanken.size()
		licht_op(i)
		Geluid.toon("tinkel", [0, 4, 7, 12][mini(i, 3)], -12.0)
		if i == klanken.size() - 1: uitgeveegd.emit()

func _welk(p: Vector2) -> int:
	var b := _blokken()
	for i in b.size(): if b[i].grow(6.0).has_point(p): return i
	return -1

func _draw() -> void:
	var p := PixelVak.PX
	var r := Rect2(Vector2.ZERO, size)
	for x: float in [size.x * 0.18, size.x * 0.82]:                # de touwtjes waar het aan hangt
		draw_rect(Rect2(roundf(x), -34.0, 3.0, 40.0), Color("8d6752"))
		draw_rect(Rect2(roundf(x) + 1.0, -34.0, 1.0, 40.0), Color("c9a184"))
	draw_rect(r.grow(p * 2.0), HOUT_DIEP)
	draw_rect(r, HOUT)
	draw_rect(Rect2(r.position, Vector2(size.x, p * 2.0)), HOUT_LICHT)
	for i in 3: draw_rect(Rect2(p * 6.0 + i * 23.0, size.y * (0.22 + 0.29 * i), size.x - 40.0 - i * 41.0, p), NERF)
	for q: Vector2 in [Vector2(8, 8), Vector2(size.x - 14, 8), Vector2(8, size.y - 14), Vector2(size.x - 14, size.y - 14)]: draw_rect(Rect2(q, Vector2(6, 6)), HOUT_DIEP)
	var m := maat()
	var b := _blokken()
	for i in b.size():
		var v := b[i]
		if stand[i] == "gat":
			draw_rect(v, GAT)
			draw_rect(Rect2(v.position, Vector2(v.size.x, p * 2.0)), Color("5f473d"))
			if fmod(_t, 1.2) < 0.6 or Hoofd.rust: draw_rect(v.grow(-p * 2.0), Color(BLOK_AAN, 0.35), false, p * 1.5)
			continue
		v.position.y -= _hup[i] * 9.0
		if stand[i] == "los" and not Hoofd.rust: v.position += Vector2(sin(_t * 9.0) * 2.5, -4.0 + sin(_t * 7.0) * 2.0)
		var licht := i == aan
		draw_rect(v.grow(p), HOUT_DIEP)
		draw_rect(v, BLOK_AAN if licht else BLOK)
		draw_rect(Rect2(v.position + Vector2(0, v.size.y - p * 2.0), Vector2(v.size.x, p * 2.0)), Color("d9b985"))
		var las := gelezen or i < int(wijs * klanken.size() + 0.01)
		var kleur := Stijl.GELEZEN if las else GOUD if stand[i] == "goud" else Stijl.INKT
		var f := Stijl.LEES
		var groot := i == _groot and _krimp < 0.5
		var tekst := klanken[i].to_upper() if groot else klanken[i]
		var knijp := absf(1.0 - 2.0 * _krimp) if i == _groot else 1.0      # hij klapt om als een kaartje
		var maat_ := minf(1.0, (v.size.x - 6.0) / f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x) if groot else 1.0
		var b2 := f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x * maat_
		draw_set_transform(Vector2(v.get_center().x, v.position.y + v.size.y * 0.5 + m * 0.26), 0.0, Vector2(maxf(0.05, knijp) * maat_, maat_))
		draw_string(f, Vector2(-b2 * 0.5 / maat_, 0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m, kleur)
		draw_set_transform(Vector2.ZERO)
