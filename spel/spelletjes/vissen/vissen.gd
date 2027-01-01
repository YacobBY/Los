# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## Letters vissen in de plas. Op het bord staat een woord met een gat: v..s. Het kind sleept de haak door het water; komt hij bij een vis, dan zegt die zijn klank. Raakt de haak hem, dan bijt hij.
## De letter vliegt naar het gat, en wat er dan op het bord staat hangt aan de haak: een o geeft een vos, een i een vis. Iets anders geeft een beestje dat zo heet (en dat gaat op de wei van het
## lege bord wonen). Je mag alles vangen. De borden worden uitgerekend uit alle woorden met een plaatje: elk bord heeft er minstens twee die goed uitkomen.
const KLEUREN := ["rood", "geel", "roze", "mint", "lila", "oranje"]
const HOOR := 84.0                      ## zo dichtbij (eenheden) zegt een vis zijn klank
const BIJT := 34.0                      ## en zo dichtbij bijt hij
const AANTAL := 6
const Bord := preload("res://spelletjes/bord/bord.gd")      ## daar staat welke woorden er nooit op een bord mogen komen

class Laag extends Control:
	var doe: Callable
	func _draw() -> void: doe.call(self)

var _water := 250.0                     ## hier begint het water
var _f := 1.333
var _bodem := 600.0
var _vissen: Array[Dictionary] = []     ## {k, p, v, r, kleur, zei: s geleden, t, weg}
var _haak := Vector2(150, 320)
var _wil := Vector2(150, 320)
var _top := Vector2(150, 110)           ## het puntje van de hengel
var _vinger_neer := false
var _beet := {}                         ## de vis die aan de haak zit
var _bezig := false
var _bord := WoordBord.new()
var _borden := {}                       ## "1|v.s" -> {klank: woord}
var _nu := ""                           ## welk bord er hangt
var _gat := 1
var _ramp: Array = []                   ## de klanken van het bord, met "." op de plek van het gat
var _vangst := 0
var _geweest: Array = []
var _gast: Node2D
var _kat: Node2D
var _boot: Node2D
var _laag := Laag.new()
var _voor := Laag.new()
var _t := 0.0
var _keer := 0
var _bellen: Array = []
var _zand: Array = []
var _eerste := true
var _los := {}                          ## de letter die naar het bord vliegt {k, p}
var _echt := {}
var _hing := 0.0

func maak(_g: Dictionary) -> void:
	Geluid.sfeer("water")
	wolk_breed = 140.0
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://spelletjes/gemeen/woorden.json"))
	if j is Dictionary: for w: String in j.get("woorden", []): _echt[w] = true
	for w: String in Plaatjes.woorden():
		var k := Klanken.van(w)
		if k.size() < 3 or k.size() > 4 or not Array(k).all(func(q: String) -> bool: return ResourceLoader.exists("res://stem/klank/%s.ogg" % q)): continue
		for p in k.size():
			var g := k.duplicate()
			g[p] = "."
			(_borden.get_or_add("%d|%s" % [p, " ".join(g)], {}) as Dictionary)[k[p]] = w
	for s: String in _borden.keys(): if _borden[s].size() < 2: _borden.erase(s)
	_laag.doe = _teken_water
	_laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_laag.z_index = 500                                   # het water ligt voor de boot
	_laag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_laag)
	_voor.doe = _teken_lijn
	_voor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voor.z_index = 3960
	_voor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_voor)
	_bord.z_index = 3970
	_bord.getikt.connect(func(_i: int) -> void: _zeg_bord())
	add_child(_bord)
	_boot = Pop.ding([Platen.ding("plas", "boot#0")], Vector2.ZERO)
	_boot.schaduw = false
	_kat = Pop.dier("poes@speler", Vector2.ZERO, 3)
	_kat.houding = "zit"
	punt = Pop.dier("egel@punt", Vector2.ZERO, 3)
	punt.houding = "zit"
	for p: Node2D in [_boot, _kat, punt]:
		p.schaduw = false
		toneel.add_child(p)
	for i in 16: _bellen.append([randf(), randf(), randf_range(2.0, 5.0), randf() * 6.0])
	for i in 60: _zand.append([randf(), randf(), randi() % 3])
	_nieuw_bord()

