# SPDX-License-Identifier: GPL-3.0-or-later
extends Zomer
## Hoofdstukje 18, de kermis. Punt staat als kegel in een rij van negen, en Vos gooit. En Vos eet een tafel, want de eerste letters van tafel en wafel zijn geruild.
## Wat het kind leest: kegel · egel · regel · vlegel · zegel · vogel · tafel · wafel · wafel · tafel · Vos eet de wafel op. / Kat eet de wafel op.
## Het schrijft de W en de T. De punten van de plek staan in plekken/dorpskermis/dorpskermis.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dorpskermis")
	var delen: Array[Callable] = [_negen, _rolt, _au_au, _overal_in, _hard, _geruild, _wafel, _tafel, _wie_eet]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=3 begint bij de kraam, 4 bij wat Vos eet
	await r.begin("dorpskermis", {"staplek": "speler", "avond": true}, _zet_klaar.bind(van))
	await r.speel_delen(delen, van)
	await r.klaar()

var geruild := false

func _zet_klaar(van: int) -> void:
	_zomer(p["weg"], "kermis_ver")
	_dier("speler").zet_neer(_voxel(_punt("speler")))
	_dier("speler").draai(0)
	r.aanwijs["sjaal"] = Rect2(228, 238, 28, 16)
	r.aanwijs["kegel"] = Rect2(225, 214, 34, 54)
	r.aanwijs["kraam"] = Rect2(174, 142, 92, 40)
	r.aanwijs["letters"] = _vak("letters")
	r.vondst("draaimolen", _vak("molen"), _rondje_molen)
	r.hang_bordje("kermis", "KERMIS", Vector2(135, 111))                 # aan de vlaggetjes hangt een echt bord, en dat is in hoofdletters
	r.vondst("kermis", Rect2(103, 98, 64, 24), _bord_kermis, true)
	_zet("das", "das" if van > 0 else "das@kegel", _punt("das"), 3)
	if van < 2:
		_punt_is("kegel")
		r.wereld.toon_ding("kegelpunt", van > 0)
	else:
		r.wereld.toon_ding("kegelpunt", false)
		r.wereld.zet_beeld("kegels", "kegels#8")
		_punt_weer(_punt("uit"), 3)
		_zijn_bordje()
	_zet("vos", "vos", _punt("vos_gooit") if van < 2 else _punt("vos_eet"), 1 if van < 2 else 3)
	if van > 3:
		for q: Array in [["vos", "tafel" if van < 7 else "wafel"], ["naast", "wafel" if van < 8 else "tafel"]]: r.hang_bordje("bord_" + q[0], q[1], _punt("bord_" + q[0]))
	if van > 6: _vos_heeft("wafel")
	if van > 7: _ernaast("tafel")

func _zijn_bordje() -> void:
	_om_zijn_nek("egel", Vector2(-2, 16))

# ------------------------------------------------------------------ kleine dingen om te vinden

## De draaimolen draait een rondje, met muziek. Er zit een slak in. Hij is nog niet halverwege.
## Het bord van de kermis. Een tik op het woord en het staat er in kleine letters, klank voor klank.
func _bord_kermis() -> void:
	await r.lees("KERMIS")

func _rondje_molen() -> void:
	r.hoor("orgel", 2.0)
	var d: Dictionary = r.wereld.ding("draaimolen")
	d["ms"] = 90.0
	r.wereld.speel_grapje("draaimolen")
	await r.pauze(2.2)
	if r.op_plek(): d["ms"] = 200.0

## De bal rolt terug naar Vos, over zijn staart.
func _bal_terug() -> void:
	r.hoor("rommel", -6.0)
	await _rol_bal(186.0, 20.0, 1.3)
	r.hoor("piep")
	r.doe("vos", "schrik", 700)

## De omgevallen kegels staan een voor een weer op. De laatste valt meteen weer om.
func _kegels_op() -> void:
	for n in range(7, -1, -1):
		if not r.op_plek(): return
		r.wereld.zet_beeld("kegels", "kegels#%d" % n)
		r.hoor("klop", -8.0)
		await r.pauze(0.13)
	await r.pauze(0.5)
	for n in range(1, 9):
		if not r.op_plek(): return
		r.wereld.zet_beeld("kegels", "kegels#%d" % n)
		await r.pauze(0.05)
	r.hoor("plof")

# ------------------------------------------------------------------ zo. Negen

