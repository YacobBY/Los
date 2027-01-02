# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Houdt alles wat een kind zelf leest tegen de regels van AVI-1 (Klanken.mis), en kijkt of alles wat klinkt ook een opname of een geluidje heeft.
##   godot --headless --path spel --script res://tests/leestekst.gd
## Leestekst staat in de hoofdstukjes als lees("..."), lees_bord("..."), kies(["...", "..."]) en wissel_letter(nr, "letter", ...); bij vul_letter staat er "moet": "het hele woord".
## Hoe moeilijk het mag zijn hangt van het hoofdstukje af (Klanken.FASEN). Met -- zonder-stem telt een opname die er nog niet is niet als fout: er komt dan alleen een lijstje.
func _initialize() -> void:
	await process_frame
	var fout := 0
	var mist := 0
	var K: GDScript = load("res://kern/klanken.gd")
	var woorden := {}
	var zinnen: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	var genoemd := {}
	for f in DirAccess.get_files_at("res://verhaal"):
		if not f.begins_with("hoofdstuk") or not f.ends_with(".gd"): continue
		var tekst := FileAccess.get_file_as_string("res://verhaal/" + f)
		var leest: Array[String] = []
		for patroon: String in ["\\blees\\(\"([^\"]+)\"", "\\blees_bord\\(\"([^\"]+)\"", "\\bkies\\(\\[([^\\]]+)\\]", "\"moet\": \"([^\"]+)\"", "\\bschrijf_woord\\(\"([^\"]+)\""]:
			var r := RegEx.create_from_string(patroon)
			for m in r.search_all(tekst): for z in m.get_string(1).split("\", \""): leest.append(z.replace("\"", ""))
		var wissel := RegEx.create_from_string("lees_bord\\(\"(\\w+)\"[^\\n]*\\n(?:[^\\n]*\\n){0,4}?[^\\n]*wissel_letter\\((\\d), \"(\\w+)\"")
		for m in wissel.search_all(tekst):
			var k: PackedStringArray = K.van(m.get_string(1))
			k[int(m.get_string(2))] = m.get_string(3)
			leest.append("".join(k))
		var nr := f.to_int()
		print("%s: %d keer lezen: %s" % [f, leest.size(), " / ".join(leest)])
		for z in leest:
			for q: String in K.mis(z, nr):
				print("  MIS  ", q)
				fout += 1
			for w in z.split(" "): woorden[K.kaal(w)] = true
		for m in RegEx.create_from_string("\"([a-z_]+)\"").search_all(tekst + FileAccess.get_file_as_string("res://kern/regie.gd") + FileAccess.get_file_as_string("res://schermen/titel/titel.gd")): genoemd[m.get_string(1)] = true
	var klanken := {}
	for w: String in woorden:
		for k in K.van(w): klanken[k] = true
		if not FileAccess.file_exists("res://stem/woord/%s.ogg" % w):
			print("  GEEN OPNAME van het woord ", w)
			mist += 1
	for k: String in klanken: if not FileAccess.file_exists("res://stem/klank/%s.ogg" % k):
		print("  GEEN OPNAME van de klank ", k)
		mist += 1
	for z: String in zinnen:
		if not FileAccess.file_exists("res://stem/nl/%s.ogg" % z):
			print("  GEEN OPNAME van de zin ", z)
			mist += 1
		if not genoemd.has(z): print("  (de zin '%s' klinkt nog nergens)" % z)
	var lijst: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/lijst.json"))
	for plek in DirAccess.get_directories_at("res://plekken"):
		var wat: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/%s/plek.json" % plek))
		if not lijst["sfeer"].has(wat.get("geluid", "")) or not FileAccess.file_exists("res://geluid/sfeer/%s.ogg" % wat.get("geluid", "")):
			print("  GEEN GELUID  hoe %s klinkt: '%s'" % [plek, wat.get("geluid", "")])
			fout += 1
		wat.erase("geluid")
		for m in RegEx.create_from_string("\"geluid\": ?\"([a-z_0-9]+)\"").search_all(JSON.stringify(wat)):
			var n: String = load("res://kern/geluid.gd").OOK.get(m.get_string(1), m.get_string(1))
			if not lijst["geluiden"].has(n) or not FileAccess.file_exists("res://geluid/%s.ogg" % (n if int(lijst["geluiden"][n][1]) == 1 else n + "_1")):
				print("  GEEN GELUID '%s' op %s" % [n, plek])
				fout += 1
	# hoofdletters: tot en met hoofdstukje 15 geen een, vanaf 16 aan het begin van een zin en in een naam, en een heel woord in hoofdletters is een bord
	for q: Array in [["vos eet kaas.", 2, true], ["Vos eet kaas.", 2, false], ["De zegel plakt op Vos.", 16, true], ["de zegel plakt op Vos.", 16, false], ["De zegel plakt op vos.", 16, false],
			["De Slak is niet vlug.", 17, false], ["De vos is niet vlug.", 17, true], ["Ik ben weer ik. En jij bent jij.", 20, true], ["Ik ben weer ik. en jij bent jij.", 20, false],
			["SPOOR", 17, true], ["SPOOR", 15, false], ["spoor", 17, true], ["De sPoor.", 17, false]]:
		if (K.mis(q[0], q[1]) as PackedStringArray).is_empty() != q[2]:
			print("  MIS  de hoofdletterregel: '%s' in hoofdstukje %d hoort %s te zijn" % [q[0], q[1], "goed" if q[2] else "fout"])
			fout += 1
	if mist > 0: print("  er zijn nog %d opnames te maken" % mist)
	if not "zonder-stem" in OS.get_cmdline_user_args(): fout += mist
	print("LEESTEKST GOED" if fout == 0 else "LEESTEKST: %d dingen kloppen niet" % fout)
	quit(mini(fout, 1))
