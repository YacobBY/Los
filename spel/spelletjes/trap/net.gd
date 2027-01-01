# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het net van de woordtrap. Elke tree is een woord; de twee volgende schelen er allebei een klank mee, en ook onderling maar een (bos: bus of bas). De woorden komen uit trap/net.json
## (spelletjes/proef/maak_net.gd maakt dat); daar zit alleen in wat nooit vastloopt: elk woord kan op minstens twee plekken een klank ruilen, en heeft daar steeds twee of meer buren.
##   var n := Net.new(7, Plaatjes.heeft)      # zeven keer kiezen, en het laatste woord heeft altijd een plaatje
##   var w := n.begin()                        # "bos"
##   var q := n.paar(w)                        # ["bus", "bas", 1]: twee woorden, en de plek van de klank die verandert
##   n.koos("bus")
## Met een microfoon (met_oor) staan er alleen woorden naast elkaar die het oor echt uit elkaar houdt. Nagemeten met het echte oor, 1 januari 2027: bos/bus, kat/mat en tas/jas gaan steeds goed,
## maar bij woorden van vier letters of meer laat oor/volg.js een letter verschil toe, en dan passen boom en boot allebei. Zulke paren komen dan pas als er niets anders is.
const BESTAND := "res://spelletjes/trap/net.json"
## Klanken die een oor (en een kind) makkelijk door elkaar haalt: die staan liever niet naast elkaar.
const LIJKT := [["b", "p"], ["d", "t"], ["s", "z"], ["v", "w"], ["m", "n"], ["v", "f"], ["g", "k"], ["e", "i"], ["ee", "ij"], ["l", "r"], ["b", "d"], ["ei", "ij"]]
static var _kas := {}
static var _laatst: Array = []          ## de woorden van de vorige trappen: die komen nu liever niet

var woorden: Array = []
var fam := {}                           ## "1|b.s" -> [bos, bus, bes]: alles wat op die plek een klank scheelt
var gezien := {}
var _nog := 0
var _kan: Array = []                    ## _kan[k] = van deze woorden kun je met nog k keer kiezen altijd op een plaatje uitkomen
var _vorig := -1
var _oor := false

func _init(stappen: int, heeft_plaat: Callable, lijst: Array = [], met_oor := false) -> void:
	_oor = met_oor
	woorden = lijst if not lijst.is_empty() else JSON.parse_string(FileAccess.get_file_as_string(BESTAND))["woorden"]
	_nog = stappen
	var sleutel := "%d %s %d" % [stappen, met_oor, woorden.size()]
	if _kas.has(sleutel):                                    # een keer uitrekenen is genoeg
		fam = _kas[sleutel][0]
		_kan = _kas[sleutel][1]
		return
	fam = families(woorden)
	var nul := {}
	for w: String in woorden: if heeft_plaat.call(w): nul[w] = true
	_kan = [nul]
	for k in stappen:
		var s := {}
		for w: String in woorden: if not _paren(w, _kan[k], false, {}, -1, met_oor).is_empty(): s[w] = true
		_kan.append(s)
	_kas[sleutel] = [fam, _kan]

static func families(lijst: Array) -> Dictionary:
	var f := {}
	for w: String in lijst:
		var k := Klanken.van(w)
		for p in k.size():
			var g := k.duplicate()
			g[p] = "."
			f.get_or_add("%d|%s" % [p, " ".join(g)], []).append(w)
	for s: String in f.keys(): if f[s].size() < 3: f.erase(s)
	return f

## Zo veel plekken van dit woord hebben een familie.
static func plekken(w: String, f: Dictionary) -> Array:
	var k := Klanken.van(w)
	var uit := []
	for p in k.size():
		var g := k.duplicate()
		g[p] = "."
		if f.has("%d|%s" % [p, " ".join(g)]): uit.append(p)
	return uit

## Wat overblijft als je alles weghaalt waar je op vast kunt lopen.
static func kern(lijst: Array) -> Array:
	var over := lijst.duplicate()
	while true:
		var f := families(over)
		var nieuw := over.filter(func(w: String) -> bool: return plekken(w, f).size() >= 2)
		if nieuw.size() == over.size(): return over
		over = nieuw
	return over

static func _lijkt(a: String, b: String) -> bool: return LIJKT.any(func(q: Array) -> bool: return a in q and b in q)

