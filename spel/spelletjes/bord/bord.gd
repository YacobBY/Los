# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## Het lege bord. Het kind legt zelf letters neer (tikken of slepen); elke letter zegt zijn klank als je hem pakt. Een tik op het bord, of een veeg over de letters, en het zegt wat er ligt.
## Een letter eraf: trek hem van het bord. Alles eraf: het wolkje. Dat hangt in de lucht, en komt naar het bord toe als het woord gelezen is.
## Wat er op een bord staat, dat is het: een woord met een plaatje staat er, met een poef. Is het geen woord, dan komt er een pluizig beestje dat zo heet, en dat blijft hier wonen
## (Bewoners: hoogstens twaalf, en dan gaat de oudste op reis). Een paar woorden doen iets (DOET): "hup", "slaap", "boe", "uit". Bij een scheldwoord wordt het beestje rood en rent weg.
const KLANKEN: Array[String] = ["b", "c", "d", "f", "g", "h", "j", "k", "l", "m", "n", "p", "r", "s", "t", "v", "w", "x", "y", "z", "a", "e", "i", "o", "u", "aa", "ee", "oo", "uu", "oe", "ie", "ij", "ei", "ui", "eu", "ou", "ng", "ch"]
## Alle letters liggen in het rek, want een kind wil zijn eigen naam leggen: Finn, Yara, Max. Deze klinken als een ander (ei en ij zijn dezelfde klank). Heeft een klank nog geen opname,
## dan tikt het hout alleen; komt de opname erbij in stem/klank, dan zegt hij vanzelf zijn klank.
const KLINKT_ALS := {"ei": ["ij"], "c": ["k"], "x": ["k", "s"], "y": ["i"]}
const MEEST := 6                         ## zoveel letters passen er op een telefoon; op een breed scherm een meer. Genoeg voor de meeste namen
const MINST := 3
const PER_RIJ := 8
const HOUT := Color("d0a87a")
const HOUT_LICHT := Color("e2c094")
const HOUT_DIEP := Color("9a7450")
const NERF := Color("b98f62")
const DOET := {"hup": "hup", "hop": "hup", "slaap": "slaap", "boe": "boe", "uit": "uit", "aan": "aan", "nat": "nat", "los": "los", "dans": "dans", "hoi": "hoi", "weg": "weg", "ren": "ren", "loop": "ren", "donker": "uit", "regen": "nat", "wind": "los"}
## Echte scheldwoorden. Hier staan ze alleen om ze te herkennen; er klinkt niets, en het beestje blijft niet.
const SCHELDT := ["kut", "lul", "hoer", "slet", "pik", "neuk", "fuk", "fok", "sjit", "shit", "trut", "teef", "tering", "tyfus", "kanker", "kenker", "mongol", "eikel", "sukkel", "klote", "kloot", "reet", "tiet", "bits", "debiel", "sekreet", "flikker", "nazi", "hitler", "kutt", "lull", "hoeren", "kuthoer", "kk", "seks"]
## Een naam die ook een woord is: wie zo heet wil een beestje. (Roos krijgt een roos.)
const NAMEN := ["bas", "lot", "ben", "noor", "koen", "jet", "kees", "loes", "tom", "teun", "sam", "sem", "lars", "bram", "max", "storm", "mees", "toon", "leen", "rik", "rob", "bob", "klaas", "kaat", "tim", "pim", "wim", "kim", "don", "ron", "jan", "piet", "roel", "rein", "mies", "miep", "anna", "lisa", "emma", "bo", "jip", "rens", "sil", "hugo", "nina", "lina", "mila", "saar", "daan", "fien", "pien", "siem", "ties", "guus", "gijs", "luuk", "tijn", "stijn", "jens", "sven", "isa", "eva", "evi", "liv", "noa", "yara", "iris", "rosa", "vera", "tara", "sara", "nora"]
## Dit zijn er geen, en een kind vindt ze grappig: ze krijgen gewoon een beestje, met rode wangen van het lachen.
const GIEBELT := ["pies", "plas", "scheet", "kont", "bil", "piemel", "drol", "kak", "pis", "snot", "boer"]

class Voor extends Control:                  ## het bord, het rek en de letter in je hand, over het toneel heen
	var spel: Control
	func _draw() -> void: spel._teken_voor(self)

var _letters: Array[Dictionary] = []      ## {k, p: waar hij nu is, h: hoe hoog hij hupt}
var _weg_wind: Array[Dictionary] = []     ## letters die wegwaaien {k, p, v, d, t}
var _aait: Node2D                         ## dit beestje wordt nu geaaid
var _hand := {}                           ## {k, p, begin, van: "rek" | "bord", nr: de letter waar je op begon, over: de letters waar je overheen veegde}
var _rek: Array[String] = []
var _voor := Voor.new()
var _bord := Rect2()
var _rekvak := Rect2()
var _blaas := Rect2()                     ## waar het wolkje nu is
var _lucht := Rect2()                     ## en zijn plek in de lucht
var _blaast := 0.0
var _weer := 0                            ## zo vaak is dit woord al nog eens gezegd
var _aan := -1                            ## dit blokje licht op
var _heel := false                        ## het hele woord klinkt
var _schud := 0.0
var _klaar_voor := ""                     ## dit woord is al gezegd
var _zegt := 0                            ## elke keer dat het bord iets zegt een ander nummer: pakt het kind een letter, dan houdt het op
var _bezig := false
var _gast: Node2D                         ## het ding dat er nu staat
var _gast_woord := ""
var _gast_bord: NaamBord
var _bordjes: Array[NaamBord] = []
var _bewoners: Array[Node2D] = []
var _nacht := 0.0
var _nacht_wil := 0.0
var _regen := 0.0
var _t := 0.0
var _rij0 := 0.0                          ## zoveel rijen van het beeld steken boven het scherm uit
var _f := 1.0
var _hints := 0
var _keer := 0
var _echt := {}
var _sterren: Array[Vector2] = []

