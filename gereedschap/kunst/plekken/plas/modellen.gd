# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/plas/leven.gd"
## Wat alleen op de plas staat: de boom die drijft waar de boot hoort, de tak die een zak hoort te zijn, en de kaas die erin zit. (Het kleine leven, zoals de eend, staat in leven.gd.)
const Bomen := preload("res://voorwerpen/bomen.gd")

static func tabel() -> Dictionary:
	return super().merged({"drijfboom": drijfboom, "tak": tak, "zak": zak, "kaasje": kaasje})

## Een boompje dat rechtop in het water drijft, met zijn voet in een kluit gras.
static func drijfboom(p := {}) -> Array:
	var v: Array = Natuur.loofboom({"maat": 0.62, "zaad": 8, "kleur": p.get("kleur", "groen")})
	for q in v: q["y"] += 3
	Vorm.ell(v, 0, 1.5, 0, 10.0, 3.6, 7.0, Palet.GRAS[2], {"e": 2.6, "ymin": 0})
	Vorm.ell(v, 0, 0.6, 0, 10.6, 2.0, 7.6, Palet.HOUT[4], {"e": 2.6, "ymin": 0})
	return v

## Een kale tak op de planken, met nog een blaadje eraan.
static func tak(_p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(-9, 1, 2), Vector3(9, 3, -2), 1.3, Palet.HOUT[4])
	Vorm.tak(v, Vector3(-2, 2, 0), Vector3(3, 9, 4), 0.9, Palet.HOUT[4])
	Vorm.tak(v, Vector3(3, 2, 0), Vector3(9, 8, -5), 0.8, Palet.HOUT[5])
	Vorm.ell(v, 4, 10, 4, 2.0, 1.4, 1.6, Palet.HERFST[1])
	Vorm.ell(v, 10, 9, -5, 1.8, 1.3, 1.5, Palet.HERFST[2])
	return v

## Een bolle bruine zak met een touwtje erom.
static func zak(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4.5, 0, 7.4, 5.4, 6.4, Palet.GEEL[4], {"e": 2.3, "ymin": 0})
	Vorm.ell(v, 0, 9.0, 0, 4.6, 3.0, 4.0, Palet.GEEL[4], {"e": 2.0})
	Vorm.cil(v, 0, 11, 0, 3.0, 2, Palet.ROOD[2])
	Vorm.ell(v, 0, 14.6, 0, 5.2, 2.0, 4.6, Palet.GEEL[3], {"e": 2.2})
	Vorm.ell(v, 0, 16.0, 0, 3.4, 1.0, 2.8, Palet.HOUT[5], {"e": 2.2})
	Vorm.bx(v, 3, 7, 3, 1, 5, 1, Palet.ROOD[2])
	return v

static func kaasje(_p := {}) -> Array:
	var v: Array = []
	for x in range(-5, 6):
		for z in range(-4, 5):
			if x + z * 1.2 > 5.5: continue
			for y in range(0, 6): v.append({"x": x, "y": y, "z": z, "k": Palet.GEEL[1] if y == 5 else Palet.GEEL[2] if (x * 7 + y * 5 + z * 3) % 11 > 1 else Palet.GEEL[3]})
	return v
