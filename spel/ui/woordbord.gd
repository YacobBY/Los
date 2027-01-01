# SPDX-License-Identifier: GPL-3.0-or-later
class_name WoordBord
extends Control
## Een houten bord met een woord in losse blokjes, een per klank (b - oo - m). Van dichtbij, om te lezen, en om een letter los te halen en een nieuwe vast te zetten.
##   var b := WoordBord.new(); add_child(b); b.size = Vector2(320, 150); b.zet("boom")
##   b.licht_op(1)            dit blokje licht op (-1 = geen)      await b.golf()       alle blokjes een voor een, en dan samen
##   b.wiebel(2)              dit blokje zit los                    b.haal_weg(2)        weg: er blijft een gat
##   b.vak(2)                 waar het zit, op het scherm           b.zet_vast(2, "t")   hier zit nu een gouden t
##   b.wijs = 0.0 .. 1.0      zo ver is het kind met zijn vinger (vingerlezen); b.gelezen = true: het hele woord is blauw
##   await b.schuif_open(1)   er viel een letter tussenuit: het bord breekt open voor blokje 1, je kijkt door het gat heen en de wind fluit erdoor. zet_vast(1, "t") maakt het weer heel
##   b.zet_dik(0, "l")        achter dit blokje zit een andere letter: er steekt een randje van uit, en het blokje wiebelt. b.zet_dik(-1) = weg
##   b.zet_blad("een", "feest", "op het plein.")      geen houten bord maar een vel papier: een zin, met een woord erin dat uit blokjes bestaat
signal getikt(blokje: int)
signal uitgeveegd()                     ## vingerlezen: de vinger ging van het eerste blokje naar het laatste

const HOUT := Color("d0a87a")
const HOUT_LICHT := Color("e2c094")
const HOUT_DIEP := Color("9a7450")
const NERF := Color("b98f62")
const BLOK := Color("fffaf0")
const BLOK_AAN := Color("ffe28f")
const GAT := Color("7a5b45")
const GOUD := Color("e08a1e")
const PAPIER := Color("fffaf0")
const PAPIER_DIEP := Color("d9c7a8")