func maak(_g: Dictionary) -> void:
	Geluid.sfeer("wind")
	_rek = KLANKEN.duplicate()
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://spelletjes/gemeen/woorden.json")) if FileAccess.file_exists("res://spelletjes/gemeen/woorden.json") else null
	if j is Dictionary: for w: String in j.get("woorden", []): _echt[w] = true
	_voor.spel = self
	_voor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voor.z_index = 3970
	_voor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_voor)
	punt = Pop.dier("egel@punt", Vector2(34, 200), 0)
	toneel.add_child(punt)
	for i in 26: _sterren.append(Vector2(randf() * 270.0, randf() * 84.0))

func _per_rij() -> int: return PER_RIJ if size.x < 560.0 else 10
func _meest() -> int: return MEEST if _bord.size.x < 390.0 else MEEST + 1

func leg() -> void:
	var v := veilig()
	_f = size.x / 270.0
	var n := _per_rij()
	var rijen := ceili(float(_rek.size()) / n)
	var stap := Vector2(minf((v.size.x - 8.0) / n, 78.0), clampf((v.size.y - 380.0) / rijen, 46.0, 62.0))
	_rekvak = Rect2(Vector2((size.x - stap.x * n) * 0.5, v.end.y - stap.y * rijen - 8.0), Vector2(stap.x * n, stap.y * rijen))
	var b := minf(v.size.x - 20.0, 480.0)
	_bord = Rect2((size.x - b) * 0.5, _rekvak.position.y - 104.0 - 14.0, b, 104.0)
	_lucht = Rect2(v.end.x - 96.0, v.position.y + 10.0, 88.0, 68.0)
	_blaas = _wolkplek()
	_rij0 = clampf(226.0 - _bord.position.y / _f, 0.0, 70.0)
	toneel.scale = Vector2(_f, _f)
	toneel.position = Vector2(0, -_rij0 * _f)
	var voorrand := _voorrand()
	punt.position = Vector2(30, voorrand - 4.0)
	for p in _bewoners:
		p.gebied = _wei()
		p.position = Vector2(clampf(p.position.x, p.gebied.position.x, p.gebied.end.x), clampf(p.position.y, p.gebied.position.y, p.gebied.end.y))
	if _gast != null and is_instance_valid(_gast): _gast.position = _gastplek(_gast_woord)
	for l in _letters: l["p"] = _vak(_letters.find(l)).get_center()
	queue_redraw()

## Is het woord gelezen, dan komt het wolkje bij het bord hangen: je ziet dat je opnieuw kunt beginnen.
func _wolkplek() -> Rect2: return Rect2(_bord.end.x - 74.0, _bord.position.y - 50.0, 88.0, 68.0) if _gelezen() and not _bezig else _lucht
func _gelezen() -> bool: return _letters.size() >= 2 and _klaar_voor == _woord()
func _voorrand() -> float: return (_bord.position.y - 12.0) / _f + _rij0          ## de laatste rij van de wei die je boven het bord ziet
func _wei() -> Rect2: return Rect2(22, 112, 226, maxf(20.0, _voorrand() - 112.0 - 26.0))
func _gastplek(w: String) -> Vector2: return Vector2(176, _voorrand() - 8.0) if w != "maan" else Vector2(196, _rij0 + 62.0)

func _zet_bewoner(n: String) -> Node2D:
	var p: Node2D = Pluisje.maak(n, Vector2(randf_range(40, 230), randf_range(120, 190)))
	p.gebied = _wei()
	toneel.add_child(p)
	_bewoners.append(p)
	return p

# ------------------------------------------------------------------ wat er na elkaar gebeurt: eerst voordoen, en dan helpen als het stil blijft

func verloop() -> void:
	for n: String in Bewoners.alle():                          # een voor een: elk beestje moet eerst getekend worden
		_zet_bewoner(n)
		await pauze(0.06)
	await pauze(0.3)
	if gestopt: return
	if _bewoners.is_empty():
		await zeg("bord_leeg")
		if _letters.is_empty(): _wijs_slepen()
		await zeg("bord_leg")
	else:
		for p in _bewoners: if randf() < 0.6: p.hop()
		await zeg("bord_hoi")
	while not gestopt:
		await pauze(0.4)
		if gestopt: return
		if _bezig or praat() or not _hand.is_empty(): continue
		var w := _woord()
		if _letters.size() >= 2 and w != _klaar_voor and stil > 2.6 and _hints == 0:      # de eerste keer vlug: een kind weet nog niet dat je erop kunt tikken
			_hints += 1
			vinger(PackedVector2Array([_bord.get_center() + Vector2(0, 14)]), 2, true)
			await zeg("bord_tik")
			stil = 0.0
			continue
		if stil < STIL_S + 3.0 * _hints: continue
		_hints += 1
		stil = 0.0
		if _hints > 5: continue                                    # dan kijkt het kind gewoon naar de beestjes
		if _letters.is_empty():
			_wijs_slepen()
			zeg("bord_jouw_naam" if _keer > 1 or _hints % 2 == 0 else "bord_leg")
		elif _letters.size() == 1: zeg("bord_nog_een")
		elif w != _klaar_voor:
			vinger(PackedVector2Array([_bord.get_center() + Vector2(0, 14)]), 2, true)
			zeg("bord_tik")
		else:
			_wijs_slepen(0)
			zeg("bord_ruil")