func leg() -> void:
	var v := veilig()
	_f = minf(size.x / 270.0, v.size.y / 480.0)
	toneel.scale = Vector2(_f, _f)
	toneel.position = Vector2.ZERO
	_water = v.position.y + maxf(238.0, v.size.y * 0.36)
	_bodem = size.y
	var b := minf(v.size.x - 76.0, 340.0)
	_bord.size = Vector2(b, minf(92.0, b * 0.33))
	_bord.position = Vector2(maxf(v.position.x + 68.0, (size.x - b) * 0.5), v.position.y + 10.0)
	_top = Vector2(size.x * 0.40, _bord.position.y + _bord.size.y + 22.0)
	_haak = Vector2(_top.x, _water + 50.0)
	_wil = _haak
	for i in _vissen.size():
		_vissen[i]["p"].y = _baan(i)
		_vissen[i]["p"].x = clampf(_vissen[i]["p"].x, 20.0, size.x - 20.0)
	queue_redraw()

func _schaal() -> float: return 1.5 * _f / 1.3333
func _baan(i: int) -> float: return lerpf(_water + 58.0, _bodem - 84.0 - veilig().position.y * 0.0, float(i) / (AANTAL - 1))

# ------------------------------------------------------------------ het bord, en de vissen die erbij horen

func _nieuw_bord() -> void:
	var l: Array = _borden.keys().filter(func(s: String) -> bool: return not s in _geweest)
	if l.is_empty():
		_geweest.clear()
		l = _borden.keys()
	_nu = "1|v . s" if _keer == 0 and _borden.has("1|v . s") else l[randi() % l.size()]      # het eerste bord is dat van de vos en de vis
	_geweest.append(_nu)
	_gat = int(_nu.get_slice("|", 0))
	_ramp = Array(_nu.get_slice("|", 1).split(" "))
	_vangst = 0
	_zet_gat()
	var goed: Array = _borden[_nu].keys()
	goed.shuffle()
	goed = goed.slice(0, 3)
	var klinker: bool = goed[0] in Klanken.KLINKERS
	var anders := (["a", "e", "i", "o", "u", "aa", "ee", "oo", "oe", "ij"] if klinker else ["b", "d", "h", "j", "k", "l", "m", "n", "p", "r", "s", "t", "v", "w", "z"]).filter(func(q: String) -> bool: return not q in _borden[_nu] and ResourceLoader.exists("res://stem/klank/%s.ogg" % q))
	anders = anders.filter(_mag)
	anders.shuffle()
	var alle: Array = goed + anders.slice(0, AANTAL - goed.size())
	alle.shuffle()
	for i in AANTAL:
		if i < _vissen.size(): _vissen[i]["nieuw"] = alle[i]      # de oude zwemt eerst uit beeld
		else: _vissen.append(_maak_vis(alle[i], i))

## Met deze letter mag er geen scheldwoord komen te staan: die vis zwemt hier dan niet.
func _mag(q: String) -> bool:
	var k := _ramp.duplicate()
	k[_gat] = q
	return not "".join(k) in Bord.SCHELDT

func _zet_gat() -> void:
	var k := _ramp.duplicate()
	k[_gat] = _borden[_nu].keys()[0]
	_bord.zet("".join(k))
	_bord.haal_weg(_gat)

func _maak_vis(k: String, i: int) -> Dictionary:
	return {"k": k, "p": Vector2(randf_range(40, 320), _baan(i)), "r": 1.0 if randf() < 0.5 else -1.0, "v": randf_range(24.0, 46.0), "kleur": KLEUREN[i % KLEUREN.size()], "zei": 99.0, "zegt": 0.0, "t": randf() * 9.0, "nieuw": "", "i": i}

func _zeg_bord() -> void:
	if helpt or _bezig or gestopt: return
	helpt = true
	hou_op()
	for i in _bord.klanken.size():
		if gestopt: return
		if i == _gat:
			await pauze(0.5)
			continue
		_bord.licht_op(i)
		await klank(_bord.klanken[i])
		await pauze(0.1)
	_bord.licht_op(-1)
	helpt = false

