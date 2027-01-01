# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/spelletje.gd"
## De woordtrap. Kat staat op een tree met een woord, en er komen twee treden bij die er een klank van schelen: bos, of bus. Het kind leest er een voor (of veegt erlangs), en daar
## buigt de trap heen. Heeft een woord een plaatje, dan staat dat ding op zijn tree. Zo klim je van de wei door de wolken naar de sterren; waar je uitkomt is het laatste woord, heel
## groot op een eiland in de lucht. Dan zweven Kat en Punt aan een paraplu weer naar beneden, en er staat een nieuwe trap.
## Alles in _wereld en _borden schuift mee met de camera (_cam, in kunstpixels: wat er midden in beeld staat).
const Net := preload("res://spelletjes/trap/net.gd")
const Lezer := preload("res://spelletjes/gemeen/lezer.gd")
const STAPPEN := 7
const HOOG := 205.0                     ## kunstpixels van de ene tree naar de volgende
const OPZIJ := 67.0
const BORD := Vector2(122, 60)
const DIEPTE := 2600                     ## de wereld loopt naar boven door: zo blijft ook boven aan de trap alles op volgorde
const SOORT := ["gras", "gras", "hout", "hout", "wolk", "wolk", "maan", "maan"]
const LUCHT := [[Color("8cc6ee"), Color("cae8f4"), Color("f1f3e2")], [Color("7fb4ea"), Color("b4ddf4"), Color("dff0ee")], [Color("7c73b5"), Color("c097c2"), Color("ffd9a2")], [Color("2c3568"), Color("465489"), Color("9c85bf")], [Color("161c42"), Color("232a58"), Color("465489")]]

var lezer := Lezer.new()
var kat: Node2D
var _borden := Control.new()
var _f := 1.0
var _cam := Vector2.ZERO                ## dit punt van de wereld staat op de plek van Kat
var _treden: Array[Dictionary] = []     ## {w, p, spr, bord, ding}
var _klein: Array[Sprite2D] = []
var _net: Net
var _hier := {}                         ## de tree waar Kat staat
var _stap := 0
var _keer := 0
var _keuze := []                        ## de twee treden die er nu te lezen zijn
var _top := {}                          ## waar de trap uitkwam: {w, p}
var _wolken: Array = []
var _sterren: Array = []
var _t := 0.0
var _oor := Button.new()
var _omlaag := false
var _wacht_top := false
var _paraplu: Node2D
var _f_hoog := 0.0

func maak(_g: Dictionary) -> void:
	Geluid.sfeer("wind")
	wolk_breed = 190.0
	lezer.spel = self
	add_child(lezer)
	_borden.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_borden.z_index = 900                                   # voor de treden, en achter Kat en Punt
	add_child(_borden)
	kat = Pop.dier("poes@speler", Vector2(-30, 6), 0)
	punt = Pop.dier("egel@punt", Vector2(34, 8), 3)
	for p: Node2D in [kat, punt]:
		p.basis = DIEPTE
		toneel.add_child(p)
	for i in 44: _wolken.append([Vector2(randf_range(-190, 190), -250.0 - HOOG * 8.0 * i / 44.0), randi() % 4, randf_range(0.55, 1.5), randf_range(-5, 5)])
	var eigen := Bewoners.alle()                            # een geheimpje: wie op de wei van het lege bord woont drijft hier voorbij op een wolk
	eigen.shuffle()
	for i in mini(eigen.size(), 6):
		var q: Array = _wolken[5 + i * 6]
		q[0].x = randf_range(40, 110) * (1.0 if i % 2 == 0 else -1.0)
		q[1] = 2
		q[2] = 1.3
		q.append(eigen[i])
	for i in 110: _sterren.append([Vector2(randf(), randf()), randf() * 6.0, 1.0 + float(randi() % 2)])
	_oor.name = "oor"
	_oor.theme_type_variation = "Rond"
	_oor.focus_mode = Control.FOCUS_NONE
	_oor.z_index = 4010
	_oor.size = Vector2(52, 52)
	_oor.draw.connect(_teken_oor)
	_oor.pressed.connect(func() -> void: if not Oor.kan(): Oor.probeer(true))
	add_child(_oor)

func leg() -> void:
	_f = minf(size.x / 270.0, size.y / 480.0)
	_f_hoog = size.y / _f
	toneel.scale = Vector2(_f, _f)
	_oor.position = Vector2(veilig().end.x - 60.0, veilig().position.y + 8.0)
	for t in _treden: _leg_bord(t)
	_schuif()