func _negen() -> void:
	r.stap("negen")
	await r.pauze(0.5)
	await _ga("das", Vector2(248, 288), 3)
	if not r.op_plek(): return
	r.hoor("klop")
	PratendPortret.kleed("das", "das")
	_zet("das", "das", Vector2(252, 300), 3)
	r.wereld.toon_ding("kegelpunt", true)
	r.wereld.zet_beeld("kegelpunt", "kegelpunt#0")
	_ga("das", _punt("das"), 3)
	await r.zeg("zo_negen")
	r.doe("vos", "juich", 900)
	await r.zeg("alle_negen_om")
	if not r.op_plek(): return
	r.hoor("rommel", 2.0)
	_rol_bal(0.0, 22.0, 2.4)                                  # de bal rolt. Heel langzaam
	r.wereld.zet_beeld("kegelpunt", "kegelpunt#1")
	await r.zeg("ik_sta_achteraan")

var bal_x := 0.0
func _rol_bal(van: float, naar: float, s: float) -> void:
	if not r.op_plek(): return
	var d: Dictionary = r.wereld.ding("bal")
	bal_x = naar
	if Hoofd.rust: return r.wereld.schuif_op(d, Vector2(naar, 0))
	var t := r.create_tween()
	t.tween_method(func(x: float) -> void:
		if not r.op_plek(): return
		r.wereld.schuif_op(d, Vector2(x, 0))
		r.wereld.zet_beeld("bal", "bal#%d" % (int(x / 9.0) % 3)), van, naar, s)
	await t.finished

# ------------------------------------------------------------------ kegel, en de k eraf

func _rolt() -> void:
	if not r.op_plek(): return
	r.stap("kegel")
	_wiebel_bal()
	await r.tik("kegelpunt", ["ik_sta_achteraan", "ik_heb_mijn_sjaal_om"], "ik_sta_achteraan")
	await r.toon_bord("kegel")
	await r.zeg("net_als_eerst")
	await r.lees_bord("", "wat_staat_er")
	r.stap("eraf")
	await r.tik_eraf("tik_hem_eraf", ["hint_vooraan", "tik_hem_eraf"])
	await r.lees_bord("", "wat_staat_er_nu")
	await r.sluit_bord()
	if not r.op_plek(): return
	r.stap("om")
	_poef(Vector2(241, 246))
	r.wereld.toon_ding("kegelpunt", false)
	_punt_weer(_punt("punt"), 3)
	_hop("maatje", _punt("uit"), 0, 18.0, 0.5)
	await r.pauze(0.6)
	r.hoor("rommel", 4.0)
	await _rol_bal(bal_x, 60.0, 0.6)
	_rol_bal(60.0, 186.0, 0.8)
	for n in range(1, 9):
		if not r.op_plek(): return
		r.wereld.zet_beeld("kegels", "kegels#%d" % n)
		r.hoor("klop", -2.0)
		await r.pauze(0.1)
	if not r.op_plek(): return
	r.hoor("dreun", -6.0)
	r.wereld.beef(Vector2(1, 1), 0.3)
	if _dier("maatje") != null:
		_dier("maatje").zet_neer(_voxel(_punt("uit")))
		_dier("maatje").draai(3)
	r.doe("vos", "juich", 900)
	await r.zeg("acht_en_een_liep_weg")

## Wacht het kind, dan wacht de bal: hij wiebelt op een hobbel.
func _wiebel_bal() -> void:
	while r.op_plek() and not Hoofd.rust and r._stap in ["kegel", "eraf"]:
		r.wereld.schuif_op(r.wereld.ding("bal"), Vector2(22.0 + sin(Time.get_ticks_msec() * 0.004) * 2.0, 0))
		await r.get_tree().process_frame

# ------------------------------------------------------------------ nu zeggen zij au

func _au_au() -> void:
	if not r.op_plek(): return
	r.stap("au_au")
	_zijn_bordje()
	var hier := _punt("uit")
	var l := ["m", "p", "n", "b"]
	for i in l.size(): _springer(l[i], Vector2(-14 - i * 16, 322), _vak("letters")).hup(Vector2(40 + i * 24, 326))
	r.hoor("boing", -4.0)
	await r.pauze(0.7)
	if not r.op_plek(): return
	r.doe("maatje", "schrik", 500)
	await r.pauze(0.4)
	_zet("maatje", "egel@bol", hier, 3)                        # hij rolt zich op, en ze landen op zijn stekels
	if r.borden.has("bordje"): r.borden["bordje"].hide()
	r.hoor("plop")
	await r.pauze(0.5)
	for i in l.size():
		var s: Node2D = r.eigen.get("springer_" + l[i])
		if s == null or not is_instance_valid(s): continue
		s.hup(hier + Vector2(-8 + i * 5, -22))
		await r.pauze(0.42)
		r.hoor("letter_au_%d" % (i + 1), 2.0)
		if is_instance_valid(s): s.hup(Vector2(-40 if i % 2 else 300, 336))
		await r.pauze(0.25)
	await r.pauze(0.4)
	_springers_weg(l)
	if not r.op_plek(): return
	_punt_weer(hier, 3)
	if r.borden.has("bordje"): r.borden["bordje"].show()
	await r.zeg("nu_zeggen_zij_au")

