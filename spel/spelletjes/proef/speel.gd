# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een los spelletje zonder beeld en zonder wachten, met een nagedaan kind, en kijkt of het nooit vastloopt.
##   godot --headless --path spel --script res://spelletjes/proef/speel.gd -- <bord|trap|molen|vissen|zinnen> [goed|stem|stil|vinger]
## goed = het oor verstaat alles; stem = het oor hoort een stem en verstaat niets (dan veegt het kind); stil = er komt niets (dan ook); vinger = er is geen microfoon.
var hoe := "goed"
var wat := "trap"
var bezig := false
var fout := 0

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	wat = a[0] if not a.is_empty() else "trap"
	hoe = a[1] if a.size() > 1 else "goed"
	root.size = Vector2i(360, 640)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://proef_spelletje_%s_%s.json" % [wat, hoe]
	staat.gegevens["instellingen"] = {}
	staat.begin_opnieuw()
	var oor: Node = root.get_node("Oor")
	oor.met_pagina = func() -> bool: return hoe != "vinger"
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	oor.nu = "klaar" if hoe != "vinger" else "geen"
	if wat == "zinnen": return _zinnen()
	await h.ga("spelletjes", {"spel": wat})
	for i in 3: await process_frame
	var s: Node = h.scherm.spel
	var tot := Time.get_ticks_msec() + 22000
	match wat:
		"bord": await _bord(s, staat)
		"trap":
			while Time.get_ticks_msec() < tot and s._keer < 3:
				await process_frame
				if s._wacht_top: s._omlaag = true
				_lees(s, oor)
			eis(s._keer >= 3, "drie trappen beklommen (%d)" % s._keer)
		"molen":
			while Time.get_ticks_msec() < tot and s._keer < 12:
				await process_frame
				if not s._draait() and not s.lezer.bezig and s._tekst == s._gedaan or s._keer == 0 and s._bewoog == 0.0:
					s._bewoog = 1.0
					for w: Dictionary in s._wiel: s._draai(w, 90.0 * (1 + randi() % 5))
					s.stil = 9.0
				_lees(s, oor)
				s.stil = maxf(s.stil, 1.0)
			eis(s._keer >= 12, "twaalf zinnen gelezen (%d)" % s._keer)
		"vissen":
			while Time.get_ticks_msec() < tot and s._keer < 14:
				await process_frame
				if not s._bezig and not s.helpt:
					for v: Dictionary in s._vissen: eis_stil(s._mag(v["nieuw"] if v["nieuw"] != "" else v["k"]), "een scheldwoord in de plas: %s op %s" % [v["k"], s._nu])
					s._vang(s._vissen[randi() % s._vissen.size()])
			eis(s._keer >= 14, "veertien keer beet (%d)" % s._keer)
			for b: String in s._borden:                       # op elk bord dat er kan komen: minstens twee die goed uitkomen, en nooit een scheldwoord
				eis_stil(s._borden[b].size() >= 2, "bord met te weinig: " + b)
				for w: String in s._borden[b].values(): eis_stil(not w in s.Bord.SCHELDT, "scheldwoord: " + w)
			print("  ", s._borden.size(), " borden")
	print("GEDAAN ", s.gedaan.slice(-10))
	# weg en weer terug: er mag niets blijven hangen
	h.scherm.terug()
	for i in 10: await process_frame
	eis(h.scherm.spel == null, "terug in het menuutje")
	await h.ga("titel")
	for i in 10: await process_frame
	eis(h.naam == "titel", "terug op het beginscherm")
	print("SPELLETJE GOED" if fout == 0 else "SPELLETJE: %d fout" % fout)
	quit(mini(fout, 1))

func eis(ja: bool, t: String) -> void:
	print("  goed  " if ja else "  FOUT  ", t)
	if not ja: fout += 1

func _lees(s: Node, oor: Node) -> void:
	if not s.lezer.bezig or s.helpt: return
	if oor.nu == "opent" and not bezig: _hoor(oor)
	if hoe in ["vinger", "stem", "stil"]:                       # het kind veegt: na een paar beurten van het oor, of meteen als er geen is
		if hoe == "vinger" or randf() < 0.05:
			var d: Array = s.lezer._doelen
			if not d.is_empty(): d[randi() % d.size()]["op"].uitgeveegd.emit()

func _hoor(oor: Node) -> void:
	bezig = true
	var beurt: int = oor._nr
	var zinnen: Array = root.get_node("Brug").verstuurd[-1]["zinnen"]
	var kies := randi() % zinnen.size()
	await process_frame
	oor._op_bericht("microfoon", {"nr": beurt, "stand": "open"})
	var maak := func(ja: bool) -> Array: return range(zinnen.size()).map(func(i: int) -> Dictionary: return {"raak": Array(str(zinnen[i]).split(" ")).map(func(_w: String) -> bool: return ja and i == kies)})
	await process_frame
	if hoe != "stil": oor._op_bericht("tussen", {"nr": beurt, "praat": true, "sterkte": 0.3, "zinnen": maak.call(false)})
	await process_frame
	oor._op_bericht("uitslag", {"nr": beurt, "praat": false, "zinnen": maak.call(hoe == "goed"), "keuze": kies if hoe == "goed" else -1, "reden": "alles" if hoe == "goed" else "stilte"})
	bezig = false

