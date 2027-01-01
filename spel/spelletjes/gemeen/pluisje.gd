# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een pluizig beestje dat uit de letters van zijn naam komt, en dat leeft: het ademt, wandelt, hupt, slaapt, wordt verlegen en gaat met een koffertje op reis.
## Hoe het eruitziet rekent gemeen/pluis.gd uit (het recept uit leesreeks/gereedschap/pluis: de eerste letter is zijn lijf, de klinker zijn kleur, de laatste letter wat hij op zijn kop draagt).
## Een beeldje tekenen kost even. Daarom maakt het spel er hoogstens een per keer, en staat er zolang een ander (werk()).
##   var p := Pluisje.maak("zoot", Vector2(80, 140))     p.gebied = Rect2(...)  = daar loopt hij rond      p.hop()    p.slaapt = true    p.schaam = 1.0    p.koffer = true
##   await p.ga(Vector2(120, 150))                       p.aai() = hij doet zijn ogen dicht van plezier
const Recept := preload("res://spelletjes/gemeen/pluis.gd")
const SPUL := "res://spelletjes/gemeen/spullen"

const MAP := "user://pluis1/"            ## hier staat wat al getekend is, een strookje per beestje. Verandert het recept, dan een ander nummer
## Wat elk beestje nodig heeft. Meer kan het recept wel, maar elk beeldje kost op een telefoon bijna een tiende tel. Ademen doet hij door te rekken, en naar links is hij omgeklapt.
const REEKS := [["staan", 0], ["knipper", 0], ["lopen", 0], ["lopen", 2], ["slapen", 0], ["blij", 0], ["blij", 1], ["aaien", 0]]
const OM_DE := 0.16                     ## s tussen twee beeldjes

static var _kas := {}                   ## "zoot/staan/0" -> Texture2D
static var _rij: Array = []             ## wat er nog getekend moet worden: [naam, houding, nr]
static var _klok := 0                   ## ms: toen werd het laatste beeldje getekend
static var _keer := 0
static var _gezocht := {}               ## van deze namen is al gekeken of er een strookje staat
static var _vers := {}                  ## naam -> {nummer in REEKS: Image}: getekend, en nog niet bewaard

var naam := ""
var gebied := Rect2()                   ## hier wandelt hij; leeg = hij blijft staan
var slaapt := false
var schaam := 0.0                       ## 0 tot 1: boven 0,3 is hij rood, en rent hij dan kijkt hij niet om
var koffer := false
var praat := false
var blij := 0.0                         ## s: zo lang is hij nog blij
var kijk := Vector2.ZERO                ## waar hij naar kijkt, van zijn kop uit
var kijkt := 1.0                        ## 1 = naar rechts, -1 = naar links
var rek := Vector2.ONE
var hoog := 0.0
var druk := false                       ## hij doet iets wat een ander zegt: dan wandelt hij niet
var schrik := 0.0
var basis := 0                          ## komt bij de diepte (zoals in pop.gd)
var _aai := 0.0
var _t := randf() * 9.0
var _rust := randf_range(0.5, 3.0)
var _stap := 0.0
var _loopt := false

static func maak(naam_: String, waar: Vector2) -> Node2D:
	var p: Node2D = (load("res://spelletjes/gemeen/pluisje.gd") as GDScript).new()
	p.naam = naam_
	p.position = waar
	return p

# ------------------------------------------------------------------ de beeldjes

static func _sleutel(n: String, h: String, nr: int) -> String: return "%s/%s/%d" % [n, h, nr]

## Een beeldje; is het er nog niet, dan komt het op de lijst, en krijg je zolang een ander. null = er is nog niets.
## `meteen`: dit moet je nu zien (hij is net geboren, of hij wordt rood), dus hij gaat voor; ook dan hoogstens een per keer.
static func plaat(n: String, houding := "staan", nr := 0, meteen := false) -> Texture2D:
	_haal(n)
	var s := _sleutel(n, houding, nr)
	if _kas.has(s): return _kas[s]
	var q := [n, houding, nr]
	if meteen or houding == "staan":
		_rij.erase(q)
		_rij.push_front(q)
		if meteen: _klok = 0
		werk()
		if _kas.has(s): return _kas[s]
	elif not q in _rij: _rij.append(q)
	for anders: String in [_sleutel(n, houding, 0), _sleutel(n, "staan", 0)]: if _kas.has(anders): return _kas[anders]
	return null