# ------------------------------------------------------------------ wat er na elkaar gebeurt

func verloop() -> void:
	await pauze(0.5)
	await zeg("vis_bord")
	if gestopt: return
	_wijs()
	await zeg("vis_sleep")
	var hints := 0
	while not gestopt:
		await pauze(0.3)
		if _bezig or praat() or _vinger_neer: continue
		if stil > STIL_S + hints * 3.0 and hints < 6:
			stil = 0.0
			hints += 1
			if hints % 3 == 2: await _zeg_bord()
			_wijs()
			zeg(["vis_sleep", "vis_hoor", "vis_alles_mag"][hints % 3])
		elif stil < 1.0: hints = mini(hints, 1)

func _wijs() -> void:
	var v: Dictionary = {}
	for q in _vissen: if q["p"].x > 50.0 and q["p"].x < size.x - 50.0 and (v.is_empty() or _borden[_nu].has(q["k"])): v = q
	if v.is_empty(): return
	vinger(PackedVector2Array([_haak + Vector2(0, 24), _haak.lerp(v["p"], 0.5) + Vector2(24, 30), v["p"] + Vector2(v["r"] * 30.0 + v["r"] * v["v"] * 1.0, 24)]), 2)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or e is InputEventScreenTouch and e.index != 0: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		stil = 0.0
		_vinger_neer = e.pressed
		if not e.pressed: return
		geen_vinger()
		if _gast != null and is_instance_valid(_gast) and _gast.vlak().has_point(op_toneel(e.position)):
			if _gast.has_method("wiebel"): _gast.wiebel()
			elif _gast.has_method("hop"): _gast.hop()
		if e.position.y > _water: _wil = e.position - Vector2(0, 26)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _vinger_neer:
		accept_event()
		stil = 0.0
		_wil = e.position - Vector2(0, 26)

func _process(delta: float) -> void:
	super(delta)
	_t += delta
	_hing += delta
	# de boot deint, en wie erin zit deint mee
	var g := sin(_t * 1.3) * 2.0
	var b := Vector2(size.x * 0.76 / _f, _water / _f + 7.0 + g)
	_boot.position = b
	_boot.scale = Vector2(1.25, 1.25)
	_boot.draai = sin(_t * 1.1) * 0.02
	_kat.position = b + Vector2(-16, -16)
	_kat.diep = 40.0
	punt.position = b + Vector2(20, -8)
	punt.diep = 46.0
	if _beet.is_empty():
		_wil.y = clampf(_wil.y, _water + 22.0, _bodem - 60.0)
		_wil.x = clampf(_wil.x, 14.0, size.x - 14.0)
		if not _bezig: _haak = _haak.move_toward(_haak.lerp(_wil, 1.0 - exp(-11.0 * delta)), 900.0 * delta)
	for v in _vissen: _zwem(v, delta)
	_laag.queue_redraw()
	_voor.queue_redraw()
	queue_redraw()

func _zwem(v: Dictionary, delta: float) -> void:
	v["t"] += delta
	v["zei"] += delta
	v["zegt"] = maxf(0.0, v["zegt"] - delta)
	if v == _beet:
		v["p"] = _haak + Vector2(0, 26)
		return
	var d: float = (v["p"] as Vector2).distance_to(_haak + Vector2(0, 8))
	var bij: bool = d < HOOR * _schaal() / 1.5 * 1.1 and _vinger_neer and not _bezig
	var vaart: float = v["v"] * (0.22 if bij else 1.0) * (6.0 if v["nieuw"] != "" else 1.0)
	v["p"].x += v["r"] * vaart * delta
	v["p"].y = lerpf(v["p"].y, _baan(v["i"]) + sin(v["t"] * 1.4) * 7.0, 1.0 - exp(-3.0 * delta))
	var rand := 62.0 * _schaal()
	if v["nieuw"] != "":
		if v["p"].x < -rand or v["p"].x > size.x + rand:      # uit beeld: er komt een andere vis
			v["k"] = v["nieuw"]
			v["nieuw"] = ""
			v["zei"] = 99.0
			v["kleur"] = KLEUREN[randi() % KLEUREN.size()]
	elif v["p"].x < 46.0 and v["r"] < 0.0: v["r"] = 1.0
	elif v["p"].x > size.x - 46.0 and v["r"] > 0.0: v["r"] = -1.0
	if not bij or v["nieuw"] != "": return
	if v["zei"] > 3.0 and not Geluid.praat() and not helpt:                 # hij ziet de haak, en zegt wie hij is
		v["zei"] = 0.0
		v["zegt"] = 0.7
		if praat(): hou_op()
		if not Hoofd.vlug and not Hoofd.rust: Geluid.stem("klank/" + str(v["k"]))
		gedaan.append("hoort:" + str(v["k"]))
	elif d < BIJT * _schaal() / 1.5 and v["zei"] > 0.4 and v["zei"] < 6.0: _vang(v)

