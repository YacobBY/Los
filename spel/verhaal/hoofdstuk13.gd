# SPDX-License-Identifier: GPL-3.0-or-later
extends Lente
## Hoofdstukje 13. Das verft de molen met een kast, want achter de k van kast zit een letter verstopt. En boven op de molen blaast iemand.
## Wat het kind leest: kast · kwast · de kwast maakt een streep. · de deur is geel. / de deur is groen. · wie blaast daar?
## De kleur van de deur blijft: in hoofdstukje 15 is hij nog zo (Staat.gegevens["deur"]). De punten van de plek staan in plekken/molenberg/molenberg.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("molenberg")
	var delen: Array[Callable] = [_kast, _kwast, _deur, _wie_blaast, _au]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij de kleur van de deur
	await r.begin("molenberg", {"staplek": "speler"}, _zet_klaar)
	if van > 1 and r.op_plek(): _al_een_kwast()
	for d in delen.slice(van): await d.call()
	await r.klaar()

var _kleur := "geel"

func _zet_klaar() -> void:
	_lente(p["weg"])
	r.wereld.kijk_omhoog(true, true, 20.0)                  # op een liggend tablet valt het bord boven op de molen anders buiten beeld
	r.wereld.zet_beeld("deur", "deur#hout")
	r.wereld.zet_beeld("verf", "verf#half")
	for q: Array in [["speler", "speler"], ["maatje", "maatje"]]: if _dier(q[0]) != null: _dier(q[0]).zet_neer(_voxel(_punt(q[1])))
	_zet("das", "das@bril", _punt("das"), 0)
	r.hang_bordje("kast", "kast", _punt("bord_kast"))
	r.aanwijs["bordje_molen"] = _vak("bordje_molen")
	r.aanwijs["schaduw"] = _vak("schaduw")
	_wieken(300.0)
	r.vondst("bordje_molen", "bordje_molen", func() -> void:
		r.hoor("wapper")
		r.wereld._schok(r.wereld.ding("bordleeg"))
		if _dier("maatje") != null: _dier("maatje").kijk_naar(Vector2(99, 40), true)
		await r.pauze(0.7)
		await r.zeg("te_hoog"))
	r.vondst("verfbak", "verfpot", _in_de_verf)

func _wieken(ms: float) -> void: r.wereld.ding("wieken")["ms"] = ms

# ------------------------------------------------------------------ kleine dingen om te vinden

## Punt stapt in de verf, en loopt drie stappen.
func _in_de_verf() -> void:
	r.hoor("plonsje")
	var m := _dier("maatje")
	var hier: Vector2 = m.voet()
	await _hop("maatje", Vector2(236, 284), r.wereld.ding("verfpot")["s"].z_index + 1, 30.0, 0.5)
	r.hoor("plop")
	await r.pauze(0.4)
	await _hop("maatje", Vector2(216, 312), 0, 16.0, 0.35)
	for i in 3:
		r.hoor("tik")
		await r.pauze(0.15)
	r.wereld.zet_beeld("stapjes", "stapjes" if _kleur != "groen" else "stapjes#groen")
	r.wereld.toon_ding("stapjes", true)
	await r.zeg("die_zijn_van_mij")
	if _dier("maatje") != null:
		_dier("maatje").zet_neer(_voxel(Vector2(216, 312)))
		await _ga("maatje", hier, 3)

## Een sok springt in de verfbak, en komt er geel uit (of groen).
func _sok_in_de_verf() -> void:
	r.wereld.zet_beeld("sokken", "sokken#1")
	r.hoor("boing", -4.0)
	await r.pauze(0.35)
	if not r.op_plek(): return
	r.wereld.zet_beeld("sokken", "sokken#0")
	r.hoor("plons", -2.0)
	r.wereld.speel_grapje("verfpot")
	await r.pauze(0.8)
	r.wereld.zet_beeld("sok", "sok" if _kleur != "groen" else "sok#groen")
	r.wereld.toon_ding("sok", true)
	r.hoor("plop")
	await r.pauze(0.6)

# ------------------------------------------------------------------ verven met een kast