# ------------------------------------------------------------------ ik zit overal in

func _overal_in() -> void:
	if not r.op_plek(): return
	r.stap("kraam")
	_ga("vos", _punt("vos_eet"), 3)
	for w: String in ["regel", "vlegel", "zegel", "vogel"]: r.hang_bordje("prijs_" + w, w, _punt("prijs_" + w)).scale = Vector2(0.62, 0.62)
	await r.zeg("ik_zit_overal_in")
	await _ga("maatje", [Vector2(214, 268)], 1)
	if not r.op_plek(): return
	if r.borden.has("bordje"): r.borden["bordje"].hide()
	r.hoor("schuif")
	_zet("maatje", "egel@punt", _punt("kraam"), 3)
	_dier("maatje").hide()                                    # hij kruipt achter de kraam
	await r.zeg("veeg_over_mijn_naam")
	for w: String in ["regel", "vlegel", "zegel"]:
		r.stap(w)
		if not r.op_plek(): return
		r.wereld.speel_grapje(w)
		await r.lees_bord(w, "hint_waar_egel_staat" if w == "regel" else "")
		await _neus()
		await r.sluit_bord()
	r.stap("vogel")
	if not r.op_plek(): return
	await r.lees_bord("vogel")
	await r.pauze(0.5)                                        # hier komt er geen neus
	r.hoor("piep")
	if r.op_plek(): r.wereld.speel_grapje("vogel")
	await r.pauze(0.4)
	await r.zeg("daar_zit_ik_niet_in")
	await r.sluit_bord()
	if not r.op_plek(): return
	_dier("maatje").show()
	_punt_weer(_punt("uit"), 3)
	if r.borden.has("bordje"): r.borden["bordje"].show()
	r.vondst("bal", "bal", _bal_terug)
	r.vondst("kegels", Rect2(92, 246, 120, 24), _kegels_op)

