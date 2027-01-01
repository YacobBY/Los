# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het kind leest iets voor, en wat het leest dat telt. Hardop als er een oor is, en altijd ook met zijn vinger: van blokje naar blokje, of van woord naar woord.
## Een tik is hulp, en nooit een keuze. Verstaat het oor het kind niet, dan ligt dat aan het oor: dan vraagt Punt of het er met zijn vinger langs wil vegen.
##   lezer.spel = self
##   var nr := await lezer.kies([{"tekst": "bos", "op": bord1}, {"tekst": "bus", "op": bord2}], op_stil, op_stem)       -1 = afgebroken of weg
## `op` is een WoordBord of een LeesKaart. op_stil(keer) = het bleef stil; op_stem(keer) = er klonk een stem, maar niet wat er staat. Allebei mogen ze praten; er wordt op gewacht.
const Spelletje := preload("res://spelletjes/gemeen/spelletje.gd")
var spel: Spelletje
var bezig := false
var hoe := ""                           ## hoe het ging: "goed" (het oor), "stem" of "vinger"
var _af := -1
var _stuk := false
var _doelen: Array = []

func breek() -> void:
	_stuk = true
	if Oor.bezig(): Oor.stop()

func kies(doelen: Array, op_stil: Callable, op_stem: Callable) -> int:
	_af = -1
	_stuk = false
	_doelen = doelen
	bezig = true
	hoe = ""
	var klaar := []
	for i in doelen.size():
		var c: Control = doelen[i]["op"]
		c.veegt = true
		if c is WoordBord: c.wijs = 0.0
		var f := func() -> void: if _af < 0: _af = i
		klaar.append(f)
		c.uitgeveegd.connect(f)
	var stille := 0.0
	var keer := 0
	var stemmen := 0
	var was := Time.get_ticks_usec()
	while not spel.gestopt and not _stuk and _af < 0:
		var nu := Time.get_ticks_usec()
		var dt := minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.3
		was = nu
		if spel.praat() or _veegt():
			stille = 0.0
			if _veegt() and Oor.bezig(): Oor.stop()
			await spel.boom_().process_frame
			continue
		if Oor.kan() and not _half():
			var u := await _luister()
			was = Time.get_ticks_usec()
			if spel.gestopt or _stuk or _af >= 0: break
			match u["soort"]:
				"goed":
					_af = u["keuze"]
					hoe = "goed"
				"stem":
					stemmen += 1
					if stemmen >= 2 and doelen.size() == 1:      # het las, en het oor verstond het niet: goed
						_af = 0
						hoe = "stem"
					else: await op_stem.call(stemmen)
				"stil":
					keer += 1
					await op_stil.call(keer)
			continue
		stille += dt
		if stille > Spelletje.STIL_S:
			stille = 0.0
			keer += 1
			_opnieuw()
			await op_stil.call(keer)
		await spel.boom_().process_frame
	if Oor.bezig(): Oor.stop()
	for i in doelen.size():
		var c: Control = doelen[i]["op"]
		if not is_instance_valid(c): continue
		c.veegt = false
		c.uitgeveegd.disconnect(klaar[i])
	bezig = false
	if spel.gestopt or _stuk: return -1
	if hoe == "": hoe = "vinger"
	for w in str(doelen[_af]["tekst"]).split(" "): Staat.las(Klanken.kaal(w))
	return _af

## Ligt er nu een vinger op iets om te lezen?
func _veegt() -> bool: return _doelen.any(func(d: Dictionary) -> bool: return is_instance_valid(d["op"]) and d["op"]._vinger)
## Is het kind met zijn vinger al een eind op weg? Dan wacht het oor even: de vinger mag het afmaken.
func _half() -> bool: return _doelen.any(func(d: Dictionary) -> bool: return is_instance_valid(d["op"]) and d["op"] is WoordBord and d["op"].wijs > 0.0 and d["op"].wijs < 1.0)
func _opnieuw() -> void: for d: Dictionary in _doelen: if is_instance_valid(d["op"]) and d["op"] is WoordBord: d["op"].wijs = 0.0

func _luister() -> Dictionary:
	await spel.tot(func() -> bool: return not Geluid.praat(), 4.0)
	if spel.gestopt or _stuk: return {"soort": "weg"}
	var uit := {}
	var stem := [false]
	var teksten := _doelen.map(func(d: Dictionary) -> String: return d["tekst"])
	var kleur := func(s: Dictionary) -> void:
		for i in _doelen.size():
			var c: Control = _doelen[i]["op"]
			if is_instance_valid(c) and c is LeesKaart and i < s["zinnen"].size():
				c.zin.kleur(s["zinnen"][i]["raak"])
				c.zin.wacht(s["zinnen"][i]["komt"])
	var tussen := func(s: Dictionary) -> void:
		if s["praat"]: stem[0] = true
		sterkte = s["sterkte"]
		kleur.call(s)
	var af := func(u: Dictionary) -> void: uit.merge(u, true)
	Oor.tussenstand.connect(tussen)
	Oor.uitslag.connect(af)
	var lang: int = teksten.map(func(z: String) -> int: return z.split(" ").size()).max()
	Oor.luister(PackedStringArray(teksten), {"stilteS": 1.6 if lang == 1 else 2.4, "maxS": 5.5 + 2.0 * lang})
	await spel.tot(func() -> bool: return not uit.is_empty() or not Oor.bezig() or _stuk or spel.praat() or _veegt(), 40.0)
	if Oor.bezig(): Oor.stop()
	Oor.tussenstand.disconnect(tussen)
	Oor.uitslag.disconnect(af)
	sterkte = 0.0
	if spel.gestopt or _stuk or uit.is_empty(): return {"soort": "weg"}
	kleur.call(uit)
	var hoogst := 0.0
	var beste := -1
	for i in _doelen.size():
		var deel: float = float(uit["zinnen"][i]["aantal"]) / maxf(1.0, uit["zinnen"][i]["totaal"])
		if deel > hoogst:
			hoogst = deel
			beste = i
	if _doelen.size() > 1: beste = uit["keuze"]
	if beste >= 0 and hoogst >= 0.6: return {"soort": "goed", "keuze": beste}
	return {"soort": "stem" if stem[0] or hoogst > 0.0 else "stil"}

var sterkte := 0.0                      ## hoe hard het kind nu praat: voor de golfjes bij het oor