func _wijs_slepen(naar := -1) -> void:
	var k := _rek.find(["m", "t", "b", "v"][randi() % 4])
	if k < 0: k = 0
	var a := _rekvlak(k).get_center()
	var b := _vak(_letters.size() if naar < 0 else naar).get_center()
	vinger(PackedVector2Array([a, a.lerp(b, 0.5) + Vector2(20, 0), b]), 2, false, _rek[k])

func _woord() -> String: return "".join(_letters.map(func(l: Dictionary) -> String: return l["k"]))

# ------------------------------------------------------------------ waar alles is

func _vakken() -> int: return clampi(_letters.size() + 1, MINST, _meest())
func _vak(i: int) -> Rect2:
	var n := _vakken()
	var m := Vector2(minf((_bord.size.x - 24.0) / maxi(5, n) - 6.0, 78.0), 78.0)
	var som := n * m.x + (n - 1) * 6.0
	return Rect2(_bord.get_center().x - som * 0.5 + i * (m.x + 6.0), _bord.get_center().y - m.y * 0.5 + 1.0, m.x, m.y)
func _rekvlak(i: int) -> Rect2:
	var n := _per_rij()
	var s := Vector2(_rekvak.size.x / n, _rekvak.size.y / ceili(float(_rek.size()) / n))
	var in_rij := mini(n, _rek.size() - (i / n) * n)
	return Rect2(_rekvak.position + Vector2((i % n) * s.x + (n - in_rij) * s.x * 0.5, (i / n) * s.y), s).grow_individual(-2.0, -2.0, -2.0, -3.0)

func vlakken() -> Dictionary:
	var uit := {"bord": _bord, "blaas": _blaas}
	for i in _rek.size(): uit["rek:" + _rek[i]] = _rekvlak(i)
	for i in _letters.size(): uit["vak:%d" % i] = _vak(i)
	for p in _bewoners: if is_instance_valid(p): uit["beestje:" + p.naam] = toneel.get_global_transform() * (p.vlak() as Rect2)
	return uit
func stand() -> Dictionary: return super().merged({"spel": "bord", "woord": _woord(), "bezig": _bezig, "gast": _gast_woord, "bewoners": Bewoners.alle()})

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.index != 0: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _neer(e.position)
		else:
			if _aait != null and is_instance_valid(_aait): _aait.hop(8.0)
			_aait = null
			_op(e.position)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _aait != null and is_instance_valid(_aait):
		accept_event()
		stil = 0.0
		if _aait.vlak().grow(14.0).has_point(op_toneel(e.position)):      # wrijf maar door
			_aait.aai(0.8)
			if randf() < 0.12: deeltjes.strooi("glans", _aait.position - Vector2(randf_range(-12, 12), 30.0), 1, 4.0)
		else: _aait = null
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and not _hand.is_empty():
		accept_event()
		_sleep(e.position)

func _neer(p: Vector2) -> void:
	stil = 0.0
	geen_vinger()
	if _blaas.grow(4.0).has_point(p): return blaas()
	for i in _rek.size(): if _rekvlak(i).grow_individual(2.0, 2.0, 2.0, 3.0).has_point(p): return _pak(_rek[i], p, "rek")
	if _bord.grow_individual(0.0, 8.0, 0.0, 8.0).has_point(p):
		_hand = {"k": "", "p": p, "begin": p, "van": "bord", "nr": -1, "over": []}
		for i in _letters.size(): if _vak(i).grow(3.0).has_point(p): _hand["nr"] = i
		return
	_tik_toneel(p)

func _pak(k: String, p: Vector2, van: String) -> void:
	_zegt += 1
	if praat() and not helpt: hou_op()
	_hand = {"k": k, "p": p, "begin": p, "van": van, "nr": -1}
	Geluid.speel("tik", -8.0)
	_laat_horen(k)
	for q in _bewoners: if is_instance_valid(q): q.slaapt = false

func _laat_horen(k: String) -> void:
	if Hoofd.vlug or Hoofd.rust: return
	for q: String in (KLINKT_ALS.get(k, [k]) if not ResourceLoader.exists("res://stem/klank/%s.ogg" % k) else [k]):
		if not ResourceLoader.exists("res://stem/klank/%s.ogg" % q): continue
		Geluid.stem("klank/" + q)
		if k == "x": await pauze(Geluid.stem_duur() * 0.8)

## Een klank zegt zichzelf, ook een die als een ander klinkt.
func klank(k: String) -> void:
	if ResourceLoader.exists("res://stem/klank/%s.ogg" % k) or not KLINKT_ALS.has(k): await super(k)
	else: for q: String in KLINKT_ALS[k]: await super(q)

