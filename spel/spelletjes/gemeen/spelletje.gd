# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De basis van de vier losse spelletjes (bord, trap, molen, vissen): een toneel in kunstpixels, Punt die iets zegt, de klanken, en wachten zonder dat er iets blijft hangen.
##   await zeg("bord_leeg")          een zin uit spelletjes/zinnen.json, in een wolkje boven wie hem zegt (wie er geen opname van heeft duurt ongeveer even lang)
##   await klank("oo")               een klank          await spreek("boot")     het hele woord: de opname, of de klanken vlug achter elkaar
##   await hak(bord)                 hakken en plakken op een WoordBord
##   await pauze(0.5)                wacht; gestopt = true zodra het kind weg is, en dan houdt alles vanzelf op
## Een spelletje hoort in schermen/spelletjes/spelletjes.gd; dat vraagt `weg()` als het kind teruggaat.
const Pop := preload("res://spelletjes/gemeen/pop.gd")
const Pluisje := preload("res://spelletjes/gemeen/pluisje.gd")
const Plaatjes := preload("res://spelletjes/gemeen/plaatjes.gd")
const Bewoners := preload("res://spelletjes/gemeen/bewoners.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const STIL_S := 8.0                      ## zo lang niets: dan komt er vanzelf een hint

signal terug_graag()

var gestopt := false
var stil := 0.0                          ## s sinds het kind iets deed
var toneel := Node2D.new()
var deeltjes := Deeltjes.new()
var punt: Node2D
var boven := Control.new()               ## wolkjes en vingers, boven alles
var wolk_breed := 152.0                  ## zo breed wordt een regel in een wolkje hoogstens
var wolk_onder := false                  ## het wolkje hangt onder wie er praat, als daarboven iets staat wat je moet zien
var helpt := false                       ## er wordt nu iets voorgedaan
var gedaan: Array[String] = []           ## wat er gebeurde, voor de proeven: "woord:kat", "beestje:zoot"
var _terug := Button.new()
var _ballon: Ballon
var _spreker: Node2D
var _beurt := 0
var _zin := ""
var _stemmetje := AudioStreamPlayer.new()
static var _zinnen := {}

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	toneel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(toneel)
	deeltjes.z_index = 3950
	toneel.add_child(deeltjes)
	add_child(_stemmetje)
	maak(g)
	boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boven.z_index = 4000
	boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(boven)
	_terug.name = "terug"
	_terug.theme_type_variation = "Rond"
	_terug.focus_mode = Control.FOCUS_NONE
	_terug.z_index = 4010
	_terug.size = Vector2(52, 52)
	_terug.draw.connect(func() -> void:
		var c := _terug.size * 0.5
		_terug.draw_polyline(PackedVector2Array([c + Vector2(12, 0), c + Vector2(-10, 0)]), Stijl.RAND, 4.0)
		_terug.draw_polyline(PackedVector2Array([c + Vector2(-2, -9), c + Vector2(-11, 0), c + Vector2(-2, 9)]), Stijl.RAND, 4.0))
	_terug.pressed.connect(func() -> void: terug_graag.emit())
	add_child(_terug)
	resized.connect(_leg_alles)
	Hoofd.nu.randen_veranderd.connect(_leg_alles)
	_leg_alles()
	verloop()

func _leg_alles() -> void:
	if size.x < 10.0: return
	_terug.position = veilig().position + Vector2(8, 8)
	leg()

# ---- wat elk spelletje zelf invult
func maak(_g: Dictionary) -> void: pass            ## alles neerzetten
func leg() -> void: pass                           ## alles op zijn plaats, bij elke maat van het scherm
func verloop() -> void: pass                       ## wat er na elkaar gebeurt

## Het kind gaat weg. Wie nog ergens op wacht ziet dan dat het klaar is.
func weg() -> void:
	if gestopt: return
	gestopt = true
	if Oor.bezig(): Oor.stop()
	Geluid.zwijg()
	Geluid.lus("")

# ------------------------------------------------------------------ wachten

static func boom_() -> SceneTree: return Engine.get_main_loop() as SceneTree

func tot(klaar_: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	while not gestopt and not klaar_.call():
		if t >= seconden: return false
		await boom_().process_frame
		var nu := Time.get_ticks_usec()
		t += minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		was = nu
	return not gestopt

func pauze(s: float) -> void: await tot(func() -> bool: return false, s)

# ------------------------------------------------------------------ praten

static func zin(id: String) -> Dictionary:
	if _zinnen.is_empty(): _zinnen = JSON.parse_string(FileAccess.get_file_as_string("res://spelletjes/zinnen.json"))["zinnen"]
	if not _zinnen.has(id): push_error("spelletjes: zin '%s' bestaat niet" % id)
	return _zinnen.get(id, {"wie": "punt", "tekst": id})

## Praat er nu iemand, of wordt er iets voorgedaan?
func praat() -> bool: return _zin != "" or helpt

## Zegt iets. `wie` = boven wie het wolkje komt (anders Punt). Begint er een andere zin, dan houdt deze op.
func zeg(id: String, wie: Node2D = null) -> void:
	if gestopt: return
	_beurt += 1
	var b := _beurt
	var z := zin(id)
	_zin = id
	gedaan.append("zin:" + id)
	if Oor.bezig(): Oor.stop()
	_wolk(wie if wie != null else punt, z["tekst"])
	if Hoofd.vlug: await pauze(0.12)
	elif ResourceLoader.exists("res://stem/nl/%s.ogg" % id) and not Hoofd.rust: await _klink("nl/" + id, func() -> bool: return b != _beurt)
	else: await tot(func() -> bool: return b != _beurt, 0.9 + 0.27 * str(z["tekst"]).split(" ").size())
	if b != _beurt: return
	if is_instance_valid(_spreker) and "praat" in _spreker: _spreker.praat = false
	if not gestopt: await tot(func() -> bool: return b != _beurt, 0.35)
	if b != _beurt: return
	_zin = ""
	if _ballon != null: _ballon.hide()

func hou_op() -> void:
	_beurt += 1
	_zin = ""
	if _ballon != null: _ballon.hide()
	if is_instance_valid(_spreker) and "praat" in _spreker: _spreker.praat = false
	if Geluid.praat(): Geluid.zwijg()

func _wolk(wie: Node2D, tekst: String) -> void:
	if is_instance_valid(_spreker) and "praat" in _spreker: _spreker.praat = false
	_spreker = wie
	if _ballon != null: _ballon.queue_free()
	_ballon = null
	if wie == null or not is_instance_valid(wie): return
	if "praat" in wie: wie.praat = true
	_ballon = Ballon.maak("", 0.3, wolk_onder)
	_ballon._tekst.add_theme_font_size_override("font_size", 17)
	_ballon._tekst.add_theme_color_override("font_color", Color(Stijl.INKT, 0.8))      # dit hoor je; wat je zelf leest is groter en zwarter
	_ballon._tekst.add_theme_constant_override("line_spacing", -4)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boven.add_child(_ballon)
	_ballon.pas(tekst, wolk_breed)
	_leg_wolk()

func _leg_wolk() -> void:
	if _ballon == null or not is_instance_valid(_ballon) or not is_instance_valid(_spreker): return
	var k := Rect2(_spreker.global_position - Vector2(20, 60), Vector2(40, 60))
	if _spreker.has_method("vlak") and _spreker.get_parent() == toneel: k = toneel.get_global_transform() * (_spreker.call("vlak") as Rect2)
	var v := veilig()
	var b := _ballon.size
	var x := clampf(k.get_center().x - b.x * 0.3, v.position.x + 8.0, maxf(v.position.x + 8.0, v.end.x - b.x - 8.0))
	var y := k.position.y - b.y - 10.0
	if _ballon.boven: y = minf(k.end.y + 14.0, v.end.y - b.y - 8.0)
	if y < v.position.y + 6.0: y = v.position.y + 6.0
	if x < _terug.position.x + 60.0 and y < _terug.position.y + 58.0 and v.size.x > b.x + 76.0: x = _terug.position.x + 60.0      # niet over de terugknop
	_ballon.position = Vector2(x, y)
	_ballon.punt = clampf((k.get_center().x - x) / maxf(1.0, b.x), 0.1, 0.9)

func _klink(id: String, breekt := Callable()) -> void:
	var klaar_ := [false]
	var oud := [1 if Geluid.zegt() == id else 0]             # dezelfde klank klinkt nog: zijn einde komt eerst binnen, en dat is niet het onze (zie Regie._klink)
	var af := func(uit: String) -> void:
		if uit != id: return
		if oud[0] > 0: oud[0] -= 1
		else: klaar_[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem(id)
	await tot(func() -> bool: return klaar_[0] or breekt.is_valid() and breekt.call(), 9.0)
	Geluid.stem_klaar.disconnect(af)

# ------------------------------------------------------------------ klanken en woorden

func klank(k: String) -> void:
	if gestopt: return
	if Hoofd.vlug or Hoofd.rust: await pauze(0.06)
	elif ResourceLoader.exists("res://stem/klank/%s.ogg" % k): await _klink("klank/" + k)
	else: await pauze(0.45)

## Het hele woord: de opname als die er is, en anders de klanken zo vlug achter elkaar dat ze een woord worden.
func spreek(w: String) -> void:
	if gestopt: return
	if Hoofd.vlug or Hoofd.rust:
		await pauze(0.1)
		return
	if ResourceLoader.exists("res://stem/woord/%s.ogg" % w):
		await _klink("woord/" + w)
		return
	var k := Klanken.van(w)
	for i in k.size():
		if gestopt or not ResourceLoader.exists("res://stem/klank/%s.ogg" % k[i]): continue
		Geluid.stem("klank/" + k[i])
		var d := Geluid.stem_duur()
		await pauze(d if i == k.size() - 1 else clampf(d * 0.6, 0.11, 0.30))

## Hakken en plakken op een bord: elk blokje zegt zijn klank, en dan klinkt het hele woord.
func hak(b: WoordBord, heel := true) -> void:
	if gestopt or helpt: return
	helpt = true
	if Oor.bezig(): Oor.stop()
	hou_op()
	for i in b.klanken.size():
		if gestopt or not is_instance_valid(b): break
		b.licht_op(i)
		await klank(b.klanken[i])
		await pauze(0.1)
	if not gestopt and is_instance_valid(b):
		b.licht_op(-1)
		if heel:
			await pauze(0.12)
			await spreek(b.woord)
	helpt = false
	stil = 0.0

## Een beestje zegt zijn naam: dezelfde klanken, in zijn eigen hoge stemmetje.
func stemmetje(p: Node2D, naam: String, hoogte := 1.42) -> void:
	if gestopt: return
	p.praat = true
	if not Array(Klanken.van(naam)).all(func(q: String) -> bool: return ResourceLoader.exists("res://stem/klank/%s.ogg" % q)):      # kan hij zijn naam nog niet zeggen, dan piept hij
		if not Hoofd.vlug and not Hoofd.rust: Geluid.speel("piep", -6.0)
		await pauze(0.8)
		if is_instance_valid(p): p.praat = false
		return
	for k in Klanken.van(naam):
		if gestopt or Hoofd.vlug or Hoofd.rust: break
		var pad := "res://stem/klank/%s.ogg" % k
		if not ResourceLoader.exists(pad): continue
		_stemmetje.stream = load(pad)
		_stemmetje.pitch_scale = hoogte
		_stemmetje.play()
		await pauze(clampf(_stemmetje.stream.get_length() / hoogte * 0.72, 0.1, 0.34))
	if is_instance_valid(p): p.praat = false

# ------------------------------------------------------------------ hulpjes

## Van het scherm naar het toneel, en terug.
func op_toneel(p: Vector2) -> Vector2: return toneel.get_global_transform().affine_inverse() * p
func op_scherm(p: Vector2) -> Vector2: return toneel.get_global_transform() * p

func poef(waar: Vector2, breed := 22.0) -> void:
	Geluid.speel("poef")
	deeltjes.strooi("stof", waar - Vector2(0, 10), 14, breed)
	deeltjes.strooi("ster", waar - Vector2(0, 18), 12, breed)

## Een vinger die voordoet wat je kunt doen: hij gaat langs deze punten (op het scherm), een paar keer.
func vinger(punten: PackedVector2Array, keer := 2, tikt := false, letter := "") -> void:
	if Hoofd.rust or gestopt: return
	for q in boven.get_children(): if q is Vinger: q.queue_free()
	var w := Vinger.new()
	w.punten = punten
	w.keer = keer
	w.tikt = tikt
	w.letter = letter
	boven.add_child(w)
func geen_vinger() -> void: for q in boven.get_children(): if q is Vinger: q.queue_free()

class Vinger extends Control:
	var punten := PackedVector2Array()
	var keer := 2
	var tikt := false
	var letter := ""
	var _t := 0.0
	func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		_t += delta
		if _t > keer * 1.7: queue_free()
		queue_redraw()
	func _draw() -> void:
		var g := fmod(_t, 1.7) / 1.35
		if g > 1.0 or punten.is_empty(): return
		var z := g * g * (3.0 - 2.0 * g)
		var p := punten[0]
		if punten.size() > 1:
			var s := z * (punten.size() - 1)
			var i := mini(int(s), punten.size() - 2)
			p = punten[i].lerp(punten[i + 1], s - i)
			for n in 8:                                   # een spoor
				var a := maxf(0.0, s - n * 0.05 * (punten.size() - 1))
				var j := mini(int(a), punten.size() - 2)
				draw_circle(punten[j].lerp(punten[j + 1], a - j), 6.0 - n * 0.6, Color(1.0, 0.95, 0.7, 0.55 - n * 0.06))
		var druk := 1.0 - absf(2.0 * g - 1.0) if tikt else 0.0
		if tikt and g > 0.5: draw_arc(p, 8.0 + (g - 0.5) * 50.0, 0.0, TAU, 28, Color(1.0, 0.95, 0.7, 1.4 * (1.0 - g)), 4.0)
		if letter != "":                                  # de letter gaat mee
			var r := Rect2(p - Vector2(25, 44), Vector2(50, 54))
			draw_rect(r.grow(2.5), Color("9a7450"))
			draw_rect(r, Color("fffaf0"))
			var gr := 40 if letter.length() == 1 else 32
			draw_string(Stijl.LEES, Vector2(r.get_center().x - Stijl.LEES.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x * 0.5, r.get_center().y + gr * 0.3), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Stijl.INKT)
		draw_set_transform(p + Vector2(3, 10) + Vector2(5, 14) * (1.0 - druk) * float(tikt), -0.32)
		for q: Array in [[2.5, Color("9a6a4c")], [0.0, Color("f7cfae")]]:      # een hand die wijst
			var d: float = q[0]
			draw_circle(Vector2.ZERO, 11.0 + d, q[1])
			draw_rect(Rect2(-11.0 - d, 0, 22.0 + d * 2.0, 34), q[1])
			draw_circle(Vector2(8, 44), 20.0 + d, q[1])
			for i in 3: draw_circle(Vector2(14.0 + i * 8.0, 30.0 + i * 4.0), 8.0 + d, q[1])
			draw_circle(Vector2(-13, 40), 8.0 + d, q[1])
		draw_arc(Vector2(0, -1), 6.5, -2.7, -0.45, 10, Color("fff3e4"), 3.0)
		for i in 2: draw_line(Vector2(17.0 + i * 8.0, 32.0 + i * 4.0), Vector2(15.0 + i * 8.0, 40.0 + i * 4.0), Color("d9a07a"), 2.0)
		draw_set_transform(Vector2.ZERO)

func _process(delta: float) -> void:
	stil += delta
	if _ballon != null and is_instance_valid(_ballon) and _ballon.visible: _leg_wolk()

func stand() -> Dictionary: return {"gedaan": gedaan.slice(-12), "zegt": _zin, "helpt": helpt}