## Tekent hoogstens een beeldje per keer, met steeds wat tijd ertussen: zo blijft alles bewegen.
static func werk() -> void:
	var beeld := Engine.get_process_frames()
	if _rij.is_empty() or beeld == _keer: return
	if Time.get_ticks_msec() - _klok < OM_DE * 1000.0 and not (_rij[0][1] == "staan" and _rij[0][2] == 0) and not Hoofd.rust: return
	_keer = beeld
	var q: Array = _rij.pop_front()
	if _kas.size() > 400:                                    # heel veel verschillende namen: begin opnieuw
		_kas.clear()
		_gezocht.clear()
	var t := Time.get_ticks_usec()
	var img: Image = Recept.beeld(q[0], q[1], q[2], 0)
	_kas[_sleutel(q[0], q[1], q[2])] = ImageTexture.create_from_image(img)
	_klok = Time.get_ticks_msec()
	if _kas.size() == 6 and OS.is_debug_build(): print("[proef] een beeldje van een beestje kost %.0f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	var nr := REEKS.find([q[1], q[2]])
	if nr < 0: return
	var v: Dictionary = _vers.get_or_add(q[0], {})
	v[nr] = img
	if v.size() == REEKS.size(): _bewaar(q[0])

## Staat er al een strookje van dit beestje? Dan hoeft er niets getekend te worden.
static func _haal(n: String) -> void:
	if _gezocht.has(n): return
	_gezocht[n] = true
	var pad := MAP + n.validate_filename() + ".png"
	if not FileAccess.file_exists(pad): return
	var img := Image.new()
	if img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad)) != OK or img.get_size() != Vector2i(Recept.VAK.x * REEKS.size(), Recept.VAK.y): return
	for i in REEKS.size(): _kas[_sleutel(n, REEKS[i][0], REEKS[i][1])] = ImageTexture.create_from_image(img.get_region(Rect2i(i * Recept.VAK.x, 0, Recept.VAK.x, Recept.VAK.y)))

static func _bewaar(n: String) -> void:
	var v: Dictionary = _vers[n]
	_vers.erase(n)
	if Hoofd.rust or not n in Staat.instelling("pluizen", []): return      # alleen van wie hier woont
	var strook := Image.create_empty(Recept.VAK.x * REEKS.size(), Recept.VAK.y, false, Image.FORMAT_RGBA8)
	for i: int in v: strook.blit_rect(v[i], Rect2i(Vector2i.ZERO, Recept.VAK), Vector2i(i * Recept.VAK.x, 0))
	DirAccess.make_dir_recursive_absolute(MAP)
	var f := FileAccess.open(MAP + n.validate_filename() + ".png", FileAccess.WRITE)
	if f != null:
		f.store_buffer(strook.save_png_to_buffer())
		f.close()

func _nu() -> Texture2D:
	if schaam > 0.3: return plaat(naam, "weg", int(_t * 9.0) % 2, true) if _loopt else plaat(naam, "verlegen", 0 if schaam < 0.75 else 1, true)
	if slaapt: return plaat(naam, "slapen")
	if _loopt: return plaat(naam, "lopen", 2 * (int(_stap * 0.7) % 2))
	if _aai > 0.0: return plaat(naam, "aaien" if fmod(_t, 0.8) < 0.5 else "staan")
	if blij > 0.0 or praat: return plaat(naam, "blij", 0 if fmod(_t, 0.4) < 0.17 or praat else 1, druk)
	if fmod(_t, 3.7) < 0.16: return plaat(naam, "knipper")
	return plaat(naam)

# ------------------------------------------------------------------ leven

func _ready() -> void:
	z_index = clampi(int(position.y) + basis, 0, 3900)
	plaat(naam)
	for q: Array in REEKS: plaat(naam, q[0], q[1])           # de rest komt vanzelf

