# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er aan de lijn hangt, recht van voren: het reusachtige vest (rood gebreid, met een knoop: kern/dieren/beest@vest.gd trekt het later aan), de vent die een vest hoort te zijn,
## een bevroren sok, en de knijpers. Voetpunt van elke plaat: het punt op de lijn waar hij hangt.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Spul := preload("res://plekken/torenhal/spul.gd")
const R := preload("res://plekken/torenhal/rijen.gd")
const M := preload("maten.gd")

const WOL: Array = [Color("#F7A38E"), Color("#EC8271"), Color("#DF6A5B"), Color("#CF5148"), Color("#BC4440"), Color("#A4383B"), Color("#873038"), Color("#6A2A36"), Color("#502533"), Color("#3E202E")]
const BOORD: Array = [Color("#D9675C"), Color("#C4504B"), Color("#B04143"), Color("#9A373E"), Color("#842F3A"), Color("#6E2A36"), Color("#582633"), Color("#46222F")]
const STOF: Array = [Color("#FFF6E2"), Color("#FCE9CC"), Color("#F4D8B6"), Color("#E6C2A0"), Color("#CFA68C"), Color("#AF877A"), Color("#8D6A69"), Color("#6B5159")]
const BROEK: Array = [Color("#AFC6E6"), Color("#93AED6"), Color("#7C98C5"), Color("#6783B2"), Color("#556E9B"), Color("#465A82"), Color("#394868"), Color("#2F3A54")]
const SNOR: Array = [Color("#C48A5E"), Color("#A97049"), Color("#8D5A3E"), Color("#724737"), Color("#5A3833"), Color("#462D2E")]
const X := Color("#3F3340")
const B := 190
const H := 170
const C := Vector2(95, 62)                 ## hier ligt het voetpunt op het doek

static func _af(d: Doek) -> Art.Plaat:
	var q := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(q.img, q.dx - int(C.x), q.dy - int(C.y))

static func _in(p: PackedVector2Array, x: float, y: float) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x, y), p)

## Een stuk gebreid goed: `punten` om C heen, `zwaai` waait de onderkant opzij. rij en toon; `plooi` maakt zachte banen licht en donker; steken zijn kleine v'tjes.
static func _brei(d: Doek, punten: Array, rij: Array, toon: float, op := {}) -> void:
	var z: float = op.get("zwaai", 0.0)
	var p := PackedVector2Array()
	for q: Array in punten: p.append(C + Vector2(q[0] + _waai(q[1], z), q[1]))
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p: r = r.expand(q)
	d.vorm(Rect2i(r.grow(1.0)), rij, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5), func(x: int, y: int) -> float:
		var q := Vector2(x + 0.5, y + 0.5) - C
		var u := q.x - _waai(q.y, z)
		var t := toon
		if op.get("rib", false): return t + (1.1 if posmod(floori(u), 3) == 0 else 0.0)
		var steek := posmod(floori(u), 4)
		if (steek in [0, 3]) and posmod(y, 3) == 0 or (steek in [1, 2]) and posmod(y, 3) == 1: t += 0.55
		if op.has("baan") and posmod(floori(u / 8.0 + 100.0), 2) == 0: t -= 0.8
		t += 0.8 * sin(u * 0.17 + q.y * 0.02 + 0.7) * op.get("plooi", 1.0)
		for k: float in [-1.0, 1.0]:                          # waar de knijper hem vasthoudt trekt hij plooien
			if op.has("knijp"):
				var w := Vector2(u - k * M.KNIJP, q.y)
				if w.length() < 26.0 and w.y > 0.0 and absf(fposmod(w.angle() * 3.2, 1.0) - 0.5) < 0.16: t += 1.0 * (1.0 - w.length() / 26.0)
		return t, op.get("lijn", 2.2))

static func _waai(y: float, z: float) -> float: return z * pow(maxf(0.0, y) / 80.0, 1.3)

static func _draad(d: Doek, a: Vector2, naar: Array, rij: Array, toon: float) -> void:
	var w := a
	for q: Array in naar:
		d.streep(w, a + Vector2(q[0], q[1]), 1.3, rij, toon, 0.0)
		w = a + Vector2(q[0], q[1])

# ------------------------------------------------------------------ het vest

