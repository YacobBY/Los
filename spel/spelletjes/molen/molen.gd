# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## De zinnenmolen. Drie wieken: wie, wat en waar. Draai er een rond met je vinger en er staat iets anders in de zin; lees de zin voor, en het gebeurt: "de vos slaapt in de pan."
## Het tafereel wordt uitgerekend uit losse delen: een dier (WIE), wat het doet (WAT, een houding met een geluid), en een ding op een plek (WAAR, met het punt waar je op of in zit).
## Ook de beestjes die op het lege bord geboren zijn doen mee: hun naam staat dan op de eerste wiek.
const Lezer := preload("res://spelletjes/gemeen/lezer.gd")
const WIE := [["de kat", "poes@speler"], ["de vos", "vos"], ["de das", "das"], ["de haan", "haan"]]
const WAT := [["zit", "zit"], ["slaapt", "slaapt"], ["danst", "danst"], ["eet", "eet"], ["staat", "staat"]]
## t = wat er staat; achter = [beeld, hoeveel rijen hij omhoog schuift]; d = [vel, plaat]; maal = zo groot; p = waar het ding staat; op = waar het dier zijn voeten heeft, vanaf het ding (voor maal);
## knip = zoveel van het dier zie je niet, want het zit erin; hoort = het geluid
const WAAR := [
	{"t": "op de bus.", "w": "bus", "achter": ["weg", 96], "d": ["weg", "bus#0"], "maal": 1.0, "p": Vector2(140, 176), "op": Vector2(-4, -50), "knip": 0.0},
	{"t": "in de pan.", "w": "pan", "achter": ["dashuis", 130], "d": ["dashuis", "pan#0"], "maal": 1.6, "p": Vector2(140, 176), "op": Vector2(0, -12), "knip": 15.0},
	{"t": "op de maan.", "w": "maan", "achter": ["nacht", 0], "d": ["dorpstuin", "maan#0"], "maal": 2.2, "p": Vector2(138, 138), "op": Vector2(0, -20), "knip": 0.0},
	{"t": "in de boot.", "w": "boot", "achter": ["plas", 30], "d": ["plas", "boot#0"], "maal": 1.4, "p": Vector2(112, 160), "op": Vector2(-2, -10), "knip": 5.0},
	{"t": "in de boom.", "w": "boom", "achter": ["wei", 60], "d": ["plas", "boom#0"], "maal": 1.4, "p": Vector2(140, 184), "op": Vector2(0, -50), "knip": 9.0, "voor": 60.0},
	{"t": "op de taart.", "w": "taart", "achter": ["wei", 60], "d": ["gemeen", "taart"], "maal": 2.4, "p": Vector2(138, 180), "op": Vector2(0, -22), "knip": 0.0},
	{"t": "in de zak.", "w": "zak", "achter": ["wei", 60], "d": ["plas", "zak#0"], "maal": 1.7, "p": Vector2(138, 182), "op": Vector2(0, -28), "knip": 18.0},
	{"t": "op de mat.", "w": "mat", "achter": ["dashuis", 130], "d": ["weg", "mat#0"], "maal": 1.7, "p": Vector2(140, 172), "op": Vector2(0, 2), "knip": 0.0},
	{"t": "in de doos.", "w": "doos", "achter": ["wei", 60], "d": ["dorpstuin", "doos#0"], "maal": 1.5, "p": Vector2(138, 188), "op": Vector2(0, -38), "knip": 16.0},
	{"t": "op de kaas.", "w": "kaas", "achter": ["plas", 100], "d": ["plas", "kaas#0"], "maal": 2.3, "p": Vector2(138, 180), "op": Vector2(0, -12), "knip": 0.0},
	{"t": "op de ton.", "w": "ton", "achter": ["dashuis", 130], "d": ["dashuis", "ton#0"], "maal": 1.4, "p": Vector2(140, 180), "op": Vector2(0, -36), "knip": 0.0},
	{"t": "op de poep.", "w": "poep", "achter": ["wei", 60], "d": ["woorden1", "poep"], "maal": 2.0, "p": Vector2(138, 180), "op": Vector2(0, -30), "knip": 0.0},
	{"t": "in de put.", "w": "put", "achter": ["wei", 60], "d": ["woorden1", "put"], "maal": 1.9, "p": Vector2(138, 184), "op": Vector2(0, -16), "knip": 14.0},
	{"t": "op de wolk.", "w": "wolk", "achter": ["lucht", 0], "d": ["spul", "wolk#2"], "maal": 2.4, "p": Vector2(138, 140), "op": Vector2(0, -2), "knip": 0.0},
	{"t": "in het bos.", "w": "bos", "achter": ["weg", 96], "d": ["weg", "bos#0"], "maal": 1.0, "p": Vector2(140, 172), "op": Vector2(2, -4), "knip": 0.0}]
