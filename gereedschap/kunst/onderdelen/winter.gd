# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/winter.png + .json: kleine spullen voor verhaal 2 van Los die op geen plek horen maar in het hoofdstukje zelf (Regie.zet_erbij).   bak.sh winter
##   kaart              de post die op de rug van Punt blijft steken          kar, karpan, karpen, koksmuts, lepel      wat Koe bij zich heeft
##   wortel, wortel_op  drijft in de soep, en steekt ergens uit              kom, kom_leeg, pan_damp#k                  soep aan tafel
##   bil, bril          op de neus van Das (voetpunt = midden tussen zijn ogen)      klokje#k, vlok                       het sneeuwt klokken
##   kuil, afdruk       een kuil, en wat het echt is: een poot zo groot als een bad     afdruk_punt, kuiltje
##   tafel              de lange tafel van het feest                          inkt, oe                                  een blauwe snuit, en een wolkje
## Het voetpunt is midden onder, behalve waar het erbij staat. Alles met het penseel, in dezelfde pixels als de plekken.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")

static func _voet(t: Penseel, x: float, y: float, omlijn := true) -> Art.Plaat: return Art.Plaat.new(t.klaar(omlijn), -int(x), -int(y))

static func kaart() -> Art.Plaat:
	var t := Penseel.new(24, 20)
	t.bk(2, 3, 22, 17, Palet.WITHOUT, {"rond": 1, "toon": 1, "hoek": -6})
	t.st([[5, 8], [12, 7]], 1, Palet.STEEN, {"toon": 3, "glad": true, "lijn": false})
	t.st([[5, 11], [13, 10]], 1, Palet.STEEN, {"toon": 3, "glad": true, "lijn": false})
	t.st([[6, 14], [11, 13]], 1, Palet.STEEN, {"toon": 3, "glad": true, "lijn": false})
	t.bk(15, 5, 20, 10, Palet.ROOD, {"toon": 2, "hoek": -6})
	t.stip([[17, 7]], Palet.GEEL[1])
	return _voet(t, 12, 18)

static func wiel(t: Penseel, x: float, y: float) -> void:
	t.ring(x, y, 9, 9, 3, Palet.HOUT, {"toon": 4})
	for h in [0, 60, 120]:
		var v := Vector2.from_angle(deg_to_rad(h + 15)) * 7.0
		t.st([[x - v.x, y - v.y], [x + v.x, y + v.y]], 2, Palet.HOUT, {"toon": 3, "lijn": false})
	t.ov(x, y, 2.6, 2.6, Palet.STEEN, {"toon": 3})

static func kar() -> Art.Plaat:
	var t := Penseel.new(92, 60)
	t.st([[72, 24], [88, 12]], 4, Palet.HOUT, {"toon": 4})            # het handvat
	t.st([[84, 15], [90, 11]], 5, Palet.ROOD, {"toon": 2})
	t.bk(8, 22, 76, 42, Palet.HOUT, {"rond": 2, "toon": 2})
	for y in [29, 36]: t.bk(9, y, 75, y + 1, Palet.HOUT, {"toon": 4, "glad": true, "lijn": false})
	for x in [26, 50]: t.bk(x, 23, x + 1, 41, Palet.HOUT, {"toon": 4, "glad": true, "lijn": false})
	t.bk(4, 18, 80, 24, Palet.HOUT, {"rond": 1, "toon": 1})            # het blad
	t.vh([[10, 24], [74, 24], [70, 31], [62, 26], [54, 32], [46, 26], [38, 32], [30, 26], [22, 32], [14, 26]], Palet.GEEL, {"toon": 1})      # een kleedje over de rand
	wiel(t, 22, 46)
	wiel(t, 62, 46)
	return _voet(t, 42, 55)

