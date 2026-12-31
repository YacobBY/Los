# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/weg/leven.gd"
## Wat er op de weg en bij de halte staat: het bosje dat een bus hoort te zijn, de bus, de tas die een jas hoort te zijn, de mat, en de vijf
## dingen waar een letter achter weg kan kruipen. (Het kleine leven, zoals de kip, staat in leven.gd.)
## De bus en het bosje hebben hun schaduw in hun eigen plaat: gaat de bus weg, dan gaat zijn schaduw mee.
const Bomen := preload("res://voorwerpen/bomen.gd")

const WIT := Palet.WITHOUT
const RUIT := [Color("#D9ECFA"), Color("#A9D3EF"), Color("#8DBCE4")]
const ZWART := [Color("#6B5C6C"), Color("#544757"), Color("#443947")]

static func tabel() -> Dictionary:
	return super().merged({"bosje": bosje, "bus": bus, "bank": bank, "schooltas": schooltas, "jas": jas, "deurmatje": deurmatje, "haltepaal": haltepaal,
		"vat": vat, "baal": baal, "postbus": postbus, "bessen": bessen, "boomstronk": boomstronk})

# ------------------------------------------------------------------ een schaduw in de plaat zelf

## De slagschaduw van voxels op de grond (y = 0), net zo gericht als die in plekbouw.gd.
static func _schaduw(v: Array) -> Art.Plaat:
	var cel := {}
	for q in v: cel[Vector2i(roundi(q["x"] - 0.14 * (q["y"] + 1.0)), roundi(q["z"] + 0.36 * (q["y"] + 1.0)))] = true
	var r := Rect2i(Vector2i.ZERO, Vector2i.ONE)
	for c: Vector2i in cel: r = r.expand(Vector2i((c.x - c.y) * 2 - 3, c.x + c.y - 1)).expand(Vector2i((c.x - c.y) * 2 + 3, c.x + c.y + 3))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for c: Vector2i in cel:
		var p := Vector2i((c.x - c.y) * 2, c.x + c.y) - r.position
		img.fill_rect(Rect2i(p.x - 1, p.y, 2, 1), SCHADUW)
		img.fill_rect(Rect2i(p.x - 2, p.y + 1, 4, 1), SCHADUW)
	return Art.Plaat.new(img, r.position.x, r.position.y)

const SCHADUW := Color(0.15, 0.09, 0.36, 0.25)

