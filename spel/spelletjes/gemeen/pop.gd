# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een dier of een ding in een spelletje. Zijn plaats is waar zijn voeten staan, in kunstpixels van het toneel; wat verder naar voren staat komt vanzelf voor.
##   var p := Pop.dier("vos", Vector2(60, 120), 3)     p.houding = "zit"      p.doe("juich", 900)      p.praat = true
##   var d := Pop.ding([Platen.ding("weg", "bus#0")], Vector2(90, 120))       d.wiebel()
##   await p.spring(Vector2(120, 90), 30.0)      p.komt_op()  = hij ploft erin       p.knip = 12  = zoveel kunstpixels van onderen zie je niet (hij zit in een pan)
const MS := {"praat": 170, "wuif": 190, "blij": 170, "juich": 160, "schrik": 110, "slaapt": 900, "hap": 200, "loop": 110, "sjok": 200, "kwispel": 150, "kraait": 100}
const SCHADUW := "res://spelletjes/gemeen/spullen"

var plaat := ""                         ## "vos", "poes@speler"; "" = een ding
var kijkt := 0                          ## 0 = naar rechts, 3 = naar links
var houding := ""
var praat := false
var knip := 0.0
var schaduw := true
var diep := 0.0                         ## zoveel verder naar voren getekend dan waar hij staat
var basis := 0                          ## komt bij de diepte: in een wereld die naar boven doorloopt is y kleiner dan nul
var hoog := 0.0                         ## zoveel kunstpixels boven de grond; de schaduw blijft liggen
var draai := 0.0
var rek := Vector2.ONE                  ## platgedrukt of uitgerekt, vanaf zijn voeten
var beelden: Array = []                 ## van een ding: een of meer platen
var ms := 200.0
var _doe := ""
var _doe_tot := 0.0
var _t := randf() * 6.0
var _wiebel := 0.0

static func dier(plaat_: String, waar: Vector2, kijkt_ := 0) -> Node2D:
	var p: Node2D = (load("res://spelletjes/gemeen/pop.gd") as GDScript).new()
	p.plaat = plaat_
	p.position = waar
	p.kijkt = kijkt_
	return p

static func ding(platen: Array, waar: Vector2, ms_ := 200.0) -> Node2D:
	var p: Node2D = (load("res://spelletjes/gemeen/pop.gd") as GDScript).new()
	p.beelden = platen.filter(func(q: Variant) -> bool: return q != null)
	p.position = waar
	p.ms = ms_
	return p

func doe(wat: String, duur_ms := 900) -> void:
	_doe = wat
	_doe_tot = _t + duur_ms / 1000.0

func wiebel() -> void: _wiebel = 0.6

func _nu() -> Platen.Plaat:
	if plaat == "": return beelden[int(_t * 1000.0 / ms) % beelden.size()] if not beelden.is_empty() else null
	var h := _doe if _t < _doe_tot else "praat" if praat and houding in ["", "zit"] else houding
	if h in ["", "rust"] and fmod(_t, 3.4) < 0.12: h = "knipper"
	var wie := "%s/%s" % [plaat, h]
	if h != "" and Platen.heeft("dieren", "%sA/%d" % [wie, kijkt]):
		return Platen.plaat("dieren", "%s%s/%d" % [wie, "AB"[int(_t * 1000.0 / MS.get(h, 200)) % 2], kijkt])
	return Platen.dier(plaat, h if h != "" else "rust", kijkt)

func maat() -> Vector2:
	var p := _nu()
	return p.maat() if p != null else Vector2(20, 20)

## Waar hij te zien is, in kunstpixels van het toneel.
func vlak() -> Rect2:
	var p := _nu()
	if p == null: return Rect2(position, Vector2.ZERO)
	return Rect2(position + Vector2(p.schuif.x * scale.x, p.schuif.y * scale.y - hoog), p.maat() * scale)

func _process(delta: float) -> void:
	_t += delta
	_wiebel = maxf(0.0, _wiebel - delta)
	z_index = clampi(int(position.y + diep) + basis, 0, 3900)
	queue_redraw()

func _draw() -> void:
	var p := _nu()
	if p == null: return
	if schaduw and knip <= 0.0:
		var s := Platen._plaat(SCHADUW, "schaduw")
		var b := clampf(p.maat().x * (0.72 if plaat != "" else 0.6), 14.0, 90.0) * (1.0 - clampf(hoog / 160.0, 0.0, 0.6))
		if s != null: draw_texture_rect(s.tex, Rect2(-b * 0.5, -b * 0.16, b, b * 0.38), false)
	var m := p.maat()
	var uit := Vector2(m.x, maxf(1.0, m.y - knip))
	draw_set_transform(Vector2(0, -hoog), draai + sin(_t * 34.0) * 0.16 * _wiebel / 0.6 * float(_wiebel > 0.0), rek)
	draw_texture_rect_region(p.tex.atlas, Rect2(p.schuif + Vector2(0, knip), uit), Rect2(p.tex.region.position, uit))
	draw_set_transform(Vector2.ZERO)

## Hij ploft erin: klein, te groot, goed.
func komt_op() -> void:
	if Hoofd.rust: return
	rek = Vector2(0.2, 0.2)
	create_tween().tween_property(self, "rek", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func spring(naar: Vector2, boog := 30.0, s := 0.45) -> void:
	if Hoofd.rust or not is_inside_tree():
		position = naar
		return
	var van := position
	if absf(naar.x - van.x) > 2.0: kijkt = 0 if naar.x > van.x else 3
	var t := create_tween()
	t.tween_property(self, "rek", Vector2(1.12, 0.84), 0.07)
	t.tween_property(self, "rek", Vector2(0.94, 1.1), 0.07)
	t.tween_method(func(g: float) -> void:
		position = van.lerp(naar, g)
		hoog = sin(g * PI) * boog, 0.0, 1.0, s)
	t.tween_property(self, "rek", Vector2(1.14, 0.82), 0.06)
	t.tween_property(self, "rek", Vector2.ONE, 0.12)
	await t.finished

func loop(naar: Vector2, per_s := 46.0) -> void:
	if Hoofd.rust or not is_inside_tree():
		position = naar
		return
	kijkt = 0 if naar.x > position.x else 3
	var was := houding
	houding = "loop"
	var t := create_tween()
	t.tween_property(self, "position", naar, maxf(0.1, position.distance_to(naar) / per_s))
	await t.finished
	houding = was
