# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zomer
extends Lente
## Wat hoofdstukje 16 tot en met 20 delen, naast alles van Lente en Winter: de spullen van de zomer (beeld/los_spul4.json, getekend in Vlot), losse letters die springen als sprinkhanen, en Punt die even iets
## anders is: een tegel, een zegel, een kegel. De tekst staat zin voor zin in Vlot (verhalen/uitgeschreven/los-4.md); hoe het gebouwd is in docs/VERHAAL-16-20.md.
##   _zomer(["kat"], "straat")                  de plek klaarzetten: wat er nu niet hoort weg, en de letters springen
##   _punt_is("tegel")                          zijn hoofd in de balk is nu een tegel, en het maatje staat er niet          _punt_weer(Vector2(...))      hij is weer een egel
##   _springers(["k", "m"], Rect2(...))         kleine letters die op de plek rondspringen; een tik, en een letter zegt zijn klank

func _zomer(weg: Array, geluid: String) -> void:
	Geluid.sfeer(geluid)
	r.springt = true
	for d: String in weg: r.wereld.toon_ding(d, false)

func _spul(naam: String, px: Vector2, z := 0, id := "") -> Sprite2D:
	if not r.op_plek(): return null
	return r.zet_erbij(id if id != "" else naam.get_slice("#", 0), Regie.plaatje("los_spul4", naam), px, Rect2(), z) as Sprite2D

func _beeld(s: Sprite2D, naam: String, vel := "los_spul4") -> void: super(s, naam, vel)

## Een plaat van een andere plek, los (de kegel van de kermis bij Das op de stoep).
func _van_plek(plek: String, naam: String, px: Vector2, z := 0, id := "") -> Sprite2D:
	var q := Platen.ding(plek, naam)
	if q == null or not r.op_plek(): return null
	var s := Sprite2D.new()
	s.centered = false
	s.texture = q.tex
	s.offset = Vector2(-q.maat().x * 0.5, -q.maat().y).round()      # zijn eigen punt hoort bij die andere plek: hier staat hij gewoon op zijn voet
	return r.zet_erbij(id if id != "" else naam.get_slice("#", 0), s, px, Rect2(), z) as Sprite2D

## Hangt het grote bord er nog? Ging het kind intussen terug naar het begin, dan is het weg.
func _bord_er() -> bool: return not r.gestopt and r.bord != null and is_instance_valid(r.bord)

func _poef(px: Vector2, hard := 1.0) -> void:
	r.hoor("poef")
	if not r.op_plek(): return
	r.wereld.deeltjes().strooi("stof", px, int(14 * hard), 24.0)
	r.wereld.deeltjes().strooi("ster", px - Vector2(0, 8), int(8 * hard), 22.0)

func _punt_is(wat: String) -> void:
	PratendPortret.kleed("punt", "egel@" + wat)
	if _dier("maatje") != null: r.wereld.haal_weg("maatje")

func _punt_weer(px: Vector2, kijkt := 0, plaat := "egel@punt") -> Node2D:
	PratendPortret.kleed("punt", plaat)
	var n := _zet("maatje", plaat, px, kijkt)
	if r.borden.has("bordje") and is_instance_valid(r.borden["bordje"]) and r.borden["bordje"].af != Vector2.ZERO: r.borden["bordje"].volgt = n      # zijn bordje hangt weer om zijn nek
	return n

## Het bordje om zijn nek: het loopt met hem mee.
func _om_zijn_nek(woord: String, af := Vector2(0, 16)) -> NaamBord:
	var m := _dier("maatje")
	if m == null: return null
	var b := r.hang_bordje("bordje", woord, m.voet() + af)
	b.volgt = m
	b.af = af
	return b

## Dit ding wordt dat ding, met een wolkje. "" = er is niets meer.
func _wordt(ding: String, beeld: String) -> void:
	if not r.op_plek(): return
	if beeld == "": r.wereld.toon_ding(ding, false)
	else:
		r.wereld.toon_ding(ding, true)
		r.wereld.zet_beeld(ding, beeld)