## Waar op het scherm (kunstpixels) Kat staat: onderin, met haar eigen bordje er nog onder.
func _staat() -> Vector2: return Vector2(size.x / _f * 0.5, _f_hoog - 116.0 - veilig().position.y * 0.0)
func _schuif() -> void:
	toneel.position = (_staat() - _cam) * _f
	_borden.position = toneel.position

func _leg_bord(t: Dictionary) -> void:
	var b: WoordBord = t["bord"]
	if not is_instance_valid(b): return
	b.size = BORD * _f
	b.position = (t["p"] + Vector2(-BORD.x * 0.5, 52.0)) * _f

func _process(delta: float) -> void:
	super(delta)
	_t += delta
	Pluisje.werk()
	_schuif()
	_oor.queue_redraw()
	queue_redraw()
	for t in _treden: if is_instance_valid(t["bord"]): t["bord"].rotation = sin(_t * 1.7 + t["p"].x) * 0.012 if not Hoofd.rust else 0.0

# ------------------------------------------------------------------ de trap

func _tree(w: String, p: Vector2, soort: String) -> Dictionary:
	var s := Sprite2D.new()
	var q := Plaatjes.spul("tree/" + soort)
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.position = p
	s.z_index = 1
	toneel.add_child(s)
	var b := WoordBord.new()
	b.zet(w)
	b.name = "bord_" + w
	_borden.add_child(b)
	var t := {"w": w, "p": p, "spr": s, "bord": b, "ding": null, "soort": soort}
	b.pivot_offset = Vector2(BORD.x * _f * 0.5, -20.0)
	b.getikt.connect(func(_i: int) -> void:                          # een tik is hulp: het bord zegt zichzelf
		stil = 0.0
		if not helpt and not gestopt:
			hou_op()
			hak(b))
	_treden.append(t)
	_leg_bord(t)
	return t

func _komt_op(t: Dictionary, van_opzij: float) -> void:
	Geluid.speel("bord_aan", -4.0)
	if Hoofd.rust: return
	var s: Sprite2D = t["spr"]
	var b: WoordBord = t["bord"]
	s.position = t["p"] + Vector2(van_opzij, -40)
	s.modulate.a = 0.0
	b.scale = Vector2(0.3, 0.3)
	b.modulate.a = 0.0
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position", t["p"], 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "modulate:a", 1.0, 0.3)
	tw.tween_property(b, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.15)
	tw.tween_property(b, "modulate:a", 1.0, 0.25).set_delay(0.15)

func _valt(t: Dictionary) -> void:
	_treden.erase(t)
	var s: Sprite2D = t["spr"]
	var b: WoordBord = t["bord"]
	if Hoofd.rust:
		s.queue_free()
		b.queue_free()
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position", s.position + Vector2(signf(t["p"].x - _cam.x) * 90.0, 190), 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(s, "modulate:a", 0.0, 1.2)
	tw.tween_property(b, "modulate:a", 0.0, 0.5)
	tw.tween_property(b, "position:y", b.position.y + 60.0, 0.8).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(s): s.queue_free()
		if is_instance_valid(b): b.queue_free())

func _ruim_op() -> void:
	for t in _treden:
		t["spr"].queue_free()
		t["bord"].queue_free()
		if t["ding"] != null and is_instance_valid(t["ding"]): t["ding"].queue_free()
	_treden.clear()
	for s in _klein: if is_instance_valid(s): s.queue_free()
	_klein.clear()
	if not _top.is_empty():
		for q: Node in [_top["spr"], _top["ding"], _top["bord"]]: if is_instance_valid(q): q.queue_free()
		_top = {}

func verloop() -> void:
	await pauze(0.3)
	while not gestopt:
		await _klim()
		if gestopt: return
		await _boven()
		_keer += 1

func _klim() -> void:
	_ruim_op()
	_net = Net.new(STAPPEN, Plaatjes.heeft, [], Oor.kan())
	_stap = 0
	_cam = Vector2.ZERO
	var w := _net.begin()
	_hier = _tree(w, Vector2.ZERO, "gras")
	_hier["bord"].gelezen = true
	kat.position = Vector2(-32, 4)
	punt.position = Vector2(34, 8)
	_komt_op(_hier, 0.0)
	await pauze(0.5)
	if _keer == 0:
		await zeg("trap_dit_is")
		await hak(_hier["bord"])
	else: await hak(_hier["bord"], true)
	_zet_ding(_hier)
	while _stap < STAPPEN and not gestopt:
		await _kies_tree()
		_stap += 1