static func karpan() -> Art.Plaat:
	var t := Penseel.new(40, 20)
	t.st([[26, 9], [38, 6]], 3, Palet.HOUT, {"toon": 5})
	t.bk(3, 7, 27, 18, Palet.BLAUW, {"rond": 4, "toon": 3})
	t.ov(15, 7, 12, 3.4, Palet.BLAUW, {"toon": 2})
	t.ov(15, 7, 10, 2.2, Palet.BLAUW, {"toon": 5, "glad": true})
	t.st([[6, 12], [6, 14]], 2, Palet.BLAUW, {"toon": 0, "glad": true, "lijn": false})
	return _voet(t, 16, 18)

static func karpen() -> Art.Plaat:
	var t := Penseel.new(40, 16)
	t.st([[13, 9], [34, 5]], 5, Palet.ROOD, {"toon": 2})
	t.st([[31, 5.5], [36, 4.6]], 5, Palet.GEEL, {"toon": 2})
	t.vh([[3, 11.5], [13, 6.5], [14.5, 11.5]], Palet.GEEL, {"toon": 1})
	t.st([[4, 11], [11, 9.6]], 1, Palet.BLAUW, {"toon": 5, "glad": true, "lijn": false})
	return _voet(t, 18, 12)

static func koksmuts() -> Art.Plaat:
	var t := Penseel.new(36, 30)
	for q in [[9, 12, 7], [26, 12, 7], [17.5, 8, 7.5], [13, 9, 7], [23, 9, 7]]: t.ov(q[0], q[1], q[2], q[2], Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})
	t.bk(8, 14, 27, 20, Palet.SNEEUW, {"toon": 2, "glad": true, "lijn": false})
	t.bk(8, 18, 27, 25, Palet.SNEEUW, {"rond": 1, "toon": 1})
	for x in [13, 18, 23]: t.st([[x, 11], [x, 16]], 1, Palet.SNEEUW, {"toon": 4, "glad": true, "lijn": false})
	return _voet(t, 17, 24)

static func lepel() -> Art.Plaat:
	var t := Penseel.new(16, 52)
	t.st([[8, 3], [8, 36]], 3.4, Palet.HOUT, {"toon": 2})
	t.ov(8, 42, 6, 8, Palet.HOUT, {"toon": 2, "bol": true})
	t.ov(8, 42, 3.4, 5.2, Palet.HOUT, {"toon": 4, "glad": true, "lijn": false})
	return _voet(t, 8, 49)

static func wortel(rechtop: bool) -> Art.Plaat:
	if rechtop:
		var u := Penseel.new(18, 28)
		for q in [[9, 9, 4, 1], [9, 9, 9, 1], [9, 9, 14, 2]]: u.st([[q[0], q[1]], [q[2], q[3]]], 2.4, Palet.LOOF, {"toon": 3})
		u.vh([[4, 9], [14, 9], [10.5, 26], [7.5, 26]], Palet.DAKPAN.slice(0, 1) + [Color("#F2A15C"), Color("#E5863F"), Color("#C96B2C")], {"toon": 1})
		for y in [13, 18]: u.st([[6, y], [9, y]], 1, Color("#C96B2C"), {"glad": true, "lijn": false})
		return _voet(u, 9, 26)
	var t := Penseel.new(32, 16)
	for q in [[22, 9, 30, 4], [22, 9, 31, 9], [22, 9, 29, 13]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.4, Palet.LOOF, {"toon": 3})
	t.vh([[23, 4.5], [23, 13.5], [4, 10], [4, 8]], Palet.DAKPAN.slice(0, 1) + [Color("#F2A15C"), Color("#E5863F"), Color("#C96B2C")], {"toon": 1})
	for x in [11, 17]: t.st([[x, 7], [x, 10]], 1, Color("#C96B2C"), {"glad": true, "lijn": false})
	return _voet(t, 15, 10)

static func kom(vol: bool) -> Art.Plaat:
	var t := Penseel.new(26, 18)
	t.vh([[2, 7], [24, 7], [22.5, 12], [18, 15.4], [8, 15.4], [3.5, 12]], Palet.ROOD, {"toon": 2})
	t.bk(8, 14, 18, 17, Palet.ROOD, {"toon": 3})
	t.ov(13, 7, 11, 3.6, Palet.ROOD, {"toon": 1})
	t.ov(13, 7, 9, 2.4, [Color("#F9CF7B"), Color("#EFAE5D"), Color("#D98F4B")] if vol else Palet.ROOD, {"toon": 1 if vol else 4, "glad": true})
	if vol: t.stip([[9, 7], [10, 7], [16, 6], [17, 6]], Color("#E5713F"))
	if vol: t.stip([[13, 8], [14, 8]], Palet.LOOF[3])
	return _voet(t, 13, 16)

