# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 2. De weg: een bos waar een bus hoort. Wat er gebeurt staat in docs/VERHAAL-2.md.
## Wat het kind leest: das · bos · bus · tas · jas · de jas is van das. · kat zit in de bus. / kat zit op de bus. · mat
## De punten van de plek (waar een bordje hangt, waar een letter zich verstopt, waar Kat in de bus zit) staan in plekken/weg/weg.json.
var r: Regie
var p := {}                             ## weg.json

func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("weg")
	var delen: Array[Callable] = [_das, _bos_en_bus, _tas_en_jas, _instappen, _mat]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij de tas
	await r.begin("weg", {"staplek": "speler"}, _zet_klaar)
	if van > 1: _al_gedaan("bos", "bus")
	if van > 2: _al_gedaan("tas", "jas")
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _punt(naam: String) -> Vector2: return Vector2(p[naam][0], p[naam][1])

func _zet_klaar() -> void:
	for d: String in ["bus", "jas", "mat"]: r.wereld.toon_ding(d, false)
	r.wereld.zet_dier({"id": "das", "plaat": "das", "staplek": "das", "houding": "sip"})
	r.hang_bordje("bos", "bos", _punt("bord_bos"))
	r.hang_bordje("tas", "tas", _punt("bord_tas"))
	r.hang_bordje("das", "das", _punt("bord_das"))

func _al_gedaan(oud: String, nieuw: String) -> void:
	r.wereld.toon_ding(oud, false)
	r.wereld.toon_ding(nieuw, true)
	r.borden[oud].zet(nieuw)
	r.borden[oud].position = _punt("bord_" + nieuw)
	r.borden["das"].hide()

# ------------------------------------------------------------------ wie staat daar?

func _das() -> void:
	r.stap("das")
	await r.zeg(["goedemorgen", "kijk_een_weg", "das_roept", "daar_staat_iemand"])
	await r.tik("das", ["hint_bij_de_halte", "tik_eens_op_hem"], "tik_eens_op_hem")
	await r.lees_bord("das", "wie_is_dat")
	r.sluit_bord()
	await r.zeg("dag_das")
	if r.borden.has("das"): r.borden["das"].hide()
	r.doe("das", "wuif", 1200)
	await r.zeg(["ik_wacht_op_de_bus", "bos_op_de_weg"])

# ------------------------------------------------------------------ bos -> bus: voor het eerst de klank in het midden

func _bos_en_bus() -> void:
	r.stap("bos")
	await r.zeg("tik_op_het_bos")
	await r.tik("bos", ["hint_op_de_weg", "tik_op_het_bos"], "tik_op_het_bos")
	await r.lees_bord("bos", "wat_staat_er")
	await r.zeg(["dus_een_bos", "bos_kan_niet_rijden"])
	r.stap("ruil_u")
	await r.wissel_letter(1, "u", ["a", "i", "e", "oe"], {"los": ["letter_hoort_niet", "nu_in_het_midden"], "vraag": "welke_midden", "vang": ["letters_verstopt", "zie_je_hun_ogen"],
		"schuil": p["schuil"].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])), "ander": "kiekeboe", "vast": ["gevangen"], "bordje": "bos"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("bus")
	r.borden["bos"].zet("bus")
	await r.wordt("bos", "bus")
	if not r.op_plek(): return
	r.borden["bos"].position = _punt("bord_bus")
	r.hoor("toeter")
	r.wereld.dier("das").houding = ""
	r.doe("das", "juich", 1400)
	await r.zeg(["bos_wordt_bus", "een_bus_eindelijk"])

# ------------------------------------------------------------------ tas -> jas