# ------------------------------------------------------------------ beet!

func _vang(v: Dictionary) -> void:
	_bezig = true
	_beet = v
	v["zegt"] = 0.0
	hou_op()
	geen_vinger()
	Geluid.speel("plonsje")
	_kat.houding = ""
	_kat.doe("juich", 900)
	punt.doe("juich", 900)
	var k: String = v["k"]
	var heel := _ramp.duplicate()
	heel[_gat] = k
	var w := "".join(heel)
	gedaan.append("ving:%s:%s" % [k, w])
	await pauze(0.15)
	if gestopt: return
	# binnenhalen: uit het water, en de letter vliegt naar het bord
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(self, "_haak", Vector2(_top.x, _top.y + 12.0), 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		await pauze(0.42)
		Geluid.speel("plons", -4.0)
		deeltjes.strooi("druppel", Vector2(_top.x, _water) / _f, 14, 20.0)
		await t.finished
	else: _haak = Vector2(_top.x, _top.y + 12.0)
	if gestopt: return
	_los = {"k": k, "p": _haak + Vector2(0, 26)}
	Geluid.speel("zwiep", -6.0)
	if not Hoofd.rust:
		var van: Vector2 = _los["p"]
		var naar := _bord.vak(_gat).get_center()
		var t := create_tween()
		t.tween_method(func(g: float) -> void: if not _los.is_empty(): _los["p"] = van.lerp(naar, g) + Vector2(sin(g * PI) * 46.0, 0), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
		await t.finished
	if gestopt: return
	_los = {}
	_bord.zet_vast(_gat, k)
	Geluid.speel("bord_neer")
	# de vis is weg; aan de haak hangt wat er op het bord staat
	var waar := Vector2(_haak.x, _haak.y + 24.0) / _f
	poef(waar + Vector2(0, 26), 20.0)
	v["p"] = Vector2(-90.0 if randf() < 0.5 else size.x + 90.0, _baan(v["i"]))
	v["r"] = 1.0 if v["p"].x < 0.0 else -1.0
	v["zei"] = 99.0
	_beet = {}
	_hang_op(w)
	await hak(_bord)
	if gestopt: return
	await _na(w)
	if gestopt: return
	_keer += 1
	_vangst += 1
	await pauze(0.5)
	_gast_weg()
	_kat.houding = "zit"
	if _vangst >= 3 or not _borden[_nu].keys().any(func(q: String) -> bool: return not "ving:%s" % q in gedaan.map(func(s: String) -> String: return s.get_slice(":", 0) + ":" + s.get_slice(":", 1))):
		Geluid.speel("windvlaag", -6.0)
		_nieuw_bord()
		zeg("vis_ander_bord")
	else:
		v["k"] = _andere()
		_zet_gat()
	_wil = Vector2(_top.x, _water + 50.0)
	_haak = Vector2(_top.x, _top.y + 12.0)
	_vinger_neer = false
	_bezig = false
	stil = 0.0

## Een letter die nog niet rondzwemt; eerst een die een plaatje geeft.
func _andere() -> String:
	var er := _vissen.map(func(q: Dictionary) -> String: return q["k"])
	var l: Array = _borden[_nu].keys().filter(func(q: String) -> bool: return not q in er)
	if l.is_empty(): l = (["a", "e", "i", "o", "u", "aa", "ee", "oo", "oe", "ij"] if _borden[_nu].keys()[0] in Klanken.KLINKERS else ["b", "d", "h", "k", "l", "m", "n", "p", "r", "s", "t", "w", "z"]).filter(func(q: String) -> bool: return not q in er and ResourceLoader.exists("res://stem/klank/%s.ogg" % q))
	l = l.filter(_mag)
	return l[randi() % l.size()] if not l.is_empty() else _borden[_nu].keys()[0]

func _hang_op(w: String) -> void:
	_gast_weg()
	var p := _gastplek()
	if Plaatjes.heeft(w):
		_gast = Plaatjes.van(w, p)
		var m: Vector2 = _gast.maat() * _gast.scale
		var ruim := (_water + 14.0 - _haak.y) / _f                       # van de haak tot net in het water
		_gast.scale *= clampf(minf(ruim / m.y, 112.0 / m.x), 0.4, 1.6)
		_gast.komt_op()
		if _gast.plaat != "": _gast.houding = "zit" if randf() < 0.5 else ""
		_gast.schaduw = false
		gedaan.append("woord:" + w)
	elif _echt.has(w):                                       # een echt woord, maar er is nog geen plaatje van: dan hangt zijn bordje aan de haak
		_gast = NaamBord.maak(w)
		_gast.scale = Vector2(2.4, 2.4)
		gedaan.append("echt:" + w)
	else:
		_gast = Pluisje.maak(w, p)
		_gast.druk = true
		_gast.scale = Vector2(1.5, 1.5)
		gedaan.append("beestje:" + w)
	toneel.add_child(_gast)
	_hing = 0.0

## Hij hangt met zijn bovenkant aan de haak.
func _gastplek() -> Vector2: return Vector2(_haak.x, _haak.y + 2.0) / _f
func _gast_weg() -> void:
	if _gast == null or not is_instance_valid(_gast): return
	poef(_gast.position - Vector2(0, 20), 18.0)
	_gast.queue_free()
	_gast = null

func _na(w: String) -> void:
	if _gast is Pop:
		Geluid.speel(Plaatjes.geluid(w))
		_gast.wiebel()
		if _gast.plaat != "": _gast.doe("wuif", 1200)
		await pauze(0.5)
		await zeg(["vis_aan_de_haak", "vis_gekke_vis", "vis_beet"][_keer % 3])
	elif _gast is NaamBord:
		_gast.schud()
		Geluid.speel("gelukt", -4.0)
		await zeg("bord_echt_woord")
	else:
		_gast.hop(8.0)
		await stemmetje(_gast, w)
		Bewoners.erbij(w)
		await zeg(["vis_wat_is_dat", "vis_naar_de_wei"][_keer % 2])

# ------------------------------------------------------------------ voor de proeven

func vlakken() -> Dictionary:
	var uit := {"haak": Rect2(_haak - Vector2(24, 0), Vector2(48, 48)), "bord": _bord.get_global_rect()}
	for v in _vissen: if v["p"].x > 30.0 and v["p"].x < size.x - 30.0 and v["nieuw"] == "": uit["vis:" + str(v["k"])] = Rect2(v["p"] - Vector2(40, 30), Vector2(80, 60))
	return uit
func stand() -> Dictionary: return super().merged({"spel": "vissen", "bord": " ".join(_ramp), "beet": not _beet.is_empty(), "bezig": _bezig, "keer": _keer, "woorden": _borden.get(_nu, {})})

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_rect(Rect2(Vector2.ZERO, size), Color("9fd1f1"))
	var a := Platen.beeld("plas")
	if a == null: return
	var s := size.x / 270.0
	draw_texture_rect_region(a, Rect2(0, _water - 112.0 * s, size.x, 112.0 * s), Rect2(0, 0, 270, 112))
	if _water - 112.0 * s > 0.0: draw_rect(Rect2(0, 0, size.x, _water - 112.0 * s + 1.0), Color("8cc6ee"))
	draw_rect(Rect2(0, _water - 12.0, size.x, 20.0), Color("88c8df"))
	for i in int(size.x / 30.0) + 1: draw_rect(Rect2(i * 30.0 + sin(_t + i) * 6.0, _water - 8.0 + (i % 3) * 3.0, 16.0, 2.5), Color("c2e9ee"))

func _teken_water(c: Control) -> void:
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var diep := _bodem - _water
	var n := 22
	for i in n:
		var y := float(i) / n
		c.draw_rect(Rect2(0, _water + floorf(diep * y), size.x, ceilf(diep / n) + 1.0), Color("7cc3de").lerp(Color("3d6ea4"), y) if i > 0 else Color(0.53, 0.80, 0.89, 0.86))
	for i in int(size.x / 24.0) + 2:                                     # het wateroppervlak
		var x := i * 24.0 - 12.0
		var y := _water + sin(_t * 1.8 + i * 0.9) * 2.5
		c.draw_rect(Rect2(x, y - 3.0, 24.0, 4.0), Color("e2f6f4"))
		c.draw_rect(Rect2(x, y + 1.0, 24.0, 4.0), Color("a4dae8"))
	for i in 5:                                                          # zonlicht dat naar beneden valt
		var x := size.x * (0.1 + 0.22 * i) + sin(_t * 0.3 + i) * 16.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(x, _water + 6.0), Vector2(x + 26.0, _water + 6.0), Vector2(x - 34.0, _bodem - 40.0), Vector2(x - 92.0, _bodem - 40.0)]), Color(1, 1, 0.9, 0.07 + 0.03 * sin(_t * 0.7 + i * 2.0)))
	# het zand, met wier en een kist
	var z := PackedVector2Array([Vector2(0, _bodem)])
	for i in 13: z.append(Vector2(size.x * i / 12.0, _bodem - 34.0 - sin(i * 1.3) * 9.0))
	z.append(Vector2(size.x, _bodem))
	c.draw_colored_polygon(z, Color("d9bd90"))
	for i in 13: z[i + 1].y += 8.0
	c.draw_colored_polygon(z, Color("efd5a6"))
	for q: Array in _zand: c.draw_rect(Rect2(q[0] * size.x, _bodem - 2.0 - q[1] * 22.0, 3.0, 3.0), [Color("cda87b"), Color("fdf0d2"), Color("b9b2cc")][q[2]])
	for i in 5:
		var w := Plaatjes.spul("wier/%d#%d" % [i % 3, int(_t * 1.7 + i) % 4])
		if w != null: c.draw_texture_rect(w.tex, Rect2(Vector2(size.x * [0.06, 0.24, 0.57, 0.80, 0.95][i], _bodem - 14.0 - (i % 2) * 8.0) + w.schuif * 1.3333, w.maat() * 1.3333), false)
	var kist := Platen.plaat("gemeen", "schatkist#%d" % (0 if sin(_t * 0.5) < 0.7 else 1 if sin(_t * 0.5) < 0.9 else 2))
	if kist != null: c.draw_texture_rect(kist.tex, Rect2(Vector2(size.x * 0.40, _bodem - 16.0) + kist.schuif * 1.1, kist.maat() * 1.1), false)
	for q: Array in _bellen:
		var y := fposmod(q[1] - _t * 0.05 * (1.0 + q[2] * 0.12), 1.0)
		var p := Vector2(q[0] * size.x + sin(_t * 1.5 + q[3]) * 6.0, _water + 10.0 + y * (diep - 40.0))
		c.draw_arc(p, q[2], 0.0, TAU, 12, Color(1, 1, 1, 0.55), 1.6)
		c.draw_rect(Rect2(p + Vector2(q[2] * 0.2, -q[2] * 0.5), Vector2(1.6, 1.6)), Color(1, 1, 1, 0.9))
	for v in _vissen: if v != _beet: _teken_vis(c, v)