func _sleep(p: Vector2) -> void:
	stil = 0.0
	_hand["p"] = p
	if _hand["k"] == "":
		if _hand["nr"] >= 0 and (p.y < _bord.position.y - 10.0 or p.y > _bord.end.y + 10.0):      # een letter van het bord af trekken
			var l: Dictionary = _letters.pop_at(_hand["nr"])
			_hand["k"] = l["k"]
			_klaar_voor = ""
			_aan = -1
			_zegt += 1
			_laat_horen(l["k"])
		elif absf(p.x - _hand["begin"].x) > 10.0: _veeg(p.x)          # over het bord heen: dan lees je
	var hier := op_toneel(p)
	for q in _bewoners: if is_instance_valid(q): q.kijk_naar(hier)

## De vinger gaat over de letters: elke letter waar hij komt zegt zijn klank. Er verschuift niets.
func _veeg(x: float) -> void:
	for i in _letters.size():
		if i in _hand["over"] or x < _vak(i).position.x - 3.0 or x > _vak(i).end.x + 3.0: continue
		if _hand["over"].is_empty():                                # hier begint hij: wat er nog klonk houdt op
			_zegt += 1
			if praat() and not helpt: hou_op()
			geen_vinger()
		_hand["over"].append(i)
		_aan = i
		_letters[i]["h"] = 1.0
		_laat_horen(_letters[i]["k"])

func _op(p: Vector2) -> void:
	if _hand.is_empty(): return
	var h := _hand
	_hand = {}
	stil = 0.0
	for q in _bewoners: if is_instance_valid(q): q.kijk = Vector2.ZERO
	if h["k"] == "":                                                     # een tik op het bord, of een veeg eroverheen
		_aan = -1
		var heel: bool = h["over"].size() == _letters.size() and _letters.size() > 1
		if heel: await pauze(0.3)                                       # de laatste klank mag uitklinken
		if not gestopt: zeg_het(heel)
		return
	if h["van"] == "rek" and p.distance_to(h["begin"]) < 14.0: return _erbij(h["k"], h["begin"], _letters.size())
	if _bord.grow(8.0 if h["van"] == "bord" else 34.0).has_point(p) or h["van"] == "rek" and p.y < _rekvak.position.y and p.y > _bord.position.y - 80.0:      # trok je hem eraf, dan blijft hij eraf
		var i := 0
		while i < _vakken() - 1 and p.x > _vak(i).end.x + 3.0: i += 1
		_erbij(h["k"], p, i, h["van"] == "rek")
	else:
		_waai(h["k"], p)
		if h["van"] == "bord": _klaar_voor = ""
		Geluid.speel("zwiep", -6.0)

## Een letter op het bord, op plek `i`. Ligt daar al een letter en komt deze uit het rek, dan ruilen ze.
func _erbij(k: String, van: Vector2, i: int, ruil := false) -> void:
	var l := {"k": k, "p": van, "h": 0.0}
	if ruil and i < _letters.size():
		_waai(_letters[i]["k"], _letters[i]["p"])
		_letters[i] = l
	elif _letters.size() >= _meest():
		_waai(k, van)
		_schud = 0.5
		Geluid.speel("boing", -8.0)
		if not praat():
			vinger(PackedVector2Array([_blaas.get_center()]), 2, true)
			zeg("bord_vol")
		return
	else: _letters.insert(mini(i, _letters.size()), l)
	_klaar_voor = ""
	_hints = mini(_hints, 1)
	Geluid.speel("bord_neer", -7.0)

func _waai(k: String, p: Vector2) -> void: _weg_wind.append({"k": k, "p": p, "v": Vector2(randf_range(-420, -260), randf_range(-240, -60)), "d": randf_range(-7, -3), "t": 0.0})

## Het wolkje blaast het bord leeg.
func blaas() -> void:
	_blaast = 1.0                                              # het wolkje schiet naar beneden, en weer omhoog
	_zegt += 1
	Geluid.speel("windvlaag")
	for l in _letters: _waai(l["k"], l["p"])
	_letters.clear()
	_klaar_voor = ""
	for p in _bewoners: if is_instance_valid(p) and randf() < 0.5: p.hop(6.0)

func _tik_toneel(p: Vector2) -> void:
	var q := op_toneel(p)
	var raak: Node2D = null
	for b in _bewoners: if is_instance_valid(b) and b.vlak().grow(6.0).has_point(q) and (raak == null or b.position.y > raak.position.y): raak = b
	if raak != null:
		_aait = raak                                             # aaien: hij doet zijn ogen dicht van plezier, en zegt hoe hij heet
		raak.aai(1.5)
		Geluid.speel("plop", -10.0)
		_naambordje(raak)
		if not praat(): stemmetje(raak, raak.naam)
		return
	if _gast != null and is_instance_valid(_gast) and _gast.vlak().grow(5.0).has_point(q): return _gast_doet()
	if punt.vlak().grow(6.0).has_point(q):
		punt.doe("juich", 800)
		if not praat() and not _bezig:
			if _letters.size() >= 2 and _klaar_voor != _woord():
				vinger(PackedVector2Array([_bord.get_center() + Vector2(0, 14)]), 2, true)
				zeg("bord_tik")
			else:
				_wijs_slepen()
				zeg("bord_leg")

func _gast_doet() -> void:
	_gast.wiebel()
	Geluid.speel(Plaatjes.geluid(_gast_woord), -2.0)
	if _gast.plaat != "": _gast.doe(["juich", "wuif", "blij"][randi() % 3], 1100)

## Het bordje met zijn naam, even boven zijn kop.
func _naambordje(p: Node2D) -> void:
	for q in p.get_children(): q.queue_free()
	var n := NaamBord.maak(p.naam)
	n.position = Vector2(0, (p.vlak().position.y - p.position.y) / p.scale.y - 17.0)
	p.add_child(n)
	n.schud()
	n.create_tween().tween_callback(n.queue_free).set_delay(2.6)

