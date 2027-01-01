# SPDX-License-Identifier: GPL-3.0-or-later
class_name Lente
extends Winter
## Wat hoofdstukje 11 tot en met 15 delen, naast alles van Winter: de spullen van de lente (beeld/los_spul3.json, getekend in de Leesreeks), een letter die aan komt waaien, en wie er giechelt.
##   _spul("hoed#0", Vector2(150, 200), 0, "hoed")      een los plaatje op de plek          _lus(s, "vlieg", 2, 120)     dat zijn beeldjes afspeelt

func _spul(naam: String, px: Vector2, z := 0, id := "") -> Sprite2D:
	if not r.op_plek(): return null
	return r.zet_erbij(id if id != "" else naam.get_slice("#", 0), Regie.plaatje("los_spul3", naam), px, Rect2(), z) as Sprite2D

func _beeld(s: Sprite2D, naam: String, vel := "los_spul3") -> void:
	if s == null or not is_instance_valid(s) or not Platen.heeft(vel, naam): return
	var q := Platen.plaat(vel, naam)
	s.texture = q.tex
	s.offset = q.schuif

## Zijn beeldjes een voor een, zolang het er is. `keer` = zoveel rondjes; 0 = het blijft doorgaan.
func _lus(s: Sprite2D, naam: String, n: int, ms: float, keer := 0) -> void:
	var i := 0
	while is_instance_valid(s) and r.op_plek() and not Hoofd.rust and (keer == 0 or i < n * keer):
		_beeld(s, "%s#%d" % [naam, i % n])
		i += 1
		await r.pauze(ms / 1000.0)

func _lente(weg: Array, geluid := "wind") -> void:
	Geluid.sfeer(geluid)
	PratendPortret.kleed("vos", "vos@hoed")
	PratendPortret.kleed("das", "das@bril")
	for d: String in weg: r.wereld.toon_ding(d, false)

## Op een liggend tablet past de molen niet in zijn geheel in beeld. Kijk dan omhoog, naar het bord op het dak, of naar de grond, waar iedereen staat. Op een telefoon zie je alles, en verandert er niets.
func _kijk_op() -> void: if r.op_plek(): r.wereld.kijk_omhoog(true, true, 20.0)
func _kijk_neer() -> void: if r.op_plek(): r.wereld.kijk_omhoog(true, true, 360.0)

## Een vlaag wind, met een giechel erin. Je ziet niemand.
func _vlaag(hard := 1.0) -> void:
	r.hoor("windvlaag", -3.0 + 5.0 * hard)
	if r.op_plek(): r.wereld.waai(hard)
	await r.pauze(0.35)
	r.hoor("giechel", 2.0)

## Een losse letter vliegt van hier naar daar, en tolt om zijn as.
func _letter(k: String, van: Vector2, naar: Vector2, s := 0.9) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var l := Label.new()
	l.text = k
	l.add_theme_font_override("font", Stijl.LEES_VET)
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Stijl.INKT)
	l.z_index = 3200
	l.pivot_offset = Vector2(7, 13)
	l.position = van - Vector2(7, 13)
	r.wereld.toneel().add_child(l)
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position", naar - Vector2(7, 13), s).set_trans(Tween.TRANS_QUAD)
	t.tween_property(l, "rotation", TAU, s)
	await t.finished
	if is_instance_valid(l): l.queue_free()

## Hier kunnen letters zich verstoppen (punten in kunstpixels: midden op de bovenrand van elk ding).
func _schuil() -> Array: return p["schuil"].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))

## Een dier op een plaats die hoger is dan de grond (een nest, een paal, een wagon): zo ver naar voren als `z`.
func _zet_op(id: String, plaat: String, px: Vector2, kijkt: int, z: int, houding := "") -> Node2D:
	var n := _zet(id, plaat, px, kijkt, houding)
	if n != null: n.z_index = z
	return n

## Hij springt of fladdert met een boog naar een punt, en blijft daar.
func _hop(id: String, naar: Vector2, z := 0, hoog := 24.0, s := 0.45) -> void:
	var n := _dier(id)
	if n == null: return
	n.kijk_naar(naar)
	if z != 0: n.z_index = maxi(z, n.z_index)
	if not Hoofd.rust:
		var van: Vector2 = n.position
		var t := n.create_tween()
		t.tween_method(func(g: float) -> void: n.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * hoog), 0.0, 1.0, s)
		await t.finished
	if not is_instance_valid(n): return
	n.position = naar
	if z != 0: n.z_index = z