## Even een ander gezicht, en dan weer terug.
func _gezicht(ding: String, beeld: String, daarna: String, s := 0.9) -> void:
	if not r.op_plek(): return
	r.wereld.zet_beeld(ding, beeld)
	await r.pauze(s)
	if r.op_plek() and not r.wereld.ding(ding).get("weg", false): r.wereld.zet_beeld(ding, daarna)

# ------------------------------------------------------------------ kleine letters die rondspringen

## Hij springt, en tussen twee sprongen zit hij stil. Tik je hem aan, dan zegt hij zijn klank en springt een stap verder; de b altijd de verkeerde kant op.
class Springer extends Node2D:
	var letter := "m"
	var vak := Rect2(20, 300, 200, 40)
	var laag := Callable()               ## f(px) -> hoe ver naar voren
	var klein := 1.0
	var _van := Vector2.ZERO
	var _naar := Vector2.ZERO
	var _t := 9.0
	var _zit := 0.6
	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_naar = position
		_zit = randf_range(0.3, 1.4)
	func hup(naar := Vector2.INF) -> void:
		_van = _naar
		_naar = naar if naar != Vector2.INF else Vector2(randf_range(vak.position.x, vak.end.x), randf_range(vak.position.y, vak.end.y))
		if naar == Vector2.INF: _naar = _van + (_naar - _van).limit_length(46.0)
		_t = 0.0
		_zit = randf_range(0.8, 2.2)
	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		var g := minf(1.0, _t / 0.42)
		position = _van.lerp(_naar, g) - Vector2(0, sin(g * PI) * 20.0 * klein) if _t < 0.42 else _naar
		scale = Vector2.ONE * klein * (Vector2(1.0, 1.0 - 0.18 * exp(-8.0 * (_t - 0.42)) * cos((_t - 0.42) * 24.0)) if _t > 0.42 else Vector2(0.94, 1.08))
		if laag.is_valid(): z_index = laag.call(_naar)
		if _t > 0.42 + _zit: hup()
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(-6, -14, 12, 13), Color("9a7450"))
		draw_rect(Rect2(-5, -13, 10, 11), Color("fffaf0"))
		for x: float in [-3.5, 2.5]: draw_rect(Rect2(x, -1, 1, 2), Color("9a7450"))
		draw_string(Stijl.LEES_VET, Vector2(-Stijl.LEES_VET.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x * 0.5, -3), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("4b3f52"))
		for x: float in [-2.5, 2.5]:
			draw_circle(Vector2(x, -14), 2.0, Color.WHITE)
			draw_circle(Vector2(x, -14), 0.9, Color("4b3f52"))

func _springer(k: String, px: Vector2, vak: Rect2) -> Springer:
	if not r.op_plek(): return null
	var s := Springer.new()
	s.letter = k
	s.vak = vak
	s.laag = r.wereld.laag
	var id := "springer_" + k
	r.zet_erbij(id, s, px, Rect2(-10, -18, 20, 22), r.wereld.laag(px))
	r.vondst(id, id, func() -> void:
		if not is_instance_valid(s): return
		s.hup(s._naar + Vector2(-26 if k == "b" else 24, 0).limit_length(26.0))
		r.hoor("boing", -10.0)
		await r.klank(k))
	return s

func _springers(letters: Array, vak: Rect2) -> void:
	for i in letters.size():
		_springer(letters[i], Vector2(vak.position.x - 20 - i * 14, vak.get_center().y), vak)
		r.hoor("tik", -6.0)
		await r.pauze(0.16)
	for k: String in letters: if r.eigen.has("springer_" + k) and is_instance_valid(r.eigen["springer_" + k]): r.eigen["springer_" + k].hup()

func _springers_weg(letters: Array) -> void:
	for k: String in letters:
		r.vondst("springer_" + k)
		if r.eigen.has("springer_" + k): r.haal_weg("springer_" + k)