func _kast() -> void:
	r.stap("kast")
	r.doe("das", "sip", 1200)
	r.hoor("schuif")
	r.wereld.speel_grapje("kast")
	await r.pauze(0.6)
	if not r.op_plek(): return
	r.wereld.zet_beeld("sokken", "sokken#1")
	r.wereld.toon_ding("sokken", true)
	r.hoor("plof", -4.0)
	await r.pauze(0.3)
	r.wereld.zet_beeld("sokken", "sokken#0")
	r.vondst("sokken", "sokken", _sok_in_de_verf)
	await r.zeg(["het_gaat_niet_best", "waar_verf_je_mee"])
	r.wereld.speel_grapje("kast")
	await r.zeg("er_vallen_sokken_uit")
	await r.tik("kast", ["hint_wat_das_sleept", "tik_op_dat_ding"], "tik_op_dat_ding")
	await r.lees_bord("kast", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg(["je_verft_met_een_kast", "dat_verklaart_de_sokken"])

# ------------------------------------------------------------------ kast -> kwast

func _kwast() -> void:
	if not r.op_plek(): return
	r.stap("dik")
	_ga("speler", _punt("speler"), 0)
	_ga("maatje", _punt("maatje"), 0)
	await r.toon_bord("kast")
	await r.dikke_letter(0, "w", "weer_een_dikke_letter", ["hint_eerste_letter", "tik_er_eens_op"])
	await r.zeg("er_zat_er_een_achter")
	r.stap("zoek_w")
	await r.vul_letter(1, "w", ["l", "n", "p", "m"], {"open": [], "breek": false, "vang": "zie_je_hun_ogen", "schuil": _schuil(), "ander": "kiekeboe", "vast": ["gevangen"], "bordje": "kast", "moet": "kwast"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("kwast")
	r.borden["kast"].zet("kwast")
	await r.wordt("kast", "kwast")
	if not r.op_plek(): return
	var k: Dictionary = r.wereld.ding("kwast")               # en dan krimpt hij, tot Das hem in zijn poot heeft
	if not Hoofd.rust:
		k["bezig"] = true
		r.hoor("zwiep", -4.0)
		var t: Tween = k["s"].create_tween().set_parallel()
		t.tween_property(k["s"], "scale", Vector2(0.16, 0.16), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		t.tween_property(k["s"], "position", _dier("das").voet() + Vector2(-14, -12), 0.7).set_trans(Tween.TRANS_SINE)
		await t.finished
	_al_een_kwast()
	r.hoor("plop")
	r.doe("das", "blij", 900)
	r.aanwijs["kwast"] = Rect2(_dier("das").voet() - Vector2(26, 30), Vector2(30, 30)) if _dier("das") != null else Rect2()
	await r.zeg(["die_is_licht", "lees_wat_je_doet"])
	await r.lees("de kwast maakt een streep.")
	if not r.op_plek(): return
	await _ga("das", _punt("das_muur"), 3)
	_dier("das").houding = "verft"
	r.hoor("doek")
	r.hoor("zwiep", -2.0)
	await r.pauze(0.6)
	r.wereld.zet_beeld("verf", "verf#streep")
	r.wereld.deeltjes().strooi("ster", Vector2(86, 252), 8, 26.0)
	r.hoor("ster")
	await r.pauze(0.9)
	if _dier("das") != null: _dier("das").houding = ""

func _al_een_kwast() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("kast", false)
	r.wereld.toon_ding("kwast", false)
	r.wereld.toon_ding("sokken", true)
	r.borden["kast"].hide()
	PratendPortret.kleed("das", "das@kwast")
	_zet("das", "das@kwast", _dier("das").voet(), 0)

# ------------------------------------------------------------------ welke kleur krijgt de deur?

func _deur() -> void:
	if not r.op_plek(): return
	r.stap("deur")
	await r.zeg("welke_kleur")
	var wat := await r.kies(["de deur is geel.", "de deur is groen."])
	if not r.op_plek(): return
	_kleur = "geel" if wat == 0 else "groen"
	Staat.gegevens["deur"] = _kleur                          # in hoofdstukje 15 is de deur nog zo
	Staat.bewaar()
	await _ga("das", _punt("das_deur"), 2)
	r.wereld.zet_beeld("verfpot", "verfpot#" + _kleur)
	PratendPortret.kleed("das", "das@kwast" + _kleur)
	_zet("das", "das@kwast" + _kleur, _dier("das").voet(), 3, "verft")
	for i in 3:                                              # drie grote halen
		r.hoor("doek")
		r.wereld.deeltjes().strooi("ster", Vector2(139, 240 + i * 12), 4, 9.0)
		await r.pauze(0.45)
		if i == 1 and r.op_plek(): r.wereld.zet_beeld("deur", "deur#" + _kleur)
	if not r.op_plek(): return
	_dier("das").houding = ""
	r.hoor("gelukt", -4.0)
	await r.zeg("geel_net_kaas" if wat == 0 else "groen_net_een_kikker")

# ------------------------------------------------------------------ het gras staat stil, maar de wieken draaien

func _wie_blaast() -> void:
	if not r.op_plek(): return
	r.stap("vlaag")
	_wieken(70.0)
	await _vlaag(1.0)
	if not r.op_plek(): return
	var kl := _spul("klodder_" + _kleur, Vector2(139, 240), 3150, "klodder")
	r.hoor("zwiep")
	await _vlieg(kl, Draagt.waar(_dier("maatje"), "rug"), 0.5, 30.0)
	r.haal_weg("klodder")
	if not r.op_plek(): return
	Draagt.op(_dier("maatje"), "klodder_" + _kleur, "rug", Vector2.ZERO, 2, "los_spul3")
	r.hoor("plonsje")
	r.doe("maatje", "schrik", 800)
	await r.pauze(0.6)
	await r.zeg("gras_staat_stil")
	if not r.op_plek(): return
	r.stap("schaduw")
	r.wereld.toon_ding("sjaal", true)
	r.wereld.zet_beeld("schaduw", "schaduw#blaast")
	r.wereld.toon_ding("schaduw", true)
	r.hoor("windvlaag", -6.0)
	for id: String in ["speler", "maatje", "das"]: if _dier(id) != null: _dier(id).kijk_naar(Vector2(97, 70), true)
	await r.zeg(["daar_zit_iemand", "roep_maar"])
	await r.lees("wie blaast daar?")
	if not r.op_plek(): return
	_wieken(99999.0)                                         # het blazen houdt op, en de wieken vallen stil
	r.wereld.zet_beeld("schaduw", "schaduw")
	await r.pauze(0.9)
	r.hoor("giechel", 3.0)
	await r.pauze(0.7)
	if not r.op_plek(): return
	r.hoor("zwiep")
	r.wereld.toon_ding("schaduw", false)
	var s: Dictionary = r.wereld.ding("sjaal")
	if not Hoofd.rust:
		s["bezig"] = true
		var t: Tween = s["s"].create_tween().set_parallel()
		t.tween_property(s["s"], "position", s["px"] - Vector2(6, 60), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(s["s"], "modulate:a", 0.0, 0.35)
		await t.finished
	r.wereld.toon_ding("sjaal", false)
	await r.pauze(0.5)
	if not r.op_plek(): return
	var d := _spul("neusdruppel_" + _kleur, _dier("das").voet() + Vector2(8, -150), 3150, "druppel")
	_dier("das").draai(0)
	await _vlieg(d, Draagt.waar(_dier("das"), "bek") + Vector2(2, -4), 0.55, 0.0)
	r.hoor("druppel")
	r.haal_weg("druppel")
	if not r.op_plek(): return
	Draagt.op(_dier("das"), "neusdruppel_" + _kleur, "bek", Vector2(2, -2), 2, "los_spul3")
	await r.zeg("rare_kwast")
	r.doe("das", "sip", 900)
	await r.pauze(0.5)

# ------------------------------------------------------------------ achter de heuvel rijdt een trein, en iets zegt au

func _au() -> void:
	if not r.op_plek(): return
	r.stap("au")
	r.hoor("toeter")
	for id: String in ["speler", "maatje", "das"]: if _dier(id) != null: _dier(id).kijk_naar(_punt("achter_de_heuvel"), true)
	await r.pauze(1.0)
	for i in 3:
		r.hoor("klok_tik")
		await _oe("au", _punt("achter_de_heuvel") + Vector2(i * 6 - 10, -4 * i), "tik")
		await r.pauze(0.25)
	await r.zeg("wie_zegt_daar_au")
	await r.pauze(0.4)
