# SPDX-License-Identifier: GPL-3.0-or-later
class_name Draagt
extends Sprite2D
## Iets dat een dier op heeft of vasthoudt, en dat met hem meebeweegt: een koksmuts, een bril, een lepel in zijn bek. Waar zijn kop in elk beeldje zit staat in beeld/koppen.json
## (gereedschap/kunst/meetkop.py). Van achteren zie je het niet.
##   Draagt.op(r.wereld.dier("koe"), "koksmuts", "kop")          r.wereld.dier("koe") heeft er nu een kind bij dat zo heet
##   Draagt.af(r.wereld.dier("das"), "bil")
## `punt_`: kop, oog, bek, oor of rug, of "voet" voor een plaatje dat al op het hele dier past.
static var _koppen := {}
var _dier: Node2D
var _plaat: Platen.Plaat
var _punt := "kop"
var _erbij := Vector2.ZERO

static func op(dier: Node2D, naam: String, punt_ := "kop", erbij := Vector2.ZERO, laag_ := 1, vel := "winter") -> Draagt:
	if dier == null: return null
	af(dier, naam)
	var d := Draagt.new()
	d.name = naam
	d.centered = false
	d._dier = dier
	d._plaat = Platen.plaat(vel, naam)
	d._punt = punt_
	d._erbij = erbij
	d.z_index = laag_
	d.texture = d._plaat.tex
	dier.lijf().add_child(d)
	d._volg()
	return d

static func af(dier: Node2D, naam: String) -> void:
	if dier == null: return
	var d: Node = dier.lijf().get_node_or_null(naam)
	if d != null:
		d.name = naam + "_weg"
		d.queue_free()

## Waar dit punt van het dier nu zit, in kunstpixels van de plek.
static func waar(dier: Node2D, punt_ := "kop") -> Vector2: return dier.voet() + dier.lijf().position + _plek(dier, punt_)

static func _plek(dier: Node2D, punt_: String) -> Vector2:
	if punt_ == "voet": return Vector2.ZERO
	var a := Platen.anker("dieren", dier.atlas() + "/" + dier.beeld(), punt_, dier.kijkt)      # de dieren uit de Leesreeks weten zelf waar hun bek en hun rug zitten
	if a != Vector2.INF: return a
	if _koppen.is_empty(): _koppen = Platen._json("res://beeld/koppen.json")
	var k: Dictionary = _koppen.get(dier.atlas(), _koppen.get(dier.atlas().get_slice("@", 0), {}))
	if k.is_empty(): return Vector2(0, -36)
	var p: Array = k.get(punt_, k["kop"])
	var w: Array = k["weg"].get(dier.beeld(), [0, 0])
	return Vector2((p[0] + w[0]) * (1.0 if dier.kant() in [0, 1] else -1.0), p[1] + w[1])

func _process(_delta: float) -> void: _volg()

func _volg() -> void:
	var links: bool = _dier.kant() in [2, 3]
	visible = _dier.kant() in [0, 3] or _punt == "kop"
	flip_h = links
	offset = Vector2(-_plaat.schuif.x - _plaat.maat().x, _plaat.schuif.y) if links else _plaat.schuif
	position = _plek(_dier, _punt) + Vector2(_erbij.x * (-1.0 if links else 1.0), _erbij.y)
	material = _dier.lijf().material
