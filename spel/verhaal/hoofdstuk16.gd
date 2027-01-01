# SPDX-License-Identifier: GPL-3.0-or-later
extends Zomer
## Hoofdstukje 16, het begin van verhaal 4 (zomer). Er sprong een letter voor "egel", en nu is Punt een tegel op de stoep. Vos staat op hem. Au.
## Wat het kind leest: tegel · de tegel zegt au. · egel · zegel · de zegel plakt op vos. / de zegel plakt op kat.
## Het tikt de t eraf; schrijven doet het hier niet: de letters zijn te vlug. De punten van de plek staan in plekken/zomerstoep/zomerstoep.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("zomerstoep")
	var delen: Array[Callable] = [_au, _wat_ben_ik, _eraf, _dun, _plakt, _een_slak]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=2 begint bij de letter die eraf moet
	await r.begin("zomerstoep", {"staplek": "speler"}, _zet_klaar.bind(van))
	await r.speel_delen(delen, van)
	await r.klaar()

func _zet_klaar(van: int) -> void:
	_zomer(["kat", "brief"], "straat")
	_punt_is("tegel" if van < 4 else "zegel")
	_dier("speler").zet_neer(_voxel(_punt("speler")))
	_spul("prikbord", Vector2(228, 356), 0, "prikbord")
	r.aanwijs["tegel"] = _vak("tegel")
	r.aanwijs["sjaal"] = Rect2(144, 296, 26, 22)
	r.aanwijs["stoep"] = Rect2(70, 240, 130, 76)
	r.aanwijs["zegel"] = Rect2(117, 211, 36, 42)
	r.wereld.zet_beeld("tegelpunt", "tegelpunt#4" if van == 0 else "tegelpunt#0")      # alleen het eind van zijn sjaal steekt tussen de tegels uit
	if van > 0:
		_vos_staat()
		r.hang_bordje("bordje", "tegel" if van < 3 else "egel" if van == 3 else "zegel", _punt("bord"))
	if van == 3: r.wereld.zet_beeld("tegelpunt", "tegelpunt#3")
	if van > 3:
		r.wereld.toon_ding("tegelpunt", false)
		r.wereld.zet_beeld("zegelpunt", "zegelpunt#0")
	for i in p["stenen"].size():
		var q := Vector2(p["stenen"][i][0], p["stenen"][i][1])
		r.vondst("steen%d" % i, Rect2(q - Vector2(22, 9), Vector2(44, 18)), func() -> void:
			Geluid.toon("tik", i * 2 - 7, 2.0)
			await r.pauze(0.3))
	r.vondst("lossetegel", "lossetegel", _mier)
	r.vondst("prikbord", "prikbord", _bladen, true)
	if van < 3: r.vondst("ijsje", _ijsje_vlak, _koud)

func _vos_staat() -> void:
	_zet("vos", "vos", _punt("vos"), 3)
	_geef_ijsje()

# ------------------------------------------------------------------ kleine dingen om te vinden

var ijs: Sprite2D
func _geef_ijsje(hoe := "ijsje#0") -> void:
	var v := _dier("vos")
	if v == null: return
	if ijs != null and is_instance_valid(ijs): ijs.queue_free()
	var q := Platen.ding("zomerstoep", hoe)
	ijs = Sprite2D.new()
	ijs.centered = false
	ijs.texture = q.tex
	ijs.offset = Vector2(-7, -24)
	ijs.z_index = 2
	v.lijf().add_child(ijs)
	ijs.position = Draagt._plek(v, "bek") + Vector2(-9 if v.kijkt in [2, 3] else 9, 4)

func _ijsje_vlak() -> Rect2:
	if ijs == null or not is_instance_valid(ijs) or _dier("vos") == null: return Rect2()
	return Rect2(_dier("vos").voet() + ijs.position + Vector2(-10, -26), Vector2(20, 32))