# ------------------------------------------------------------------ wat er staat, dat is het

## `geveegd`: het kind veegde zelf over alle letters, en heeft de klanken dus al gehoord.
func zeg_het(geveegd := false) -> void:
	if _letters.is_empty():
		_schud = 0.4
		Geluid.speel("boing", -10.0)
		if not praat():
			_wijs_slepen()
			zeg("bord_leg")
		return
	_zegt += 1
	var z := _zegt
	_bezig = true
	hou_op()
	geen_vinger()
	var w := _woord()
	_weer = _weer + 1 if w == _klaar_voor else 0
	for i in _letters.size() if not geveegd else 0:
		if z != _zegt or gestopt: break
		_aan = i
		_letters[i]["h"] = 1.0
		await klank(_letters[i]["k"])
		await pauze(0.07)
	_aan = -1
	if z == _zegt and not gestopt:
		await pauze(0.1)
		if _letters.size() > 1:
			_heel = true
			for l in _letters: l["h"] = 0.7
			await spreek(w)
			_heel = false
	if z == _zegt and not gestopt:
		stil = 0.0
		_hints = 1
		_klaar_voor = w
		if _letters.size() > 1: await kom(w)
		elif not gestopt: zeg("bord_nog_een")
	_bezig = false
	if z == _zegt and not gestopt and _weer >= 1 and _gelezen() and not praat(): vinger(PackedVector2Array([_wolkplek().get_center()]), 2, true)      # steeds hetzelfde woord: wijs het wolkje aan

func kom(w: String) -> void:
	_keer += 1
	if w in SCHELDT or w.trim_suffix("s") in SCHELDT: await _scheldt(w)
	elif DOET.has(w): await _doet(w)
	elif Plaatjes.heeft(w): await _ding(w)
	elif _echt.has(w) and not w in NAMEN: await _echt_woord(w)
	else: await _beestje(w)

func _gast_weg() -> void:
	if _gast_bord != null and is_instance_valid(_gast_bord): _gast_bord.queue_free()
	_gast_bord = null
	if _gast != null and is_instance_valid(_gast):
		var g := _gast
		var t := create_tween()
		t.tween_property(g, "rek", Vector2(0.1, 0.1), 0.16)
		t.tween_callback(g.queue_free)
	_gast = null
	_gast_woord = ""

func _ding(w: String) -> void:
	gedaan.append("woord:" + w)
	_gast_weg()
	var waar := _gastplek(w)
	poef(waar, 30.0)
	punt.doe("schrik", 500)
	await pauze(0.14)
	if gestopt: return
	_gast = Plaatjes.van(w, waar)
	_gast_woord = w
	var m: Vector2 = _gast.maat() * 1.5                                      # wat er komt staat vooraan, en is dus groot
	if _gast.scale.x < 1.5 and m.x < 150.0 and m.y < minf(150.0, _voorrand() - _rij0 - 30.0): _gast.scale = Vector2(1.5, 1.5)
	if w == "maan": _gast.schaduw = false
	toneel.add_child(_gast)
	_gast.komt_op()
	if w == "maan": _nacht_wil = 1.0
	Geluid.speel("ster")
	for p in _bewoners: if is_instance_valid(p):
		p.kijk_naar(waar)
		if randf() < 0.7: p.hop(8.0)
	await pauze(0.3)
	if gestopt or not is_instance_valid(_gast): return
	_gast_bord = NaamBord.maak(w)
	_gast_bord.position = Vector2(clampf(waar.x, 40.0, 230.0), maxf(_gast.vlak().position.y - 6.0, _rij0 + 20.0))
	toneel.add_child(_gast_bord)
	_gast_bord.schud()
	_gast_doet()
	punt.doe("juich", 1000)
	await pauze(0.9)
	if not gestopt and _keer % 3 == 1 and _hand.is_empty(): zeg(["bord_staat_echt", "bord_uit_letters", "bord_wat_je_legt"][_keer / 3 % 3])

## Een echt woord, maar er is (nog) geen plaatje van: het komt op een bordje in het gras.
func _echt_woord(w: String) -> void:
	gedaan.append("echt:" + w)
	_gast_weg()
	var waar := Vector2(randf_range(90, 190), _voorrand() - 16.0)
	poef(waar, 18.0)
	await pauze(0.12)
	if gestopt: return
	var n := NaamBord.maak(w)
	n.scale = Vector2(1.7, 1.7)
	n.position = waar - Vector2(0, 26)
	toneel.add_child(n)
	n.schud()
	_bordjes.append(n)
	if _bordjes.size() > 2:
		var oud: NaamBord = _bordjes.pop_front()
		if is_instance_valid(oud): oud.queue_free()
	Geluid.speel("gelukt", -4.0)
	punt.doe("juich", 900)
	await pauze(0.4)
	if not gestopt: zeg("bord_echt_woord")