var woord := ""
var klanken := PackedStringArray()
var stand: Array[String] = []           ## per blokje: "vast", "los", "gat" of "goud"
var aan := -1
var aan_tot := -1                       ## tot en met dit blokje is het licht: een stuk van een lang woord (e - gel)
var plakt := false                      ## en deze plakt: met een tik krijg je hem er niet af (een zegel)
var _trek := 0.0                        ## zo ver rekt hij nu uit
func trek() -> void:
	if Hoofd.rust: return
	var t := create_tween()
	t.tween_method(func(w: float) -> void:
		_trek = w
		queue_redraw(), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_method(func(w: float) -> void:
		_trek = w
		queue_redraw(), 1.0, 0.0, 0.16).set_trans(Tween.TRANS_BACK)
var hurkt := -1                         ## deze letter sprong ervoor en hoort er niet: hij zit gehurkt en wiebelt (Regie.tik_eraf)
var gelezen := false:
	set(w):
		gelezen = w
		queue_redraw()
var wijs := 0.0:
	set(w):
		wijs = clampf(w, 0.0, 1.0)
		queue_redraw()
var tikbaar := true
var _t := 0.0
var _groot := -1                       ## dit blokje laat nog even de hoofdletter zien
var _krimp := 0.0:
	set(w):
		_krimp = w
		queue_redraw()
var _hup: Array[float] = []             ## per blokje: zo hoog hupt het nu
var spleet := -1                        ## voor dit blokje brak het bord open: er viel een letter tussenuit (schuif_open)
var voor := ""                          ## een blad: wat er op dezelfde regel voor het woord staat ...
var na := ""                            ## ... en wat er op de regel eronder komt
var blad := false                       ## een vel papier, en geen hout
var dik := -1                           ## achter dit blokje heeft zich een andere letter verstopt ...
var dik_klank := ""                     ## ... en dat is deze
var half := []                          ## [blokje, letter]: deze staat er al, en zijn maatje moet nog komen (zet_half)
var _gat := 1.0:                        ## zo breed is het lege vak nu: 0 = de blokjes staan nog tegen elkaar, 1 = er past een letter in
	set(w):
		_gat = w
		queue_redraw()
var _wijd := 0.0:                       ## zo ver staat het hout open
	set(w):
		_wijd = w
		queue_redraw()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func zet(woord_: String) -> void:
	woord = woord_
	klanken = Klanken.van(woord_)
	stand.clear()
	_hup.clear()
	for k in klanken:
		stand.append("vast")
		_hup.append(0.0)
	aan = -1
	aan_tot = -1
	hurkt = -1
	plakt = false
	gelezen = false
	wijs = 0.0
	spleet = -1
	dik = -1
	voor = ""
	na = ""
	blad = false
	_gat = 1.0
	_wijd = 0.0
	queue_redraw()

## Een blad met een zin: `voor_` staat voor het woord, `na_` op de regel eronder. De blokjes doen alles wat ze op een houten bord ook doen.
func zet_blad(voor_: String, woord_: String, na_: String) -> void:
	zet(woord_)
	voor = voor_
	na = na_
	blad = true
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	if "los" in stand or "gat" in stand or _wijd > 0.0 or dik >= 0: queue_redraw()

## Zoveel letters staan er naast elkaar; een leeg vak telt mee zo ver het open is.
func _letters() -> float:
	var n := 0.0
	for k in klanken: n += float(k.length()) if k != "" else 1.2 * _gat
	return n
func maat() -> int:
	var breed := 0.62 * _letters() + 0.18 * klanken.size() + (0.56 * (voor.length() + 1) if voor != "" else 0.0)
	return int(minf(size.y * (0.62 if not blad else 0.3), (size.x - 44.0) / maxf(1.6, maxf(breed, 0.5 * na.length()))))

## De blokjes, in dit vlak: elk zo breed als zijn letters.
func _blokken() -> Array[Rect2]:
	var m := maat()
	var breed: Array[float] = []
	var som := 0.0
	for k in klanken:
		var b := maxf(m * 0.62, Stijl.LEES.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x + m * 0.22)
		if k == "": b = m * 0.86 * _gat                          # een leeg vak is ruim: je moet het in een oogopslag zien
		breed.append(b)
		som += b
	var tussen := m * 0.08
	som += tussen * (klanken.size() - 1)
	var x := (size.x - som) * 0.5
	var hoog := m * 1.22
	var y := (size.y - hoog) * 0.5 + (3.0 if not Klanken.GREPEN.has(woord) else -m * 0.08)      # onder een lang woord komen nog boogjes
	if blad:                                                     # "een" en dan de blokjes, samen in het midden van de bovenste regel
		x = (size.x - som - _voor_breed(m)) * 0.5 + _voor_breed(m)
		y = size.y * 0.5 - hoog - 1.0
	var uit: Array[Rect2] = []
	for b in breed:
		uit.append(Rect2(x, y, b, hoog))
		x += b + tussen
	return uit

## Op een blad dat net opengevouwen is ontbreken er klanken: lege vakken, die een voor een vol worden.
func leeg(welke: Array) -> void:
	for i: int in welke:
		klanken[i] = ""
		stand[i] = "gat"
	queue_redraw()

## Even proberen: deze letter wordt in het lege vak geblazen, en zit er los in. probeer(i, "") = hij waait er weer uit.
func probeer(i: int, klank: String) -> void:
	klanken[i] = klank
	stand[i] = "los" if klank != "" else "gat"
	if klank != "": licht_op(i)
	queue_redraw()

## Een tweetekenklank wordt in twee keer geschreven: de eerste letter staat er vast, in het lege vak.
func zet_half(i: int, letter: String) -> void:
	half = [i, letter]
	queue_redraw()

func _voor_breed(m: int) -> float: return Stijl.LEES.get_string_size(voor + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, m).x + m * 0.1 if voor != "" else 0.0

func vak(i: int) -> Rect2:
	var r := _blokken()[i]
	return get_global_transform() * r

func licht_op(i: int, tot := -1) -> void:
	aan = i
	aan_tot = tot if i >= 0 else -1
	for n in range(i, maxi(i, tot) + 1):
		if n < 0 or n >= _hup.size() or Hoofd.rust: continue
		var t := create_tween()
		t.tween_method(_zet_hup.bind(n), 0.0, 1.0, 0.1)
		t.tween_method(_zet_hup.bind(n), 1.0, 0.0, 0.16)
	queue_redraw()

## Er komt een letter bij, vooraan (of op plaats `i`): de blokjes schuiven op, en daar zit hij, gehurkt.
func erbij(i: int, klank: String) -> void:
	klanken.insert(i, klank)
	stand.insert(i, "los")
	_hup.insert(i, 0.0)
	woord = "".join(klanken)
	hurkt = i
	_anders()
## En hij springt er weer af: het lege vak wordt smal, tot het er niet meer is.
func eraf(i: int) -> void:
	hurkt = -1
	klanken[i] = ""
	stand[i] = "gat"
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(self, "_gat", 0.0, 0.35).from(0.7).set_trans(Tween.TRANS_QUAD)
		await t.finished
	if i >= klanken.size(): return
	klanken.remove_at(i)
	stand.remove_at(i)
	_hup.remove_at(i)
	_gat = 1.0
	woord = "".join(klanken)
	_anders()
func _anders() -> void:
	aan = -1
	aan_tot = -1
	gelezen = false
	wijs = 0.0
	queue_redraw()
func _zet_hup(w: float, i: int) -> void:
	if i < _hup.size(): _hup[i] = w
	queue_redraw()

## "Kijk, hier": het lege vak (of anders het hele woord) hupt een paar keer.
func wijs_gat() -> void:
	if Hoofd.rust: return
	var t := create_tween()
	for n in 3:
		t.tween_property(self, "_wenk", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
		t.tween_property(self, "_wenk", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
var _wenk := 0.0:
	set(w):
		_wenk = w
		queue_redraw()

func wiebel(i: int) -> void:
	stand[i] = "los"
	queue_redraw()
func zet_dik(i: int, klank := "") -> void:
	dik = i
	dik_klank = klank
	queue_redraw()
func haal_weg(i: int) -> void:
	stand[i] = "gat"
	queue_redraw()

## Er is een letter tussenuit gevallen: de blokjes schuiven uit elkaar, het hout breekt open, en in het midden zie je wat erachter is. Er komt een leeg vak bij: blokje `i`.
## Met `breek` = false blijft het hout heel: er komt alleen plaats tussen de blokjes.
func schuif_open(i: int, breek := true) -> void:
	klanken.insert(i, "")
	stand.insert(i, "gat")
	_hup.insert(i, 0.0)
	spleet = i if breek else -1
	aan = -1
	gelezen = false
	wijs = 0.0
	if Hoofd.rust:
		_gat = 1.0
		_wijd = 1.0 if breek else 0.0
		return
	_gat = 0.0
	_wijd = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(self, "_gat", 1.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if breek: t.tween_property(self, "_wijd", 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await t.finished
## `eerst_groot`: het kind schreef hem als hoofdletter. Die staat er even, en krimpt dan tot de kleine letter die je leest.
func zet_vast(i: int, klank: String, eerst_groot := false) -> void:
	if eerst_groot and not Hoofd.rust:
		_groot = i
		var t := create_tween()
		t.tween_interval(0.7)
		t.tween_property(self, "_krimp", 1.0, 0.3).from(0.0)
		t.tween_callback(func() -> void: _groot = -1)
	klanken[i] = klank
	woord = "".join(klanken)
	half = []
	stand[i] = "goud"
	if i == spleet: _sluit()
	licht_op(i)

## De letter zit erin: het hout gaat weer dicht.
func _sluit() -> void:
	if Hoofd.rust:
		_wijd = 0.0
		return
	var t := create_tween()
	t.tween_property(self, "_wijd", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: spleet = -1)

## Een tik is hulp. Met `veegt` leest het kind met zijn vinger: van het eerste blokje naar het laatste, en elk blokje licht op als de vinger er is.
var veegt := false
var _vinger := false
var _begin := Vector2.ZERO
func _gui_input(e: InputEvent) -> void:
	if not tikbaar or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed:
			_vinger = true
			_begin = e.position
		elif _vinger:
			_vinger = false
			if _begin.distance_to(e.position) < 14.0: getikt.emit(_welk(e.position))
	elif _vinger and veegt and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		accept_event()
		var i := _welk(e.position)
		var klaar_tot := int(wijs * klanken.size() + 0.01)
		if i != klaar_tot or _begin.distance_to(e.position) < 14.0: return
		wijs = float(i + 1) / klanken.size()
		licht_op(i)
		Geluid.toon("tinkel", [0, 4, 7, 12][mini(i, 3)], -12.0)
		if i == klanken.size() - 1: uitgeveegd.emit()

func _welk(p: Vector2) -> int:
	var b := _blokken()
	for i in b.size(): if b[i].grow(6.0).has_point(p): return i
	return -1

func _draw() -> void:
	if blad: _teken_blad()
	elif _wijd > 0.005 and spleet >= 0: _teken_open()
	else: _teken_hout(0.0, size.x)
	_teken_blokken()
	if _wijd > 0.005 and spleet >= 0: _teken_wind()

func _teken_hout(van: float, tot: float) -> void:
	var p := PixelVak.PX
	var r := Rect2(van, 0.0, tot - van, size.y)
	for x: float in [size.x * 0.18, size.x * 0.82]:                # de touwtjes waar het aan hangt
		if x < van or x > tot: continue
		draw_rect(Rect2(roundf(x), -34.0, 3.0, 40.0), Color("8d6752"))
		draw_rect(Rect2(roundf(x) + 1.0, -34.0, 1.0, 40.0), Color("c9a184"))
	draw_rect(r.grow(p * 2.0), HOUT_DIEP)
	draw_rect(r, HOUT)
	draw_rect(Rect2(r.position, Vector2(r.size.x, p * 2.0)), HOUT_LICHT)
	for i in 3:
		var x0 := maxf(van + 4.0, p * 6.0 + i * 23.0)
		var x1 := minf(tot - 4.0, p * 6.0 + i * 23.0 + size.x - 40.0 - i * 41.0)
		if x1 > x0: draw_rect(Rect2(x0, size.y * (0.22 + 0.29 * i), x1 - x0, p), NERF)
	for q: Vector2 in [Vector2(8, 8), Vector2(size.x - 14, 8), Vector2(8, size.y - 14), Vector2(size.x - 14, size.y - 14)]: if q.x >= van and q.x + 6.0 <= tot: draw_rect(Rect2(q, Vector2(6, 6)), HOUT_DIEP)

## Twee helften met een rafelrand, en ertussen niets: je ziet de plek erachter.
func _teken_open() -> void:
	var v := _blokken()[spleet]
	var ruim := 7.0 * _wijd
	var links := lerpf(v.get_center().x, v.position.x - ruim, _wijd)
	var rechts := lerpf(v.get_center().x, v.end.x + ruim, _wijd)
	_teken_hout(0.0, links)
	_teken_hout(rechts, size.x)
	var trede := PixelVak.PX * 3.0
	var y := 0.0
	var n := 0
	while y < size.y:                                              # splinters: om en om een stukje langer, elke keer hetzelfde
		var h := minf(trede, size.y - y)
		var a := float([3, 9, 5, 12, 2, 7, 4, 10][n % 8]) * _wijd
		var b := float([8, 3, 11, 5, 9, 2, 6, 4][n % 8]) * _wijd
		for q: Array in [[Rect2(links, y, a, h), true], [Rect2(rechts - b, y, b, h), false]]:
			draw_rect(q[0], HOUT_LICHT)
			draw_rect(Rect2(q[0].end.x - 2.0 if q[1] else q[0].position.x, y, 2.0, h), HOUT_DIEP)
		y += trede
		n += 1

## De wind die door het gat fluit: strepen die erdoor komen, naar voren en opzij, met een krul.
func _teken_wind() -> void:
	if Hoofd.rust or _wijd < 0.3: return
	var v := _blokken()[spleet]
	for i in 6:
		var g := fmod(_t * 0.75 + i * 0.37, 1.0)
		var y0 := v.position.y + v.size.y * (0.08 + 0.17 * i) + sin(i * 2.1 + _t) * 3.0
		var x0 := v.get_center().x - v.size.x * 0.3 + g * (52.0 + 9.0 * i)
		var lang := 18.0 + 5.0 * (i % 3)
		var l := PackedVector2Array()
		for q in 7: l.append(Vector2(x0 + q * lang / 6.0, y0 + sin(g * 5.0 + q * 0.55) * 3.0 - g * 9.0))
		if i % 2 == 0: l.append_array(PackedVector2Array([l[-1] + Vector2(5, -3), l[-1] + Vector2(5, -8), l[-1] + Vector2(0, -9)]))
		var kleur := Color(1.0, 1.0, 1.0, sin(g * PI) * 0.95 * _wijd)
		draw_polyline(l, Color(0.45, 0.6, 0.78, kleur.a * 0.55), 4.0)
		draw_polyline(l, kleur, 2.2)

## Een vel papier met twee punaises: wat er op het aanplakbord hangt, van dichtbij.
func _teken_blad() -> void:
	var p := PixelVak.PX
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(r.position + Vector2(5, 7), r.size), Color(0.25, 0.2, 0.35, 0.22))
	draw_rect(r.grow(p * 1.5), PAPIER_DIEP.darkened(0.25))
	draw_rect(r, PAPIER)
	draw_rect(Rect2(0, size.y - p * 3.0, size.x, p * 3.0), PAPIER_DIEP.lightened(0.35))
	for x: float in [0.32, 0.67]: draw_rect(Rect2(roundf(size.x * x), 0.0, p, size.y), Color(PAPIER_DIEP, 0.35))      # het was opgevouwen
	draw_colored_polygon(PackedVector2Array([Vector2(size.x - 18, size.y), Vector2(size.x, size.y - 18), Vector2(size.x, size.y)]), PAPIER_DIEP)
	for x: float in [16.0, size.x - 16.0]:
		draw_circle(Vector2(x + 1.0, 13.0), 6.5, Color(0.25, 0.2, 0.35, 0.3))
		draw_circle(Vector2(x, 11.0), 6.0, Color("de6f62"))
		draw_circle(Vector2(x - 1.5, 9.5), 2.0, Color("f9b9a8"))
	var m := maat()
	var b := _blokken()
	var kleur := Stijl.GELEZEN if gelezen else Stijl.INKT
	var lijn := b[0].position.y + b[0].size.y * 0.5 + m * 0.26
	if voor != "": draw_string(Stijl.LEES, Vector2(b[0].position.x - _voor_breed(m), lijn), voor, HORIZONTAL_ALIGNMENT_LEFT, -1, m, kleur)
	if na != "":
		var breed := Stijl.LEES.get_string_size(na, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
		draw_string(Stijl.LEES, Vector2((size.x - breed) * 0.5, size.y * 0.5 + m * 1.02), na, HORIZONTAL_ALIGNMENT_LEFT, -1, m, kleur)

func _teken_blokken() -> void:
	var p := PixelVak.PX
	var m := maat()
	var b := _blokken()
	for i in b.size():
		var v := b[i]
		if stand[i] == "gat":
			if i == spleet or blad:                                  # hier zie je dwars doorheen, of hier zit niets op het papier: een stippellijn, waar een letter hoort
				if v.size.x < 12.0: continue
				v = v.grow(_wenk * 4.0)
				if blad: draw_rect(v, Color(PAPIER_DIEP, 0.35))
				if _wenk > 0.0: draw_rect(v.grow(3.0), Color(BLOK_AAN, 0.55 * _wenk))
				var aan_ := 0.55 + 0.45 * sin(_t * 4.2) if not Hoofd.rust else 1.0
				_stippel(v.grow(-p), Color("b9772a") if blad else Color(1.0, 0.99, 0.9), aan_)
				if half.size() == 2 and half[0] == i: draw_string(Stijl.LEES, Vector2(v.position.x + v.size.x * 0.08, v.position.y + v.size.y * 0.5 + m * 0.26), half[1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(m * 0.72), GOUD)
				continue
			draw_rect(v, GAT)
			draw_rect(Rect2(v.position, Vector2(v.size.x, p * 2.0)), Color("5f473d"))
			if fmod(_t, 1.2) < 0.6 or Hoofd.rust: draw_rect(v.grow(-p * 2.0), Color(BLOK_AAN, 0.35), false, p * 1.5)
			continue
		v.position.y -= _hup[i] * 9.0
		if i == dik:                                             # er zit er een achter: zijn vak steekt erachter uit, met een stukje van de letter
			var w := Rect2(v.position + Vector2(v.size.x * 0.3, -v.size.y * 0.09), v.size)
			if not Hoofd.rust: w.position += Vector2(sin(_t * 6.0) * 2.0, cos(_t * 5.0) * 1.5)
			draw_rect(w.grow(p), HOUT_DIEP)
			draw_rect(w, Color("fff1cf"))
			var bb := Stijl.LEES.get_string_size(dik_klank, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
			draw_string(Stijl.LEES, Vector2(w.end.x - bb - m * 0.06, w.position.y + w.size.y * 0.5 + m * 0.26), dik_klank, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Color(Stijl.INKT, 0.75))
			if not Hoofd.rust: v.position += Vector2(sin(_t * 11.0) * 1.8, 0)
		if i == hurkt:                                           # hij zakt door zijn poten, en wiebelt met zijn achterste
			var zak := 0.10 + 0.05 * sin(_t * 6.0) if not Hoofd.rust else 0.1
			v = Rect2(v.position.x + (sin(_t * 12.0) * 2.2 if not Hoofd.rust else 0.0), v.position.y + v.size.y * zak, v.size.x, v.size.y * (1.0 - zak))
			if _trek > 0.0:                                          # hij springt omhoog, en er rekt een draad lijm uit
				var onder := Vector2(v.get_center().x, v.end.y)
				v.position -= Vector2(14, 40) * _trek
				draw_line(onder, Vector2(v.get_center().x, v.end.y - 4.0), Color("fffdf4"), 9.0 - 5.0 * _trek)
				draw_circle(onder, 7.0, Color("fffdf4"))
		elif stand[i] == "los" and not Hoofd.rust: v.position += Vector2(sin(_t * 9.0) * 2.5, -4.0 + sin(_t * 7.0) * 2.0)
		var licht := i == aan or i > aan and i <= aan_tot
		draw_rect(v.grow(p), HOUT_DIEP)
		draw_rect(v, BLOK_AAN if licht else BLOK)
		draw_rect(Rect2(v.position + Vector2(0, v.size.y - p * 2.0), Vector2(v.size.x, p * 2.0)), Color("d9b985"))
		var las := gelezen or i < int(wijs * klanken.size() + 0.01)
		var kleur := Stijl.GELEZEN if las else GOUD if stand[i] == "goud" else Stijl.INKT
		var f := Stijl.LEES
		var groot := i == _groot and _krimp < 0.5
		var tekst := klanken[i].to_upper() if groot else klanken[i]
		var knijp := absf(1.0 - 2.0 * _krimp) if i == _groot else 1.0      # hij klapt om als een kaartje
		var maat_ := minf(1.0, (v.size.x - 6.0) / f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x) if groot else 1.0
		var b2 := f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x * maat_
		draw_set_transform(Vector2(v.get_center().x, v.position.y + v.size.y * 0.5 + m * 0.26), 0.0, Vector2(maxf(0.05, knijp) * maat_, maat_))
		draw_string(f, Vector2(-b2 * 0.5 / maat_, 0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m, kleur)
		draw_set_transform(Vector2.ZERO)
		if i == hurkt: for k: float in [-1.0, 1.0]:              # en hij heeft ogen, net als de letters die rondspringen
			var c := Vector2(v.get_center().x + k * v.size.x * 0.22, v.position.y)
			draw_circle(c, m * 0.15, HOUT_DIEP)
			draw_circle(c, m * 0.12, Color.WHITE)
			draw_circle(c + Vector2(m * 0.04, 0), m * 0.06, Stijl.INKT)
	_teken_boogjes(b, m)

## Onder een lang woord staat een boogje per stuk: e - gel. Zo ziet een kind waar het mag knippen.
func _teken_boogjes(b: Array[Rect2], m: int) -> void:
	if not Klanken.GREPEN.has(woord) or "gat" in stand or hurkt >= 0 or blad: return
	var i := 0
	for n: int in Klanken.GREPEN[woord]:
		var links := b[i].position.x + 2.0
		var rechts := b[i + n - 1].end.x - 2.0
		var y := b[i].end.y + m * 0.06
		var l := PackedVector2Array()
		for q in 9: l.append(Vector2(lerpf(links, rechts, q / 8.0), y + sin(q / 8.0 * PI) * m * 0.13))
		draw_polyline(l, HOUT_DIEP, maxf(2.0, m * 0.045))
		i += n

func _stippel(r: Rect2, kleur: Color, sterk: float) -> void:
	var hoeken := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		draw_dashed_line(hoeken[i], hoeken[(i + 1) % 4], Color(0.35, 0.25, 0.2, 0.55 * sterk), 5.0, 7.0)
		draw_dashed_line(hoeken[i], hoeken[(i + 1) % 4], Color(kleur, sterk), 3.0, 7.0)