## Vindt het oor deze twee hetzelfde? Dezelfde regel als `lijkt` in oor/volg.js: een letter verschil mag vanaf vier letters.
static func zelfde_voor_het_oor(a: String, b: String) -> bool:
	if maxi(a.length(), b.length()) < 4 or absi(a.length() - b.length()) > 1: return false
	var i := 0
	while i < mini(a.length(), b.length()) and a[i] == b[i]: i += 1
	var j := 0
	while j < mini(a.length(), b.length()) - i and a[-1 - j] == b[-1 - j]: j += 1
	return maxi(a.length(), b.length()) - i - j <= 1

## Alle paren bij dit woord: allebei in `goed`, niet al gezien, en niet op dezelfde plek als de vorige keer.
func _paren(w: String, goed: Dictionary, streng: bool, weg: Dictionary, niet: int, oor := false) -> Array:
	var k := Klanken.van(w)
	var uit := []
	for p in k.size():
		if p == niet: continue
		var g := k.duplicate()
		g[p] = "."
		var l: Array = fam.get("%d|%s" % [p, " ".join(g)], []).filter(func(q: String) -> bool: return q != w and goed.has(q) and not weg.has(q))
		for i in l.size(): for j in range(i + 1, l.size()):
			if streng and _lijkt(Klanken.van(l[i])[p], Klanken.van(l[j])[p]): continue
			if oor and zelfde_voor_het_oor(l[i], l[j]): continue
			uit.append([l[i], l[j], p])
			if weg.is_empty() and niet < 0 and not streng: return uit      # alleen vragen of er een is
	return uit

func begin() -> String:
	var l: Array = _kan[_nog].keys()
	var nieuw := l.filter(func(w: String) -> bool: return not w in _laatst)
	if nieuw.size() > 20: l = nieuw
	var w: String = l[randi() % l.size()]
	gezien[w] = true
	return w

## De volgende twee treden. Eerst zoals het hoort; kan dat niet, dan mag er steeds iets meer. Er is altijd een paar.
func paar(w: String) -> Array:
	var goed: Dictionary = _kan[maxi(0, _nog - 1)]
	var l := []
	var eisen := [[true, true, true, _oor], [false, true, true, _oor], [false, true, false, _oor], [false, true, false, false], [false, false, false, _oor], [false, false, false, false]]      # [klinkt niet te veel hetzelfde, nog niet geweest, op een andere plek, het oor houdt ze uit elkaar]
	for eis: Array in eisen:
		l = _paren(w, goed, eis[0], gezien if eis[1] else {"": true}, _vorig if eis[2] else -2, eis[3])
		if l.is_empty(): continue
		if eis[1] and _nog > 1:                              # kijk vooruit: na allebei moet er weer een nieuw paar zijn
			l.shuffle()
			var leeft := l.slice(0, 40).filter(func(q: Array) -> bool: return _leeft(q, _nog - 1, 2, eis[3]))
			if leeft.is_empty(): continue
			l = leeft
		break
	if l.is_empty(): l = _paren(w, _alle(), false, {"": true}, -2)
	if l.size() > 4:                                         # wat je net had komt liever niet, en een paar met een plaatje liever wel
		l.shuffle()
		l = l.slice(0, 24)
		l.sort_custom(func(a: Array, b: Array) -> bool: return _punten(a) > _punten(b))
		l = l.slice(0, 5)
	var q: Array = l[randi() % l.size()]
	return q if randf() < 0.5 else [q[1], q[0], q[2]]

## Kan het na allebei deze woorden nog `diep` keer verder met woorden die nog niet geweest zijn?
func _leeft(q: Array, nog: int, diep: int, oor: bool) -> bool:
	if nog <= 0 or diep <= 0: return true
	var was: Dictionary = gezien
	for w: String in [q[0], q[1]]:
		gezien = was.duplicate()
		gezien[w] = true
		var l := _paren(w, _kan[nog - 1], false, gezien, -2, oor)
		if l.size() > 12: l = l.slice(0, 12)
		var ja := l.any(func(r: Array) -> bool: return _leeft(r, nog - 1, diep - 1, oor))
		gezien = was
		if not ja: return false
	return true

func _punten(q: Array) -> float: return float(_kan[0].has(q[0])) + float(_kan[0].has(q[1])) - 1.5 * float(q[0] in _laatst) - 1.5 * float(q[1] in _laatst)
func _alle() -> Dictionary:
	var d := {}
	for w: String in woorden: d[w] = true
	return d

func koos(w: String, plek := -1) -> void:
	gezien[w] = true
	_vorig = plek
	_nog -= 1
	_laatst.append(w)
	if _laatst.size() > 50: _laatst.pop_front()