const NAAST := Vector2(16, 0)           ## alles een stukje naar rechts: links praat Punt, en zijn wolkje mag er niet voor hangen
const KLEUR := ["roze", "geel", "blauw"]
const STREEP := [Color("e0879e"), Color("edb952"), Color("6a9ccf")]

class Voor extends Control:
	var spel: Control
	func _draw() -> void: spel._teken_voor(self)

var lezer := Lezer.new()
var _f := 1.0
var _vloer := 300.0                     ## tot hier loopt het toneel, in eenheden
var _wiel: Array[Dictionary] = []       ## {hoek, v, nr, rij, m: midden, r, was}
var _voor := Voor.new()
var _kaart: LeesKaart
var _pak := -1
var _pak_hoek := 0.0
var _pak_tijd := 0
var _bewoog := 0.0
var _tekst := ""
var _gedaan := ""                       ## deze zin is al gebeurd
var _speler: Node2D
var _ding: Node2D
var _achter := ["wei", 60]
var _wachters: Array[Node2D] = []
var _t := 0.0
var _z := 0.0
var _keer := 0
var _sterren: Array = []
var _slaap := false

func maak(_g: Dictionary) -> void:
	Geluid.sfeer("wind")
	lezer.spel = self
	add_child(lezer)
	var wie := WIE.duplicate()
	var eigen := Bewoners.alle()
	eigen.reverse()
	for n: String in eigen.slice(0, 4): if Klanken.van(n).size() in [2, 3, 4]: wie.append([n, "pluis:" + n])
	wolk_breed = 130.0
	wie.shuffle()
	var wat := WAT.duplicate()
	wat.shuffle()
	var waar := WAAR.duplicate()
	waar.shuffle()
	for i in 3: _wiel.append({"hoek": randf_range(-4, 4), "v": 0.0, "nr": 0, "rij": [wie, wat, waar][i], "m": Vector2.ZERO, "r": 50.0, "naar": INF})
	_voor.spel = self
	_voor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voor.z_index = 3970
	_voor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_voor)
	punt = Pop.dier("egel@punt", Vector2(30, 190), 0)
	toneel.add_child(punt)
	for i in 50: _sterren.append([Vector2(randf() * 270.0, randf() * 220.0), randf() * 6.0])
	_schrijf()

func leg() -> void:
	var v := veilig()
	_f = minf(size.x / 270.0, v.size.y * 0.47 / 196.0)
	var wiel := minf((v.size.x - 16.0) / 3.0, v.size.y * 0.24)
	var maat := 34 if v.size.x < 430.0 else 44
	var breed := minf(v.size.x - 16.0, 560.0)
	if _kaart != null: _kaart.queue_free()
	_kaart = LeesKaart.maak(_tekst, breed, maat)
	_kaart.z_index = 3980
	_kaart.woord_getikt.connect(_help)
	add_child(_kaart)
	_breek_de_zin()
	var twee := LeesZin.hoogte("de haan slaapt in de boom.", maat, breed - 28.0) + 18.0
	var onder := v.end.y - 10.0
	for i in 3:
		_wiel[i]["r"] = wiel * 0.5
		_wiel[i]["m"] = Vector2(v.get_center().x + (i - 1) * (wiel + 2.0), onder - wiel * 0.5 - 4.0)
	_kaart.size = Vector2(breed, twee)
	_kaart.position = Vector2((size.x - breed) * 0.5, onder - wiel - twee - 16.0)
	_vloer = _kaart.position.y - 12.0
	toneel.scale = Vector2(_f, _f)
	toneel.position = Vector2((size.x - 270.0 * _f) * 0.5, _vloer - 200.0 * _f)
	lezer.breek()
	queue_redraw()