## Zo groot dat er een huis in past. 0 tot 3: hij schommelt.
static func vest(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var z: float = [0.0, 3.0, 0.0, -3.0][k]
	var d := Doek.new(B, H)
	# de binnenkant van de rug, in de hals
	_brei(d, [[-15, -2], [15, -2], [12, 14], [0, 26], [-12, 14]], BOORD, 4.2, {"plooi": 0.4, "zwaai": z})
	for s: float in [-1.0, 1.0]:                               # de mouwen hangen opzij
		_brei(d, [[s * 27, -1], [s * 38, 4], [s * 47, 18], [s * 59, 46], [s * 57.5, 53], [s * 46, 57], [s * 40, 52], [s * 33, 30]], WOL, 3.6 if s < 0.0 else 2.9, {"plooi": 0.5, "zwaai": z * 1.5})
		_brei(d, [[s * 59.5, 46], [s * 61, 55], [s * 47.5, 62], [s * 42.5, 54]], BOORD, 2.4 if s < 0.0 else 1.8, {"rib": true, "zwaai": z * 1.5})
	for s: float in [-1.0, 1.0]:                               # de twee panden
		_brei(d, [[0, 27], [s * 13, -2], [s * 29, -2], [s * 35, 6], [s * 36, 26], [s * 39, 52], [s * 42, 78], [0, 82]], WOL, 3.2 if s < 0.0 else 2.6, {"baan": true, "knijp": true, "zwaai": z})
	_brei(d, [[-42.5, 76], [0, 80], [42.5, 76], [43.5, 86], [0, 91], [-43.5, 86]], BOORD, 1.9, {"rib": true, "zwaai": z})
	for s: float in [-1.0, 1.0]:                               # de boord langs de hals
		_brei(d, [[s * 10, -2], [s * 15.5, -2], [s * 3.0, 29], [0, 32], [0, 24]], BOORD, 1.9, {"plooi": 0.0, "zwaai": z})
	_brei(d, [[-3, 27], [3.4, 27], [3.6, 90], [-3, 90]], BOORD, 1.7, {"plooi": 0.0, "zwaai": z})
	# er zit nog een knoop aan; van de andere twee is alleen het draadje over
	for y: float in [38.0, 70.0]: _draad(d, C + Vector2(0.5 + _waai(y, z), y), [[2, 2], [1, 5], [3, 7]], STOF, 1.0)
	var q := C + Vector2(0.4 + _waai(54.0, z), 54.0)
	d.ovaal(q.x, q.y, 6.2, 6.2, STOF, 1.4, 2.4)
	d.ovaal(q.x, q.y, 3.9, 3.9, STOF, 2.0, 0.0)
	for i: Vector2 in [Vector2(-1.6, -1.6), Vector2(1.4, -1.6), Vector2(-1.6, 1.4), Vector2(1.4, 1.4)]: d.zet(floori(q.x + i.x), floori(q.y + i.y), STOF, 5.5)
	return _af(d)

# ------------------------------------------------------------------ de vent

## Een platte man van stof, en hij is het er niet mee eens. 0 handen in de zij; 1 hij praat; 2 hij schudt zijn vuist; 3 praat en schudt; 4 is 0, met zijn benen de andere kant op.
static func vent(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var d := Doek.new(B, H)
	var z: float = [0.0, 1.0, -1.5, 1.5, 1.6][k]
	if k == 4: k = 0
	# zijn benen bungelen: ze zijn plat, met een naad langs de rand, en zijn schoenen wijzen omlaag
	for s: float in [-1.0, 1.0]:
		var w: float = z * (2.0 if s > 0.0 else 1.4)
		_lap(d, [[s * 9 + w, 71], [s * 20 + w, 70], [s * 23 + w * 1.6, 79], [s * 20 + w * 2.0, 90], [s * 15 + w * 2.2, 93], [s * 10 + w * 2.0, 88]], SNOR, 1.2 if s > 0.0 else 1.9, z)
		_lap(d, [[s * 1.0, 50], [s * 23, 49], [s * 22 + w * 0.5, 62], [s * 21.5 + w, 73], [s * 7 + w, 74.5], [s * 4 + w * 0.5, 62]], BROEK, 2.4 if s > 0.0 else 3.2, z)
	# armen: links in zijn zij, rechts ook, of met een vuist omhoog
	var armen := [[[-28, 6], [-47, 24], [-50, 30], [-29, 46], [-25, 37], [-36, 29], [-25, 20]], [[28, 6], [47, 24], [50, 30], [29, 46], [25, 37], [36, 29], [25, 20]]]
	if k >= 2: armen[1] = [[26, 4], [40, 10], [47, 4], [45, -22], [56, -24], [60, 6], [47, 24], [27, 20]]
	for i in 2: _brei(d, armen[i], WOL, 3.8 if i == 0 else 3.0, {"plooi": 0.4})
	for i in 2:
		var h := Vector2(-28, 41) if i == 0 else (Vector2(28, 41) if k < 2 else Vector2(51, -29))
		if i == 1 and k >= 2:
			d.ovaal(C.x + h.x, C.y + h.y, 9.0, 8.0, STOF, func(x: int, y: int) -> float: return 1.6 + (y - C.y - h.y) * 0.10, 2.0)
			for j in 3: d.streep(C + h + Vector2(-4.5 + j * 4.0, -4.5), C + h + Vector2(-5.0 + j * 4.0, 1.5), 1.2, STOF, 4.0, 0.0)
			d.ovaal(C.x + h.x - 5.0, C.y + h.y + 4.0, 4.0, 3.0, STOF, 1.2, 2.0)
		else: d.ovaal(C.x + h.x, C.y + h.y, 5.6, 5.0, STOF, 1.8, 2.2)
	# zijn lijf is het vest
	for s: float in [-1.0, 1.0]:
		_brei(d, [[0, 12], [s * 8, -2], [s * 24, -2], [s * 31, 7], [s * 28, 26], [s * 29, 48], [0, 50]], WOL, 3.2 if s < 0.0 else 2.6, {"baan": true, "knijp": true})
	_brei(d, [[-29.5, 46], [0, 48], [29.5, 46], [30, 55], [0, 58], [-30, 55]], BOORD, 1.9, {"rib": true})
	_lap(d, [[-9, -4], [9, -4], [0, 13]], STOF, 2.4, 0.0)
	for s: float in [-1.0, 1.0]: _brei(d, [[s * 6.5, -3], [s * 11.5, -3], [s * 2.6, 15], [0, 17], [0, 11]], BOORD, 1.9, {"plooi": 0.0})
	_brei(d, [[-2.4, 14], [2.8, 14], [2.8, 57], [-2.4, 57]], BOORD, 1.7, {"plooi": 0.0})
	d.ovaal(C.x + 0.4, C.y + 31.0, 5.0, 5.0, STOF, 1.4, 2.4)
	for i: Vector2 in [Vector2(-1.4, -1.4), Vector2(1.2, -1.4), Vector2(-1.4, 1.2), Vector2(1.2, 1.2)]: d.zet(floori(C.x + 0.4 + i.x), floori(C.y + 31.0 + i.y), STOF, 5.5)
	_kop(d, C + Vector2(0, -24 - (1 if k in [1, 3] else 0)), k)
	return _af(d)

## Een lap stof met een rijgdraad langs de rand.
static func _lap(d: Doek, punten: Array, rij: Array, toon: float, _z: float) -> void:
	var p := PackedVector2Array()
	for q: Array in punten: p.append(C + Vector2(q[0], q[1]))
	_vlak(d, p, rij, toon)

static func _vlak(d: Doek, p: PackedVector2Array, rij: Array, toon: float, naad := true) -> void:
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p: r = r.expand(q)
	d.vorm(Rect2i(r.grow(1.0)), rij, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5), func(x: int, y: int) -> float:
		var af := 99.0
		var m := Vector2(x + 0.5, y + 0.5)
		if naad:
			for i in p.size(): af = minf(af, m.distance_to(Geometry2D.get_closest_point_to_segment(m, p[i], p[(i + 1) % p.size()])))
			if af > 2.0 and af < 3.1 and posmod(x + y * 2, 5) < 3: return toon + 1.3
		return toon + (0.4 if Ruis.vlek(x, y, 9.0, 4) > 0.64 else 0.0), 2.0)

static func _kop(d: Doek, c: Vector2, k: int) -> void:
	for s: float in [-1.0, 1.0]: d.ovaal(c.x + s * 21.0, c.y + 3.0, 5.0, 6.0, STOF, 2.2 if s > 0.0 else 3.0, 2.0)      # oren
	var p := PackedVector2Array()
	for i in 28:
		var a := i * TAU / 28.0
		p.append(c + Vector2(cos(a) * 20.0, sin(a) * 19.5 if sin(a) < 0.0 else sin(a) * 21.0))
	_vlak(d, p, STOF, 1.0)
	for q: Array in [[-5, -19, -9, -26, -13, -27], [0, -20, 0, -28, 4, -30], [5, -19, 9, -26, 14, -26]]:                   # drie haren van wol
		d.streep(c + Vector2(q[0], q[1]), c + Vector2(q[2], q[3]), 2.0, SNOR, 1.6, 0.0)
		d.streep(c + Vector2(q[2], q[3]), c + Vector2(q[4], q[5]), 2.0, SNOR, 1.0, 0.0)
	var boos := 0.0 if k in [0, 1] else -1.5
	for s: float in [-1.0, 1.0]:
		var o := c + Vector2(s * 8.0, -2.0)
		d.ovaal(o.x, o.y, 5.2, 6.0, R.WIT, 0.0, 1.6)
		d.ovaal(o.x - s * 0.6 + 0.4, o.y + 1.4, 2.5, 3.2, [X], 0.0, 0.0)
		d.zet(floori(o.x + 1.0), floori(o.y - 0.5), R.WIT, 0.0)
		for j in 13:                                                       # bovenaan het oog valt een zwaar ooglid, en daarboven de wenkbrauw
			var bx := o.x - 6.0 + j
			var by := o.y - 6.6 + boos + (j if s > 0.0 else 12 - j) * -0.44 + 3.4
			for h in 4: d.zet(floori(bx), floori(by) + h - 1, SNOR, [1.2, 2.2, 2.8, 4.0][h])
		d.ovaal(c.x + s * 14.0, c.y + 7.5, 3.6, 2.4, [Color("#F2A79B")], 0.0, 0.0)
	d.ovaal(c.x, c.y + 4.6, 4.2, 3.6, [Color("#F7BBA6"), Color("#EE9F8C"), Color("#DD8577"), Color("#C06D66"), Color("#A05A59")], 1.2, 1.8)
	if k in [1, 3]:                                                         # hij praat: een grote open mond onder zijn snor
		d.ovaal(c.x, c.y + 14.5, 6.8, 5.6, [Color("#8A3644"), Color("#6E2B3B")], 0.0, 1.0)
		d.ovaal(c.x, c.y + 17.4, 4.0, 2.2, [Color("#E88A8C")], 0.0, 0.0)
	else: for j in 9: d.zet(floori(c.x) - 4 + j, floori(c.y) + 16 - (1 if j in [3, 4, 5] else 0), STOF, 6.4)
	for s: float in [-1.0, 1.0]:                                            # en de snor, van draadjes wol
		var s_ := PackedVector2Array()
		for q: Array in [[0, 7.4], [6, 7.0], [12, 9.4], [18, 6.6], [17, 12.0], [11, 14.6], [4, 13.4], [0, 11.6]]: s_.append(c + Vector2(q[0] * s, q[1]))
		var r := Rect2(s_[0], Vector2.ZERO)
		for q in s_: r = r.expand(q)
		d.vorm(Rect2i(r.grow(1.0)), SNOR, func(x: int, y: int) -> bool: return _in(s_, x + 0.5, y + 0.5), func(x: int, y: int) -> float: return 1.5 + (1.1 if posmod(floori(absf(x - c.x) + y * 1.6), 4) == 0 else 0.0), 1.6)

# ------------------------------------------------------------------ klein goed

## De twee knijpers waar hij aan hangt: groot, want hij is zwaar.
static func knijpers(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	for s: float in [-1.0, 1.0]: _knijper(d, C + Vector2(s * M.KNIJP, 1), s * 0.06, 1.0)
	return _af(d)

static func _knijper(d: Doek, c: Vector2, a: float, m: float) -> void:
	for s: float in [-1.0, 1.0]:
		var om := func(x: float, y: float) -> Vector2: return c + Vector2(x, y).rotated(a) * m
		d.streep(om.call(s * 2.4, -7.0), om.call(s * 1.5, 7.5), 3.4, R.HOUT, 1.4 if s > 0.0 else 2.4, 1.6)
	for j in 2: d.streep(c + Vector2(-3.6, -0.6 + j * 2.0) * m, c + Vector2(3.6, -1.0 + j * 2.0) * m, 1.1, R.IJZER, 1.4, 0.0)

## Een sok die stijf bevroren is: hij staat schuin in de wind en beweegt niet.
static func sok(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	var p := PackedVector2Array()
	for q: Array in [[-6, 0], [6, 1], [1, 21], [6, 25], [5, 31], [-3, 33], [-12, 28], [-10, 18]]: p.append(C + Vector2(q[0], q[1]))
	d.vorm(Rect2i(int(C.x) - 16, int(C.y) - 2, 30, 40), Palet.BLAUW, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5), func(x: int, y: int) -> float:
		var q := Vector2(x + 0.5, y + 0.5) - C
		return (0.8 if posmod(floori((q.y - q.x * 0.1) / 4.0), 2) else 2.6) + (0.9 if q.x < -4.0 - q.y * 0.1 else 0.0), 1.6)
	for q: Array in [[-10, 31, 6], [-5, 34, 9], [0, 33, 5], [4, 31, 7]]:            # ijspegels aan zijn tenen
		for j in int(q[2]): d.zet(int(C.x) + q[0], int(C.y) + q[1] + j, R.SNEEUW, 1.0 if j < q[2] - 2 else 0.0)
		for j in int(q[2]) - 3: d.zet(int(C.x) + q[0] + 1, int(C.y) + q[1] + j, R.SNEEUW, 3.0)
	_knijper(d, C + Vector2(0, 1), 0.04, 0.8)
	return _af(d)