## De neus van Punt steekt door het bordje, daar waar egel staat.
func _neus() -> void:
	var b := r.bord
	if r.gestopt or b == null: return
	var q := Platen.plaat("los_spul4", "neus_door#0")
	var n := TextureRect.new()
	n.texture = q.tex
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var laatste: Rect2 = b._blokken()[-1]
	var eerste: Rect2 = b._blokken()[b.klanken.size() - 4]
	var m := eerste.merge(laatste).get_center()
	n.size = q.maat() * 2.0
	n.position = m - n.size * 0.5
	n.pivot_offset = n.size * 0.5
	b.add_child(n)
	r.hoor("krak", -4.0)
	if not Hoofd.rust: n.create_tween().tween_property(n, "scale", Vector2.ONE, 0.25).from(Vector2(0.2, 0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await r.pauze(0.5)
	for i in 3:                                              # en hij snuffelt
		if not is_instance_valid(n): return
		n.texture = Platen.plaat("los_spul4", "neus_door#%d" % ((i + 1) % 2)).tex
		r.hoor("snuif", -8.0)
		await r.pauze(0.22)

# ------------------------------------------------------------------ Vos eet een tafel

func _hard() -> void:
	if not r.op_plek(): return
	r.stap("hard")
	r.doe("vos", "hap", 900)
	r.hoor("krak", 2.0)
	await r.pauze(0.5)
	await r.zeg(["hij_is_hard", "smaakt_naar_een_boom"])
	r.hang_bordje("bord_vos", "tafel", _punt("bord_vos"))
	r.hang_bordje("bord_naast", "wafel", _punt("bord_naast"))
	await r.tik("tafel_hap", ["hint_wat_vos_eet", "tik_op_zijn_wafel"], "hint_wat_vos_eet")
	await r.lees_bord("tafel", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg("je_eet_een_tafel")
	if not r.op_plek(): return
	r.stap("wat_is_dat")
	r.hoor("blub")
	for n in [1, 2]:                                         # het kopje zakt helemaal weg
		if not r.op_plek(): return
		r.wereld.zet_beeld("kopje", "kopje#%d" % n)
		await r.pauze(0.4)
	r.aanwijs["wafel"] = Rect2(8, 284, 88, 48)
	await r.zeg("wat_is_dat_dan")
	await r.tik("wafel", ["wat_is_dat_dan"], "wat_is_dat_dan")
	await r.lees_bord("wafel", "wat_staat_er")
	await r.sluit_bord()

# ------------------------------------------------------------------ die twee zijn geruild

func _geruild() -> void:
	if not r.op_plek(): return
	r.stap("geruild")
	_ga("speler", _punt("speler"), 0)
	await r.zeg("die_twee_zijn_geruild")
	await r.toon_bord("tafel")
	await r.tik_eraf("tik_hem_eraf", ["hint_vooraan", "tik_hem_eraf"], "bord_vos")
	await r.pauze(0.3)
	await r.sluit_bord()
	await r.toon_bord("wafel")
	await r.tik_eraf([], ["hint_vooraan", "tik_hem_eraf"], "bord_naast")
	await r.pauze(0.3)
	await r.sluit_bord()

func _wafel() -> void:
	if not r.op_plek(): return
	r.stap("w")
	r.borden["bord_vos"].zet("afel")
	r.borden["bord_naast"].zet("afel" if r.borden["bord_naast"].woord != "tafel" else "tafel")
	await r.toon_bord("afel")
	await r.vul_letter(0, "w", ["t", "k", "s", "h", "m"], {"open": [], "breek": false, "moet": "wafel", "vraag": "welke_begin", "vang": "daar_springen_ze", "vast": ["gevangen"], "bordje": "bord_vos"})
	await r.sluit_bord()
	if not r.op_plek(): return
	r.stap("wafel")
	_poef(Vector2(120, 322))
	_vos_heeft("wafel")
	r.doe("vos", "hap", 900)
	r.hoor("hap")
	await r.pauze(0.6)
	r.doe("vos", "blij", 1000)
	await r.zeg("al_van_gegeten")

func _vos_heeft(wat: String) -> void:
	r.wereld.toon_ding("tafel_hap", wat == "tafel")
	r.wereld.toon_ding("wafel_hap", wat == "wafel")

func _ernaast(wat: String) -> void:
	r.wereld.toon_ding("wafel", wat == "wafel")
	r.wereld.toon_ding("tafel", wat == "tafel")
	if wat == "tafel": r.wereld.zet_beeld("kopje", "kopje#0")

func _tafel() -> void:
	if not r.op_plek(): return
	r.stap("t")
	r.borden["bord_naast"].zet("afel")
	await r.toon_bord("afel")
	await r.vul_letter(0, "t", ["k", "s", "h", "m"], {"open": [], "breek": false, "moet": "tafel", "vraag": "welke_begin", "vang": "daar_springen_ze", "vast": ["gevangen"], "bordje": "bord_naast"})
	await r.sluit_bord()
	if not r.op_plek(): return
	r.stap("tafel")
	_poef(Vector2(54, 306))
	_ernaast("tafel")
	r.hoor("klop")
	await r.pauze(0.7)

# ------------------------------------------------------------------ wie eet hem op?

func _wie_eet() -> void:
	if not r.op_plek(): return
	r.stap("wie_eet")
	r.aanwijs["wafel"] = Rect2(95, 306, 51, 29)
	await r.zeg("wie_eet_hem_op")
	var wat := await r.kies(["Vos eet de wafel op.", "Kat eet de wafel op."])
	if not r.op_plek(): return
	if wat == 0:
		for i in 3:
			r.doe("vos", "hap", 420)
			r.hoor("hap")
			await r.pauze(0.45)
		if r.op_plek(): r.wereld.toon_ding("wafel_hap", false)
		r.doe("vos", "blij", 900)
		await r.zeg("beter_dan_hout")
	else:
		await _ga("speler", Vector2(96, 342), 0)
		if not r.op_plek(): return
		_zet("speler", "poes@doet", Vector2(96, 342), 0, "eet")
		for i in 3:
			r.hoor("hap")
			await r.pauze(0.45)
		if not r.op_plek(): return
		r.wereld.toon_ding("wafel_hap", false)
		_zet("speler", "poes@speler", Vector2(96, 342), 0)
		r.doe("vos", "sip", 1100)
		await r.zeg("ik_at_de_tafel")
	# het haakje: er valt een prijs van de plank, voor de poten van Vos
	if not r.op_plek(): return
	r.stap("vlag")
	r.hoor("plop_los")
	r.wereld.zet_beeld("vlag", "vlag#0")
	r.wereld.toon_ding("vlag", true)
	await r.pauze(0.35)
	r.hoor("plof")
	if not r.op_plek(): return
	r.wereld.zet_beeld("vlag", "vlag#1")
	r.aanwijs["vlag"] = Rect2(146, 306, 56, 20)
	r.doe("vos", "juich", 1000)
	await r.zeg(["waar_hang_ik_die", "op_een_dak"])
	await r.pauze(0.4)