## Een bol valt van het ijsje, boven op Punt.
func _koud() -> void:
	r.vondst("ijsje")
	_geef_ijsje("ijsje#1")
	r.hoor("plop_los", -2.0)
	if not r.op_plek(): return
	r.wereld.zet_beeld("bol", "bol#0")
	r.wereld.toon_ding("bol", true)
	r.hoor("plonsje", -2.0)
	_gezicht("tegelpunt", "tegelpunt#1", "tegelpunt#0", 1.0)
	await r.zeg("koud")
	if r.op_plek(): r.wereld.toon_ding("bol", false)

## Een losse tegel wipt op. Eronder staat een mier met een koffer, handen in de zij. En dicht.
func _mier() -> void:
	for q: Array in [["lossetegel#1", 0.25], ["lossetegel#2", 0.9], ["lossetegel#3", 0.5], ["lossetegel#2", 0.5], ["lossetegel#1", 0.12], ["lossetegel#0", 0.1]]:
		if not r.op_plek(): return
		r.wereld.zet_beeld("lossetegel", q[0])
		if q[0] == "lossetegel#1": r.hoor("knars", -6.0)
		await r.pauze(q[1])
	r.hoor("klop")

## De twee bladen van de winter hangen er nog.
func _bladen() -> void:
	await r.lees("een beest op het plein.")
	await r.lees("een feest op het plein.")
	r.hoor("lichtjes")

# ------------------------------------------------------------------ wie zei daar au?

func _au() -> void:
	r.stap("au")
	await r.pauze(0.5)
	_zet("vos", "vos", Vector2(-30, 296), 0)
	_geef_ijsje()
	_tikt(5)
	await _ga("vos", [Vector2(70, 292), _punt("erop")], 0)
	r.hoor("klop", 2.0)
	await r.zeg("au_punt")
	r.doe("vos", "schrik", 700)
	await _hop("vos", _punt("vos"), 0, 26.0)
	if _dier("vos") == null: return
	_dier("vos").zet_neer(_voxel(_punt("vos")))
	_dier("vos").draai(3)
	_geef_ijsje()
	await r.zeg(["wie_zei_daar_au", "ik_hier_beneden"])
	r.doe("vos", "sip", 1100)                                 # Vos kijkt onder zijn ijsje
	await r.pauze(0.8)
	await r.tik("tegel", ["ik_lig_op_de_stoep", "ik_heb_mijn_sjaal_om"], "ik_lig_op_de_stoep")
	if not r.op_plek(): return
	r.hoor("klop")
	_gezicht("tegelpunt", "tegelpunt#1", "tegelpunt#0", 1.3)
	r.wereld.deeltjes().strooi("stof", Vector2(135, 300), 8, 30.0)
	await r.zeg("au_punt")

## Zijn voetstappen op de stoep: tik, tik, tik.
func _tikt(n: int) -> void:
	for i in n:
		r.hoor("stap_steen")
		await r.pauze(0.3)

# ------------------------------------------------------------------ tegel: een lang woord

func _wat_ben_ik() -> void:
	if not r.op_plek(): return
	r.stap("tegel")
	_ga("speler", _punt("speler"), 0)
	r.hang_bordje("bordje", "tegel", _punt("bord"))
	r.hoor("bord_neer")
	await r.zeg("lees_wat_ik_ben")
	await r.toon_bord("tegel")
	if not _bord_er(): return
	r.bord.licht_op(1, 4)
	await r.zeg("e_gel_hoor_je")
	if _bord_er(): r.bord.licht_op(-1)
	await r.zeg("nu_met_die_letter_ervoor")
	await r.lees_bord("", "wat_staat_er")
	await r.sluit_bord()
	if not r.op_plek(): return
	r.doe("vos", "schrik", 900)
	await r.zeg(["ik_stond_op_je", "ik_ben_van_steen", "nu_een_zin"])
	r.stap("zegt_au")
	await r.lees("de tegel zegt au.")
	if not r.op_plek(): return
	await _hop("vos", _punt("vos") + Vector2(-20, -2), 0, 8.0, 0.25)
	r.hoor("klop")
	r.wereld.zet_beeld("tegelpunt", "tegelpunt#1")
	await r.zeg("dat_hoefde_nou_niet")
	if not r.op_plek(): return
	r.wereld.zet_beeld("tegelpunt", "tegelpunt#0")
	_hop("vos", _punt("vos"), 0, 8.0, 0.25)