func _schrijf() -> void:
	_tekst = " ".join(_wiel.map(func(w: Dictionary) -> String: return _wat_staat(w)))
	if _kaart != null and is_instance_valid(_kaart):
		_kaart.zin.zet(_tekst, _kaart.zin.get_child(0).get_theme_font_size("font_size"))
		_breek_de_zin()

## Past de zin niet op een regel, dan staat "waar" op de tweede: de das slaapt / op de ton.
func _breek_de_zin() -> void:
	var maat: int = _kaart.zin.get_child(0).get_theme_font_size("font_size")
	var ruim := _kaart.custom_minimum_size.x - 28.0
	var voor := LeesZin.breedte(" ".join([_wat_staat(_wiel[0]), _wat_staat(_wiel[1])]), maat)
	var na := LeesZin.breedte(_wat_staat(_wiel[2]), maat)
	_kaart.zin.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_kaart.zin.custom_minimum_size.x = ruim if LeesZin.breedte(_tekst, maat) <= ruim else minf(ruim, maxf(voor, na) + 4.0)

func _wat_staat(w: Dictionary) -> String:
	var q: Variant = w["rij"][posmod(w["nr"], w["rij"].size())]
	return q["t"] if q is Dictionary else q[0]
func _keus(i: int) -> Variant: return _wiel[i]["rij"][posmod(_wiel[i]["nr"], _wiel[i]["rij"].size())]

func _help(n: int) -> void:
	stil = 0.0
	if helpt or gestopt: return
	helpt = true
	if Oor.bezig(): Oor.stop()
	hou_op()
	var w := Klanken.kaal(_tekst.split(" ")[n])
	_kaart.zin.gloei = n
	var b := WoordBord.new()                                 # het woord groot, in blokjes
	b.tikbaar = false
	b.zet(w)
	b.size = Vector2(minf(size.x - 60.0, 330.0), 120.0)
	b.position = Vector2((size.x - b.size.x) * 0.5, _vloer - 150.0)
	boven.add_child(b)
	helpt = false
	await hak(b)
	await pauze(0.4)
	if is_instance_valid(b): b.queue_free()
	if is_instance_valid(_kaart): _kaart.zin.gloei = -1

# ------------------------------------------------------------------ wat er na elkaar gebeurt

func verloop() -> void:
	_zet_wachters()
	await pauze(0.5)
	zeg("molen_draai")
	_wijs_draaien()
	var hints := 0
	while not gestopt:
		await pauze(0.15)
		if gestopt: return
		if _draait() or _pak >= 0: continue
		if _tekst == _gedaan or _keer == 0 and _bewoog == 0.0:       # eerst draaien
			if stil > STIL_S + hints * 3.0 and not praat() and hints < 5:
				stil = 0.0
				hints += 1
				_wijs_draaien()
				zeg("molen_draai" if _keer == 0 else ["molen_nog_eens", "molen_andere_plek", "molen_wie"][hints % 3])
			continue
		hints = 0
		if stil < 0.5: continue
		if _keer == 0 and _gedaan == "": await zeg("molen_lees")
		if gestopt or _draait(): continue
		var z := _tekst
		var nr: int = await lezer.kies([{"tekst": z, "op": _kaart}], _bleef_stil, _klonk_iets)
		if nr < 0 or gestopt or z != _tekst: continue
		gedaan.append("las:%s:%s" % [z, lezer.hoe])
		_gedaan = z
		_kaart.aan_de_beurt(true)
		await _kaart.zin.veeg()
		Geluid.speel("gelukt")
		await _gebeurt()
		if is_instance_valid(_kaart): _kaart.aan_de_beurt(false)
		_keer += 1
		stil = 0.0

func _bleef_stil(keer: int) -> void:
	if gestopt or keer > 5: return
	var r := _kaart.get_global_rect()
	if not Oor.kan() or keer % 2 == 0: vinger(PackedVector2Array([Vector2(r.position.x + 20.0, r.position.y + 52.0), Vector2(r.end.x - 30.0, r.position.y + 52.0)]), 2)
	await zeg("molen_lees" if Oor.kan() and keer % 2 == 1 else "molen_veeg" if keer % 2 == 1 or Oor.kan() else "trap_tik_voor_hulp")
func _klonk_iets(_k: int) -> void: await zeg("molen_lees_nog_eens")

func _draait() -> bool: return _wiel.any(func(w: Dictionary) -> bool: return absf(w["v"]) > 0.0 or w["naar"] != INF)