## Platen op elkaar, van onder naar boven; elk is [Plaat, dy].
static func _stapel(l: Array) -> Art.Plaat:
	var r := Rect2i(l[0][0].dx, l[0][0].dy, 1, 1)
	for q in l: r = r.merge(Rect2i(q[0].dx, q[0].dy + q[1], q[0].img.get_width(), q[0].img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q in l: img.blend_rect(q[0].img, Rect2i(Vector2i.ZERO, q[0].img.get_size()), Vector2i(q[0].dx, q[0].dy + q[1]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

# ------------------------------------------------------------------ midden op de weg

## Een klein bos met zijn eigen lapje bosgrond, zo van zijn plaats gewaaid en op de weg neergezet.
static func bosje(_p := {}) -> Art.Plaat:
	var v: Array = []
	for x in range(-24, 25):
		for z in range(-13, 14):
			var d := pow(absf(x) / 21.0, 2.6) + pow(absf(z) / 10.5, 2.6)
			if d > 1.0 + (Ruis.punt(x >> 1, z >> 1, 3) - 0.5) * 0.5: continue
			var rand := d > 0.80
			v.append({"x": x, "y": 0, "z": z, "k": Palet.AARDE[3]})
			v.append({"x": x, "y": 1, "z": z, "k": Palet.GRAS[2] if rand else Palet.GRAS[4 if Ruis.wolk(x, z, 7.0, 2) > 0.5 else 3]})
	_den(v, -12, -4, 0.66, 2)
	_loof(v, -15, 6, 10, 5.6, Palet.WILG, Palet.HOUT, 3)
	_den(v, 3, -8, 0.60, 5)
	_loof(v, -3, 1, 11, 6.2, Palet.LOOF, Palet.HOUT, 6)
	_loof(v, 16, -7, 13, 5.8, Palet.WILG, [], 11)
	_den(v, 7, 6, 0.40, 7)
	_loof(v, 16, 4, 8, 5.0, Palet.LOOF, Palet.HOUT, 4)
	for i in Natuur.struik({"maat": 0.42, "zaad": 7, "bloem": Palet.ROZE[1]}): v.append({"x": i["x"] - 5, "y": i["y"] + 2, "z": i["z"] + 8, "k": i["k"]})
	for q in [[1, 9, 3], [3, 10, 2], [19, 8, 2]]:
		Vorm.bx(v, q[0], 2, q[1], 1, q[2], 1, Palet.PLEISTER[0])
		Vorm.bx(v, q[0] - 1, 1 + q[2], q[1] - 1, 3, 1, 3, Palet.ROOD[2])
		Vorm.bx(v, q[0], 2 + q[2], q[1], 1, 1, 1, WIT[0])
	return _stapel([[_schaduw(v), 0], [Art.bak(v), 0]])

static func _den(v: Array, x: int, z: int, m: float, zaad: int) -> void:
	for i in Natuur.den({"maat": m, "zaad": zaad}): v.append({"x": i["x"] + x, "y": i["y"] + 2, "z": i["z"] + z, "k": i["k"]})

## Een rond boompje op een stam die je goed ziet: `stam` hoog, kruin met straal `r`. Zonder `hout` is het een berkje.
static func _loof(v: Array, x: int, z: int, stam: int, r: float, rij: Array, hout: Array, zaad: int) -> void:
	for y in stam + 3:
		for q in [[0, 0], [1, 0], [0, 1], [1, 1]] + ([[-1, 0], [0, 2], [2, 1], [1, -1]] if y < 1 else []):
			var k: Color = (hout[5] if (y + q[0]) % 3 == 0 else hout[4]) if not hout.is_empty() else (Color("#8A7E80") if Ruis.punt(q[0] + q[1], y / 2, zaad) < 0.25 else Color("#F2EDE6"))
			v.append({"x": x + q[0], "y": y + 2, "z": z + q[1], "k": k})
	Vorm.loof(v, x + 0.5, stam + 2 + r * 0.8, z + 0.5, r, r * 1.05, r, rij, {"zaad": zaad, "ruw": 0.25})

const LANG := 20                 ## de halve lengte van de bus in voxels
const BREED := 8.6               ## en zijn halve breedte
const DAK := 24

## Binnen de carrosserie? Afgeronde hoeken, de voorruit staat wat schuin, het dak is bol aan de randen en plat in het midden.
static func _in_bus(x: float, y: float, z: float) -> bool:
	if y < 3 or y > DAK: return false
	var krimp := 0.0 if y < 21 else (y - 20.0) * (y - 20.0) * 0.19
	var ax := LANG - krimp - (maxf(0.0, y - 11.0) * 0.16 if x > 0 else 0.0)
	var az := BREED - krimp
	var h := Vector2(maxf(0.0, absf(x) - (ax - 3.0)), maxf(0.0, absf(z) - (az - 3.0)))
	return h.length() <= 3.05

## De bus rijdt naar rechtsonder. 0 tot 3: de motor loopt, de bak gaat een pixel op en neer en de wielen blijven staan.
static func bus(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var rood := Palet.ROOD
	var v: Array = []
	for x in range(-LANG, LANG + 1):
		for z in range(-9, 10):
			for y in range(3, DAK + 1):
				if not _in_bus(x, y, z): continue
				if _in_bus(x - 1, y, z) and _in_bus(x + 1, y, z) and _in_bus(x, y, z + 1) and _in_bus(x, y, z - 1) and _in_bus(x, y + 1, z): continue
				var c: Color = rood[2]
				if y <= 4: c = rood[3]
				elif y == 11: c = WIT[0]
				elif y > 11: c = Palet.PLEISTER[0] if y < 21 else WIT[0]
				v.append({"x": x, "y": y, "z": z, "k": c})
	var n := v.size()
	# een vlak op de zijkant (naar ons toe, +z) of op de voorkant (+x): kleurt de buitenste voxels
	var opzij := func(x0: int, x1: int, y0: int, y1: int, f: Callable) -> void:
		for i in n:
			var q: Dictionary = v[i]
			if q["x"] >= x0 and q["x"] <= x1 and q["y"] >= y0 and q["y"] <= y1 and q["z"] >= 6 and not _in_bus(q["x"], q["y"], q["z"] + 1): q["k"] = f.call(q["x"] - x0, q["y"] - y0, x1 - x0, y1 - y0)
	var voor := func(z0: int, z1: int, y0: int, y1: int, f: Callable) -> void:
		for i in n:
			var q: Dictionary = v[i]
			if q["z"] >= z0 and q["z"] <= z1 and q["y"] >= y0 and q["y"] <= y1 and q["x"] >= 12 and not _in_bus(q["x"] + 1, q["y"], q["z"]): q["k"] = f.call(z1 - q["z"], q["y"] - y0, z1 - z0, y1 - y0)
	var glas := func(a: int, y: int, br: int, h: int) -> Color:
		if a == 0 or y == 0 or a == br or y == h: return Palet.BLAUW[4] if y == h or a == 0 else Palet.BLAUW[3]
		var s := a - y
		return RUIT[0] if s in [-1, 0, 3] else RUIT[1]
	for q in [[-18, -11], [-9, -2], [0, 8]]: opzij.call(q[0], q[1], 12, 20, glas)
	# de deur: twee smalle ruiten boven elkaar in een rood deurtje
	opzij.call(10, 16, 4, 20, func(a: int, y: int, br: int, h: int) -> Color:
		if a == 0 or a == br or y == h or y == 0: return Palet.BLAUW[4]
		if a == br / 2: return Palet.BLAUW[3]
		return RUIT[0] if (a - y) % 7 in [0, -1, 6] else RUIT[1])
	voor.call(-6, 6, 12, 20, glas)
	# het gezicht: twee ronde koplampen, een lachende grille en een bumper
	for z in [-5, 5]:
		for y in range(6, 10):
			for zz in range(z - 2, z + 2):
				if not (y in [6, 9] and zz in [z - 2, z + 1]): voor.call(zz, zz, y, y, func(_a, _b, _c, _d) -> Color: return Palet.LICHT if y > 6 else Palet.LICHT_D)
	for q in [[-3, 8], [-2, 7], [-1, 6], [0, 6], [1, 7], [2, 8]]: voor.call(q[0], q[0], q[1], q[1], func(_a, _b, _c, _d) -> Color: return Palet.ROOD[4])
	for z in range(-8, 9): Vorm.bx(v, LANG - (1 if absi(z) > 6 else 0), 3, z, 1, 2, 1, Palet.STEEN[0])
	# een spiegel aan de overkant; aan deze kant zou hij voor de deur hangen
	Vorm.bx(v, 17, 18, -10, 1, 1, 2, ZWART[1])
	Vorm.bx(v, 17, 15, -11, 2, 4, 1, ZWART[1])
	# de wielkasten
	for wx in WIEL:
		opzij.call(wx - 5, wx + 5, 3, 9, func(a: int, y: int, _br: int, _h: int) -> Color: return ZWART[2] if Vector2(a - 5, y - 0.4).length() < 4.7 else (rood[2] if y > 1 else rood[3]))
	# het onderstel, dat stil blijft staan
	var o: Array = []
	Vorm.bx(o, -18, 1, -7, 37, 3, 14, ZWART[2])
	for wx in WIEL:
		_wiel(o, wx, -8)
	var w: Array = []
	for wx in WIEL: _wiel(w, wx, 7)
	var op: int = [0, -1, -1, 0][k]
	var alles := v + o
	return _stapel([[_schaduw(alles), 0], [Art.bak(o), 0], [Art.bak(v), op], [Art.bak(w), 0]])

const WIEL := [-12, 5]

static func _wiel(v: Array, cx: int, z: int) -> void:
	for x in range(-4, 5):
		for y in range(0, 8):
			var d := Vector2(x, y - 3.5).length()
			if d > 3.9: continue
			Vorm.bx(v, cx + x, y, z, 1, 1, 2, ZWART[1] if d > 1.9 else Palet.STEEN[0 if d > 1.0 else 2])

# ------------------------------------------------------------------ de halte

## De bank langs x, met de leuning aan de kant van de weg. De zitting is 7 hoog, de leuning 17.
static func bank(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for x in [-11, 9]:
		Vorm.bx(v, x, 0, -4, 2, 18, 2, h[5])
		Vorm.bx(v, x, 0, 3, 2, 6, 2, h[5])
	for z in [-2, 1, 4]: Vorm.bx(v, -12, 6, z, 24, 1, 2, h[1 if z != 1 else 2])
	for x in 24: Vorm.bx(v, x - 12, 5, -2, 1, 1, 7, h[4])
	for y in [10, 14]: Vorm.bx(v, -12, y, -2, 24, 3, 1, h[1 if y > 10 else 2])
	return v

## Een paarse schooltas die op de bank staat: klep met twee gele gespen, een vak ervoor en een hengsel. Voetpunt: de zitting.
static func schooltas(_p := {}) -> Array:
	var v: Array = []
	var b: Array = Palet.LILA
	for x in range(-7, 8):
		for y in range(0, 13):
			for z in range(-2, 4):
				if (absi(x) == 7 and (y == 0 or y > 11)) or (y == 12 and z in [-2, 3]): continue
				v.append({"x": x, "y": y, "z": z, "k": b[3]})
	# de klep: over de bovenkant en halverwege naar beneden, rond van onderen
	for x in range(-7, 8):
		var tot := 6 if absi(x) < 5 else (7 if absi(x) < 7 else 8)
		for y in range(tot, 13): v.append({"x": x, "y": y, "z": 4, "k": b[4] if y == tot else b[2]})
		if absi(x) < 7: Vorm.bx(v, x, 13, -1, 1, 1, 5, b[2])
	Vorm.bx(v, -5, 1, 4, 11, 4, 1, b[2])
	Vorm.bx(v, -5, 4, 4, 11, 1, 1, b[4])
	for x in [-4, 3]:
		Vorm.bx(v, x, 4, 5, 2, 5, 1, Palet.HOUT[4])
		Vorm.bx(v, x, 5, 5, 2, 2, 1, Palet.GEEL[1])
	for q in [[-3, 14], [-3, 15], [-2, 16], [-1, 16], [0, 16], [1, 16], [2, 16], [3, 15], [3, 14]]: Vorm.bx(v, q[0], q[1], 0, 1, 1, 2, Palet.HOUT[4])
	return v

## Een jas over de leuning, zoals om een stoel: een kraag, mouwen die los naast het lijf hangen, een rij knopen en twee zakken. Voetpunt: de zitting.
static func jas(p := {}) -> Array:
	var v: Array = []
	var g: Array = p.get("rij", Palet.MINT)
	# het lijf: een plat pand dat voor de leuning hangt, onderaan wat wijder
	for y in range(0, 13):
		var half := 5 if y > 3 else 6
		Vorm.bx(v, -half, y, 1, half * 2 + 1, 1, 2, g[3] if y > 0 else g[4])
	# de schouders, en de mouwen los ernaast (daartussen zie je de leuning)
	Vorm.bx(v, -7, 12, 0, 15, 1, 3, g[2])
	for kant in [-1, 1]:
		for j in 11:
			var x: int = kant * (8 + (1 if j > 3 else 0) + (1 if j > 7 else 0))
			Vorm.bx(v, x - 1, 12 - j, 0, 3, 1, 3, g[3] if j < 9 else WIT[1])
	# de kraag, open, met de lichte voering erin
	Vorm.bx(v, -3, 13, 0, 7, 2, 1, g[4])
	Vorm.bx(v, -2, 13, 1, 5, 1, 1, WIT[1])
	for q in [[-1, 12], [0, 12], [1, 12], [0, 11]]: Vorm.bx(v, q[0], q[1], 2, 1, 1, 1, WIT[1])
	for q in [[-3, 13], [-3, 12], [-2, 12], [-2, 11], [-1, 11], [-1, 10], [3, 13], [3, 12], [2, 12], [2, 11], [1, 11], [1, 10]]: Vorm.bx(v, q[0], q[1], 3, 1, 1, 1, g[5])
	# de sluiting, de knopen en de zakken
	for y in range(0, 10): Vorm.bx(v, 0, y, 2, 1, 1, 1, g[5])
	for y in [1, 4, 7]: Vorm.bx(v, 0, y, 3, 2, 1, 1, Palet.GEEL[1])
	for x in [-5, 3]:
		Vorm.bx(v, x, 4, 2, 3, 1, 1, g[5])
		Vorm.bx(v, x, 2, 2, 3, 2, 1, g[4])
	return v

## Een deurmat: bruine kokos met een rode rand.
static func deurmatje(_p := {}) -> Array:
	var v: Array = []
	for x in range(-8, 9):
		for z in range(-5, 6):
			var rand := mini(8 - absi(x), 5 - absi(z))
			var c: Color = Palet.HOUT[5] if rand == 0 else (Palet.ROOD[2] if rand == 1 else (Palet.HOUT[1] if Ruis.punt(x, z, 5) > 0.25 else Palet.HOUT[2]))
			v.append({"x": x, "y": 0, "z": z, "k": c})
	return v

## De paal van de halte: een leeg wit bord met een blauwe rand, en een lampje bovenop.
static func haltepaal(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -2, 0, -2, 4, 2, 4, Palet.STEEN[3])
	Vorm.bx(v, -1, 2, -1, 2, 26, 2, Palet.STEEN[4])
	for x in range(-6, 6):
		for y in range(14, 25):
			var rand := mini(mini(x + 6, 5 - x), mini(y - 14, 24 - y))
			if rand == 0 and (x in [-6, 5]) and (y in [14, 24]): continue
			Vorm.bx(v, x, y, 0, 1, 1, 2, Palet.BLAUW[3] if rand == 0 else WIT[0])
	Vorm.bx(v, -2, 26, -2, 4, 3, 4, Palet.LICHT)
	Vorm.bx(v, -3, 29, -3, 6, 1, 6, Palet.BLAUW[4])
	return v

# ------------------------------------------------------------------ waar een letter achter kan kruipen

static func bessen(_p := {}) -> Array: return Natuur.struik({"maat": 0.82, "zaad": 5, "bloem": Palet.ROOD[2]})

static func vat(_p := {}) -> Array:
	var v: Array = []
	for y in 13: Vorm.cil(v, 0, y, 0, 4.6 + sin(PI * y / 12.0) * 1.3, 1, Palet.STEEN[4] if y in [2, 10] else Palet.HOUT[3])
	for q in v: if q["k"] == Palet.HOUT[3] and (int(q["x"]) - int(q["z"]) + 40) % 4 == 0: q["k"] = Palet.HOUT[4]
	Vorm.cil(v, 0, 13, 0, 3.8, 1, Palet.HOUT[1])
	return v

## Een kleine rol hooi op zijn kant.
static func baal(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.GEEL
	for x in range(-4, 5):
		for y in 12:
			for z in range(-5, 6):
				var d := Vector2(y - 5.5, z).length()
				if d > 5.8: continue
				var k: Color = r[2]
				if x == 4: k = r[3] if int(d + Vector2(y - 5.5, z).angle() / TAU * 2.0 + 10) % 2 else r[1]
				elif Ruis.punt(x, int(Vector2(y - 5.5, z).angle() * 6.0), 3) < 0.4: k = r[1 + 2 * (x & 1)]
				if absi(x) == 2 and d > 4.8: k = r[4]
				v.append({"x": x, "y": y, "z": z, "k": k})
	return v

## Een rode brievenbus op een paaltje, zoals bij een boerderij aan de weg.
static func postbus(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.ROOD
	Vorm.bx(v, -1, 0, -1, 3, 8, 3, Palet.HOUT[4])
	for x in range(-5, 6):
		for z in range(-4, 5):
			for y in 9:
				if y > 3 and Vector2(z, y - 3.4).length() > 4.7: continue
				v.append({"x": x, "y": 8 + y, "z": z, "k": r[3] if x in [-5, 5] else (r[1] if y > 6 else r[2])})
	Vorm.bx(v, 6, 10, -2, 1, 4, 5, WIT[0])
	Vorm.bx(v, 6, 13, -2, 1, 1, 5, WIT[2])
	Vorm.bx(v, -1, 11, 5, 1, 7, 1, Palet.STEEN[3])
	Vorm.bx(v, 0, 16, 5, 3, 2, 1, Palet.GEEL[2])
	return v

static func boomstronk(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.4, 2, Palet.HOUT[4])
	for q in [[6, 2], [-3, 6], [4, -5]]: Vorm.bx(v, q[0], 0, q[1], 2, 2, 2, Palet.HOUT[4])
	Vorm.cil(v, 0, 0, 0, 5.4, 9, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.35, 4)
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length()
			if d <= 5.5: v.append({"x": x, "y": 9, "z": z, "k": Palet.HOUT[3] if d > 4.5 else (Palet.HOUT[1] if int(d) % 2 else Palet.HOUT[0])})
	for q in [[6, 5, 1, 2], [2, 3, 6, 1]]:
		Vorm.bx(v, q[0], q[1], q[2], 2, 1, 2, Palet.ROOD[1])
		Vorm.bx(v, q[0], q[1] - 1, q[2], 1, 1, 1, Palet.PLEISTER[0])
	return v