func _kies_tree() -> void:
	var q := _net.paar(_hier["w"])
	var p: Vector2 = _hier["p"]
	var soort: String = SOORT[mini(_stap + 1, SOORT.size() - 1)]
	_keuze = [_tree(q[0], p + Vector2(-OPZIJ, -HOOG), soort), _tree(q[1], p + Vector2(OPZIJ, -HOOG), soort)]
	_komt_op(_keuze[0], -90.0)
	await pauze(0.25)
	if gestopt: return
	_komt_op(_keuze[1], 90.0)
	kat.doe("kijk", 900)
	await pauze(0.5)
	if gestopt: return
	if _keer == 0 and _stap == 0:
		_wijs()
		await zeg("trap_lees_er_een")
	elif _stap == 1 and _keer == 0: zeg("trap_welke_nu")
	if gestopt: return
	var nr: int = await lezer.kies([{"tekst": q[0], "op": _keuze[0]["bord"]}, {"tekst": q[1], "op": _keuze[1]["bord"]}], _bleef_stil, _klonk_iets)
	if nr < 0 or gestopt: return
	var ja: Dictionary = _keuze[nr]
	var nee: Dictionary = _keuze[1 - nr]
	_keuze = []
	gedaan.append("las:%s:%s" % [ja["w"], lezer.hoe])
	_net.koos(ja["w"], q[2])
	ja["bord"].licht_op(-1)
	ja["bord"].gelezen = true
	Geluid.speel("goed")
	kat.doe("juich", 500)
	punt.doe("juich", 500)
	_valt(nee)
	await spreek(ja["w"])
	if gestopt: return
	await _loop_naar(ja)
	_zet_ding(ja)
	# wat ver onder ons is hoeft niet te blijven
	for t in _treden.duplicate(): if t["p"].y > ja["p"].y + HOOG * 2.5:
		_treden.erase(t)
		t["spr"].queue_free()
		t["bord"].queue_free()
		if t["ding"] != null and is_instance_valid(t["ding"]): t["ding"].queue_free()
	_hier = ja
	await pauze(0.45)