func _bord(s: Node, staat: Node) -> void:
	var leg := func(w: PackedStringArray) -> void:
		s.blaas()
		for k in w: s._erbij(k, Vector2(100, 500), s._letters.size())
		await s.zeg_het()
	await leg.call(PackedStringArray(["k", "a", "t"]))
	eis("woord:kat" in s.gedaan, "kat geeft een kat")
	await leg.call(PackedStringArray(["z", "oo", "t"]))
	eis("beestje:zoot" in s.gedaan and "zoot" in staat.instelling("pluizen", []), "zoot wordt een beestje, en blijft")
	await leg.call(PackedStringArray(["p", "oe", "p"]))
	eis("beestje:poep" in s.gedaan, "poep is gewoon een beestje: het spel heeft er geen plaatje of stem bij (de eigenaar, 1 januari 2027)")
	await leg.call(PackedStringArray(["m", "e", "s", "t"]))
	eis("beestje:mest" in s.gedaan and not FileAccess.file_exists("res://stem/woord/mest.ogg") and not FileAccess.file_exists("res://stem/woord/poep.ogg"), "mest ook: geen plaatje en geen opname (de eigenaar, 1 januari 2027)")
	eis(not "mest" in load("res://spelletjes/gemeen/plaatjes.gd").woorden(), "mest staat niet bij de woorden met een plaatje: dan komt het ook niet bij het vissen")
	await leg.call(PackedStringArray(["k", "u", "t"]))
	eis("scheldt" in s.gedaan and not "kut" in staat.instelling("pluizen", []), "een scheldwoord rent weg, en blijft niet")
	await leg.call(PackedStringArray(["h", "u", "p"]))
	eis("doet:hup" in s.gedaan, "hup doet iets")
	var vreemd := ["moop", "wiks", "bloe", "taap", "rups", "kloon", "jeem", "sij", "vlop", "deet", "noek", "plaa", "zwin"]
	for w: String in vreemd: await leg.call(load("res://kern/klanken.gd").van(w))
	var l: Array = staat.instelling("pluizen", [])
	eis(l.size() <= 12, "hoogstens twaalf bewoners (%d)" % l.size())
	eis(not "zoot" in l and s.gedaan.any(func(q: String) -> bool: return q == "reis:zoot"), "de oudste ging op reis")
	for i in 9: s._erbij("a", Vector2.ZERO, 9)
	eis(s._letters.size() == s._meest(), "er passen %d letters op" % s._meest())
	# je eigen naam: elke naam geeft een beestje (Roos krijgt een roos)
	for naam: Array in [["n", "oo", "r"], ["s", "e", "m"], ["m", "ee", "s"], ["f", "i", "n", "n"], ["y", "a", "r", "a"], ["m", "i", "l", "a"], ["m", "a", "x"], ["b", "a", "s"], ["j", "u", "l", "i", "a", "n"]]:
		await leg.call(PackedStringArray(naam))
		eis("beestje:" + "".join(naam) in s.gedaan, "".join(naam) + " krijgt een beestje")

## Alles wat een kind in de spelletjes zelf leest past bij de klanken van groep 3, en elke zin die gezegd wordt bestaat.
func _zinnen() -> void:
	var K: GDScript = load("res://kern/klanken.gd")
	var M: GDScript = load("res://spelletjes/molen/molen.gd")
	var letters := []
	for f in DirAccess.get_files_at("res://stem/klank"): if f.get_extension() == "ogg": letters.append(f.get_basename())
	var woorden := {}
	for q: Array in M.WIE + M.WAT: for w in str(q[0]).split(" "): woorden[w] = true
	for q: Dictionary in M.WAAR: for w in str(q["t"]).split(" "): woorden[K.kaal(w)] = true
	for w: String in woorden:
		var mis: PackedStringArray = K.mis(w, 6)
		if not mis.is_empty(): print("  let op  ", w, ": ", mis)
		for k in K.van(w): eis_stil(k in letters, "geen klank voor " + w)
	var net: Array = JSON.parse_string(FileAccess.get_file_as_string("res://spelletjes/trap/net.json"))["woorden"]
	for w: String in net: eis_stil((K.mis(w, 6) as PackedStringArray).is_empty() and Array(K.van(w)).all(func(k: String) -> bool: return k in letters), "trap: " + w)
	eis(net.size() > 150, "het net van de trap heeft %d woorden, allemaal langs Klanken.mis" % net.size())
	var zinnen: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://spelletjes/zinnen.json"))["zinnen"]
	var genoemd := {}
	for m: String in ["gemeen", "bord", "trap", "molen", "vissen"]:
		for f in DirAccess.get_files_at("res://spelletjes/" + m):
			if not f.ends_with(".gd"): continue
			for q in FileAccess.get_file_as_string("res://spelletjes/%s/%s" % [m, f]).split("\""):
				if q.get_slice("_", 0) in ["bord", "trap", "molen", "vis"] and q.contains("_") and not q.contains(" ") and q == q.to_lower() and q.length() < 30: genoemd[q] = true
	for z: String in genoemd: if not z in ["bord_neer", "bord_aan", "bord_"]: eis_stil(zinnen.has(z), "zin bestaat niet: " + z)
	for z: String in zinnen: if not genoemd.has(z) and not z.begins_with("spel_") and z != "kies_een_spel": print("  (", z, " klinkt nergens)")
	eis(true, "%d zinnen" % zinnen.size())
	print("SPELLETJE GOED" if fout == 0 else "SPELLETJE: %d fout" % fout)
	quit(mini(fout, 1))
func eis_stil(ja: bool, t: String) -> void: if not ja: eis(false, t)