## Rond en roze, met een touwtje om zijn oren. Twee bollen en een naad: geen hartje.
static func bil() -> Art.Plaat:
	var t := Penseel.new(38, 20)
	for k in [0, 37]: t.st([[19, 9], [k, 4]], 1, Palet.HOUT, {"toon": 5, "glad": true, "lijn": false})
	var huid := [Color("#FFE0D8"), Color("#FBC8BE"), Color("#F4AFA6"), Color("#DE8E8A"), Color("#BE7075")]
	t.ov(13.5, 10, 7.5, 7.5, huid, {"toon": 1, "bol": true, "lijn": false})
	t.ov(24.5, 10, 7.5, 7.5, huid, {"toon": 1, "bol": true})
	t.st([[19, 5], [19, 16]], 1, huid[4], {"glad": true, "lijn": false})
	t.st([[18.5, 4], [18.5, 7]], 1, huid[3], {"glad": true, "lijn": false})
	t.stip([[10, 13], [11, 14], [28, 13], [27, 14]], huid[3])
	return _voet(t, 19, 7)

static func bril() -> Art.Plaat:
	var t := Penseel.new(34, 18)
	for x in [10, 24]:
		t.ov(x, 9, 6.6, 6.6, Color("#CFEAF7", 0.45), {"glad": true, "lijn": false})
		t.ring(x, 9, 7.6, 7.6, 2.2, Palet.ROOD, {"toon": 3, "glad": true, "lijn": false})
	t.st([[16, 8], [18, 8]], 2, Palet.ROOD, {"toon": 3, "glad": true, "lijn": false})
	for q in [[7, 6], [8, 5], [21, 6], [22, 5], [7, 7], [21, 7]]: t.stip([q], Color.WHITE)
	return _voet(t, 17, 9, false)

static func klokje(k: int) -> Art.Plaat:
	var t := Penseel.new(28, 30)
	for x in [8, 20]: t.ov(x, 6, 4.2, 3.6, Palet.GEEL, {"toon": 2, "bol": true})
	t.st([[14, 2], [14, 6]], 2, Palet.STEEN, {"toon": 4})
	for x in [7, 21]: t.st([[14, 20], [x, 27]], 2.6, Palet.STEEN, {"toon": 4})
	t.ov(14, 16, 10, 10, Palet.ROOD, {"toon": 2, "bol": true})
	t.ov(14, 16, 7.4, 7.4, Palet.WITHOUT, {"toon": 0, "glad": true})
	for h in 4:
		var v := Vector2.from_angle(h * TAU / 4.0) * 6.0
		t.stip([[int(14 + v.x), int(16 + v.y)]], Palet.STEEN[4])
	var groot := Vector2.from_angle(-TAU / 4.0 + k * TAU / 8.0) * 5.5
	t.st([[14, 16], [14 + groot.x, 16 + groot.y]], 1.4, Palet.GROT, {"toon": 5, "glad": true, "lijn": false})
	t.st([[14, 16], [17, 18]], 1.4, Palet.GROT, {"toon": 5, "glad": true, "lijn": false})
	return _voet(t, 14, 27)

static func vlok() -> Art.Plaat:
	var t := Penseel.new(24, 24)
	for h in 3:
		var v := Vector2.from_angle(deg_to_rad(h * 60 + 90)) * 9.5
		t.st([[12 - v.x, 12 - v.y], [12 + v.x, 12 + v.y]], 2, Palet.SNEEUW, {"toon": 0, "glad": true, "lijn": false})
		for q: Array in [[-1, -35], [-1, 35], [1, -35], [1, 35]]:
			var k: int = q[0]
			var z: int = q[1]
			var p: Vector2 = Vector2(12, 12) + v * 0.6 * k
			var w: Vector2 = p + (v * 0.35 * k).rotated(deg_to_rad(z))
			t.st([[p.x, p.y], [w.x, w.y]], 1.4, Palet.SNEEUW, {"toon": 1, "glad": true, "lijn": false})
	return _voet(t, 12, 12)

