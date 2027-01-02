# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesKaart
extends PanelContainer
## Een zin om voor te lezen: groot, met kleine letters, en met een punt. Wat het oor hoort kleurt blauw. Op de punt zit Punt.
##   var k := LeesKaart.maak("ik ben kat.", 300)      k.zin.kleur(...)      k.tel_vinger(plek)  -> vingerlezen: veeg langs de woorden
##   k.woord_getikt(nr)                                 het kind wil hulp bij dit woord
signal woord_getikt(nr: int)
signal uitgeveegd()                     ## de vinger ging langs alle woorden
const PER_WOORD := 0.28                 ## s: vlugger dan dit kan niemand een woord lezen; zo is vegen lezen, en geen veeg
var zin: LeesZin
var veegt := false                      ## vingerlezen: er is geen oor, of het verstond het kind niet
var _vinger := false
var _begin := Vector2.ZERO
var _vorig := 0.0

static func maak(tekst: String, breed: float, maat := 38) -> LeesKaart:
	var k := LeesKaart.new()
	k.theme_type_variation = "Kaart"
	k.zin = LeesZin.maak(tekst, maat)
	k.zin.custom_minimum_size.x = breed - 28.0
	k.custom_minimum_size.x = breed
	k.add_child(k.zin)
	k.mouse_filter = Control.MOUSE_FILTER_STOP
	return k

func hoogte() -> float: return LeesZin.hoogte(zin.zin, zin.get_child(0).get_theme_font_size("font_size"), custom_minimum_size.x - 28.0) + 18.0
func aan_de_beurt(ja: bool) -> void: theme_type_variation = "KaartAan" if ja else "Kaart"

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	var p := Vector2.INF
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_vinger = true
			_begin = e.position
			p = e.position
		elif _vinger:
			_vinger = false
			var n := zin.woord_op(e.position - zin.position)
			if n >= 0 and _begin.distance_to(e.position) < 12.0: woord_getikt.emit(n)
			return
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _vinger: p = e.position
	if p == Vector2.INF: return
	accept_event()
	if veegt and p.distance_to(_begin) >= 12.0: _veeg(p)

## De vinger kleurt het volgende woord als hij erop ligt, een voor een, en niet vlugger dan je kunt lezen.
func _veeg(p: Vector2) -> void:
	var nu := Time.get_ticks_msec() / 1000.0
	var raak := zin.raak()
	var volgende := raak.find(false)
	if volgende < 0 or nu - _vorig < (0.0 if Hoofd.rust else PER_WOORD): return
	if zin.woord_op(p - zin.position) < volgende: return
	raak[volgende] = true
	_vorig = nu
	zin.kleur(raak)
	Geluid.toon("tinkel", [0, 2, 4, 7, 9][volgende % 5], -12.0)
	if not false in raak: uitgeveegd.emit()

## Midden van de punt aan het eind van de zin, op het scherm.
func punt() -> Vector2:
	var w: Label = zin.get_child(zin.get_child_count() - 1)
	if zin.zin.strip_edges().right(1) in [".", "!", "?"]: return w.global_position + Vector2(w.size.x - 4.0, w.size.y * 0.62)
	return Vector2(minf(w.global_position.x + w.size.x + 20.0, global_position.x + size.x - 22.0), w.global_position.y + w.size.y * 0.62)      # een los woord heeft geen punt (spoor): dan zit Punt erachter, en niet op de laatste letter
