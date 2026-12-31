# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kleine leven langs de weg: de kip, het roodborstje op het hek, de vogelverschrikker en de molen in de verte. `beeld` kiest het beeldje.
const Vorm := preload("res://kern/vorm.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")
const Erf := preload("res://voorwerpen/erf.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const OOG := Color("#4A3F47")

## Leeft of draait: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["kip", "vogeltje", "stroman", "molen"]

static func tabel() -> Dictionary:
	return {"kip": kip, "vogeltje": vogeltje, "stroman": stroman, "molen": molen}

## Een witte kip. 0 staat, 1 pikt, 2 fladdert, 3 schudt haar veren op, 4 naast het ei dat ze net gelegd heeft.
static func kip(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var w: Array = Palet.WITHOUT
	var y := 5 if k == 2 else 2
	for z in [-1, 1]:
		Vorm.bx(v, 0, y - 2, z, 1, 3, 1, Palet.GEEL[3])
		Vorm.bx(v, 1, y - 2, z, 1, 1, 1, Palet.GEEL[3])
	var dik := 0.5 if k == 3 else 0.0
	Vorm.ell(v, 0, y + 2.6, 0, 4.4 + dik, 2.9 + dik, 3.1 + dik, w[0], {"e": 2.3})
	Vorm.bx(v, -5, y + 4, -1, 2, 3, 2, w[1])
	Vorm.bx(v, -6, y + 6, -1, 2, 2, 2, w[2])
	for z in [-3.4 - dik, 3.4 + dik]:
		if k == 2:
			for j in 4: Vorm.bx(v, -2, y + 3 + j, z + signf(z) * j, 4 - j / 2, 1, 1, w[2 if j % 2 else 1])
		else: Vorm.ell(v, -0.8, y + 2.8, z, 2.8, 1.7, 0.8, w[2], {"e": 2.4})
	var kx := 4 if k != 1 else 6
	var ky := y + 5 if k != 1 else y
	if k != 1: Vorm.bx(v, 2, y + 4, -1, 3, 3, 3, w[0])
	else: Vorm.bx(v, 4, y + 1, -1, 2, 3, 3, w[0])
	var n := v.size()
	Vorm.ell(v, kx, ky + 2, 0, 1.9, 2.0, 1.8, w[0], {"e": 2.6})
	Vorm.oog(v, ky + 2, 1, 1, OOG, n)
	Vorm.oog(v, ky + 2, -1, 1, OOG, n)
	Vorm.bx(v, kx + 2, ky + 1, 0, 2, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, kx + 1, ky, 0, 1, 1, 1, Palet.ROOD[2])
	Vorm.bx(v, kx - 1, ky + 4, 0, 3, 1, 1, Palet.ROOD[2])
	Vorm.bx(v, kx - 1, ky + 5, 0, 1, 1, 1, Palet.ROOD[2])
	Vorm.bx(v, kx + 1, ky + 5, 0, 1, 1, 1, Palet.ROOD[2])
	if k == 4: Vorm.ell(v, -4, 1.6, 6, 1.9, 2.1, 1.6, Palet.PLEISTER[1], {"e": 2.2, "ymin": 0})
	return v

## Een roodborstje. 0 zit, 1 zingt, 2 en 3 vliegt even op.
static func vogeltje(p := {}) -> Art.Plaat:
	var kl := {"n": Palet.HOUT[5], "b": Palet.HOUT[3], "d": Palet.HOUT[4], "o": Palet.HERFST[2], "O": Palet.HERFST[3], "w": Palet.WITHOUT[0], "W": Palet.WITHOUT[2], "k": OOG, "y": Palet.HOUT[6]}
	return [Teken.vel([
			"......nnnn...", ".....nbbbbn..", ".....nbkoony.", "....nbbooon..", "...nbbboooon.", "..nbddbooOn..", ".nbdddbwwWn..", "nbdnnbwwWn...", "nn...nnnn....", "......y.y...."], kl, -7, -9),
		Teken.vel([
			".......nnn.y.", "......nbbbny.", ".....nbbkoo..", "....nbboooony", "...nbbbooooon", "..nbddboooOn.", ".nbdddbwwwWn.", "nbdnnbwwwWn..", "nn...nnnnn...", "......y.y...."], kl, -7, -9),
		Teken.vel([
			"..nn....nn....", ".nbdn..ndbn...", ".nbddnnddbnn..", "..nbbbbbbbkon.", "...nbbbboooony", "..nbbboooooon.", ".nbdnwwwwWnn..", "nbdn.nnnnn....", "nn............"], kl, -7, -21),
		Teken.vel([
			"..............", "......nnnn....", "..nnnnbbbkon..", "nnbbbbbboooony", "nbdnnbbooooon.", "nn.nbdwwwwWn..", "..nbddnnnnn...", "..nbdn........", "...nn........."], kl, -7, -21)][k_(p)]

static func k_(p: Dictionary) -> int: return int(p.get("beeld", 0)) % 4

## De gewone vogelverschrikker van het erf, twee maten kleiner: hij staat verder weg. 1 zwaait met zijn hoed.
static func stroman(p := {}) -> Array:
	var v: Array = Maat.bouw(Maat.bouw(Erf.vogelverschrikker(p), Maat.om_nul()), Maat.om_nul())
	for z in [0, 3]: Vorm.oog(v, 17, z, 1, OOG)                     # op deze maat vallen zijn ogen en zijn mond weg
	for z in [1, 2]: Vorm.oog(v, 15, z, 1, Palet.ROOD[3])
	return v

## De molen van het dorp, van ver. 0 tot 5: de wieken draaien een kwart rond. Naar de molen van de viersprong in Leesspel.
static func molen(p := {}) -> Art.Plaat:
	var t := Penseel.new(72, 76)
	t.schuif = Vector2(36, 64)
	var muur := [Color("#FBE6D2"), Color("#F2D3BC"), Color("#E6BEA8"), Color("#D3A496"), Color("#B98A86")]
	t.vh([[-10, 4], [10, 4], [6, -27], [-6, -27]], muur, {"toon": 1})
	t.vh([[-10, 4], [-3, 4], [-3, -27], [-6, -27]], muur, {"toon": 3, "lijn": false, "glad": true})
	t.bk(-12, -10, 12, -7.5, Palet.HOUT, {"toon": 2})
	t.bk(1, -21, 4, -17, Palet.BLAUW, {"toon": 3, "lijn": false})
	t.bk(-1, -4, 4, 4, Palet.MINT, {"toon": 4, "lijn": false})
	t.vh([[-8, -26], [8, -26], [5, -33], [0, -36], [-5, -33]], Palet.DAKPAN, {"toon": 1})
	var naaf := Vector2(0, -29)
	for i in 4:
		var g := deg_to_rad(i * 90.0 + int(p.get("beeld", 0)) * 15.0 + 12.0)
		var d := Vector2(cos(g), sin(g))
		var n := Vector2(-d.y, d.x)
		var h := func(u: float, w: float) -> Array:
			var q := naaf + d * u + n * w
			return [q.x, q.y]
		t.vh([h.call(6, 0), h.call(25, 0), h.call(25, 5.5), h.call(6, 5)], Palet.WITHOUT, {"toon": 0})
		t.st([h.call(0, 0), h.call(26, 0)], 1.6, Palet.HOUT, {"toon": 4, "lijn": false})
		for u in [12, 18]: t.st([h.call(u, 0), h.call(u, 5)], 0.9, Palet.HOUT, {"toon": 2, "lijn": false})
	t.ov(0, -29, 2.0, 2.0, Palet.HOUT, {"toon": 4})
	var img := t.klaar()
	img = img.get_region(Rect2i(0, 0, 72, 67))
	return Art.Plaat.new(img, -36, -64)