func _teken_vis(c: Control, v: Dictionary) -> void:
	var s := _schaal()
	var p: Vector2 = v["p"]
	var zegt: bool = v["zegt"] > 0.0
	var q := Plaatjes.spul("vis/%s%s" % [v["kleur"], "!" if zegt else "#%d" % (int(v["t"] * 6.0) % 4)])
	if q == null: return
	if zegt: for i in 2:                                                # zo zie je wie er praat
		var g := fmod(_t * 1.6 + i * 0.5, 1.0)
		c.draw_arc(p + Vector2(v["r"] * 46.0 * s / 1.5, 2), 8.0 + g * 24.0, -0.8 if v["r"] > 0.0 else PI - 0.8, 0.8 if v["r"] > 0.0 else PI + 0.8, 12, Color(1, 1, 0.9, 1.0 - g), 4.0)
	var gr := 1.0 + (0.14 if zegt else 0.0)
	c.draw_set_transform(p, sin(v["t"] * 3.0) * 0.04, Vector2(v["r"] * gr, gr) * s)
	c.draw_texture_rect(q.tex, Rect2(-31, -23, 62, 46), false)
	c.draw_set_transform(Vector2.ZERO)
	_letter(c, v["k"], p + Vector2(-2.5 * v["r"] * s * gr, 0), int((26 if str(v["k"]).length() == 1 else 19) * s * gr / 1.5 * 1.45))

