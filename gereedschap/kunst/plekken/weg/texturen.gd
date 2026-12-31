# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het asfalt van de landweg: grijs met lapjes en spikkels, en langs allebei de kanten een onderbroken witte streep.
## De weg loopt langs x, van z = Z0 tot Z1 (plek.gd gebruikt dezelfde maten).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["asfalt"]
const STEMPELS := {}
const Z0 := 37
const Z1 := 65

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var rand := mini(p.y - Z0, Z1 - p.y)
	if rand in [3, 4] and posmod(p.x, 15) < 9:
		return Palet.WITHOUT[0] if Ruis.punt(px.x, px.y, zaad + 4) > 0.07 else Palet.STEEN[1]
	var c: Color = Palet.STEEN[2].lerp(Palet.STEEN[3], 0.55)
	var w := Ruis.wolk(p.x, p.y * 1.7, 17.0, zaad)
	if w > 0.60: c = Palet.STEEN[2].lerp(Palet.STEEN[3], 0.25)
	elif w < 0.36: c = Palet.STEEN[3]
	var r := Ruis.punt(px.x, px.y, zaad + 1)
	if r < 0.045: return Palet.STEEN[4].lerp(c, 0.45)
	if r > 0.955: return Palet.STEEN[1].lerp(c, 0.35)
	if rand < 1: return c.lerp(Palet.ZAND[3], 0.45)
	return c
