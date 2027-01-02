# SPDX-License-Identifier: GPL-3.0-or-later
extends Zomer
## Hoofdstukje 17. Punt is een zegel, en zit op een brief. De slak brengt hem naar Das. Het is niet ver, het is alleen lang: elk duwtje van Kat is een stuk weg, en onderweg wordt het nacht.
## Wat het kind leest: Aan Das. · In het huis bij de beek. · De slak is niet vlug. · Wij gaan langs de put. / Wij gaan langs de beek. · Dag Das. · Kom je ook naar de kermis? · Vos. · egel · kegel
## Het schrijft hier niets: de letters springen zelf. De punten staan in plekken/beekweg/beekweg.json en plekken/dashal/dashal.json.
const LETTERS := ["k", "m", "p", "n"]

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_brief, _vlug, _splitsing, _nacht, _das, _weer_egel, _kegel]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=4 begint bij Das voor de deur
	if van < 4: await _naar_het_weggetje(van)
	else: await _naar_de_deur(van)
	await r.speel_delen(delen, van)
	await r.klaar()

var slak: Node2D
var spoor: Spoortje
var groot := 1.0                         ## hoe verder weg, hoe kleiner

## Het zilveren spoor van de slak: overdag zie je het bijna niet, en als de maan schijnt glanst het.
class Spoortje extends Node2D:
	var punten := PackedVector2Array()
	var licht := 0.28:
		set(w):
			licht = w
			queue_redraw()
	func erbij(p: Vector2) -> void:
		if punten.is_empty() or punten[-1].distance_to(p) > 2.0:
			punten.append(p.round())
			queue_redraw()
	func _draw() -> void:
		if punten.size() < 2: return
		draw_polyline(punten, Color(0.62, 0.72, 0.95, licht * 0.6), 5.0)
		draw_polyline(punten, Color(0.96, 0.98, 1.0, licht), 2.0)

func _naar_het_weggetje(van: int) -> void:
	p = Platen.punten("beekweg")
	await r.begin("beekweg", {"staplek": "speler", "avond": van > 3}, _zet_klaar.bind(van))

func _zet_klaar(van: int) -> void:
	_zomer(p["weg"], "beek")
	_punt_is("zegel")
	PratendPortret.kleed("slak", "krul@brief")
	spoor = Spoortje.new()
	spoor.z_index = 2
	r.wereld.toneel().add_child(spoor)
	spoor.erbij(Vector2(-10, 312))
	var hier: Vector2 = _punt("start") if van == 0 else Vector2(p["stuk"][-1][0], p["stuk"][-1][1])
	slak = _zet("slak", "krul@brief", hier, 0)
	_dier("speler").zet_neer(_voxel(hier + Vector2(-30, 14)))
	_dier("speler").draai(0)
	r.aanwijs["brief"] = Rect2(hier - Vector2(16, 34), Vector2(30, 24))
	r.aanwijs["huis"] = _vak("das_huis")
	r.aanwijs["letters"] = _vak("letters")
	r.aanwijs["spoor"] = Rect2(60, 296, 60, 20)
	r.vondst("busje", "busje", _minibrief)
	r.vondst("rook", Rect2(184, 20, 50, 60), _rook)
	if van > 1: _springers(LETTERS + ["b"], _vak("letters"))

# ------------------------------------------------------------------ kleine dingen om te vinden

## In het brievenbusje ligt een heel kleine brief. Er komt een mier, die hem meeneemt.
func _minibrief() -> void:
	r.vondst("busje")
	r.wereld.zet_beeld("busje", "busje#1")
	r.hoor("klik")
	var b := _spul("minibrief", Vector2(95, 276), 3000, "minibrief")
	await r.pauze(0.7)
	if b == null or not is_instance_valid(b): return
	r.hoor("plop_los", -8.0)
	await _vlieg(b, Vector2(96, 296), 0.4, 6.0)
	for i in 5:                                              # de mier zie je bijna niet: er loopt een brief weg
		r.hoor("tik", -14.0)
		await _vlieg(b, b.position + Vector2(-9, 2), 0.22, 2.0) if is_instance_valid(b) else null
	r.haal_weg("minibrief")
	if r.op_plek(): r.wereld.zet_beeld("busje", "busje#0")