func _beestje(w: String) -> void:
	_gast_weg()
	for p in _bewoners: if is_instance_valid(p) and p.naam == w:             # die woont hier al
		gedaan.append("thuis:" + w)
		p.druk = true
		p.slaapt = false
		await p.ga(Vector2(178, _voorrand() - 12.0), 90.0)
		if gestopt or not is_instance_valid(p): return
		p.hop(18.0)
		_naambordje(p)
		await stemmetje(p, w)
		if is_instance_valid(p): p.druk = false
		if not gestopt: zeg("bord_al_thuis")
		return
	gedaan.append("beestje:" + w)
	var waar := Vector2(178, _voorrand() - 10.0)
	poef(waar, 24.0)
	punt.doe("schrik", 700)
	await pauze(0.14)
	if gestopt: return
	var weg := Bewoners.erbij(w)
	var b := _zet_bewoner(w)
	b.druk = true
	b.position = waar
	b.gebied = _wei()
	b.scale = Vector2(1.5, 1.5)
	if not Hoofd.rust:
		b.rek = Vector2(0.1, 0.1)
		b.create_tween().tween_property(b, "rek", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Geluid.speel("plop")
	await pauze(0.5)
	if gestopt or not is_instance_valid(b): return
	b.hop(20.0)
	if w in GIEBELT: create_tween().tween_property(b, "schaam", 0.45, 0.4)
	_naambordje(b)
	await stemmetje(b, w)                                                    # hij zegt zelf hoe hij heet
	await pauze(0.35)
	if gestopt: return
	if _hand.is_empty(): zeg(["bord_nieuw", "bord_kom_wonen", "bord_wie_is_dat"][_keer % 3])
	await pauze(0.8)
	if gestopt or not is_instance_valid(b): return
	b.druk = false
	if w in GIEBELT: create_tween().tween_property(b, "schaam", 0.0, 2.0)
	if not Hoofd.rust: b.create_tween().tween_property(b, "scale", Vector2.ONE, 1.6)
	else: b.scale = Vector2.ONE
	b.ga(Vector2(randf_range(60, 220), randf_range(_wei().position.y, _wei().end.y)), 34.0)
	if weg != "": await _op_reis(weg)

## Er is geen plaats meer: wie hier het langst woont pakt zijn koffertje en gaat op reis.
func _op_reis(n: String) -> void:
	gedaan.append("reis:" + n)
	for p in _bewoners.duplicate(): if is_instance_valid(p) and p.naam == n:
		_bewoners.erase(p)
		p.druk = true
		p.koffer = true
		p.slaapt = false
		await pauze(0.4)
		if gestopt or not is_instance_valid(p): return
		p.hop(12.0)
		_naambordje(p)
		zeg("bord_op_reis")
		await pauze(1.5)
		if gestopt or not is_instance_valid(p): return
		await p.ga(Vector2(310, p.position.y - 8.0), 40.0)
		if is_instance_valid(p): p.queue_free()

## Een scheldwoord: het beestje hoort hoe het heet, wordt rood, en rent weg. Het blijft niet.
func _scheldt(_w: String) -> void:
	gedaan.append("scheldt")
	_gast_weg()
	var waar := Vector2(178, _voorrand() - 10.0)
	poef(waar, 24.0)
	await pauze(0.14)
	if gestopt: return
	var b: Node2D = Pluisje.maak(["miep", "boel", "wam", "toef"][randi() % 4], waar)
	b.druk = true
	b.scale = Vector2(1.5, 1.5)
	toneel.add_child(b)
	await pauze(0.5)
	if gestopt or not is_instance_valid(b): return
	for q: Array in [["verlegen", 0], ["verlegen", 1], ["weg", 0], ["weg", 1]]:      # eerst zijn rode beeldjes: op een trage telefoon is hij anders al weg voor hij rood is
		Pluisje.plaat(b.naam, q[0], q[1], true)
		await boom_().process_frame
		if gestopt or not is_instance_valid(b): return
	b.schrik = 1.4
	create_tween().tween_property(b, "schaam", 1.0, 1.0)
	Geluid.speel("piep")
	punt.doe("schrik", 1200)
	await pauze(1.1)
	if gestopt or not is_instance_valid(b): return
	zeg("bord_rood")
	Geluid.speel("zwiep")
	await b.ga(Vector2(320, waar.y - 6.0), 150.0)
	if is_instance_valid(b): b.queue_free()

## Een paar woorden zijn niet een ding, maar doen iets.
func _doet(w: String) -> void:
	gedaan.append("doet:" + w)
	var allen: Array = _bewoners.filter(func(p: Variant) -> bool: return is_instance_valid(p))
	match DOET[w]:
		"hup":
			Geluid.speel("boing")
			for i in 3:
				for p: Node2D in allen: if is_instance_valid(p): p.hop(18.0)
				punt.spring(punt.position, 22.0, 0.34)
				if _gast != null and is_instance_valid(_gast): _gast.spring(_gast.position, 22.0, 0.34)
				await pauze(0.62)
		"slaap":
			_nacht_wil = 1.0
			for p: Node2D in allen: p.slaapt = true
			punt.houding = "slaapt"
			Geluid.speel("snurk")
			await pauze(3.2)
			punt.houding = ""
		"boe":
			Geluid.speel("plof")
			_schud = 0.6
			for p: Node2D in allen:
				p.schrik = 1.0
				p.slaapt = false
				p.hop(12.0)
			punt.doe("schrik", 1200)
			await pauze(1.0)
		"uit": _nacht_wil = 1.0
		"aan": _nacht_wil = 0.0
		"nat":
			_regen = 4.0
			Geluid.speel("plons", -6.0)
			for p: Node2D in allen: p.hop(8.0)
		"los":
			for l in _letters: l["h"] = 2.2
			Geluid.speel("plop_los")
			await pauze(0.5)
			if not gestopt: blaas()
		"dans":
			for i in 5:
				Geluid.toon("tinkel", [0, 4, 7, 4, 12][i], -6.0)
				for p: Node2D in allen: if is_instance_valid(p):
					p.hop(10.0)
					p.kijkt = -p.kijkt
				deeltjes.strooi("noot", Vector2(randf_range(50, 220), _voorrand() - 30.0), 4, 20.0)
				await pauze(0.5)
		"hoi":
			for p: Node2D in allen: p.hop(14.0)
			punt.doe("wuif", 1500)
			await zeg("bord_hoi")
		"weg":
			_gast_weg()
			for p: Node2D in allen: _uit_en_thuis(p)
			punt.doe("schrik", 800)
			await pauze(1.6)
		"ren":
			for i in 3:
				for p: Node2D in allen: if is_instance_valid(p): p.ga(Vector2(randf_range(30, 240), clampf(p.position.y + randf_range(-14, 14), _wei().position.y, _wei().end.y)), 120.0)
				await pauze(0.9)

func _uit_en_thuis(p: Node2D) -> void:
	p.druk = true
	var thuis := p.position
	await p.ga(Vector2(-40 if randf() < 0.5 else 310, p.position.y), 130.0)
	await pauze(1.2 + randf())
	if gestopt or not is_instance_valid(p): return
	await p.ga(thuis, 60.0)
	if is_instance_valid(p): p.druk = false

# ------------------------------------------------------------------ tekenen

func _process(delta: float) -> void:
	super(delta)
	_t += delta
	_schud = maxf(0.0, _schud - delta)
	_blaast = maxf(0.0, _blaast - delta)
	_regen = maxf(0.0, _regen - delta)
	_nacht = move_toward(_nacht, _nacht_wil, delta * 0.8)
	if _nacht_wil > 0.0 and _nacht >= 1.0 and stil > 9.0 and not _bezig and _gast_woord != "maan": _nacht_wil = 0.0
	if _gast_woord != "maan" and _klaar_voor != "uit" and _klaar_voor != "slaap" and _nacht >= 1.0 and _bezig: _nacht_wil = 0.0
	for n in toneel.get_children(): if n != deeltjes: n.modulate = Color.WHITE.lerp(Color(0.66, 0.68, 0.92), _nacht) if n != _gast or _gast_woord != "maan" else Color.WHITE      # de maan blijft licht
	for i in _letters.size():
		var l := _letters[i]
		l["p"] = (l["p"] as Vector2).lerp(_vak(i).get_center(), 1.0 - exp(-16.0 * delta)) if not Hoofd.rust else _vak(i).get_center()
		l["h"] = move_toward(l["h"], 0.0, delta * 3.4)
	for l in _weg_wind:
		l["t"] += delta
		l["p"] += l["v"] * delta
		l["v"] += Vector2(-240, 120) * delta
	_weg_wind = _weg_wind.filter(func(l: Dictionary) -> bool: return l["t"] < 1.6)
	var plek := _wolkplek()
	_blaas.position = _blaas.position.lerp(plek.position, 1.0 - exp(-5.0 * delta)) if not Hoofd.rust else plek.position
	queue_redraw()
	_voor.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("a8d58c"))
	var a := Platen._textuur("res://spelletjes/bord/achter.png")
	if a == null: return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect(a, Rect2(Vector2(0, -_rij0 * _f), a.get_size() * _f), false)
	if _nacht <= 0.0: return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.13, 0.36, 0.62 * _nacht))
	for i in _sterren.size():
		var p := Vector2(_sterren[i].x, _sterren[i].y - _rij0) * _f
		if p.y > 4.0: draw_rect(Rect2(p, Vector2(3, 3)), Color(1.0, 0.97, 0.8, _nacht * (0.5 + 0.5 * sin(_t * 2.0 + i))))

