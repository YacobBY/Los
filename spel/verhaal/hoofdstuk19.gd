# SPDX-License-Identifier: GPL-3.0-or-later
extends Zomer
## Hoofdstukje 19. Das slaat een spijker in de muur met een kamer. En tegen het dak ligt geen ladder, maar een adder. Op het dak komen alle letters tegelijk, en dan breekt het bordje van Punt.
## Wat het kind leest: kamer · Das slaat met een kamer. · hamer · Das slaat met de hamer. · adder · Ik klim op de adder. / Ik aai de adder. · ladder · Ik klim op de ladder. · Ik zet de vlag op het dak.
## Het schrijft de H en de L. De punten staan in plekken/dashuis/dashuis.json (zomer) en plekken/nachtdak/nachtdak.json (zomer).
func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_pet, _kamer, _hamer, _een_tik, _dak, _adder, _ladder, _vlag, _allemaal]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=4 begint buiten, bij het dak
	if van < 4: await _naar_binnen(van)
	else: await _naar_het_dak(van)
	await r.speel_delen(delen, van)
	await r.klaar()

func _naar_binnen(van: int) -> void:
	p = Platen.punten("dashuis")["zomer"]
	await r.begin("dashuis", {"staplek": "speler"}, func() -> void:      # het is zomer: ook na het eten is het nog licht
		_zomer(["ton", "wafel", "pen"], "vuur")
		PratendPortret.kleed("das", "das@kaal")
		_das_met("kamer" if van < 3 else "hamer")
		_zet("vos", "vos", _punt("vos"), 3)
		_spul("spijker#%d" % (0 if van == 0 else 1), _punt("spijker"), 60, "spijker")
		_spul("pet_tafel", _punt("pet"), 0, "pet").z_index = r.wereld.ding("tafel")["s"].z_index + 1
		r.hang_bordje("bordje", "kamer" if van < 3 else "hamer", _punt("bord"))
		if van < 3: r.vondst("raampje", func() -> Rect2: return r.aanwijs.get("kamer", Rect2()) if r._wacht["wat"] != "kamer" else Rect2(), _gordijntjes))

## Das staat bij de muur, met zijn rug naar ons toe, en heeft iets in zijn poot.
func _das_met(wat: String) -> void:
	PratendPortret.kleed("das", "das@" + wat)
	_zet("das", "das@" + wat, _punt("das_" + wat), 1)
	r.aanwijs["kamer"] = Rect2(_punt("das_kamer") + Vector2(-4, -72), Vector2(52, 46))

## Hij haalt uit, en slaat.
func _slaat(geluid := "bonk", db := 0.0) -> void:
	var d := _dier("das")
	if d == null: return
	d.draai(1)
	d.vast(true)
	d.toon("muurA")
	await r.pauze(0.42)
	if not is_instance_valid(d): return
	d.toon("muurB")
	r.hoor(geluid, db)
	if r.op_plek(): r.wereld.beef(Vector2(1, 1), 0.2)
	await r.pauze(0.34)
	if not is_instance_valid(d): return
	d.vast(false)

# ------------------------------------------------------------------ kleine dingen om te vinden

## Tik op het raampje van de kamer: de gordijntjes gaan dicht.
func _gordijntjes() -> void:
	var k := _van_dichtbij("kamer#0")
	await r.pauze(0.5)
	r.hoor("doek")
	_beeld(k, "kamer#2")
	await r.pauze(1.0)
	r.haal_weg("dichtbij")