## De trap buigt erheen: er komen kleine treetjes bij, en Kat en Punt huppen naar boven. De camera gaat mee.
func _loop_naar(t: Dictionary) -> void:
	var van: Vector2 = _hier["p"]
	var naar: Vector2 = t["p"]
	var kant := signf(naar.x - van.x)
	var treetjes: Array[Vector2] = []
	for i in 4:
		var g := (i + 1) / 5.0
		treetjes.append(van.lerp(naar, g) + Vector2(kant * sin(g * PI) * 40.0, -6.0))
		var s := Sprite2D.new()
		var q := Plaatjes.spul("treetje/" + str(t["soort"]))
		s.texture = q.tex
		s.centered = false
		s.offset = q.schuif
		s.position = treetjes[i]
		s.z_index = 2
		toneel.add_child(s)
		_klein.append(s)
		if Hoofd.rust: continue
		s.scale = Vector2(0.1, 0.1)
		s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Geluid.toon("tinkel", [0, 2, 4, 7][i], -8.0)
		await pauze(0.09)
	if gestopt: return
	if Hoofd.rust: _cam = naar
	else: create_tween().tween_property(self, "_cam", naar, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 5:
		if gestopt: return
		var q: Vector2 = treetjes[i] if i < 4 else naar + Vector2(-32, 4)
		punt.spring((treetjes[i - 1] if i > 0 else van + Vector2(20, 2)) + Vector2(4, 1), 14.0, 0.2)
		Geluid.speel("stap_hout", -6.0)
		await kat.spring(q, 20.0, 0.2)
	if gestopt: return
	await punt.spring(naar + Vector2(36, 8), 20.0, 0.24)
	kat.kijkt = 0
	punt.kijkt = 3
	_cam = naar

## Wat er op zijn bordje staat, dat is het: heeft het woord een plaatje, dan staat het er.
func _zet_ding(t: Dictionary) -> void:
	if gestopt or not Plaatjes.heeft(t["w"]):
		if not gestopt: deeltjes.strooi("ster", t["p"] - Vector2(0, 20), 8, 30.0)
		return
	var d := Plaatjes.van(t["w"], t["p"] + Vector2(2, -12))
	var m: Vector2 = d.maat() * d.scale
	var s := minf(1.0, minf(74.0 / m.y, 92.0 / m.x))
	d.scale *= s
	d.schaduw = false
	d.diep = -14.0
	d.basis = DIEPTE
	toneel.add_child(d)
	d.komt_op()
	t["ding"] = d
	poef(t["p"] - Vector2(0, 14), 24.0)
	Geluid.speel(Plaatjes.geluid(t["w"]), -4.0)
	gedaan.append("ding:" + str(t["w"]))

# ---- hulp bij het lezen

func _wijs() -> void:
	if _keuze.is_empty(): return
	var b: WoordBord = _keuze[randi() % 2]["bord"]
	var r := b.get_global_rect()
	vinger(PackedVector2Array([Vector2(r.position.x + 16.0, r.get_center().y + 12.0), Vector2(r.end.x - 16.0, r.get_center().y + 12.0)]), 2)

func _bleef_stil(keer: int) -> void:
	if gestopt or _keuze.is_empty(): return
	if keer > 4 and keer % 3 != 0: return
	_wijs()
	await zeg(["trap_lees_er_een", "trap_tik_voor_hulp", "trap_waar_wil_je_heen"][(keer - 1) % 3] if Oor.kan() else ["trap_veeg", "trap_tik_voor_hulp"][(keer - 1) % 2])

func _klonk_iets(_keer_: int) -> void:
	if gestopt: return
	_wijs()
	await zeg("trap_welke_las_je")

# ------------------------------------------------------------------ boven

func _boven() -> void:
	var w: String = _hier["w"]
	var soort: String = ["wolk", "gras", "maan"][randi() % 3]
	var p: Vector2 = _hier["p"] + Vector2(0, -HOOG - 14.0)
	var s := Sprite2D.new()
	var q := Plaatjes.spul("eiland/" + soort)
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.position = p
	s.scale = Vector2(1.5, 1.5)
	s.z_index = 3
	toneel.add_child(s)
	var d := Plaatjes.van(w, p + Vector2(0, -14))
	if d == null: d = Plaatjes.van("boom", p + Vector2(0, -14))
	var m: Vector2 = d.maat()
	d.scale = Vector2.ONE * (2.0 if m.x < 72.0 and m.y < 74.0 else 1.5 if m.x < 100.0 and m.y < 100.0 else 1.0)
	d.schaduw = false
	d.diep = -20.0
	d.basis = DIEPTE
	toneel.add_child(d)
	d.komt_op()
	var n := NaamBord.maak(w)
	n.scale = Vector2(1.6, 1.6)
	n.position = Vector2(p.x, d.vlak().position.y - 16.0)
	toneel.add_child(n)
	_top = {"w": w, "p": p, "spr": s, "ding": d, "bord": n}
	gedaan.append("boven:" + w)
	wolk_onder = true
	Geluid.speel("tover")
	if not Hoofd.rust: create_tween().tween_property(self, "_cam", p + Vector2(0, 34), 1.1).set_trans(Tween.TRANS_SINE)
	else: _cam = p + Vector2(0, 34)
	await pauze(0.3)
	if gestopt: return
	punt.spring(p + Vector2(74, 16), 60.0, 0.8)
	await kat.spring(p + Vector2(-74, 14), 70.0, 0.75)
	if gestopt: return
	Geluid.speel("gelukt")
	for i in 3: deeltjes.strooi("ster", p + Vector2((i - 1) * 50.0, -50.0), 12, 30.0)
	kat.doe("juich", 1400)
	punt.doe("juich", 1400)
	n.schud()
	d.wiebel()
	await pauze(0.5)
	Geluid.speel(Plaatjes.geluid(w))
	await spreek(w)
	await zeg(["trap_boven", "trap_kijk_waar", "trap_wat_gek"][_keer % 3])
	if gestopt: return
	# naar beneden aan de paraplu: dat wil het kind zelf
	_paraplu = Pop.ding([Platen.plaat("gemeen", "paraplu")], kat.position + Vector2(30, 14))
	_paraplu.scale = Vector2(1.3, 1.3)
	_paraplu.basis = DIEPTE
	toneel.add_child(_paraplu)
	_paraplu.komt_op()
	Geluid.speel("plop")
	_wacht_top = true
	_omlaag = false
	stil = 0.0
	var keer := 0
	zeg("trap_springen")
	while not gestopt and not _omlaag:
		await pauze(0.3)
		if stil > 5.0 + keer * 3.0 and not praat():
			stil = 0.0
			keer += 1
			_paraplu.wiebel()
			vinger(PackedVector2Array([op_scherm(_paraplu.position - Vector2(0, 20))]), 2, true)
			if keer < 4: zeg("trap_springen")
	_wacht_top = false
	if gestopt: return
	await _zweef()

## Aan de paraplu naar beneden: de sterren uit, de wolken voorbij, en daar is de wei weer.
func _zweef() -> void:
	geen_vinger()
	hou_op()
	wolk_onder = false
	Geluid.speel("zwiep")
	for p: Node2D in [kat, punt]: p.schaduw = false
	_paraplu.schaduw = false
	var van := kat.position
	var naar := Vector2(-32, 4)
	_paraplu.diep = 30.0
	if Hoofd.rust: _cam = Vector2.ZERO
	else:
		var t := create_tween().set_parallel()
		t.tween_method(func(g: float) -> void:
			var h := lerpf(van.y, naar.y, g)
			var x := lerpf(van.x, naar.x, g) + sin(g * 16.0) * 34.0 * (1.0 - g)
			kat.position = Vector2(x, h)
			kat.draai = cos(g * 16.0) * 0.16 * (1.0 - g)
			_paraplu.position = Vector2(x + 2.0, h - 30.0)
			punt.position = Vector2(x + 30.0, h + 20.0 + sin(g * 30.0) * 4.0 * (1.0 - g)).lerp(Vector2(34, 8), smoothstep(0.85, 1.0, g))
			punt.draai = -cos(g * 16.0) * 0.2 * (1.0 - g)
			_cam = Vector2(x * 0.5, h - 30.0).lerp(Vector2.ZERO, smoothstep(0.7, 1.0, g)), 0.0, 1.0, 4.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_later(0.9, func() -> void: zeg("trap_wiee"))
		await t.finished
	if gestopt: return
	for p: Node2D in [kat, punt]:
		p.draai = 0.0
		p.schaduw = true
	Geluid.speel("plof", -6.0)
	deeltjes.strooi("stof", Vector2(-20, 6), 10, 30.0)
	_paraplu.queue_free()
	_cam = Vector2.ZERO

func _later(s: float, f: Callable) -> void:
	await pauze(s)
	if not gestopt: f.call()

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	stil = 0.0
	var q := op_toneel(e.position)
	if _wacht_top and is_instance_valid(_paraplu) and _paraplu.vlak().grow(8.0).has_point(q):
		_omlaag = true
		return
	if not _top.is_empty() and is_instance_valid(_top["ding"]) and _top["ding"].vlak().has_point(q):
		_top["ding"].wiebel()
		Geluid.speel(Plaatjes.geluid(_top["w"]))
		return
	if _wacht_top:
		_omlaag = true
		return
	for t in _treden: if t["ding"] != null and is_instance_valid(t["ding"]) and t["ding"].vlak().has_point(q):
		t["ding"].wiebel()
		Geluid.speel(Plaatjes.geluid(t["w"]), -4.0)
		return
	for p: Node2D in [kat, punt]: if p.vlak().grow(5.0).has_point(q):
		p.doe("wuif", 900)
		Geluid.speel("plop", -8.0)
		if p == punt and not _keuze.is_empty() and not praat(): _bleef_stil(1)

# ------------------------------------------------------------------ voor de proeven

func vlakken() -> Dictionary:
	var uit := {}
	for i in _keuze.size():
		var b: WoordBord = _keuze[i]["bord"]
		if not is_instance_valid(b): continue
		uit["bord:%d" % i] = b.get_global_rect()
		for n in b.klanken.size(): uit["blok%d:%d" % [i, n]] = b.vak(n)
	if _wacht_top and is_instance_valid(_paraplu): uit["paraplu"] = toneel.get_global_transform() * (_paraplu.vlak() as Rect2)
	return uit
func stand() -> Dictionary: return super().merged({"spel": "trap", "hier": _hier.get("w", ""), "keuze": _keuze.map(func(t: Dictionary) -> String: return t["w"]), "stap": _stap, "leest": lezer.bezig, "boven": _wacht_top, "keer": _keer})

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var h := clampf(-_cam.y / (HOOG * STAPPEN), 0.0, 1.0)
	var i := mini(int(h * 4.0), 3)
	var g := h * 4.0 - i
	var n := 30
	for b in n:
		var y := float(b) / n
		var a: Array = [0, 1].map(func(k: int) -> Color: return (LUCHT[i + k][0] as Color).lerp(LUCHT[i + k][1], y * 2.0) if y < 0.5 else (LUCHT[i + k][1] as Color).lerp(LUCHT[i + k][2], y * 2.0 - 1.0))
		draw_rect(Rect2(0, floorf(size.y * y), size.x, ceilf(size.y / n) + 1.0), (a[0] as Color).lerp(a[1], g))
	var nacht := smoothstep(0.5, 0.85, h)
	if nacht > 0.0: for q: Array in _sterren:
		var p := Vector2(q[0].x * size.x, fposmod(q[0].y * size.y - _cam.y * _f * 0.12, size.y))
		draw_rect(Rect2(p, Vector2(q[2], q[2]) * _f), Color(1.0, 0.97, 0.82, nacht * (0.45 + 0.55 * sin(_t * 1.6 + q[1]))))
	var mid := _staat() * _f
	for q: Array in _wolken:
		var pl := Plaatjes.spul("wolk#%d" % q[1])
		var diep: float = 0.45 + q[2] * 0.3
		var p: Vector2 = mid + ((q[0] + Vector2(sin(_t * 0.1 + q[3]) * 14.0, 0)) - _cam * diep - Vector2(0, 0)) * _f
		p.y = mid.y + (q[0].y * diep - _cam.y * diep) * _f
		if p.y < -60.0 or p.y > size.y + 60.0: continue
		var m: Vector2 = pl.maat() * _f * float(q[2])
		draw_texture_rect(pl.tex, Rect2(p - m * 0.5, m), false, Color(1, 1, 1, 0.9).lerp(Color(0.55, 0.56, 0.85, 0.55), nacht))
		if q.size() > 4:
			var b := Pluisje.plaat(q[4], "slapen" if fmod(_t * 0.1 + q[3], 1.0) < 0.5 else "staan")
			if b != null: draw_texture_rect(b, Rect2(p + Vector2(-Pluisje.Recept.VOET.x, -Pluisje.Recept.VOET.y + 1.0) * _f * 1.1, Vector2(Pluisje.Recept.VAK) * _f * 1.1), false, Color.WHITE.lerp(Color(0.66, 0.68, 0.92), nacht))
	# de wei, onder aan de trap
	var a := Platen._textuur("res://spelletjes/bord/achter.png")
	var y0 := mid.y - _cam.y * _f - 120.0 * _f
	if y0 < size.y and a != null:
		for k in range(-1, 2):
			var bron := Rect2(0, 62, 270, 298)
			var x := size.x * 0.5 - 135.0 * _f - _cam.x * _f * 0.6 + k * 270.0 * _f
			if k == 0: draw_texture_rect_region(a, Rect2(x, y0, 270.0 * _f, 298.0 * _f), bron)
			else:
				draw_set_transform(Vector2(x * 2.0 + 270.0 * _f, 0), 0.0, Vector2(-1, 1))
				draw_texture_rect_region(a, Rect2(x, y0, 270.0 * _f, 298.0 * _f), bron)
				draw_set_transform(Vector2.ZERO)

func _teken_oor() -> void:
	var c := _oor.size * 0.5
	var kan := Oor.kan()
	var hoort := Oor.nu == "luistert"
	var kleur := Stijl.GELEZEN if hoort else Stijl.RAND if kan else Color(Stijl.RAND, 0.45)
	_oor.draw_arc(c + Vector2(-2, -3), 10.0, -3.6, 0.9, 16, kleur, 4.0)
	_oor.draw_polyline(PackedVector2Array([c + Vector2(4, 5), c + Vector2(-1, 12), c + Vector2(-7, 11)]), kleur, 4.0)
	_oor.draw_arc(c + Vector2(-2, -3), 4.0, -3.4, 1.2, 10, kleur, 3.0)
	if not kan: _oor.draw_line(c + Vector2(-13, 13), c + Vector2(13, -13), Color("b3245f", 0.8), 3.5)
	elif hoort: for i in 3: _oor.draw_arc(c + Vector2(-4, 0), 24.0 + i * 8.0 + sin(_t * 6.0 + i) * 1.5, 2.5, 3.8, 10, Color(Stijl.GELEZEN, clampf(lezer.sterkte * 4.0 - i * 0.5, 0.2, 1.0)), 3.5)