## De rook uit de schoorsteen van Das krult in de vorm van een slakkenhuis.
func _rook() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("damp", false)
	r.hoor("poef", -6.0)
	var s := _spul("rookslak#0", _punt("schoorsteen"), 60, "rookslak")
	for n in 3:
		_beeld(s, "rookslak#%d" % n)
		await r.pauze(0.35)
	await r.pauze(0.8)
	r.haal_weg("rookslak")
	if r.op_plek(): r.wereld.toon_ding("damp", true)

## Als het nacht is staat er een bordje naast het spoor, in hoofdletters zoals een echt bord: SPOOR. Een tik op het woord en het staat er in kleine letters. Punt legt zijn oor erop.
func _bij_het_spoor() -> void:
	await r.lees("SPOOR", "", true)
	await r.zeg("dit_spoor_zegt_geen_au")
	r.paneel.weg_met_kaarten()

# ------------------------------------------------------------------ de slak glijdt, en Kat duwt

## Hij glijdt langs deze punten, over zijn eigen spoor. Kat loopt erachteraan.
func _glijdt(punten: Array, s: float, kleiner := -1.0) -> void:
	if slak == null or not is_instance_valid(slak): return
	var weg: Array[Vector2] = [slak.voet()]
	for q: Variant in punten: weg.append(q if q is Vector2 else Vector2(q[0], q[1]))
	var lang := 0.0
	for i in weg.size() - 1: lang += weg[i].distance_to(weg[i + 1])
	var was := groot
	if kleiner > 0.0: groot = kleiner
	var kat := _dier("speler")
	if Hoofd.rust:
		for q in weg: spoor.erbij(q)
		slak.zet_neer(_voxel(weg[-1]))
		slak.scale = Vector2.ONE * groot
		if kat != null: kat.zet_neer(_voxel(weg[-1] + Vector2(-30, 14) * groot))
		return
	slak.draai(0 if weg[-1].x >= weg[0].x else 3)
	r.hoor("schuif", -4.0)
	slak.vast(true)
	var t := slak.create_tween()
	t.tween_method(func(g: float) -> void:
		var af := g * lang
		for i in weg.size() - 1:
			var d := weg[i].distance_to(weg[i + 1])
			if af <= d or i == weg.size() - 2:
				var hier := weg[i].lerp(weg[i + 1], clampf(af / maxf(1.0, d), 0.0, 1.0))
				slak.zet_neer(_voxel(hier))
				spoor.erbij(hier)
				break
			af -= d
		slak.scale = Vector2.ONE * lerpf(was, groot, g)
		slak.toon("loopB" if int(g * 6.0) % 2 else "loopM"), 0.0, 1.0, s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if kat != null: _later(s * 0.35, func() -> void:
		if not is_instance_valid(kat): return
		kat.create_tween().tween_property(kat, "scale", Vector2.ONE * groot, s * 0.6)
		_ga("speler", weg[-1] + Vector2(-30, 14) * groot, 0))
	await t.finished
	if is_instance_valid(slak): slak.vast(false)
	await r.tot(func() -> bool: return kat == null or not is_instance_valid(kat) or not kat.loopt(), 3.0)

## Het kind tikt op de slak, en Kat geeft hem een duwtje.
func _duwtje(hints := ["tik_op_de_slak", "achter_op_zijn_huisje"]) -> void:
	await r.tik("slak", hints, hints[0])
	var kat := _dier("speler")
	if kat == null or slak == null or not is_instance_valid(slak): return
	if not Hoofd.rust:                                       # ze duwt met allebei haar voorpoten tegen zijn huisje
		var bij: Vector2 = slak.voet() + Vector2(-24, 3) * groot
		if kat.voet().distance_to(bij) > 8.0: await _ga("speler", bij, 0)
		if not r.op_plek(): return
		_zet("speler", "poes@doet", bij, 0, "duwt").scale = Vector2.ONE * groot
		r.hoor("zwiep", -6.0)
		await r.pauze(0.5)
		if not r.op_plek(): return
		_zet("speler", "poes@speler", bij, 0).scale = Vector2.ONE * groot

# ------------------------------------------------------------------ waar gaat hij heen?

func _brief() -> void:
	r.stap("brief")
	await r.pauze(0.5)
	await r.zeg(["niet_ver_alleen_lang", "lees_waar_ik_heen_ga"])
	if not r.op_plek(): return
	_grote_brief()                                           # de brief komt groot in beeld, met Punt rechtsboven
	await r.lees("Aan Das.")
	await r.lees("In het huis bij de beek.")
	r.haal_weg("grote_brief")
	r.wijs("huis")
	await r.zeg(["dat_kleine_daar", "jaaa"])

func _grote_brief() -> void:
	var s := _van_plek("zomerstoep", "briefpunt#0", Vector2(135, 226), 3300, "grote_brief")
	if s == null: return
	for q: Array in [["Aan Das.", Vector2(-44, -46)], ["In het huis", Vector2(-44, -30)], ["bij de beek.", Vector2(-44, -17)]]:      # wat het leest staat er ook echt op
		var l := Label.new()
		l.text = q[0]
		l.position = q[1] - Vector2(0, 8)
		l.add_theme_font_override("font", Stijl.LEES_VET)
		l.add_theme_font_size_override("font_size", 10)
		l.add_theme_color_override("font_color", Color("4a5f9e"))
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		s.add_child(l)
	if Hoofd.rust: return
	r.hoor("papier")
	s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.35).from(Vector2(0.2, 0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ------------------------------------------------------------------ de slak is niet vlug

func _vlug() -> void:
	if not r.op_plek(): return
	r.stap("vlug")
	_glijdt([_punt("start") + Vector2(7, 1)], 3.0)           # de zon schuift, en het huis wordt niet groter
	await r.zeg(["lopen_we_al", "nu_een_zin"])
	await r.lees("De slak is niet vlug.")
	if slak != null and is_instance_valid(slak): slak.doe("kijk", 1400)
	await r.zeg("dat_hoorde_ik")
	r.stap("duwtje")
	await r.zeg("geef_hem_een_duwtje")
	await _duwtje()
	if not r.op_plek(): return
	_glijdt(p["stuk"], 2.0)
	await r.zeg("hooo")
	await r.pauze(0.8)
	await r.zeg("ik_stuur_wel")

# ------------------------------------------------------------------ langs de put, of langs de beek?

func _splitsing() -> void:
	if not r.op_plek(): return
	r.stap("letters")
	_springers(LETTERS, _vak("letters"))
	await r.pauze(1.0)
	if not r.op_plek(): return
	r.wereld.zet_beeld("busje", "busje#1")                     # er komt er een uit het brievenbusje bij: de b
	r.hoor("klik")
	_springer("b", Vector2(98, 276), _vak("letters")).hup(Vector2(104, 318))
	r.hoor("boing", -4.0)
	await r.pauze(0.5)
	if r.op_plek(): r.wereld.zet_beeld("busje", "busje#0")
	await r.zeg("ze_komen_achter_ons_aan")
	r.stap("splitsing")
	await r.zeg(["ik_heb_de_tijd", "en_kat_lees_maar"])
	var wat := await r.kies(["Wij gaan langs de put.", "Wij gaan langs de beek."])
	if not r.op_plek(): return
	if wat == 0:
		await _glijdt(p["bij_put"], 2.0)
		if not r.op_plek(): return
		r.hoor("kwaak")
		for n in [1, 2, 3]:
			r.wereld.zet_beeld("put", "put#%d" % n)
			await r.pauze(0.16)
		var t := _spul("tong#0", Vector2(214, 262), 3200, "tong")
		r.hoor("slurp")
		for n in 3:
			_beeld(t, "tong#%d" % n)
			await r.pauze(0.09)
		await r.zeg("ik_ben_geen_vlieg")
		for n in [1, 0]:
			_beeld(t, "tong#%d" % n)
			await r.pauze(0.09)
		r.haal_weg("tong")
		r.hoor("plop_los")
		if r.op_plek(): r.wereld.zet_beeld("put", "put#0")
		await r.pauze(0.4)
	else:
		for i in 3:                                          # de stapstenen, een voor een; bij de derde springt er een vis over de brief
			await _glijdt([p["stenen"][i]], 0.7)
			r.hoor("tik")
		if not r.op_plek(): return
		r.hoor("plons")
		r.wereld.deeltjes().strooi("druppel", Vector2(157, 210), 16, 24.0)
		var v: Dictionary = r.wereld.ding("vis")
		for n in range(1, 7):
			if not r.op_plek(): return
			r.wereld.zet_beeld("vis", "vis#%d" % n)
			r.wereld.schuif_op(v, Vector2(-82 + (n - 3) * 7, 22 - sin(n / 6.0 * PI) * 30.0))
			await r.pauze(0.1)
		if not r.op_plek(): return
		r.wereld.schuif_op(v)
		r.wereld.zet_beeld("vis", "vis#0")
		await r.zeg("nat_en_dun")

# ------------------------------------------------------------------ nog drie duwtjes: avond, nacht, en daar is het huis

func _nacht() -> void:
	if not r.op_plek(): return
	for i in 3:
		r.stap(["avond", "nacht", "bij_das"][i])
		await _duwtje()
		if not r.op_plek(): return
		if i == 0:
			var rest: Array = p["stenen"] if slak == null or not is_instance_valid(slak) or slak.voet().y > 250.0 else p["stenen"].slice(3)
			_avondrood()
			await _glijdt(rest, 2.2, 0.72)
			_kijk_mee(1.25)
		elif i == 1:
			_springers_weg(LETTERS + ["b"])
			r.wereld.zet_licht("avond")                       # de maan komt op, en het spoor glanst over het hele weggetje
			if not Hoofd.rust: spoor.create_tween().tween_property(spoor, "licht", 1.0, 1.4)
			else: spoor.licht = 1.0
			r.hoor("glinster")
			await _glijdt(p["heuvel"], 2.0, 0.5)
			r.hang_bordje("spoor", "SPOOR", Vector2(172, 176)).scale = Vector2(0.6, 0.6)
			r.vondst("spoor", Rect2(150, 160, 44, 30), _bij_het_spoor, true)
			_kijk_mee(1.6)
		else:
			await _glijdt(p["huis"], 2.0, 0.36)
			_kijk_mee(2.1)
		await r.pauze(0.5)
	await r.zeg(["we_zijn_er", "bijna_morgen"])

func _avondrood() -> void:
	if not r.op_plek() or Hoofd.rust: return
	r.create_tween().tween_property(r.wereld.toneel(), "modulate", Color(1.0, 0.86, 0.78), 1.6)
	await r.pauze(3.4)
	if r.op_plek(): r.create_tween().tween_property(r.wereld.toneel(), "modulate", Color.WHITE, 1.2)

## Het huis wordt steeds een stukje groter: we komen dichterbij.
func _kijk_mee(keer: float) -> void: if r.op_plek(): r.wereld.van_dichtbij(keer, 190.0, 24.0 * (keer - 1.0))

# ------------------------------------------------------------------ bij Das voor de deur

func _naar_de_deur(van: int) -> void:
	p = Platen.punten("dashal")
	await r.begin("dashal", {"staplek": "speler", "avond": true}, func() -> void:
		_zomer([], "krekels")
		r.wereld.zet_beeld("spoor", "spoor#aan")
		r.wereld.zet_beeld("lamp", "lamp#uit")
		PratendPortret.kleed("slak", "krul@brief" if van < 6 else "krul@post")
		_punt_is("zegel")
		_dier("speler").zet_neer(_voxel(_punt("speler")))
		_dier("speler").draai(2)
		slak = _zet("slak", "krul@brief" if van < 5 else "krul@post", _punt("slak"), 2 if van < 5 else 3)
		r.aanwijs["zegel"] = Rect2(_punt("slak") - Vector2(10, 34), Vector2(24, 20))
		r.aanwijs["brief"] = Rect2(_punt("das_stoep") - Vector2(18, 40), Vector2(36, 30))
		if van > 4:
			_deur_open()
			PratendPortret.kleed("das", "das@brief")
			_zet("das", "das@brief", _punt("das_stoep"), 0)
		if van > 5: _punt_staat()
		r.vondst("bel", "bel", func() -> void:
			r.hoor("bel")
			r.wereld.speel_grapje("bel")
			await r.pauze(0.6)))

func _deur_open() -> void:
	r.wereld.zet_beeld("deur", "deur#open")
	r.wereld.zet_beeld("lamp", "lamp#aan")

func _das() -> void:
	if r.gestopt: return
	if Staat.plek != "dashal": await _naar_de_deur(4)
	if not r.op_plek(): return
	r.stap("das")
	await r.pauze(0.6)
	r.hoor("klop")
	await r.pauze(0.7)
	_deur_open()
	r.hoor("deur")
	PratendPortret.kleed("das", "das@lamp")
	_zet("das", "das@lamp", _punt("das"), 0)
	await r.zeg("post")
	await _ga("das", _punt("das_stoep"), 0)
	if not r.op_plek(): return
	r.hoor("papier")
	PratendPortret.kleed("slak", "krul@post")
	slak = _zet("slak", "krul@post", _punt("slak"), 3)
	PratendPortret.kleed("das", "das@brief")
	_zet("das", "das@brief", _punt("das_stoep"), 0)
	r.doe("das", "leest", 1600)                               # hij draait hem twee keer om
	await r.pauze(1.0)
	r.hoor("papier", -4.0)
	await r.zeg("lees_jij_kat")
	await r.lees("Dag Das.")
	await r.lees("Kom je ook naar de kermis?")
	await r.lees("Vos.")
	r.doe("das", "blij", 1000)
	await r.zeg("de_kermis_ik_kom")

# ------------------------------------------------------------------ de z blijft plakken

func _weer_egel() -> void:
	if not r.op_plek(): return
	r.stap("zegel")
	if _dier("das") != null: _dier("das").houding = "neus"      # de brief vlak voor zijn neus
	await r.zeg("mooie_zegel")
	await r.toon_bord("zegel")
	if not _bord_er(): return
	r.bord.hurkt = 0
	r.bord.plakt = true
	r.bord.trek()
	r.hoor("zwiep")
	await r.pauze(0.5)
	if not _bord_er(): return
	r.hoor("plop_los", 2.0)
	await r.bord.eraf(0)
	if not r.op_plek(): return
	if _dier("das") != null: _dier("das").houding = ""
	_poef(_punt("punt") - Vector2(0, 14))
	_punt_staat()
	await r.pauze(0.4)
	r.stap("egel")
	await r.lees_bord("", "wat_staat_er_nu")
	await r.zeg("he_he")

func _punt_staat() -> void:
	_punt_weer(_punt("punt"), 3)
	r.hang_bordje("bordje", "egel", _punt("bord"))

# ------------------------------------------------------------------ tik, tik: een k

func _kegel() -> void:
	if not r.op_plek(): return
	r.stap("kegel")
	if r.bord == null: await r.toon_bord("egel")
	await r.spring_ervoor("k", "bordje", ["m", "p", "n", "b"], false)
	if not r.op_plek(): return
	_poef(_punt("punt") - Vector2(0, 14))
	_punt_is("kegel")
	var k := _van_plek("dorpskermis", "kegelpunt#1", _punt("punt"), r.wereld.laag(_punt("punt")), "kegel")
	await r.pauze(0.4)
	await r.lees_bord("", "wat_staat_er_nu")
	await r.sluit_bord()
	if not r.op_plek(): return
	PratendPortret.kleed("das", "das")
	_zet("das", "das", _punt("das_stoep"), 0)
	await r.zeg("een_kegel_komt_goed_uit")
	await _ga("das", _punt("punt") + Vector2(-20, -4), 0)
	if not r.op_plek(): return
	r.hoor("zwiep", -6.0)                                     # hij neemt hem onder zijn arm, met bordje en al
	if is_instance_valid(k): r.haal_weg("kegel")
	if r.borden.has("bordje"): r.borden["bordje"].hide()
	PratendPortret.kleed("das", "das@kegel")
	var d := _zet("das", "das@kegel", _punt("punt") + Vector2(-20, -4), 0)
	if d != null: d.doe("kegel", 1600)
	await r.zeg(["das_ik_ben_het", "kegel_die_praat"])
	if not r.op_plek(): return
	r.stap("haakje")
	Geluid.sfeer("kermis_ver")                                 # over de heuvel: lichtjes, en muziek
	r.hoor("orgel", -8.0)
	for i in 6: r.wereld.deeltjes().strooi("ster", Vector2(196 + i * 9, 148 - (i % 3) * 6), 3, 10.0)
	_ga("das", Vector2(196, 292), 1)
	await r.pauze(1.5)
	r.hoor("rommel", 2.0)
	await r.zeg("wat_rolt_daar")
	await r.pauze(0.5)
