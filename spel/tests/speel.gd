# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstukje van begin tot eind, zonder beeld en zonder wachten, met een nagedaan kind.
##   godot --headless --path spel --script res://tests/speel.gd -- goed 1    het oor verstaat alles; hoofdstukje 1
##   ... -- stem     het oor hoort een stem en verstaat niets        ... -- stil    het kind zegt niets
##   ... -- vinger   er is geen microfoon: het kind leest met zijn vinger
##   ... -- traag    als goed, maar het kind wacht steeds lang voor het iets doet: zo komt elke hint aan de beurt
##   ... -- vind     als goed, en het tikt onderweg alle kleine dingen aan die er te vinden zijn
##   ... -- terug    als goed, maar het gaat halverwege een bord naar het beginscherm en komt weer: het moet verdergaan waar het was
## Eindigt met UIT en code 0, of met VAST en code 1.
var hoe := "goed"
var nr := 1
var t := 0.0
var oor_bezig := false
var last := ""

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if not a.is_empty(): hoe = a[0]
	var terug := hoe == "terug"                            # het kind gaat halverwege een bord terug naar het beginscherm, en begint dan weer: het moet verder gaan waar het was
	if terug: hoe = "goed"
	if a.size() > 1: nr = int(a[1])
	root.size = Vector2i(360, 780)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://proef_%s_%d.json" % [hoe, nr]
	staat.begin_opnieuw()
	var oor: Node = root.get_node("Oor")
	oor.nu = "klaar" if hoe != "vinger" else "geen"
	oor.met_pagina = func() -> bool: return hoe != "vinger"
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	oor.nu = "klaar" if hoe != "vinger" else "geen"
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	var zover := ["", begin]                              # [waar het is, sinds wanneer]: tien tellen niets nieuws = vast
	while Time.get_ticks_msec() - zover[1] < 10000:
		await process_frame
		var nu_: String = str(h.regie.stand()) if h.regie != null and is_instance_valid(h.regie) else ""
		if nu_ != zover[0]: zover = [nu_, Time.get_ticks_msec()]
		var r: Node = h.regie
		if r == null or not is_instance_valid(r):
			if staat.is_uit(nr): break
			continue
		if terug and r.bord != null and int(staat.gegevens["waar"].get("deel", 0)) >= 1:
			terug = false
			var was: String = r.stappen[-1]
			h.naar_titel()
			for i in 30: await process_frame
			h.speel(nr)
			while h.regie == null or not is_instance_valid(h.regie) or h.regie.stappen.is_empty(): await process_frame
			print("TERUG na ", was, ", en weer verder bij ", h.regie.stappen[0], " (deel ", staat.gegevens["waar"]["deel"], ")")
			if int(staat.gegevens["waar"]["deel"]) < 1: quit(1)
			zover = ["", Time.get_ticks_msec()]
			continue
		_speel(r, oor)
		if staat.is_uit(nr) and h.naam == "titel": break
	var r2: Node = h.regie
	print("GELEZEN ", gelezen)
	if hoe == "vind": print("GEVONDEN ", gevonden)
	print("LETTERS ", staat.gegevens["tas"], " GESCHREVEN ", staat.gegevens["geschreven"])
	if staat.is_uit(nr): print("UIT in %d ms" % (Time.get_ticks_msec() - begin))
	else: print("VAST bij ", r2.stand() if is_instance_valid(r2) else "niets")
	quit(0 if staat.is_uit(nr) else 1)

var gelezen := []
var gevonden := {}
var _wacht_op := ""
var _wachtte := 0
func _speel(r: Node, oor: Node) -> void:
	if r.gelezen.size() > gelezen.size(): gelezen = r.gelezen.duplicate()
	if hoe == "traag" and r._wacht["soort"] in ["tik", "vang", "schrijf", "letter"]:
		if str(r._wacht) != _wacht_op:
			_wacht_op = str(r._wacht)
			_wachtte = 0
		_wachtte += 1
		if _wachtte < 120: return                            # een tel telt hier voor vier beelden: dat is een halve minuut niets doen
	if r._vindt != "" and not r._wacht["soort"] in ["lees", "vang", "schrijf"]: return
	if hoe == "vind" and r._vindt == "" and r._spreekt == "" and not r._helpt and r._wacht["soort"] in ["tik", "lees", "kies"]:
		for v: String in r._vondsten.keys():
			var vaak: int = gevonden.get(v, 0)
			if vaak >= 3 or not r._vlak_px(v).has_area(): continue
			if not r._eerst(r._vlak_px(v).get_center(), false): continue
			if r._vindt != "":
				gevonden[v] = vaak + 1
				return
	if oor.nu == "opent" and not oor_bezig: _lees_voor(oor)
	var w: Dictionary = r._wacht
	match w["soort"]:
		"tik": r._op_tik(w["wat"])
		"vang":
			if r.wind == null: return
			for l in r.wind.letters:
				if l.klank == w["wat"] and not r.wind.stil:
					if r.wind.has_method("_kom_op"): r.wind._kom_op(l)
					else: l.getikt.emit(l)
		"schrijf": if r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft": _schrijf(r.vlak)
		"letter": if r.rek != null and is_instance_valid(r.rek):
			if r.rek.mag_klaar and r._wacht["wat"].length() > 2: r.rek.af.emit()      # een eigen woord van drie letters
			else:
				r.rek.kies("m")
				r.rek.klaar()
		"lees", "kies":
			for k in r.paneel.kaarten: if k.veegt: k.uitgeveegd.emit()
			if r.bord != null and r.bord.veegt: r.bord.uitgeveegd.emit()

func _schrijf(v: Control) -> void:
	for lijn: PackedVector2Array in _lijnen(v):
		v._neer(lijn[0], 0)
		for p in lijn: v._sleep(p)
		if v._pen: v._op()

func _lijnen(v: Control) -> Array:
	var uit := []
	for n in v._streek.size():
		while uit.size() <= v._streek[n]: uit.append(PackedVector2Array())
		uit[v._streek[n]].append(v._punt[n])
	return uit

func _lees_voor(oor: Node) -> void:
	oor_bezig = true
	var beurt: int = oor._nr
	var zinnen: Array = root.get_node("Brug").verstuurd[-1]["zinnen"]
	await process_frame
	oor._op_bericht("microfoon", {"nr": beurt, "stand": "open"})
	var maak := func(deel: bool) -> Array: return zinnen.map(func(z: String) -> Dictionary: return {"raak": Array(z.split(" ")).map(func(_w: String) -> bool: return deel and z == zinnen[0])})
	await process_frame
	if hoe != "stil": oor._op_bericht("tussen", {"nr": beurt, "praat": true, "sterkte": 0.3, "zinnen": maak.call(false)})
	await process_frame
	oor._op_bericht("uitslag", {"nr": beurt, "praat": false, "zinnen": maak.call(hoe in ["goed", "vind", "traag"]), "keuze": 0 if hoe in ["goed", "vind", "traag"] else -1, "reden": "alles" if hoe in ["goed", "vind", "traag"] else "stilte"})
	oor_bezig = false
