# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het vel van de vier losse spelletjes: spel/spelletjes/gemeen/spullen.png + .json.   ./bak.sh spelletjes   (schrijft beeld/spullen.*; zet het daarna op zijn plaats)
##   vis/<kleur>#0..3  vis/<kleur>!     een vis met een wit rondje voor zijn letter, vier standen van zijn staart, en een met zijn mond open
##   wiel/<kleur>#0..11                 een wiekenkruis, een kwart rond in twaalf standen
##   tree/<soort>  treetje/<soort>      een tree van de woordtrap, en de kleine treetjes ertussen
##   eiland/<soort>                     waar de trap uitkomt
##   wolk#0..3  blaas#0..1  haak  dobber  koffer  bel#0..2  wier#k  mand
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const DONKER := Color("#4A3F47")
const WIT := [Color("#FFFFFF"), Color("#FFFDF6"), Color("#F5EFE4"), Color("#E4DCD4"), Color("#CBC2C2")]
const VISSEN := {"rood": Palet.ROOD, "geel": Palet.GEEL, "roze": Palet.ROZE, "mint": Palet.MINT, "lila": Palet.LILA, "oranje": Palet.HERFST}
const WIELEN := {"roze": Palet.ROZE, "geel": Palet.GEEL, "blauw": Palet.BLAUW}