func _tas_en_jas() -> void:
	r.stap("tas")
	r.doe("das", "tril", 1200)
	await r.zeg(["waar_is_mijn_jas", "alleen_een_tas", "tik_op_de_tas"])
	await r.tik("tas", ["hint_op_de_bank", "tik_op_de_tas"], "tik_op_de_tas")
	await r.lees_bord("tas", "wat_staat_er")
	r.stap("ruil_j")
	await r.wissel_letter(0, "j", ["m", "s", "k", "n"], {"los": ["letter_hoort_niet", "begin_is_anders"], "vraag": "welke_begin", "vast": ["gevangen"], "bordje": "tas"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("jas")
	r.borden["tas"].zet("jas")
	await r.wordt("tas", "jas")
	if not r.op_plek(): return
	r.borden["tas"].position = _punt("bord_jas")
	await r.zeg(["tas_wordt_jas", "van_wie_is_die_jas"])
	await r.lees("de jas is van das.")
	if not r.op_plek(): return
	r.wereld.toon_ding("jas", false)
	r.borden["tas"].hide()
	r.hoor("wapper")
	r.wereld.deeltjes().strooi("ster", r.wereld.dier("das").voet() - Vector2(0, 16), 8, 14.0)
	r.doe("das", "blij", 1200)
	await r.zeg("lekker_warm")

# ------------------------------------------------------------------ in of op: een klein woordje, en Kat zit ergens anders

var _mee: Array[Node2D] = []            ## wie er nu aan de bus vastzit
var _thuis := Vector2.ZERO              ## waar de bus staat

func _instappen() -> void:
	r.stap("instappen")
	await r.zeg(["stap_maar_in", "waar_ga_jij_zitten", "wat_je_leest_gebeurt"])
	var waar := await r.kies(["kat zit in de bus.", "kat zit op de bus."])
	if not r.op_plek(): return
	r.borden["bos"].hide()
	_thuis = r.wereld.ding("bus")["s"].position
	await r.loop("speler", "bij_bus")
	if not r.op_plek(): return
	await _spring("speler", _punt("raam") if waar == 0 else _punt("dak"), waar == 0)
	await r.zeg("goede_plek" if waar == 0 else "hou_je_vast")
	if not r.op_plek(): return
	await _spring("das", _punt("raam2"), true)
	r.stap("weg")
	r.hoor("toeter")
	r.zeg("wacht_op_mij")
	await _rijd(0.0, 260.0, 2.2)
	await r.pauze(1.2)

## Iemand springt de bus in of erop. In de bus zie je alleen zijn kop, voor het raam.
func _spring(wie: String, naar: Vector2, binnen: bool) -> void:
	var d: Node2D = r.wereld.dier(wie)
	if d == null: return
	r.hoor("boing")
	if not Hoofd.rust:
		var van: Vector2 = d.position
		var t := d.create_tween()
		t.tween_method(func(g: float) -> void: d.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 30.0), 0.0, 1.0, 0.45)
		await t.finished
	if not r.op_plek(): return
	var plaat := Platen.dier(d.plaat, "zit", 0)
	var s := Sprite2D.new()
	s.texture = plaat.tex
	s.centered = false
	s.z_index = r.wereld.ding("bus")["s"].z_index + 1
	if binnen:                                               # alleen het bovenste stuk van het plaatje: kop en schouders
		s.region_enabled = false
		var a := AtlasTexture.new()
		a.atlas = plaat.tex.atlas
		a.region = Rect2(plaat.tex.region.position, Vector2(plaat.tex.region.size.x, minf(plaat.tex.region.size.y, float(p.get("raam_hoog", 16)))))
		s.texture = a
		s.offset = Vector2(-a.region.size.x * 0.5, -a.region.size.y + 9.0)      # hij kijkt naar buiten: zijn kin op de rand van het raam
	else: s.offset = plaat.schuif
	s.position = naar
	r.wereld.toneel().add_child(s)
	s.set_meta("wie", wie)
	_mee.append(s)
	r.wereld.haal_weg(wie)
	r.hoor("plof")

## De bus rijdt van `van` naar `tot` (kunstpixels opzij van waar hij staat), met wie erin zit.
func _rijd(van: float, tot: float, s: float) -> void:
	if not r.op_plek(): return
	var bus: Dictionary = r.wereld.ding("bus")
	var alle: Array = [bus["s"]] + _mee
	var begin := [_thuis]
	for m in _mee: begin.append(m.position - Vector2(_opzij, 0.0))
	if not Hoofd.rust:
		bus["bezig"] = true
		var t: Tween = bus["s"].create_tween()
		t.tween_method(func(g: float) -> void:
			for i in alle.size(): if is_instance_valid(alle[i]): alle[i].position = begin[i] + _langs_de_weg(lerpf(van, tot, g)) + Vector2(0, -absf(sin(g * 22.0)) * 1.4), 0.0, 1.0, s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if tot > 0.0 else Tween.EASE_OUT)
		await t.finished
		if not r.op_plek(): return
	for i in alle.size(): if is_instance_valid(alle[i]): alle[i].position = begin[i] + _langs_de_weg(tot)
	_opzij = _langs_de_weg(tot).x

var _opzij := 0.0
## De weg loopt een beetje schuin: zoveel omlaag per kunstpixel opzij.
func _langs_de_weg(x: float) -> Vector2: return Vector2(x, x * float(p.get("helling", 0.0)))

# ------------------------------------------------------------------ kat wordt een mat

func _mat() -> void:
	if not r.op_plek(): return
	r.stap("terug")
	if _thuis == Vector2.ZERO: _thuis = r.wereld.ding("bus")["s"].position
	for m in _mee: if is_instance_valid(m): m.queue_free()
	_mee.clear()
	_opzij = 0.0
	r.hoor("toeter")
	_later(0.8, func() -> void: r.zeg("daar_is_de_bus_weer"))      # als je hem ziet aankomen
	await _rijd(-260.0, 0.0, 2.0)
	await r.pauze(0.6)
	if not r.op_plek(): return
	if r.wereld.dier("speler") != null: r.wereld.haal_weg("speler")
	if r.wereld.dier("das") == null: r.wereld.zet_dier({"id": "das", "plaat": "das", "staplek": "das"})
	r.wereld.zet_dier({"id": "speler", "plaat": "poes@speler", "staplek": "kat_mat"})
	r.hoor("plof")
	r.hang_bordje("kat", "kat", _punt("bord_mat"))
	await r.pauze(0.8)
	if not r.op_plek(): return
	r.hoor("windvlaag")
	r.wereld.waai(1.0)
	r.borden["kat"].schud()
	await r.zeg("wat_waait_het")
	if not r.op_plek(): return
	r.hoor("plop_los")
	r.borden["kat"].zet("at")
	_letter("k", _punt("bord_mat"), _punt("bord_mat") + Vector2(150, -130))
	await r.pauze(0.9)
	await _letter("m", Vector2(-20, 60), _punt("bord_mat") - Vector2(14, 0))
	if not r.op_plek(): return
	r.borden["kat"].zet("mat")
	r.hoor("bord_neer")
	r.wereld.deeltjes().strooi("stof", r.wereld.ding_px("mat") - Vector2(0, 10), 14, 24.0)
	r.hoor("poef")
	r.wereld.haal_weg("speler")
	r.wereld.toon_ding("mat", true)
	r.stap("mat")
	r.doe("maatje", "schrik")
	await r.zeg(["kat_waar_ben_je", "wat_ligt_daar"])
	await r.tik("mat", ["hint_op_de_grond", "wat_ligt_daar"], "wat_ligt_daar")
	await r.lees_bord("mat", "wat_staat_er")
	r.sluit_bord()
	await r.zeg(["kat_is_een_mat", "niet_bang_zijn", "morgen_weer_goed"])

func _later(s: float, f: Callable) -> void:
	await r.pauze(s)
	if r.op_plek(): f.call()

func _letter(k: String, van: Vector2, naar: Vector2) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var l := Label.new()
	l.text = k
	l.add_theme_font_override("font", Stijl.LEES_VET)
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Stijl.INKT)
	l.z_index = 3100
	l.pivot_offset = Vector2(6, 12)
	l.position = van - Vector2(6, 12)
	r.wereld.toneel().add_child(l)
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position", naar - Vector2(6, 12), 0.9).set_trans(Tween.TRANS_QUAD)
	t.tween_property(l, "rotation", TAU, 0.9)
	await t.finished
	if is_instance_valid(l): l.queue_free()