func _wijs_draaien() -> void:
	var w := _wiel[_keer % 3]
	var l := PackedVector2Array()
	for i in 7: l.append(w["m"] + Vector2.from_angle(-1.9 + i * 0.42) * w["r"] * 0.72)
	vinger(l, 2)

## Voor het begint staat iedereen te wachten bij de molen.
func _zet_wachters() -> void:
	_achter = ["wei", 60]
	var m: Node2D = Plaatjes.van("molen", Vector2(150, 150))
	m.scale = Vector2(1.5, 1.5)
	m.ms = 130.0
	_wachters.append(m)
	for q: Array in [["poes@speler", 96, 178, 0], ["vos", 150, 190, 0], ["das", 196, 178, 3], ["haan", 236, 190, 3]]: _wachters.append(Pop.dier(q[0], Vector2(q[1], q[2]), q[3]))
	for w in _wachters: toneel.add_child(w)

# ------------------------------------------------------------------ het gebeurt

func _gebeurt() -> void:
	var wie: Array = _keus(0)
	var wat: Array = _keus(1)
	var waar: Dictionary = _keus(2)
	await _doek_dicht()
	if gestopt: return
	zet_neer(wie, wat, waar)
	_doek = 0.0 if Hoofd.rust else 1.0
	Geluid.speel("poef")
	gedaan.append("gebeurt:%s|%s|%s" % [wie[0], wat[0], waar["w"]])
	if not Hoofd.rust: create_tween().tween_property(self, "_doek", 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await pauze(0.35)
	if gestopt: return
	_ding.wiebel()
	Geluid.speel(Plaatjes.geluid(waar["w"]), -3.0)
	await _spring_erop(waar, _knip(waar, wat))
	if gestopt: return
	await _doe(str(wat[1]))
	if gestopt: return
	punt.doe("juich", 1000)
	if _keer % 2 == 0: await zeg(["molen_haha", "molen_kan_niet", "molen_echt"][(_keer / 2) % 3])
	if not gestopt and _keer == 0:
		_wijs_draaien()
		await zeg("molen_nog_eens")

var _doek := 0.0                        ## 0 = open, 1 = dicht
func _doek_dicht() -> void:
	if Hoofd.rust: return
	Geluid.speel("wapper")
	var t := create_tween()
	t.tween_property(self, "_doek", 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await t.finished

## Zet het tafereel klaar: het ding op zijn plek, en het dier op of in het ding. (Los te roepen: het proefvel met alle plekken doet dat ook.)
## Wie ligt te slapen ligt laag: dan zou er niets van hem overblijven.
static func _knip(waar: Dictionary, wat: Array) -> float: return float(waar["knip"]) * (0.3 if wat[1] == "slaapt" else 1.0)

func zet_neer(wie: Array, _wat: Array, waar: Dictionary) -> void:
	for w in _wachters: w.queue_free()
	_wachters.clear()
	for n: Node2D in [_speler, _ding]: if n != null and is_instance_valid(n): n.queue_free()
	_slaap = false
	_achter = waar["achter"]
	_ding = Pop.ding([Plaatjes._stuk(waar["d"][0], waar["d"][1])], waar["p"] + NAAST)
	_ding.scale = Vector2.ONE * float(waar["maal"])
	_ding.schaduw = not waar["w"] in ["maan", "wolk", "poep", "put"]
	toneel.add_child(_ding)
	var p: Vector2 = waar["p"] + NAAST + waar["op"] * float(waar["maal"])
	if str(wie[1]).begins_with("pluis:"):
		_speler = Pluisje.maak(str(wie[1]).trim_prefix("pluis:"), p)
		_speler.druk = true
		_speler.basis = 60 + int(waar.get("voor", 0.0))
	else:
		_speler = Pop.dier(wie[1], p, 0)
		_speler.diep = 60.0 + float(waar.get("voor", 0.0))
		_speler.knip = _knip(waar, _wat)
		_speler.schaduw = false
	_speler.scale = Vector2(1.25, 1.25)
	toneel.add_child(_speler)
	punt.position = Vector2(28, 192)
	punt.diep = 80.0

func _spring_erop(_waar: Dictionary, knip: float) -> void:
	var p: Vector2 = _speler.position
	if Hoofd.rust: return
	if _speler is Pop: _speler.knip = 0.0
	_speler.position = Vector2(300, p.y + 20.0)
	Geluid.speel("boing", -4.0)
	if _speler.has_method("spring"): await _speler.spring(p, 46.0, 0.55)
	else:
		var t := create_tween()
		t.tween_method(func(g: float) -> void:
			_speler.position = Vector2(300, p.y + 20.0).lerp(p, g)
			_speler.hoog = sin(g * PI) * 46.0, 0.0, 1.0, 0.55)
		await t.finished
	if gestopt or not is_instance_valid(_speler): return
	if knip > 0.0 and "knip" in _speler: _speler.knip = knip
	Geluid.speel("plof", -6.0)
	_ding.wiebel()
	deeltjes.strooi("stof", p, 8, 18.0)

func _doe(wat: String) -> void:
	var s := _speler
	var pluis: bool = not "houding" in s
	match wat:
		"zit":
			if not pluis: s.houding = "zit"
			else: s.hop(6.0)
			Geluid.speel("plop", -4.0)
			await pauze(1.0)
		"slaapt":
			if not pluis: s.houding = "slaapt"
			else: s.slaapt = true
			_slaap = not pluis
			Geluid.speel("snurk")
			await pauze(1.8)
		"danst":
			for i in 6:
				if gestopt or not is_instance_valid(s): return
				Geluid.toon("tinkel", [0, 4, 7, 12, 7, 4][i], -6.0)
				if pluis: s.hop(12.0)
				else:
					s.kijkt = 3 if s.kijkt == 0 else 0
					s.doe("juich", 420)
					s.create_tween().tween_method(func(g: float) -> void: if is_instance_valid(s): s.hoog = sin(g * PI) * 10.0, 0.0, 1.0, 0.3)
				deeltjes.strooi("noot", s.position - Vector2(0, 50), 2, 16.0)
				await pauze(0.36)
		"eet":
			for i in 3:
				if gestopt or not is_instance_valid(s): return
				Geluid.speel("hap", -2.0)
				if pluis: s.praat = true
				else: s.doe("hap" if Platen.heeft("dieren", s.plaat + "/hapA/0") or Platen.heeft("dieren", s.plaat + "/hap/0") else "blij", 420)
				deeltjes.strooi("kruimel", s.position - Vector2(-8, 22), 7, 10.0)
				_ding.wiebel()
				await pauze(0.5)
			if pluis and is_instance_valid(s): s.praat = false
		"staat":
			if not pluis: s.doe("juich", 1100)
			else: s.hop(10.0)
			deeltjes.strooi("ster", s.position - Vector2(0, 50), 12, 26.0)
			Geluid.speel("ster")
			await pauze(1.0)

# ------------------------------------------------------------------ draaien

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or e is InputEventScreenTouch and e.index != 0: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _neer(e.position)
		else: _los()
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _pak >= 0:
		accept_event()
		var w := _wiel[_pak]
		var h := rad_to_deg((e.position - w["m"]).angle())
		var d := wrapf(h - _pak_hoek, -180.0, 180.0)
		_pak_hoek = h
		var nu := Time.get_ticks_msec()
		var dt := maxf(0.008, (nu - _pak_tijd) / 1000.0)
		_pak_tijd = nu
		_bewoog += absf(d)
		w["v"] = lerpf(w["v"], clampf(d / dt, -1100.0, 1100.0), 0.5)
		_draai(w, d)
		stil = 0.0

func _neer(p: Vector2) -> void:
	stil = 0.0
	for i in 3:
		var w := _wiel[i]
		if p.distance_to(w["m"]) < w["r"] + 6.0:
			geen_vinger()
			_pak = i
			_pak_hoek = rad_to_deg((p - w["m"]).angle())
			_pak_tijd = Time.get_ticks_msec()
			_bewoog = 0.001
			w["v"] = 0.0
			w["naar"] = INF
			lezer.breek()
			if praat() and not helpt: hou_op()
			return
	var q := op_toneel(p)
	for n: Node2D in ([_speler, _ding, punt] + _wachters): if n != null and is_instance_valid(n) and n.vlak().has_point(q):
		if n == _speler and n.has_method("hop"): n.hop()
		elif n.has_method("wiebel"): n.wiebel()
		if "plaat" in n and n.plaat != "": n.doe("wuif", 900)
		Geluid.speel("plop", -6.0)
		return

func _los() -> void:
	if _pak < 0: return
	var w := _wiel[_pak]
	_pak = -1
	if _bewoog < 6.0: w["naar"] = roundf(w["hoek"] / 90.0) * 90.0 + 90.0      # een tik: een kwartslag
	elif absf(w["v"]) < 60.0 or Time.get_ticks_msec() - _pak_tijd > 120: w["naar"] = roundf(w["hoek"] / 90.0) * 90.0
	if w["naar"] != INF: w["v"] = 0.0
	stil = 0.0

func _draai(w: Dictionary, d: float) -> void:
	var was := roundi(w["hoek"] / 90.0)
	w["hoek"] += d
	var nu := roundi(w["hoek"] / 90.0)
	if nu == was: return
	w["nr"] += nu - was
	Geluid.speel("klik", -5.0)
	_schrijf()

func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for i in 3:
		var w := _wiel[i]
		if i == _pak: continue
		if w["naar"] != INF:
			var d: float = move_toward(w["hoek"], w["naar"], (60.0 + absf(w["naar"] - w["hoek"]) * 7.0) * delta) - w["hoek"]
			_draai(w, d)
			if absf(w["hoek"] - w["naar"]) < 0.2:
				w["naar"] = INF
				stil = 0.0
		elif w["v"] != 0.0:
			_draai(w, w["v"] * delta)
			w["v"] *= exp(-1.5 * delta)
			if absf(w["v"]) < 70.0:
				w["naar"] = (ceilf(w["hoek"] / 90.0) if w["v"] > 0.0 else floorf(w["hoek"] / 90.0)) * 90.0
				w["v"] = 0.0
			stil = 0.0
	queue_redraw()
	_voor.queue_redraw()

func vlakken() -> Dictionary:
	var uit := {}
	for i in 3: uit["wiel:%d" % i] = Rect2(_wiel[i]["m"] - Vector2(1, 1) * _wiel[i]["r"], Vector2(2, 2) * _wiel[i]["r"])
	if is_instance_valid(_kaart): for n in _kaart.zin.get_child_count(): uit["woord:%d" % n] = _kaart.zin.woord_vlak(n)
	return uit
func stand() -> Dictionary: return super().merged({"spel": "molen", "zin": _tekst, "leest": lezer.bezig, "draait": _draait(), "keer": _keer})

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var b: String = _achter[0]
	draw_rect(Rect2(0, 0, size.x, _vloer + 20.0), Color("a8d58c") if b != "nacht" else Color("1d2350"))
	if b == "nacht":
		for i in 16: draw_rect(Rect2(0, _vloer * i / 16.0, size.x, _vloer / 16.0 + 1.0), Color("161c42").lerp(Color("544e86"), i / 15.0))
		for q: Array in _sterren: draw_rect(Rect2(Vector2(q[0].x / 270.0 * size.x, q[0].y / 220.0 * _vloer), Vector2(2, 2) * _f), Color(1, 0.97, 0.8, 0.45 + 0.55 * sin(_t * 1.5 + q[1])))
		return
	if b == "lucht":                                         # hoog in de lucht, met wolken die langsdrijven
		for i in 16: draw_rect(Rect2(0, _vloer * i / 16.0, size.x, _vloer / 16.0 + 1.0), Color("7fb4ea").lerp(Color("dff0ee"), i / 15.0))
		for i in 6:
			var q := Plaatjes.spul("wolk#%d" % (i % 4))
			var m: Vector2 = q.maat() * _f * (0.7 + 0.25 * (i % 3))
			draw_texture_rect(q.tex, Rect2(Vector2(fposmod(i * 97.0 + _t * (5.0 + i * 2.0), size.x + 160.0) - 130.0, _vloer * (0.08 + 0.15 * i)), m), false, Color(1, 1, 1, 0.8))
		return
	var a := Platen._textuur("res://spelletjes/bord/achter.png") if b == "wei" else Platen.beeld(b)
	if a == null: return
	var s := maxf(_f, size.x / 270.0)
	var y := toneel.position.y - float(_achter[1]) * s                 # de rijen van het beeld lopen gelijk met die van het toneel
	if y > 0.0: y = 0.0
	draw_texture_rect(a, Rect2(Vector2((size.x - 270.0 * s) * 0.5, y), a.get_size() * s), false)

func _teken_voor(c: Control) -> void:
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _slaap and is_instance_valid(_speler):
		var p := op_scherm(_speler.position + Vector2(20, -44))
		for i in 3:
			var g := fmod(_t * 0.4 + i / 3.0, 1.0)
			c.draw_string(Stijl.LEES_VET, p + Vector2(g * 34.0 + sin(g * 9.0) * 5.0, -g * 60.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(18 + g * 20), Color(1, 1, 1, sin(g * PI)))
	if _doek > 0.0:                                                    # het doek van een molenwiek gaat ervoor
		var h := (_vloer + 4.0) * _doek
		c.draw_rect(Rect2(0, 0, size.x, h), Color("f3a9ba"))
		var n := int(size.x / 36.0) + 1
		for i in n: c.draw_rect(Rect2(i * 36.0, 0, 18.0, h), Color("fbcbd5"))
		for i in n * 2: c.draw_circle(Vector2(i * 18.0 + 9.0, h), 9.0, Color("fbcbd5") if i % 2 == 0 else Color("f3a9ba"))
	# de wand van de molen: groene planken, een witte balk
	var w := Rect2(0, _vloer, size.x, size.y - _vloer)
	c.draw_rect(w, Color("5d9e8d"))
	for i in int(w.size.y / 22.0) + 1:
		c.draw_rect(Rect2(0, w.position.y + i * 22.0, size.x, 18.0), Color("7abca6") if i % 2 == 0 else Color("74b5a0"))
		c.draw_rect(Rect2(0, w.position.y + i * 22.0, size.x, 2.0), Color("9dd5bf"))
	c.draw_rect(Rect2(0, _vloer - 5.0, size.x, 13.0), Color("7a5b45"))
	c.draw_rect(Rect2(0, _vloer - 3.0, size.x, 8.0), Color("fffaf0"))
	c.draw_rect(Rect2(0, _vloer + 2.0, size.x, 3.0), Color("e4dcd4"))
	for i in 3:
		var q := _wiel[i]
		var m: Vector2 = q["m"]
		var r: float = q["r"]
		c.draw_circle(m, r * 0.97, Color("4b7f77"))
		c.draw_circle(m, r * 0.90, Color("c2e8d6") if i != _pak else Color("e2f6ea"))
		c.draw_arc(m, r * 0.94, 0.0, TAU, 40, STREEP[i], 4.0)
		var hk := fposmod(q["hoek"], 90.0)
		var p := Plaatjes.spul("wiel/%s#%d" % [KLEUR[i], int(hk / 7.5) % 12])
		var g := p.maat() * r * 1.84 / 96.0
		c.draw_texture_rect(p.tex, Rect2(m - g * 0.5, g), false)
		if not _draait() and (_tekst == _gedaan or _keer == 0 and _bewoog == 0.0):      # draai maar: een pijl loopt rond
			var a0 := _t * 1.6 + i * 2.0
			c.draw_arc(m, r * 0.82, a0, a0 + 1.5, 14, Color(1, 1, 1, 0.85), 4.0)
			var e := m + Vector2.from_angle(a0 + 1.55) * r * 0.82
			var d := Vector2.from_angle(a0 + 1.55 + PI * 0.5)
			c.draw_colored_polygon(PackedVector2Array([e + d * 11.0, e + d.orthogonal() * 9.0, e - d.orthogonal() * 9.0]), Color(1, 1, 1, 0.9))
	# elk stuk van de zin heeft de kleur van zijn wiek
	if is_instance_valid(_kaart):
		var n := 0
		for i in 3: for _w in _wat_staat(_wiel[i]).split(" "):
			if n < _kaart.zin.get_child_count():
				var v := _kaart.zin.woord_vlak(n)
				var o := get_global_rect().position
				_strepen.append([Rect2(v.position.x - o.x, v.end.y - o.y - 5.0, v.size.x, 4.0), STREEP[i]])
			n += 1
		_strepen_laag.queue_redraw()

var _strepen: Array = []
var _strepen_laag := Control.new()
func _ready() -> void:
	_strepen_laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strepen_laag.z_index = 3985
	add_child(_strepen_laag)
	_strepen_laag.draw.connect(func() -> void:
		for q: Array in _strepen: _strepen_laag.draw_rect(q[0], q[1])
		_strepen.clear())
