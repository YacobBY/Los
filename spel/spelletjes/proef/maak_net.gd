# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Maakt het net van de woordtrap uit gemeen/woorden.json, en beklimt de trap daarna drieduizend keer.   godot --headless --path spel --script res://spelletjes/proef/maak_net.gd
## Mee doet wat door Klanken.mis komt (mk, km of mkm, en het klinkt zoals het er staat) en waarvan elke klank een opname heeft. Komt er een klank bij, draai dit dan opnieuw.
func _initialize() -> void:
	await process_frame
	var Net: GDScript = load("res://spelletjes/trap/net.gd")
	var K: GDScript = load("res://kern/klanken.gd")
	var P: GDScript = load("res://spelletjes/gemeen/plaatjes.gd")
	var letters := []
	for f in DirAccess.get_files_at("res://stem/klank"): if f.get_extension() == "ogg": letters.append(f.get_basename())
	var niet := ["zo", "pap", "kil", "sop", "sap"]      # kil en zo: geen woord voor een plaatje
	var goed := {}
	for w: String in JSON.parse_string(FileAccess.get_file_as_string("res://spelletjes/gemeen/woorden.json"))["woorden"]: if (K.mis(w, 6) as PackedStringArray).is_empty() and Array(K.van(w)).all(func(k: String) -> bool: return k in letters): goed[w] = true
	var kern: Array = Net.kern(goed.keys())
	kern.sort()
	var f := FileAccess.open("res://spelletjes/trap/net.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"uitleg": "Gemaakt door spelletjes/proef/maak_net.gd", "woorden": kern}))
	f.close()
	print("%d woorden goed, %d in het net, %d met een plaatje" % [goed.size(), kern.size(), kern.filter(func(w: String) -> bool: return P.heeft(w)).size()])
	for met_oor: bool in [false, true]:
		var eind := {}
		var reeksen := {}
		var weer := 0
		var doof := 0
		var mis := 0
		for i in 400:
			if i % 100 == 0: set_meta("n", Net.new(7, P.heeft, kern, met_oor))
			var n: RefCounted = get_meta("n")
			n.gezien = {}
			n._nog = 7
			n._vorig = -1
			var w: String = n.begin()
			var rij := [w]
			for s in 7:
				var q: Array = n.paar(w)
				if scheelt(K.van(q[0]), K.van(q[1])) != 1 or scheelt(K.van(w), K.van(q[0])) != 1 or scheelt(K.van(w), K.van(q[1])) != 1: mis += 1
				if q[0] in rij or q[1] in rij: weer += 1
				if Net.zelfde_voor_het_oor(q[0], q[1]): doof += 1
				w = q[randi() % 2]
				n.koos(w, q[2])
				rij.append(w)
			if not P.heeft(w): mis += 1
			eind[w] = true
			reeksen[" ".join(rij)] = true
			if i < 3: print("  ", " - ".join(rij))
		print("%s: 400 trappen, %d verschillend, %d eindes; %d van 2800 keer een woord dat er al was, %d keer een paar dat het oor niet kan kiezen; %d fout" % ["met oor" if met_oor else "met de vinger", reeksen.size(), eind.size(), weer, doof, mis])
		if mis > 0: quit(1)
	quit(0)

func scheelt(a: PackedStringArray, b: PackedStringArray) -> int:
	if a.size() != b.size(): return 9
	var n := 0
	for i in a.size(): n += int(a[i] != b[i])
	return n