func hop(hoogte := 14.0) -> void:
	blij = 1.2
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(self, "rek", Vector2(1.14, 0.82), 0.08)
	t.tween_property(self, "rek", Vector2(0.93, 1.1), 0.08)
	t.tween_method(func(g: float) -> void: hoog = sin(g * PI) * hoogte, 0.0, 1.0, 0.34)
	t.tween_property(self, "rek", Vector2(1.13, 0.85), 0.06)
	t.tween_property(self, "rek", Vector2.ONE, 0.14)

func aai(s := 0.9) -> void:
	_aai = s
	slaapt = false

## Naar een plek lopen, in hupjes.
func ga(naar: Vector2, per_s := 30.0) -> void:
	if Hoofd.rust or not is_inside_tree():
		position = naar
		return
	kijkt = 1.0 if naar.x >= position.x else -1.0
	_loopt = true
	slaapt = false
	var t := create_tween()
	t.tween_property(self, "position", naar, maxf(0.15, position.distance_to(naar) / per_s))
	await t.finished
	_loopt = false
	hoog = 0.0

func vlak() -> Rect2: return Rect2(position + Vector2(-20.0, -38.0) * scale - Vector2(0, hoog), Vector2(40.0, 42.0) * scale)

func kijk_naar(p: Vector2) -> void:
	kijk = (p - position + Vector2(0, 14)).normalized()
	if not _loopt and absf(p.x - position.x) > 14.0: kijkt = signf(p.x - position.x)

func _process(delta: float) -> void:
	_t += delta
	blij = maxf(0.0, blij - delta)
	schrik = maxf(0.0, schrik - delta)
	_aai = maxf(0.0, _aai - delta)
	z_index = clampi(int(position.y) + basis, 0, 3900)
	werk()
	if _loopt:
		_stap += delta * 9.0
		hoog = absf(sin(_stap * 0.9)) * 2.0
	elif gebied.has_area() and not druk and not slaapt and _aai <= 0.0:
		_rust -= delta
		if _rust < 0.0:
			_rust = randf_range(2.0, 6.5)
			if randf() < 0.14: slaapt = true
			elif randf() < 0.2: hop(7.0)
			else: ga(Vector2(clampf(position.x + randf_range(-46.0, 46.0), gebied.position.x, gebied.end.x), clampf(position.y + randf_range(-16.0, 16.0), gebied.position.y, gebied.end.y)), randf_range(18.0, 28.0))
	elif slaapt and not druk:
		_rust -= delta
		if _rust < -7.0: slaapt = false
	queue_redraw()

func _draw() -> void:
	var s := Platen._plaat(SPUL, "schaduw")
	if s != null: draw_texture_rect(s.tex, Rect2(-15.0, -5.0, 30.0, 10.0), false)
	var b := _nu()
	if koffer:
		var q := Platen._plaat(SPUL, "koffer")
		if q != null: draw_texture(q.tex, Vector2(kijkt * 21.0 - q.maat().x * 0.5, 3.0 - q.maat().y - hoog * 0.6))
	if b == null: return
	var tril := sin(_t * 46.0) * 0.8 if schaam > 0.6 and not _loopt or schrik > 0.0 else 0.0
	var adem := sin(_t * (1.5 if slaapt else 2.8)) * 0.022 if not _loopt else 0.0
	draw_set_transform(Vector2(tril, -hoog), 0.0, Vector2(rek.x * (1.0 - adem) * kijkt, rek.y * (1.0 + adem)))
	draw_texture(b, -Vector2(Recept.VOET))
	draw_set_transform(Vector2.ZERO)
	if praat: for i in 2:                                    # hij zegt iets: boogjes naast zijn kop
		var g := fmod(_t * 2.2 + i * 0.5, 1.0)
		draw_arc(Vector2(kijkt * 15.0, -18.0 - hoog), 5.0 + g * 9.0, -0.8 if kijkt > 0.0 else PI - 0.8, 0.8 if kijkt > 0.0 else PI + 0.8, 8, Color(1, 1, 1, 1.0 - g), 1.5)
	if slaapt: for i in 2:
		var g := fmod(_t * 0.45 + i * 0.5, 1.0)
		draw_string(Stijl.LEES_VET, Vector2(9.0 + g * 7.0, -28.0 - g * 14.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 9 + i * 2, Color(1, 1, 1, sin(g * PI)))
