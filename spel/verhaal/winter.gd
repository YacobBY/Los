# SPDX-License-Identifier: GPL-3.0-or-later
class_name Winter
extends RefCounted
## Wat hoofdstukje 6 tot en met 10 delen: ze spelen bijna allemaal op het plein, met dezelfde spullen (beeld/winter.json). Een hoofdstukje begint met `extends Winter`.
##   _zet("das", "das", Vector2(216, 224), 0)       een dier op een punt van het beeld (kunstpixels)        await _ga("das", Vector2(...), 3)      het loopt erheen
##   _plaat("wortel", Vector2(150, 190))             een los plaatje op de plek, te tikken als "wortel"
var r: Regie
var p := {}                             ## plekken/<plek>/<plek>.json: de punten, in kunstpixels

func _punt(naam: String) -> Vector2: return Vector2(p[naam][0], p[naam][1])
func _vak(naam: String) -> Rect2: return Rect2(p[naam][0], p[naam][1], p[naam][2], p[naam][3])
func _voxel(px: Vector2) -> Vector2: return Platen.van_plek(r.wereld.plek, px)
func _dier(id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

func _zet(id: String, plaat: String, px: Vector2, kijkt := 0, houding := "") -> Node2D:
	if not r.op_plek(): return null
	var v := _voxel(px)
	return r.wereld.zet_dier({"id": id, "plaat": plaat, "x": v.x, "z": v.y, "kijkt": kijkt, "houding": houding})

func _ga(id: String, px: Variant, kijkt := -1) -> void:
	var n := _dier(id)
	if n == null: return
	var weg := PackedVector2Array()
	for q: Vector2 in (px if px is Array else [px]): weg.append(_voxel(q))
	await n.ga(weg)
	if kijkt >= 0 and is_instance_valid(n): n.draai(kijkt)

func _plaat(naam: String, px: Vector2, z := 0, id := "") -> Sprite2D:
	if not r.op_plek(): return null
	return r.zet_erbij(id if id != "" else naam, Regie.plaatje("winter", naam), px, Rect2(), z) as Sprite2D

## Een plaatje vliegt met een boog van hier naar daar.
func _vlieg(s: Node2D, naar: Vector2, tijd := 0.6, hoog := 30.0, keer := 0.0) -> void:
	if s == null or not is_instance_valid(s): return
	if Hoofd.rust:
		s.position = naar
		return
	var van := s.position
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void:
		s.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * hoog)
		s.rotation = keer * TAU * g, 0.0, 1.0, tijd).set_trans(Tween.TRANS_SINE)
	await t.finished

func _later(s: float, f: Callable) -> void:
	await r.pauze(s)
	if r.op_plek(): f.call()

## Het plein zoals het in elk hoofdstukje staat: wat er nu niet hoort is weg, en het eerste vel hangt op het aanplakbord.
func _plein(weg: Array) -> void:
	Geluid.sfeer("sneeuw")
	r.wereld.deeltjes().winter = true
	for d: String in weg: r.wereld.toon_ding(d, false)
	for d: String in ["vlokken", "klokken"]: if not r.wereld.ding(d).is_empty(): r.wereld.ding(d)["s"].z_index = r.wereld.ding("bord1")["s"].z_index - 6      # wat er valt blijft achter de borden: een vlok op een letter, en er staat iets anders
	r.wereld.zet_beeld("slinger", "slinger#uit")
	r.aanwijs["lantaarn"] = _vak("lantaarn")
	r.aanwijs["toren"] = _vak("toren")
	r.aanwijs["plein"] = _vak("plein")
	r.aanwijs["slinger"] = _vak("slinger")
	_hang_blad("bord1", ["een beest", "op het", "plein."])

func _hang_blad(bord: String, regels: Array) -> Blad:
	var b := Blad.maak(regels)
	r.zet_erbij(bord, b, _punt(bord), Rect2(-b.maat() * 0.5, b.maat()), r.wereld.ding(bord)["s"].z_index + 1)
	return b

## Na een tik staat Kat bij waar het kind op tikte. Gaat daar iets gebeuren, dan lopen Kat en Punt weer naar voren.
func _naar_huis() -> void:
	_ga("speler", _thuis("speler"), 0)
	_ga("maatje", _thuis("maatje"), 3)