static func vis(rij: Array, k: int, praat := false) -> Art.Plaat:
	var t := Penseel.new(62, 46)
	var s: float = [0.0, 2.0, 0.0, -2.0][k]
	t.vh([[16, 23], [5 + absf(s) * 0.5, 10 + s], [1 + absf(s), 13 + s], [6, 23], [1 + absf(s), 33 - s], [5 + absf(s) * 0.5, 36 - s]], rij, {"toon": 3})
	for q in [[8, 17 + s * 0.6], [8, 29 - s * 0.6]]: t.st([[q[0] - 3.0, q[1] + (-1.0 if q[1] < 23 else 1.0)], [q[0] + 3.0, (q[1] + 23.0) * 0.5]], 1.0, rij, {"toon": 4, "lijn": false})
	t.vh([[22, 13], [25, 4], [32, 1], [41, 5], [44, 13]], rij, {"toon": 3})
	for x in [28, 34, 39]: t.st([[x, 5], [x + 1, 12]], 1.0, rij, {"toon": 4, "lijn": false})
	t.vh([[28, 34], [22, 43], [30, 43], [38, 35]], rij, {"toon": 3})
	t.ov(33, 23, 22, 15, rij, {"bol": true})
	t.ov(33, 31, 15, 6, rij, {"toon": 0, "lijn": false, "glad": true, "op": true})
	t.ov(28.5, 23, 12.5, 11.5, WIT, {"toon": 1})
	t.ov(47.5, 17.5, 4.6, 5.0, WIT, {"toon": 0})
	t.bk(47, 15, 50, 20, [DONKER, DONKER, DONKER], {"lijn": false, "glad": true})
	t.stip([[48, 15], [49, 15]], Color.WHITE)
	if praat:
		t.ov(52.0, 26.5, 2.8, 3.6, [Color("#7A3F4E"), Color("#7A3F4E"), Color("#7A3F4E")], {"glad": true})
		t.stip([[51, 28], [52, 28]], Color("#F3A9BA"))
	else: t.st([[49, 26.5], [51, 28], [54, 26.5]], 1.2, [DONKER, DONKER, DONKER], {"lijn": false, "glad": true})
	t.ov(44.0, 25.5, 2.2, 1.6, Palet.ROZE, {"toon": 1, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -31, -23)

static func wiel(rij: Array, k: int) -> Art.Plaat:
	var t := Penseel.new(96, 96)
	t.schuif = Vector2(48, 48)
	for i in 4:
		var g := deg_to_rad(i * 90.0 + k * 7.5)
		var d := Vector2(cos(g), sin(g))
		var n := Vector2(-d.y, d.x)
		var h := func(u: float, w: float) -> Array:
			var q := d * u + n * w
			return [q.x, q.y]
		t.vh([h.call(13, 1), h.call(44, 1), h.call(44, 15), h.call(13, 12)], rij, {"toon": 1})
		for u in [21.0, 29.0, 37.0]: t.st([h.call(u, 1), h.call(u, 13)], 1.4, WIT, {"toon": 1, "lijn": false})
		t.st([h.call(13, 7), h.call(44, 8)], 1.2, WIT, {"toon": 1, "lijn": false})
		t.st([h.call(0, 0), h.call(46, 0)], 3.4, Palet.HOUT, {"toon": 4})
	t.ov(0, 0, 8.5, 8.5, Palet.HOUT, {"toon": 3, "bol": true})
	t.ov(0, 0, 4.6, 4.6, rij, {"toon": 2, "bol": true})
	return Art.Plaat.new(t.klaar(), -48, -48)

static func tree(soort: String, w: int, h: int, d: int) -> Art.Plaat:
	var v: Array = []
	for x in range(-w, w + 1):
		for z in range(-d, d + 1):
			var hoekig := absi(x) == w and absi(z) == d
			if hoekig: continue
			for y in h:
				var boven := y == h - 1
				var c: Color
				match soort:
					"hout":
						c = Palet.HOUT[2 if posmod(z, 5) != 0 else 4] if boven else Palet.HOUT[3 + (x + y) % 2]
						if boven and posmod(z, 5) == 2 and absi(x) == w - 2: c = Palet.HOUT[5]
					"steen":
						c = Palet.STEEN[1 if Ruis.punt(x >> 1, z >> 1, 4) > 0.3 else 2] if boven else Palet.STEEN[3 if posmod(x + z + y * 3, 9) > 0 else 4]
					"gras":
						c = Palet.GRAS[2 if Ruis.wolk(x, z, 5.0, 2) > 0.45 else 3] if boven else (Palet.GRAS[4] if y == h - 2 and Ruis.punt(x, z, 2) > 0.5 else Palet.AARDE[3 if y > 1 else 4])
					"maan":
						c = Palet.LILA[1 if Ruis.punt(x >> 1, z >> 1, 6) > 0.3 else 2] if boven else Palet.LILA[3 if posmod(x + z + y, 7) > 0 else 4]
				v.append({"x": x, "y": y - h + 1, "z": z, "k": c})
	if soort == "gras":
		for q in [[w - 3, -d + 2, Palet.ROZE[1]], [-w + 2, d - 2, Palet.GEEL[1]], [w - 2, d - 1, WIT[0]]]:
			Vorm.bx(v, q[0], 1, q[1], 1, 1, 1, Palet.GRAS[4])
			Vorm.bx(v, q[0], 2, q[1], 1, 1, 1, q[2])
	if soort == "maan":
		for q in [[w - 3, -d + 2], [-w + 2, d - 2]]: Vorm.bx(v, q[0], 1, q[1], 1, 1, 1, Palet.GEEL[1])
	return Art.bak(v)

static func wolktree(w: float, d: float, h: float) -> Art.Plaat:
	var v: Array = []
	for q in [[0.0, 0.0, 1.0], [-0.55, 0.1, 0.62], [0.55, -0.1, 0.62], [0.1, 0.5, 0.58], [-0.1, -0.5, 0.58]]:
		Vorm.ell(v, q[0] * w, -h * 0.55, q[1] * d, w * q[2], h, d * q[2], Palet.SNEEUW[1], {"e": 2.4})
	for p in v: if p["y"] < -h: p["k"] = Palet.SNEEUW[2]
	v = v.filter(func(p: Dictionary) -> bool: return p["y"] <= 0)
	return Art.bak(v)

static func eiland(soort: String) -> Art.Plaat:
	var v: Array = []
	if soort == "wolk":
		for q in [[0.0, 0.0, 20.0, 9.0, 15.0], [-15.0, 6.0, 12.0, 7.0, 10.0], [14.0, -6.0, 13.0, 8.0, 10.0], [4.0, 13.0, 12.0, 6.0, 9.0], [-5.0, -12.0, 13.0, 7.0, 9.0]]:
			Vorm.ell(v, q[0], -5, q[1], q[2], q[3], q[4], Palet.SNEEUW[1], {"e": 2.4})
		v = v.filter(func(p: Dictionary) -> bool: return p["y"] <= 0)
		for p in v: if p["y"] < -9: p["k"] = Palet.SNEEUW[3]
		return Art.bak(v)
	for x in range(-26, 27):
		for z in range(-19, 20):
			var d := pow(absf(x) / 25.0, 2.4) + pow(absf(z) / 18.0, 2.4)
			if d > 1.0 + (Ruis.punt(x >> 1, z >> 1, 3) - 0.5) * 0.3: continue
			var diep := int(2.0 + 14.0 * (1.0 - d) * (0.6 + 0.6 * Ruis.wolk(x, z, 6.0, 5)))
			for y in diep:
				var c: Color
				if soort == "gras": c = (Palet.GRAS[2 if Ruis.wolk(x, z, 6.0, 2) > 0.45 else 3]) if y == 0 else (Palet.GRAS[4] if y == 1 else Palet.AARDE[2 + mini(3, y / 4)])
				else: c = Palet.LILA[1 if Ruis.wolk(x, z, 5.0, 9) > 0.4 else 2] if y == 0 else Palet.LILA[2 + mini(3, y / 4)]
				v.append({"x": x, "y": -y, "z": z, "k": c})
	if soort == "maan":
		for q in [[-14, 6, 4], [10, -8, 5], [13, 9, 3]]:
			for p in v: if p["y"] == 0 and Vector2(p["x"] - q[0], p["z"] - q[1]).length() < q[2]: p["k"] = Palet.LILA[3]
	else:
		for q in [[-19, 5, Palet.ROZE[1]], [18, -7, Palet.GEEL[1]], [15, 8, WIT[0]], [-10, -13, Palet.ROZE[1]], [2, 16, Palet.GEEL[1]]]:
			Vorm.bx(v, q[0], 1, q[1], 1, 2, 1, Palet.GRAS[4])
			Vorm.bx(v, q[0], 3, q[1], 1, 1, 1, q[2])
	return Art.bak(v)

static func wolk(k: int) -> Art.Plaat:
	var t := Penseel.new(76, 36)
	var s: Array = [[[20, 24, 14, 9], [36, 17, 16, 13], [54, 22, 15, 10], [38, 27, 28, 6]], [[18, 24, 12, 8], [32, 20, 13, 11], [44, 25, 14, 7]],
		[[24, 20, 15, 12], [44, 16, 17, 14], [62, 23, 11, 9], [42, 27, 30, 6]], [[14, 26, 9, 6], [26, 23, 12, 9], [38, 27, 10, 5]]][k]
	for q in s: t.ov(q[0], q[1], q[2], q[3], Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})
	return Art.Plaat.new(t.klaar(false), -38, -18)