## Een kuil in de sneeuw, plat op de grond: boven ligt schaduw, onder een opgeduwd randje. Met `tenen` zie je wat het echt is.
static func kuil(breed: float, hoog: float, tenen: bool) -> Art.Plaat:
	var b := int(breed * 1.24) + 8
	var h := int(hoog * (1.9 if tenen else 1.1)) + 8
	var t := Penseel.new(b, h)
	var mx := b * 0.5
	var my := h - 4.0 - hoog * 0.5
	var deuk := func(x: float, y: float, rx: float, ry: float) -> void:
		t.ov(x, y + 1.6, rx + 1.6, ry + 1.6, Palet.SNEEUW[0], {"glad": true, "lijn": false})
		t.ov(x, y, rx, ry, Color("#7F9CC6"), {"glad": true, "lijn": false})
		t.ov(x - rx * 0.02, y + ry * 0.14, rx * 0.95, ry * 0.86, Palet.SNEEUW[5], {"glad": true, "lijn": false})
		t.ov(x - rx * 0.04, y + ry * 0.34, rx * 0.8, ry * 0.58, Palet.SNEEUW[4], {"glad": true, "lijn": false})
	if tenen: for q: Array in [[-0.5, -0.66, 0.15], [-0.18, -1.02, 0.17], [0.18, -1.02, 0.17], [0.5, -0.66, 0.15]]: deuk.call(mx + breed * q[0], my + hoog * q[1], breed * q[2], breed * q[2] * 0.62)
	deuk.call(mx, my, breed * 0.5, hoog * 0.5)
	return _voet(t, mx, my, false)

static func tafel() -> Art.Plaat:
	var t := Penseel.new(196, 50)
	for x in [20, 96, 172]: t.bk(x - 4, 22, x + 4, 46, Palet.HOUT, {"toon": 4})
	t.bk(6, 12, 190, 30, Palet.HOUT, {"rond": 2, "toon": 2})
	t.vh([[8, 9], [188, 9], [192, 20], [4, 20]], Palet.WITHOUT, {"toon": 1})
	for i in 12: t.vh([[4 + i * 15.7, 20], [4 + (i + 1) * 15.7, 20], [4 + (i + 0.5) * 15.7, 30]], Palet.GEEL if i % 2 else Palet.BLAUW, {"toon": 2 if i % 2 else 1})
	return _voet(t, 98, 46)

static func damp(k: int) -> Art.Plaat:
	var t := Penseel.new(26, 30)
	for i in 2:
		var p := []
		for y in 7: p.append([8 + i * 9 + sin((y + k * 1.5 + i) * 1.1) * 2.6, 27 - y * (3.6 + i * 0.3)])
		t.slinger(p, 2.0, Palet.SNEEUW, {"toon": 0, "glad": true, "lijn": false})
	var img := t.klaar(false)
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.0: img.set_pixel(x, y, Color(img.get_pixel(x, y), 0.85 * minf(1.0, y / 18.0)))
	return Art.Plaat.new(img, -13, -28)