## De grote klok slaat: BONG. De sneeuw trilt van de daken.
func _bong(db := 0.0) -> void:
	r.hoor("bong", db)
	if not r.op_plek(): return
	r.wereld.beef(Vector2(1, 1), 0.5)
	for q: Vector2 in [Vector2(60, 110), Vector2(200, 112), Vector2(125, 60)]: r.wereld.deeltjes().strooi("sneeuw", q, 5, 16.0)

## Een wolkje met een klank erin, boven in de toren of boven een dier: "oe?" Kort, en in letters die een kind zelf kan lezen.
class Wolkje extends Node2D:
	var tekst := ""
	var _t := 0.0
	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		z_index = 3200
	func _process(delta: float) -> void:
		_t += delta
		if _t > 2.2 or Hoofd.rust: queue_free()
		queue_redraw()
	func _draw() -> void:
		var g := minf(1.0, _t * 6.0) * clampf((2.2 - _t) * 4.0, 0.0, 1.0)
		var b := Stijl.LEES_VET.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 12.0
		draw_set_transform(Vector2(0, -2.0 * sin(_t * 3.0)), 0.0, Vector2(g, g))
		var v := StyleBoxFlat.new()
		v.bg_color = Color("fffaf0")
		v.border_color = Color("6b5876")
		v.set_border_width_all(1)
		v.set_corner_radius_all(9)
		v.anti_aliasing = false
		draw_colored_polygon(PackedVector2Array([Vector2(-4, -6), Vector2(5, -6), Vector2(-2, 2)]), Color("6b5876"))
		draw_style_box(v, Rect2(-b * 0.5, -26, b, 21))
		draw_string(Stijl.LEES_VET, Vector2(-b * 0.5 + 6.0, -10), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("4b3f52"))

## Het beest zegt zacht "oe": een geluid, geen woord. `waar` = waar het wolkje hangt. `zolang` = wat er klinkt zolang er geen opname is.
func _oe(id: String, waar: Vector2, zolang := "oe") -> void:
	if not r.op_plek(): return
	var w := Wolkje.new()
	w.tekst = Zinnen.tekst(id).to_lower().trim_suffix(".")
	w.position = waar
	r.wereld.toneel().add_child(w)
	if ResourceLoader.exists("res://stem/nl/%s.ogg" % id): await r._klink("nl/" + id)
	else:
		r.hoor(zolang)
		await r.pauze(1.2 if zolang == "oe" else 0.5)

## Koe met haar koksmuts, en haar lepel in haar bek.
func _koe(px: Vector2, kijkt := 0) -> Node2D:
	var k := _zet("koe", "koe", px, kijkt)
	if k == null: return null
	Draagt.op(k, "koksmuts", "kop", Vector2(-1, 3))
	return k

## Zij loopt, en haar kar rolt voor haar uit of achter haar aan: `af` = waar de kar staat, vanaf haar voet.
func _rij_kar(naar: Vector2, af: Vector2, kijkt := -1) -> void:
	var k := _dier("koe")
	if k == null: return
	r.hoor("kar_kraakt")
	_ga("koe", naar, kijkt)
	while r.op_plek() and is_instance_valid(k) and k.loopt():
		_kar_op(k.voet() + af + Vector2(0, -absf(sin(Time.get_ticks_msec() * 0.016)) * 1.2))
		await r.get_tree().process_frame
	if r.op_plek(): _kar_op(naar + af)

## De kar met wat erop ligt.
func _kar_op(px: Vector2) -> void:
	for q: Array in [["kar", Vector2.ZERO, 0], ["karpan", Vector2(-12, -36), 1], ["karpen", Vector2(20, -37), 1], ["karsoep", Vector2(2, -36), 1]]:
		if not r.eigen.has(q[0]) or not is_instance_valid(r.eigen[q[0]]): continue
		r.eigen[q[0]].position = (px + q[1]).round()
		r.eigen[q[0]].z_index = r.wereld.laag(px) + q[2]
	for q: Array in [["karpan", Vector2(-19, -18)], ["karpen", Vector2(19, -18)]]: if r.borden.has(q[0]): r.borden[q[0]].position = px + q[1]

## Een staplek van de plek, in kunstpixels.
func _thuis(staplek: String) -> Vector2:
	if not r.op_plek(): return Vector2.ZERO                 # het kind ging net terug naar het beginscherm
	var v: Vector2 = r.wereld.staplek(staplek)
	return Platen.op_plek(r.wereld.plek, v.x, v.y)