static func blaas(k: int) -> Art.Plaat:
	var t := Penseel.new(50, 40)
	for q in [[36, 16, 11, 10], [24, 13, 12, 11], [20, 24, 14, 11], [35, 25, 12, 9]]: t.ov(q[0], q[1], q[2], q[3], Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})
	t.ov(26, 21, 15, 11, Palet.SNEEUW, {"toon": 1, "lijn": false, "glad": true})
	for x in [17, 27]:
		if k == 0: t.bk(x, 15, x + 3, 19, [DONKER, DONKER, DONKER], {"lijn": false, "glad": true})
		else: t.st([[x, 17.5], [x + 3.5, 17.5]], 1.4, [DONKER, DONKER, DONKER], {"lijn": false, "glad": true})
	for x in [11.5, 31.0]: t.ov(x, 23 - k, 3.4 + k, 2.6 + k, Palet.ROZE, {"toon": 1, "lijn": false, "glad": true})
	t.ov(20.5, 25, 2.2 + k * 0.8, 2.2 + k * 0.8, [Color("#7A5B6E"), Color("#7A5B6E"), Color("#7A5B6E")], {"glad": true})
	if k == 1: for q in [[2, 20, 11, 22], [0, 27, 10, 27], [3, 34, 12, 31]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.6, Palet.BLAUW, {"toon": 1, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -25, -20)

static func haak() -> Art.Plaat:
	var t := Penseel.new(22, 34)
	t.ov(11, 7, 5.5, 5.5, Palet.ROOD, {"toon": 2, "bol": true})
	t.vh([[5, 7], [17, 7], [15.5, 11.5], [11, 13], [6.5, 11.5]], WIT, {"toon": 1, "lijn": false})
	t.st([[11, 13], [11, 25]], 2.2, Palet.STEEN, {"toon": 3})
	t.ring(7.5, 25, 5.2, 6.2, 2.4, Palet.STEEN, {"toon": 3, "van": 0.0, "tot": 185.0})
	t.vh([[1, 21], [5.4, 22.5], [2.5, 26.5]], Palet.STEEN, {"toon": 3})
	return Art.Plaat.new(t.klaar(), -11, -7)

static func bel(r: float) -> Art.Plaat:
	var n := int(r * 2 + 3)
	var t := Penseel.new(n, n)
	t.ring(n / 2.0, n / 2.0, r, r, 1.2, Palet.WATER, {"toon": 0, "lijn": false, "glad": true})
	t.stip([[int(n / 2.0 + r * 0.3), int(n / 2.0 - r * 0.5)]], Color.WHITE)
	return Art.Plaat.new(t.klaar(false), -n / 2, -n / 2)

static func wier(k: int, soort: int) -> Art.Plaat:
	var t := Penseel.new(40, 74)
	var rij: Array = [Palet.MOS, Palet.MINT, Palet.LOOF][soort]
	for i in 4:
		var x := 9.0 + i * 7.0
		var hoog: float = [58.0, 42.0, 64.0, 34.0][(i + soort) % 4]
		var p: Array = []
		for j in 6: p.append([x + sin(j * 1.1 + i * 1.7 + k * TAU / 4.0) * (1.0 + j * 0.7), 73.0 - hoog * j / 5.0])
		t.slinger(p, 4.6, rij, {"toon": 2 + i % 2})
	return Art.Plaat.new(t.klaar(), -20, -73)

static func platen() -> Dictionary:
	var uit := {}
	for n: String in VISSEN:
		for k in 4: uit["vis/%s#%d" % [n, k]] = vis(VISSEN[n], k)
		uit["vis/%s!" % n] = vis(VISSEN[n], 0, true)
	for n: String in WIELEN: for k in 12: uit["wiel/%s#%d" % [n, k]] = wiel(WIELEN[n], k)
	for s: String in ["hout", "steen", "gras", "maan"]:
		uit["tree/" + s] = tree(s, 20, 4, 11)
		uit["treetje/" + s] = tree(s, 5, 2, 3)
	uit["tree/wolk"] = wolktree(20.0, 12.0, 5.0)
	uit["treetje/wolk"] = wolktree(5.5, 3.8, 2.6)
	for s: String in ["wolk", "gras", "maan"]: uit["eiland/" + s] = eiland(s)
	for k in 4: uit["wolk#%d" % k] = wolk(k)
	for k in 2: uit["blaas#%d" % k] = blaas(k)
	uit["haak"] = haak()
	for k in 3: uit["bel#%d" % k] = bel([2.0, 3.0, 4.5][k])
	for s in 3: for k in 4: uit["wier/%d#%d" % [s, k]] = wier(k, s)
	uit["koffer"] = Art.bak(Art.model("koffer"))
	uit["schaduw"] = _schaduw()
	return uit

static func _schaduw() -> Art.Plaat:
	var s := Image.create_empty(40, 16, false, Image.FORMAT_RGBA8)
	for y in 16: for x in 40: if Vector2((x - 19.5) / 20.0, (y - 7.5) / 8.0).length() <= 1.0: s.set_pixel(x, y, Color(Palet.GROT[5], 0.24))
	return Art.Plaat.new(s, -20, -8)

static func bak(uit: String) -> void:
	var at := Teken.atlas(platen(), 640)
	Teken.bewaar(at[0], uit + "/spullen.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spullen.json", {"platen": at[1]})