## De plas op het plein, als er een hap uit is (`vol` 0.5) of als hij leeg is (0): de vorm komt uit het plaatje van de soep zelf (plekken/dorpsplein), zonder de damp.
static func geul(vol: float) -> Art.Plaat:
	var map := ProjectSettings.globalize_path("res://").path_join("../../spel/plekken/dorpsplein/dingen")
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(map + ".json"))["platen"]["soep#0"]
	var vel := Image.load_from_file(map + ".png")
	var img := Image.create_empty(int(q.b), int(q.h), false, Image.FORMAT_RGBA8)
	var soep := [Color("#FBD58A"), Color("#F4BC68"), Color("#E79F55")]
	var boven := []
	var onder := []
	for x in int(q.b):
		var top := -1
		var eind := -1
		for y in int(q.h):
			var c := vel.get_pixel(int(q.x) + x, int(q.y) + y)
			if c.a < 0.5 or c.s < 0.16 and c.v > 0.5: continue            # doorzichtig, of damp
			if top < 0: top = y
			eind = y
		boven.append(top)
		onder.append(eind)
	for x in int(q.b):
		var top: int = boven[x]
		if top < 0: continue
		if x > 28 and x < int(q.b) - 10: for k in range(maxi(28, x - 14), mini(int(q.b) - 8, x + 14)): if boven[k] >= 0: top = mini(top, roundi(boven[k] + (x - k) * 0.5))      # waar damp hing loopt de rand gewoon door
		var eind: int = onder[x]
		for y in range(top, eind + 1):
			var diep := y - top
			var k: Color = Palet.GROT[3] if diep == 0 else Palet.STEEN[4] if diep < 4 else Palet.STEEN[3] if diep < 7 or (x * 7 + y * 3) % 23 == 0 else Palet.STEEN[2]
			if vol > 0.0 and diep >= 6: k = soep[1] if diep > 8 else soep[2]
			if vol > 0.0 and (x + y * 2) % 29 < 3 and diep > 9: k = soep[0]
			if y >= eind - 1: k = Palet.SNEEUW[0]
			img.set_pixel(x, y, k)
	return Art.Plaat.new(img, int(q.dx), int(q.dy))

## Soep die over zijn oren loopt.
static func spat() -> Art.Plaat:
	var t := Penseel.new(34, 22)
	var soep := [Color("#FBD58A"), Color("#F4BC68"), Color("#E79F55"), Color("#C9793B")]
	t.ov(17, 7, 13, 4.4, soep, {"toon": 1, "lijn": false})
	for q in [[6, 7, 14], [12, 8, 18], [21, 8, 15], [28, 7, 19]]: t.st([[q[0], q[1]], [q[0], q[2]]], 3.2, soep, {"toon": 1, "lijn": false})
	t.bk(14, 3, 18, 6, Palet.LOOF, {"toon": 3})
	return _voet(t, 17, 8)

## De gouden strik uit de staart, los in de sneeuw.
static func strik() -> Art.Plaat:
	var t := Penseel.new(44, 32)
	t.vh([[20, 15], [14, 29], [20, 26], [23, 30], [24, 16]], Palet.GEEL, {"toon": 3})
	t.vh([[24, 15], [31, 29], [26, 26], [22, 30], [21, 16]], Palet.GEEL, {"toon": 2})
	t.ov(11, 11, 9.5, 7.5, Palet.GEEL, {"toon": 2, "bol": true, "hoek": 12})
	t.ov(33, 11, 9.5, 7.5, Palet.GEEL, {"toon": 2, "bol": true, "hoek": -12})
	t.ov(10, 12, 4, 2.6, Palet.GEEL, {"toon": 4, "glad": true, "lijn": false, "hoek": 12})
	t.ov(34, 12, 4, 2.6, Palet.GEEL, {"toon": 4, "glad": true, "lijn": false, "hoek": -12})
	t.ov(22, 12, 5, 5.4, Palet.GEEL, {"toon": 1, "bol": true})
	return _voet(t, 22, 28)

## Wat er nog meer aan de lijn hangt (voetpunt = waar het aan de lijn zit): een rok, en een bontmuts met oorflappen. En een mouw die omhoog gaat en wijst.
static func rok() -> Art.Plaat:
	var t := Penseel.new(42, 46)
	t.vh([[11, 6], [31, 6], [39, 38], [3, 38]], Palet.ROZE, {"toon": 2})
	t.bk(10, 5, 32, 10, Palet.ROZE, {"toon": 3})
	for x in [11, 19, 27]: t.st([[x + 2, 12], [x - 1 + (x - 19) * 0.5, 36]], 1, Palet.ROZE, {"toon": 4, "glad": true, "lijn": false})
	for q in [[14, 18], [24, 16], [20, 26], [31, 24], [11, 31], [27, 33]]: t.ov(q[0], q[1], 1.6, 1.6, Palet.WITHOUT, {"toon": 0, "glad": true, "lijn": false})
	for x in [6, 13, 20, 27, 34]: t.ov(x, 38.5, 4, 2.6, Palet.WITHOUT, {"toon": 1, "lijn": false})
	for x in [13, 29]: t.bk(x - 1.5, 0, x + 1.5, 9, Palet.HOUT, {"toon": 1})
	return _voet(t, 21, 4)
