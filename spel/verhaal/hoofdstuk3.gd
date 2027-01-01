# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 3. Het huis van Das: Kat is nog een mat, en op het vuur staat een pen. In de pan zit inkt, en daarmee schrijft het kind zijn eigen letter.
## Wat het kind leest: mat · kat · ik ben kat. · pen · pan
## De punten van de plek (waar een bordje hangt, waar een letter zich verstopt) staan in plekken/dashuis/dashuis.json.
var r: Regie
var p := {}

func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dashuis")
	var delen: Array[Callable] = [_mat_en_kat, _pen_en_pan, _eigen_letter, _buiten]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=1 begint bij de pen
	await r.begin("dashuis", {"speler": "" if van < 1 else "poes@speler"}, _zet_klaar)
	if van > 0 and r.op_plek():
		r.wereld.toon_ding("mat", false)
		r.borden["mat"].hide()
		r.wereld.zet_dier({"id": "das", "plaat": "das", "staplek": "das"})
	if van > 1 and r.op_plek(): _al_een_pan()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _punt(naam: String) -> Vector2: return Vector2(p[naam][0], p[naam][1])

func _zet_klaar() -> void:
	Geluid.sfeer("vuur")
	for d: String in p.get("weg", []): r.wereld.toon_ding(d, false)
	r.wereld.zet_beeld("deur", "deur#dicht")
	r.hang_bordje("mat", "mat", _punt("bord_mat"))
	r.hang_bordje("pen", "pen", _punt("bord_pen"))

func _al_een_pan() -> void:
	r.wereld.toon_ding("pen", false)
	r.wereld.toon_ding("pan", true)
	r.borden["pen"].zet("pan")
	r.borden["pen"].position = _punt("bord_pan")

# ------------------------------------------------------------------ Das veegt zijn poten af aan een mat die miauw zegt