## Wat Das in zijn poot heeft, groot in beeld.
func _van_dichtbij(naam: String) -> Sprite2D:
	var s := _spul(naam, Vector2(135, 262), 3300, "dichtbij")
	if s != null and not Hoofd.rust: s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.3).from(Vector2(0.2, 0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return s

## De pet aan de spijker draait een rondje, en blijft scheef hangen. Das hangt hem recht. Hij zakt weer scheef.
func _pet_draait() -> void:
	var s: Sprite2D = r.eigen.get("pet")
	for n in [1, 2, 3, 0, 1, 2, 3, 1]:
		_beeld(s, "pet_haak%d" % n)
		r.hoor("zwiep", -14.0)
		await r.pauze(0.1)
	await r.pauze(0.7)
	_beeld(s, "pet_haak0")
	r.hoor("tik")
	await r.pauze(0.6)
	_beeld(s, "pet_haak1")
	r.hoor("plop", -10.0)

## Er vliegt een haan voor de maan langs. Hij kraait niet. Hij zwaait.
func _haan_zwaait() -> void:
	r.hoor("vleugels")
	r.wereld.toon_ding("haan", true)
	await r.pauze(2.6)
	if r.op_plek(): r.wereld.toon_ding("haan", false)

# ------------------------------------------------------------------ eerst mijn pet ophangen

func _pet() -> void:
	r.stap("pet")
	await r.pauze(0.6)
	await r.zeg("eerst_mijn_pet")
	for i in 2:                                              # in de kamer valt een stoeltje om. Het lampje gaat uit, en weer aan
		await _slaat()
		r.hoor("lepel_tinkt" if i == 0 else "klik", -6.0)
		await r.pauze(0.25)
	_beeld(r.eigen.get("spijker"), "spijker#1")
	r.hoor("boing", -6.0)
	r.doe("das", "sip", 1000)
	await r.zeg("hij_wil_er_niet_in")

func _kamer() -> void:
	if not r.op_plek(): return
	r.stap("kamer")
	await r.tik("kamer", ["hint_waar_das_mee_slaat", "tik_op_ding_met_raam"], "hint_waar_das_mee_slaat")
	_van_dichtbij("kamer#0")
	await r.toon_bord("kamer")
	if not _bord_er(): return
	r.bord.licht_op(0, 1)
	await r.zeg("ka_mer")
	if _bord_er(): r.bord.licht_op(-1)
	await r.lees_bord("", "wat_staat_er")
	await r.sluit_bord()
	r.haal_weg("dichtbij")
	await r.zeg("nu_een_zin")
	r.stap("slaat")
	await r.lees("Das slaat met een kamer.")
	if not r.op_plek(): return
	await _slaat("bonk", 3.0)
	var b := _spul("bedje#0", _punt("bedje"), 3200, "bedje")      # uit het raampje vliegt een bedje
	r.hoor("zwiep")
	_lus(b, "bedje", 2, 90, 5)
	await _vlieg(b, Vector2(150, 262), 0.8, 40.0, 1.0)
	r.hoor("plof")
	_beeld(b, "bedje#0")
	await r.zeg("waarom_het_rammelt")

# ------------------------------------------------------------------ kamer -> hamer

func _hamer() -> void:
	if not r.op_plek(): return
	r.stap("hamer")
	r.vondst("raampje")
	_ga("speler", _thuis("speler"), 0)
	await r.toon_bord("kamer")
	await r.wissel_letter(0, "h", ["z", "t", "n", "p"], {"los": ["letter_hoort_niet", "begin_is_anders"], "moet": "hamer", "vraag": "welke_begin", "vang": "daar_springen_ze", "vast": ["gevangen"], "bordje": "bordje"})
	if not r.op_plek(): return
	_poef(_punt("das_kamer") + Vector2(14, -50))
	_das_met("hamer")
	_van_dichtbij("hamer")
	await r.sluit_bord()
	await r.pauze(0.6)
	r.haal_weg("dichtbij")

func _een_tik() -> void:
	if not r.op_plek(): return
	r.stap("tik")
	_beeld(r.eigen.get("spijker"), "spijker#0")
	await r.zeg("lees_wat_je_doet")
	await r.lees("Das slaat met de hamer.")
	if not r.op_plek(): return
	await _slaat("klop", 4.0)                                 # tik. De spijker zit erin, in een keer
	_beeld(r.eigen.get("spijker"), "spijker#2")
	r.hoor("ster", -4.0)
	await r.pauze(0.4)
	if not r.op_plek(): return
	PratendPortret.kleed("das", "das@kaal")
	_zet("das", "das@kaal", _punt("das_hamer"), 0)
	var s: Sprite2D = r.eigen.get("pet")
	if s != null and is_instance_valid(s):
		s.z_index = 3000
		await _vlieg(s, _punt("spijker"), 0.7, 40.0)
		s.z_index = 61
		_beeld(s, "pet_haak0")
		r.hoor("plop")
	r.vondst("pet", "pet", _pet_draait)
	await r.zeg("een_tik")
	r.doe("vos", "juich", 1000)
	await r.zeg("nu_het_dak_op")

# ------------------------------------------------------------------ een rare ladder

func _naar_het_dak(van: int) -> void:
	p = Platen.punten("nachtdak")["zomer"]
	await r.begin("nachtdak", {"staplek": "speler"}, func() -> void:
		_zomer(["ster", "letters", "sneeuw", "haan", "adder", "ladder"], "nacht")
		PratendPortret.kleed("das", "das@kaal")
		_dier("speler").zet_neer(_voxel(_punt("speler")))
		_dier("maatje").zet_neer(_voxel(_punt("maatje")))
		_zet("vos", "vos", _punt("vos"), 3)
		r.aanwijs["adder"] = _vak("adder")
		r.aanwijs["letters"] = Rect2(84, 140, 168, 72)
		if van < 7: _spul("adder_slaapt", _punt("adder_nul"), r.wereld.ding("adder")["s"].z_index, "slang")
		else:
			r.wereld.toon_ding("ladder", true)
			_boven_op_het_dak()
		if van > 7: _vlag_staat()
		r.vondst("maan", Rect2(140, 50, 88, 84), _haan_zwaait))

func _dak() -> void:
	if r.gestopt: return
	if Staat.plek != "nachtdak": await _naar_het_dak(4)
	if not r.op_plek(): return
	r.stap("dak")
	await r.pauze(0.7)
	r.hoor("snurk", -10.0)
	await r.zeg("rare_ladder")
	await r.tik("adder", ["hint_tegen_het_dak", "tik_op_die_ladder"], "hint_tegen_het_dak")
	await r.toon_bord("adder")
	if not _bord_er(): return
	r.bord.licht_op(0, 1)
	await r.zeg("ad_der")
	if _bord_er(): r.bord.licht_op(-1)
	await r.lees_bord("", "wat_staat_er")
	await r.sluit_bord()

func _slang(hoe: String) -> void: _beeld(r.eigen.get("slang"), hoe)

func _adder() -> void:
	if not r.op_plek(): return
	r.stap("adder")
	_slang("adder_oog")
	r.hoor("sis")
	await r.pauze(0.8)
	await r.zeg("wat_doet_kat")
	var wat := await r.kies(["Ik klim op de adder.", "Ik aai de adder."])
	if not r.op_plek(): return
	_slang("adder_slaapt")
	var onder := _punt("onder_aan")
	await _ga("speler", onder + Vector2(-26, 4), 0)
	if not r.op_plek(): return
	if wat == 0:
		var k := _zet_op("speler", "poes@doet", onder, 1, 3000, "klimt")
		for i in 3:                                          # een sport. Twee. Bij de derde kronkelt de adder onder Kat vandaan
			r.hoor("stap_hout", -2.0)
			if k != null and is_instance_valid(k) and not Hoofd.rust: await _hop("speler", onder - Vector2(0, 16 * (i + 1)), 3000, 4.0, 0.3)
			await r.pauze(0.2)
		r.hoor("sis", 2.0)
		for i in 6:
			_slang("adder_oog" if i % 2 else "adder_slaapt")
			var s: Variant = r.eigen.get("slang")
			if s != null and is_instance_valid(s): s.position.x = _punt("adder_nul").x + (4 if i % 2 else -4)
			await r.pauze(0.07)
		var s2: Variant = r.eigen.get("slang")
		if s2 != null and is_instance_valid(s2): s2.position = _punt("adder_nul")
		if not r.op_plek(): return
		_zet_op("speler", "poes@speler", onder - Vector2(0, 48), 3, 3000, "")
		r.doe("speler", "schrik", 600)
		await _hop("speler", _punt("speler"), 3000, 30.0, 0.5)
		r.hoor("blaadjes", 2.0)
		r.hoor("plof")
		_zet("speler", "poes@speler", _punt("speler"), 0)
		await r.zeg("hij_doet_het_erom")
	else:
		_zet_op("speler", "poes@doet", onder + Vector2(-26, 4), 0, 3000, "aait")
		r.hoor("sis", -8.0)
		await r.pauze(1.0)
		if not r.op_plek(): return
		r.eigen["slang"].hide()                              # hij krult van plezier om Kat heen, als een sjaal
		_zet_op("speler", "poes@speler", onder + Vector2(-26, 4), 0, 3000, "zit")
		var s := _spul("adder_sjaal#0", onder + Vector2(-26, 4), 3001, "sjaal_slang")
		_lus(s, "adder_sjaal", 2, 380)
		r.hoor("doek")
		await r.pauze(1.9)
		r.haal_weg("sjaal_slang")
		if not r.op_plek(): return
		r.eigen["slang"].show()
		_zet("speler", "poes@speler", _punt("speler"), 0)
		r.doe("vos", "schrik", 900)
		await r.zeg("daar_klim_ik_niet_op")

# ------------------------------------------------------------------ adder -> ladder

func _ladder() -> void:
	if not r.op_plek(): return
	r.stap("l")
	await r.toon_bord("adder")
	await r.vul_letter(0, "l", ["m", "k", "s", "p"], {"open": [], "breek": false, "moet": "ladder", "vraag": "welke_begin", "vang": "daar_springen_ze", "vast": ["gevangen"]})
	await r.sluit_bord()
	if not r.op_plek(): return
	r.stap("ladder")
	r.hoor("sis")
	await r.pauze(0.4)
	r.hoor("krak", 2.0)
	_poef(Vector2(206, 300), 1.6)
	if not r.op_plek(): return
	r.haal_weg("slang")                                      # en hij wordt van hout
	r.wereld.toon_ding("ladder", true)
	await r.pauze(0.6)
	await r.zeg("lees_wat_je_doet")
	await r.lees("Ik klim op de ladder.")
	if not r.op_plek(): return
	var onder := _punt("onder_aan")
	await _ga("speler", onder + Vector2(-20, 2), 0)
	if not r.op_plek(): return
	r.wereld.haal_weg("maatje")                              # Kat klimt, met Punt op haar rug
	var k := _zet_op("speler", "poes@doet", onder, 1, 3000, "klimt")
	if k != null:
		var q := Platen.dier("egel@punt", "zit", 1)
		var m := Sprite2D.new()
		m.centered = false
		m.texture = q.tex
		m.offset = q.schuif
		m.scale = Vector2(0.7, 0.7)
		m.position = Vector2(-4, -22)
		m.z_index = 1
		k.add_child(m)
	for i in 6:
		r.hoor("stap_hout", -2.0)
		await _hop("speler", onder - Vector2(0, 15 * (i + 1)), 3000, 4.0, 0.28)
	if not r.op_plek(): return
	_boven_op_het_dak()

func _boven_op_het_dak() -> void:
	_zet("speler", "poes@speler", _punt("kat_boven"), 3)
	_punt_weer(_punt("punt_boven"), 0)
	_om_zijn_nek("egel", Vector2(0, 14))

func _vlag_staat() -> void:
	var v := _spul("vlag#0", _punt("schoorsteen"), 168, "vlag")
	_lus(v, "vlag", 4, 170)

func _vlag() -> void:
	if not r.op_plek(): return
	r.stap("vlag")
	await r.lees("Ik zet de vlag op het dak.")
	if not r.op_plek(): return
	await _ga("speler", _punt("bij_schoorsteen"), 3)
	r.hoor("klop")
	_vlag_staat()
	r.hoor("wapper", 2.0)
	r.doe("vos", "juich", 1400)
	r.hoor("juich", -6.0)
	await r.pauze(1.1)
	_ga("speler", _punt("kat_boven"), 0)

# ------------------------------------------------------------------ daar komen ze. Allemaal

func _allemaal() -> void:
	if not r.op_plek(): return
	r.stap("allemaal")
	r.wereld.toon_ding("letters", true)                       # boven de heuvel glinstert iets
	r.hoor("glinster")
	await r.pauze(1.2)
	await r.zeg("daar_komen_ze_allemaal")
	if not r.op_plek(): return
	r.wereld.toon_ding("letters", false)
	var hier := _punt("punt_boven")
	var woord := "egel"
	var flits := [["zomerstoep", "tegelpunt#1"], ["zomerstoep", "zegelpunt#1"], ["dorpskermis", "kegelpunt#1"], ["", "punt_raar#0"], ["", "punt_raar#1"], ["", "punt_raar#0"], ["", "punt_raar#1"]]
	_dier("maatje").hide()
	for i in 7:                                              # ze springen een voor een vooraan op het bordje. Bij elke letter flitst Punt
		if not r.op_plek(): return
		var k: String = ["t", "z", "k", "m", "p", "n", "b"][i]
		var s := _springer(k, Vector2(290, 240 - i * 5), Rect2(hier - Vector2(6, 6), Vector2(12, 12)))
		s.hup(Vector2(210, 262))
		r.hoor("tik")
		await r.pauze(0.24)
		if is_instance_valid(s): s.hup(hier + Vector2(8, 0))
		await r.pauze(0.3)
		if not r.op_plek(): return
		r.haal_weg("springer_" + k)
		r.vondst("springer_" + k)
		woord = k + woord
		r.borden["bordje"].zet(woord)
		r.borden["bordje"].op_zijn_kop = 0.03 * i * (1 if i % 2 else -1)      # het bordje buigt door
		Geluid.toon("plop", i * 2, 1.0)
		r.haal_weg("flits")
		if flits[i][0] == "": _spul(flits[i][1], hier, 3000, "flits")
		else: _van_plek(flits[i][0], flits[i][1], hier, 3000, "flits")
	await r.pauze(0.35)
	if not r.op_plek(): return
	r.haal_weg("flits")
	_punt_weer(hier, 0)
	r.hoor("krak", 4.0)                                      # knap: het touwtje breekt
	var b: NaamBord = r.borden["bordje"]
	b.volgt = null
	b.z_index = 3300
	r.hoor("zwiep")
	if not Hoofd.rust:
		var t := b.create_tween().set_parallel()
		t.tween_property(b, "position", Vector2(96, 410), 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(b, "op_zijn_kop", 1.3, 1.1)
		await t.finished
	if r.borden.has("bordje") and is_instance_valid(b): b.hide()
	await r.pauze(0.25)
	r.hoor("plons", -2.0)
	await r.pauze(1.3)                                        # het is stil
	if not r.op_plek(): return
	r.stap("grijs")
	_punt_weer(hier, 0, "egel@grijs0")                        # hij wordt grijs, eerst zijn neus, dan zijn stekels. Alleen zijn sjaal houdt kleur
	r.hoor("zucht", -4.0)
	_dier("speler").kijk_naar(hier)
	r.doe("maatje", "sip", 1600)
	await r.pauze(0.8)
	await r.zeg("ik_weet_niet_meer_wat_ik_ben")
	await r.pauze(0.8)