static func muts() -> Art.Plaat:
	var t := Penseel.new(40, 42)
	var bont := [Palet.GEEL[3], Palet.GEEL[4], Palet.GEEL[5], Palet.HOUT[5]]
	for k in [-1, 1]:
		t.st([[20 + k * 13, 34], [20 + k * 13, 39]], 1, Palet.LILA, {"toon": 5, "glad": true, "lijn": false})
		t.ov(20 + k * 13, 27, 4.6, 8, bont, {"toon": 1, "bol": true})
	t.ov(20, 16, 14, 12, Palet.LILA, {"toon": 2, "bol": true})
	t.bk(5, 18, 35, 26, bont, {"rond": 3, "toon": 1})
	for x in [9, 14, 19, 24, 29]: t.st([[x, 20], [x + 2, 24]], 1, bont[2], {"glad": true, "lijn": false})
	for x in [13, 27]: t.bk(x - 1.5, 0, x + 1.5, 9, Palet.HOUT, {"toon": 1})
	return _voet(t, 20, 4)
static func mouw() -> Art.Plaat:
	var t := Penseel.new(46, 66)
	t.st([[35, 64], [31, 40], [19, 20], [13, 13]], 15, Palet.ROOD, {"toon": 2})
	for q in [[34, 54], [32, 46], [29, 38], [25, 31], [21, 24]]: t.st([[q[0] - 6, q[1] + 2], [q[0] + 6, q[1] - 2]], 1, Palet.ROOD, {"toon": 3, "glad": true, "lijn": false})
	t.st([[7, 20], [20, 8]], 7, Palet.ROOD, {"toon": 3})
	t.ov(9, 9, 4.6, 3.6, Palet.ROOD, {"toon": 4, "glad": true, "hoek": -45})
	return _voet(t, 35, 64)

static func inkt() -> Art.Plaat:
	var t := Penseel.new(14, 10)
	t.ov(7, 5, 5, 3.4, Palet.BLAUW, {"toon": 4, "lijn": false})
	t.stip([[2, 7], [12, 2], [11, 8]], Palet.BLAUW[4])
	return _voet(t, 7, 5, false)

static func platen() -> Dictionary:
	var uit := {"kaart": kaart(), "kar": kar(), "karpan": karpan(), "karpen": karpen(), "koksmuts": koksmuts(), "lepel": lepel(), "wortel": wortel(false), "wortel_op": wortel(true), "kom": kom(true), "kom_leeg": kom(false),
		"bil": bil(), "bril": bril(), "vlok": vlok(), "kuil": kuil(96, 40, false), "afdruk": kuil(96, 40, true), "kuiltje": kuil(34, 15, false), "afdrukje": kuil(34, 15, true), "afdruk_punt": kuil(15, 8, true), "tafel": tafel(), "inkt": inkt()}
	uit["geul"] = geul(0.0)
	uit["soep_laag"] = geul(0.5)
	uit["spat"] = spat()
	uit["strik"] = strik()
	uit["rok"] = rok()
	uit["muts"] = muts()
	uit["mouw"] = mouw()
	for k in 4: uit["klokje#%d" % k] = klokje(k)
	for k in 4: uit["damp#%d" % k] = damp(k)
	return uit

static func bak(uit: String) -> void:
	var at := Teken.atlas(platen())
	Teken.bewaar(at[0], uit + "/winter.png")
	load("res://kern/bak.gd")._schrijf(uit + "/winter.json", {"platen": at[1]})