func _blok(op: CanvasItem, m: Vector2, maat: Vector2, k: String, kleur := Stijl.INKT, vlak := Color("fffaf0"), draai := 0.0) -> void:
	op.draw_set_transform(m, draai)
	var r := Rect2(-maat * 0.5, maat)
	op.draw_rect(r.grow(2.0), HOUT_DIEP)
	op.draw_rect(r, vlak)
	op.draw_rect(Rect2(r.position + Vector2(0, maat.y - 4.0), Vector2(maat.x, 4.0)), vlak.darkened(0.16))
	var g := int(minf(maat.y * 0.74, maat.x * (0.98 if k.length() == 1 else 0.80)))
	var b := Stijl.LEES.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	op.draw_string(Stijl.LEES, Vector2(-b * 0.5, g * 0.30), k, HORIZONTAL_ALIGNMENT_LEFT, -1, g, kleur)
	op.draw_set_transform(Vector2.ZERO)

func _teken_voor(c: Control) -> void:
	if _regen > 0.0:
		for i in 46:
			var x := fposmod(i * 61.7 + _t * 60.0, size.x + 30.0)
			var y := fposmod(i * 97.3 + _t * 620.0, _bord.position.y + 10.0)
			c.draw_line(Vector2(x, y), Vector2(x - 4.0, y + 15.0), Color(0.75, 0.9, 1.0, 0.8), 2.5)
	var gras := Color("8dc07a").lerp(Color("4a6a72"), _nacht)
	c.draw_rect(Rect2(0, _bord.end.y + 4.0, size.x, size.y), gras)
	for i in int(size.x / 11.0): c.draw_rect(Rect2(i * 11.0 + (i * 37 % 7), _bord.end.y - 2.0 - (i * 29 % 5), 4.0, 9.0), gras)
	var s := Vector2(sin(_t * 40.0) * 5.0 * _schud, 0)
	# de palen en de plank
	for x: float in [0.16, 0.84]:
		var q := Rect2(_bord.position.x + _bord.size.x * x - 7.0, _bord.position.y - 12.0, 14.0, _bord.size.y + 26.0)
		c.draw_rect(q.grow(2.0), Color("5f473d"))
		c.draw_rect(q, HOUT_DIEP)
		c.draw_rect(Rect2(q.position, Vector2(4.0, q.size.y)), NERF)
	var b := Rect2(_bord.position + s, _bord.size)
	c.draw_rect(b.grow(3.0), Color("7a5b45"))
	c.draw_rect(b, HOUT)
	c.draw_rect(Rect2(b.position, Vector2(b.size.x, 4.0)), HOUT_LICHT)
	c.draw_rect(Rect2(b.position + Vector2(0, b.size.y - 5.0), Vector2(b.size.x, 5.0)), NERF)
	for i in 3: c.draw_rect(Rect2(b.position + Vector2(10.0 + i * 31.0, b.size.y * (0.2 + 0.3 * i)), Vector2(b.size.x - 40.0 - i * 47.0, 2.0)), NERF)
	var wacht := _letters.size() >= 2 and _klaar_voor != _woord() and _hand.is_empty() and not _bezig
	if wacht:                                                       # tik maar: de plank gloeit zacht
		for i in 3: c.draw_rect(b.grow(4.0 + i * 4.0 + sin(_t * 5.0) * 2.0), Color(1.0, 0.9, 0.45, 0.30 - i * 0.08), false, 4.0)
	# de vakjes
	var boven_vak := -1
	if not _hand.is_empty() and _hand["k"] != "" and _bord.grow(8.0 if _hand["van"] == "bord" else 34.0).has_point(_hand["p"]):
		boven_vak = 0
		while boven_vak < _vakken() - 1 and _hand["p"].x > _vak(boven_vak).end.x + 3.0: boven_vak += 1
	for i in _vakken():
		var v := _vak(i)
		v.position += s
		c.draw_rect(v, Color("8d6752"))
		c.draw_rect(Rect2(v.position, Vector2(v.size.x, 4.0)), Color("6f5043"))
		if i == boven_vak or i == _letters.size() and fmod(_t, 1.4) < 0.7 and _letters.size() < 2 and _hand.is_empty(): c.draw_rect(v.grow(-3.0), Color(1.0, 0.9, 0.5, 0.45), false, 4.0)
	for i in _letters.size():
		var l := _letters[i]
		var v := _vak(i)
		var wieb := sin(_t * 3.0 + i * 1.3) * 0.025 if wacht else 0.0
		_blok(c, l["p"] + s - Vector2(0, sin(minf(1.0, l["h"]) * PI * 0.5) * 12.0), v.size - Vector2(4, 4), l["k"], Stijl.GELEZEN if _heel or _klaar_voor == _woord() and not wacht else Stijl.INKT, Color("ffe28f") if i == _aan or _heel else Color("fffaf0"), wieb)
	# het wolkje dat het bord leeg blaast
	var w := Platen._plaat(Plaatjes.SPUL, "blaas#%d" % int(_blaast > 0.0))
	if w != null:
		var m := w.maat() * 1.5
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.draw_texture_rect(w.tex, Rect2(_blaas.get_center().lerp(_bord.get_center() + Vector2(90, -70), sin(clampf(_blaast, 0.0, 1.0) * PI) * 0.8) - m * 0.5 + Vector2(sin(_t * 0.5) * 6.0, sin(_t * 1.6) * 3.0), m), false)
	# het rek
	var rk := _rekvak.grow_individual(4.0, 5.0, 4.0, 3.0)
	c.draw_rect(rk.grow(2.5), Color("7a5b45"))
	c.draw_rect(rk, Color("c79d6f"))
	for i in _rek.size():
		var v := _rekvlak(i)
		var klinker := _rek[i] in Klanken.KLINKERS
		if not _hand.is_empty() and _hand["van"] == "rek" and _hand["k"] == _rek[i]:
			c.draw_rect(v, Color("a87a4c"))
			continue
		_blok(c, v.get_center(), v.size - Vector2(3, 4), _rek[i], Stijl.INKT, Color("fff0bd") if klinker else Color("fffaf0"))
	for l in _weg_wind: _blok(c, l["p"], Vector2(48, 54) * (1.0 - l["t"] * 0.4), l["k"], Stijl.INKT, Color("fffaf0"), l["d"] * l["t"])
	if not _hand.is_empty() and _hand["k"] != "":                  # de letter in je hand kijkt om zich heen
		var p: Vector2 = _hand["p"] - Vector2(0, 30)
		var d := sin(_t * 9.0) * 0.06
		_blok(c, p, Vector2(64, 70), _hand["k"], Stijl.INKT, Color("fffaf0"), d)
		for x: float in [-11.0, 11.0]:
			var o := p + Vector2(x - 35.0 * sin(d), -36.0)
			c.draw_circle(o, 8.5, HOUT_DIEP)
			c.draw_circle(o, 7.0, Color.WHITE)
			c.draw_circle(o + Vector2(0, 2.0 if fmod(_t, 2.0) > 0.12 else 0.0), 3.6, Stijl.INKT)