func _letter(c: Control, k: String, m: Vector2, g: int) -> void:
	var b := Stijl.LEES_VET.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	c.draw_string(Stijl.LEES_VET, Vector2(m.x - b * 0.5, m.y + g * 0.27), k, HORIZONTAL_ALIGNMENT_LEFT, -1, g, Stijl.INKT)

## De hengel, de lijn en de haak; en wat er aan de haak hangt.
func _teken_lijn(c: Control) -> void:
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var hand := toneel.get_global_transform() * (_kat.position + Vector2(-16, -14))
	var trek := 10.0 if not _beet.is_empty() else 0.0
	var tip := _top + Vector2(0, trek)
	var l := PackedVector2Array()
	for i in 9:
		var g := i / 8.0
		l.append(hand.lerp(tip, g) + Vector2(0, -sin(g * PI) * (26.0 + trek)))
	c.draw_polyline(l, Color("5f473d"), 7.0)
	c.draw_polyline(l, Color("b98f62"), 4.0)
	var m := PackedVector2Array()
	for i in 9:
		var g := i / 8.0
		m.append(tip.lerp(_haak, g) + Vector2(sin(g * PI) * sin(_t * 1.3) * 5.0, 0))
	c.draw_polyline(m, Color(1, 1, 1, 0.9), 2.0)
	var h := Plaatjes.spul("haak")
	if h != null and (_gast == null or not is_instance_valid(_gast)): c.draw_texture_rect(h.tex, Rect2(_haak + h.schuif * 1.5, h.maat() * 1.5), false)
	if not _beet.is_empty(): _teken_vis(c, _beet)
	if _gast != null and is_instance_valid(_gast):                       # druppels
		var onder: float = 49.0                                          # zijn voeten hangen zo ver onder de haak dat zijn bovenkant eraan vastzit
		if _gast is Pop:
			var pl: Platen.Plaat = _gast._nu()
			if pl != null: onder = -pl.schuif.y * _gast.scale.y - 3.0
		elif _gast is NaamBord: onder = 34.0
		_gast.position = _gastplek() + Vector2(sin(_t * 1.9) * 4.0, onder)
		_gast.rotation = sin(_t * 1.9) * 0.07
		var q: Rect2 = toneel.get_global_transform() * (_gast.vlak() as Rect2)
		for i in 4:
			var g := fmod(_t * 1.2 + i * 0.25, 1.0)
			c.draw_rect(Rect2(q.position.x + q.size.x * (0.2 + 0.2 * i), q.end.y + g * 34.0, 3.0, 7.0), Color(0.75, 0.92, 1.0, 1.0 - g))
	if not _los.is_empty():
		c.draw_rect(Rect2(_los["p"] - Vector2(22, 24), Vector2(44, 48)).grow(2.5), Color("9a7450"))
		c.draw_rect(Rect2(_los["p"] - Vector2(22, 24), Vector2(44, 48)), Color("fffaf0"))
		_letter(c, _los["k"], _los["p"], 34 if str(_los["k"]).length() == 1 else 27)