# ------------------------------------------------------------------ de t eraf

func _eraf() -> void:
	if not r.op_plek(): return
	r.stap("eraf")
	await r.toon_bord("tegel")
	await r.tik_eraf(["er_sprong_een_letter_voor", "letter_zoekt_een_woord", "tik_hem_eraf"], ["hint_vooraan", "tik_hem_eraf"], "bordje")
	if not r.op_plek(): return
	r.hoor("krak")
	r.wereld.beef(Vector2(1, 1), 0.3)
	r.wereld.deeltjes().strooi("stof", Vector2(135, 290), 14, 36.0)
	r.wereld.zet_beeld("tegelpunt", "tegelpunt#3")             # de steen barst: er komen stekels door, en een neus
	await r.pauze(0.5)
	r.stap("egel")
	await r.lees_bord("", "wat_staat_er_nu")
	await r.zeg("ja_bijna")

# ------------------------------------------------------------------ plop: een z

func _dun() -> void:
	if not r.op_plek(): return
	r.stap("zegel")
	r.vondst("ijsje")
	if r.bord == null: await r.toon_bord("egel")
	await r.spring_ervoor("z", "bordje", ["k", "m", "p", "n"])
	if not r.op_plek(): return
	_poef(Vector2(135, 282))
	r.wereld.toon_ding("tegelpunt", false)
	r.wereld.zet_beeld("zegelpunt", "zegelpunt#1")
	r.wereld.toon_ding("zegelpunt", true)
	_punt_is("zegel")
	await r.zeg("nu_ben_ik_dun")
	if r.op_plek(): r.wereld.zet_beeld("zegelpunt", "zegelpunt#0")
	await r.lees_bord("", "wat_staat_er_nu")
	await r.sluit_bord()

# ------------------------------------------------------------------ hij plakt. Maar waar?

func _plakt() -> void:
	if not r.op_plek(): return
	r.stap("waait")
	r.hoor("windvlaag", 2.0)
	r.wereld.waai(0.7)
	r.wereld.toon_ding("zegelpunt", false)
	var z := _spul("zegeltje#0", _punt("zegel") + Vector2(0, 10), 3200, "zegeltje")
	_lus(z, "zegeltje", 4, 130)
	var vos: Vector2 = _dier("vos").voet() if _dier("vos") != null else _punt("vos")
	_vlieg(z, vos + Vector2(-34, -44), 1.5, 46.0)
	await r.zeg(["help_ik_plak", "maar_waar"])
	var wat := await r.kies(["de zegel plakt op vos.", "de zegel plakt op kat."])
	if not r.op_plek(): return
	var wie := "vos" if wat == 0 else "speler"
	await _vlieg(z, Draagt.waar(_dier(wie), "bek" if wat == 0 else "kop") + Vector2(0, 2), 1.0, 40.0)
	r.hoor("plop", 2.0)
	r.haal_weg("zegeltje")
	if not r.op_plek(): return
	Draagt.op(_dier(wie), "zegeltje#0", "bek" if wat == 0 else "kop", Vector2(0, -2) if wat == 0 else Vector2(3, 6), 3, "los_spul4")
	r.doe(wie, "schrik", 600)
	await r.pauze(0.6)
	r.doe(wie, "kijk", 1600)
	await r.zeg("ik_zie_alleen_neus" if wat == 0 else "ik_zie_alleen_oren")

# ------------------------------------------------------------------ het haakje: ik zoek een zegel

func _een_slak() -> void:
	if not r.op_plek(): return
	r.stap("slak")
	_zet("slak", "krul@post", Vector2(-24, 350), 0)
	_ga("slak", Vector2(22, 350), 0)
	for i in 4:
		r.hoor("schuif", -12.0)
		await r.pauze(0.5)
	for id: String in ["speler", "vos"]: if _dier(id) != null: _dier(id).kijk_naar(Vector2(30, 340))
	await r.zeg(["ik_zoek_een_zegel", "o_nee", "jaaa"])
	await r.pauze(0.5)