func _mat_en_kat() -> void:
	r.stap("mat")
	await r.zeg(["thuis_bij_das", "kat_ligt_bij_de_deur"])
	if not r.op_plek(): return
	r.hoor("deur")
	r.wereld.zet_beeld("deur", "deur#open")
	r.wereld.zet_dier({"id": "das", "plaat": "das", "staplek": "mat"})
	await r.zeg("mooie_mat")
	if not r.op_plek(): return
	r.wereld.zet_beeld("deur", "deur#dicht")
	r.zeg("poten_vegen")
	await r.pauze(0.7)
	await _veeg()
	if not r.op_plek(): return
	r.hoor("miauw", 4.0)
	r.borden["mat"].schud()
	r.doe("das", "schrik", 1100)
	r.doe("maatje", "schrik", 900)
	await r.pauze(1.0)
	await r.loop("das", "das")                              # hij stapt er gauw af
	await r.zeg(["mat_zegt_miauw", "dat_is_kat"])
	await r.tik("mat", ["hint_bij_de_deur", "tik_op_de_mat"], "tik_op_de_mat")
	await r.lees_bord("mat", "wat_staat_er")
	r.stap("ruil_k")
	await r.wissel_letter(0, "k", ["s", "b", "n", "h"], {"los": ["letter_hoort_niet", "begin_is_anders"], "vraag": "welke_begin", "vast": ["gevangen"], "bordje": "mat"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("kat")
	await _kat_is_er_weer()
	await r.zeg(["daar_is_kat", "sorry_kat"])
	await r.lees("ik ben kat.")
	if r.op_plek(): r.borden["mat"].hide()

## Drie keer heen en weer met zijn poten: de mat schuift mee.
func _veeg() -> void:
	if not r.op_plek(): return
	var mat: Dictionary = r.wereld.ding("mat")
	if Hoofd.rust or mat.is_empty(): return
	var s: Node2D = mat["s"]
	var was := s.position
	mat["bezig"] = true
	for i in 6:
		if not r.op_plek(): return
		r.hoor("zwiep", -6.0)
		r.doe("das", "wuif" if i % 2 else "blij", 220)
		var t := s.create_tween()
		t.tween_property(s, "position", was + Vector2(4.0 if i % 2 else -4.0, 2.0 if i % 2 else -2.0), 0.2).set_trans(Tween.TRANS_SINE)
		await t.finished
	if is_instance_valid(s): s.position = was
	mat["bezig"] = false

func _kat_is_er_weer() -> void:
	if not r.op_plek(): return
	var px: Vector2 = r.wereld.ding_px("mat") - Vector2(0, 14)
	r.borden["mat"].zet("kat")
	r.hoor("poef")
	r.wereld.deeltjes().strooi("stof", px, 14, 26.0)
	r.wereld.deeltjes().strooi("ster", px - Vector2(0, 12), 10, 24.0)
	await r.pauze(0.16)
	if not r.op_plek(): return
	r.wereld.toon_ding("mat", false)
	r.wereld.zet_dier({"id": "speler", "plaat": "poes@speler", "staplek": "mat"})
	r.borden["mat"].position = _punt("bord_kat")
	r.hoor("ster")
	r.hoor("miauw")
	r.doe("speler", "blij", 1400)
	await r.pauze(0.7)

# ------------------------------------------------------------------ pen -> pan, en er zit inkt in

func _pen_en_pan() -> void:
	if not r.op_plek(): return
	r.stap("pen")
	await r.zeg("ik_maak_soep")
	await r.loop("das", "fornuis")
	await r.zeg(["waar_is_mijn_pan", "op_het_vuur_een_pen"])
	await r.tik("pen", ["hint_op_het_vuur", "tik_op_de_pen"], "tik_op_de_pen")
	await r.lees_bord("pen", "wat_staat_er")
	r.stap("ruil_a")
	await r.wissel_letter(1, "a", ["i", "o", "u", "oo"], {"los": ["letter_hoort_niet", "nu_in_het_midden"], "vraag": "welke_midden", "vang": ["letters_verstopt", "zie_je_hun_ogen"],
		"schuil": p["schuil"].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])), "ander": "kiekeboe", "vast": ["gevangen"], "bordje": "pen"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("pan")
	r.borden["pen"].zet("pan")
	await r.wordt("pen", "pan")
	if not r.op_plek(): return
	r.borden["pen"].position = _punt("bord_pan")
	r.hoor("pruttel")
	r.doe("das", "juich", 1200)
	await r.zeg("mijn_pan")
	if not r.op_plek(): return
	_blauwe_damp()
	r.hoor("pruttel")
	r.doe("das", "schrik", 1000)
	await r.zeg(["soep_is_blauw", "het_is_inkt"])

## Wat er uit de pan komt is blauw.
func _blauwe_damp() -> void:
	r.wereld.toon_ding("damp", true)
	if not r.wereld.ding("damp").is_empty(): r.wereld.ding("damp")["s"].self_modulate = Color("a9bcf5")

# ------------------------------------------------------------------ met inkt kun je schrijven: een eigen letter, op een eigen bordje

func _eigen_letter() -> void:
	if not r.op_plek(): return
	_blauwe_damp()
	r.stap("eigen")
	await r.zeg("met_inkt_schrijven")
	var k := await r.kies_letter("welke_letter_van_jou", "kies_een_mooie")
	if r.gestopt: return
	Staat.gegevens["eigen"] = k
	Staat.bewaar()
	await r.schrijf(k, 0, ["schrijf_je_letter"])
	if not r.op_plek(): return
	r.hang_bordje("eigen", k.to_upper(), _punt("bord_eigen"))
	r.hoor("bord_neer")
	r.wereld.deeltjes().strooi("ster", _punt("bord_eigen"), 14, 26.0)
	r.doe("speler", "juich", 1200)
	await r.zeg("jouw_eigen_bordje")

# ------------------------------------------------------------------ buiten roept iemand

func _buiten() -> void:
	if not r.op_plek(): return
	r.stap("buiten")
	r.hoor("plons", 2.0)
	r.doe("maatje", "schrik", 900)
	await r.zeg("ik_ben_nat")
	r.hoor("plonsje")
	await r.zeg("vos_roept_in_de_tuin")
	if not r.op_plek(): return
	r.hoor("deur")
	r.wereld.zet_beeld("deur", "deur#open")
	r.zeg("kom_mee_kat")
	await r.loop("speler", "mat")
	await r.pauze(0.6)
