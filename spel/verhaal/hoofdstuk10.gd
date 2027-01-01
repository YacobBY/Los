# SPDX-License-Identifier: GPL-3.0-or-later
extends Winter
## Hoofdstukje 10, het slot van verhaal 2. Het beest zit op het plein en is bang voor ons. Zet je de f op de plaats van de b, dan komt er feest, maar dan is het beest weg. Dus komt er een tweede bord.
## Wat het kind leest: dag beest. · een beest op het plein. · een feest op het plein. · een vlok op de stoep. · een vlok in de soep. · een beest in een vest. / een beest in een nest. · dat feest was het best.
## Hier schrijft het kind twee klanken: eerst de F uit de zak, en dan de EE (een klank, twee letters). De punten staan in plekken/dorpsplein/dorpsplein.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dorpsplein")
	r.pak_letter("f")                                   # wie hoofdstukje 8 oversloeg heeft hem toch
	var delen: Array[Callable] = [_bang, _letter_wil, _tweede_bord, _feest, _vier_kaartjes, _slot]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij het tweede bord
	await r.begin("dorpsplein", {"staplek": "speler", "avond": true}, _zet_klaar)
	if van > 0 and r.op_plek(): _keert_om()
	if van > 2 and r.op_plek(): _hang_tweede("feest op")
	if van > 3 and r.op_plek(): _feest_staat_er()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _zet_klaar() -> void:
	_plein(["soep", "staart", "klokken", "poten", "vlokken"])
	_zet("beest", "beest", _punt("beest"), 2)
	_verlicht()
	_zet("vos", "vos", _punt("vos_avond"), 3)
	_zet("das", "das", _punt("das_avond"), 3)
	Draagt.op(_dier("das"), "bril", "oog", Vector2(0, 1), 2)
	r.vondst("lantaarn", "lantaarn", func() -> void:       # het schuift er nog verder achter; aan de andere kant steekt zijn neus er weer uit
		r.hoor("schuif", -4.0)
		await _schuif_beest(Vector2(16, -6))
		await _oe("beest_oe", _dier("beest").voet() - Vector2(10, 78))
		await _schuif_beest(Vector2.ZERO))
	r.vondst("strik", func() -> Rect2: return Rect2(_punt("beest") + Vector2(-46, -24), Vector2(44, 30)), func() -> void:
		r.doe("beest", "wuif", 1300)
		r.hoor("zwiep")
		r.wereld.deeltjes().strooi("sneeuw", _punt("beest") + Vector2(-20, 14), 16, 50.0)
		await r.pauze(0.5)
		r.doe("vos", "juich", 800)
		r.hoor("boing", -4.0)
		await r.pauze(0.9))

## Het beest is blauw en de avond ook: het krijgt zijn eigen licht, anders zie je het niet.
func _verlicht() -> void:
	if _dier("beest") == null: return
	_dier("beest").zet_materiaal(null)
	_dier("beest").lijf().self_modulate = Color(0.86, 0.86, 0.98)

func _schuif_beest(af: Vector2) -> void:
	var b := _dier("beest")
	if b == null: return
	var naar := _punt("beest") + af
	if not Hoofd.rust:
		var t := b.create_tween()
		t.tween_property(b, "position", naar, 0.6).set_trans(Tween.TRANS_SINE)
		await t.finished
	if is_instance_valid(b): b.position = naar

# ------------------------------------------------------------------ het beest is bang, voor ons

func _bang() -> void:
	r.stap("beest")
	r.doe("vos", "schrik", 900)
	await r.zeg(["daar_is_het_beest", "ik_sta_achter_je"])
	if not r.op_plek(): return
	_keert_om()
	r.doe("beest", "schrik", 2600)
	r.hoor("dreun")
	r.wereld.beef(Vector2(1, 1), 1.2)
	for q: Vector2 in [Vector2(40, 110), Vector2(200, 116), Vector2(246, 150), Vector2(122, 70)]: r.wereld.deeltjes().strooi("sneeuw", q, 10, 24.0)
	await r.pauze(1.3)
	r.doe("beest", "schrik", 3200)
	await r.zeg(["ogen_dicht", "bang_voor_ons", "zeg_maar_dag"])
	await r.lees("dag beest.")
	if not r.op_plek(): return
	_dier("beest").houding = ""
	r.doe("beest", "kijk", 1600)
	await _oe("beest_oe", _punt("beest") - Vector2(-16, 84))

func _keert_om() -> void:
	if _dier("beest") == null: return
	_dier("beest").draai(0)
	_dier("beest").houding = "zit"

# ------------------------------------------------------------------ de f wil naar het bord, waar de b staat

## De f hangt voor het vel: een letter met ogen, in kunstpixels.
class Zweef extends Node2D:
	var letter := "f"
	var duwt := 0.0
	var _t := 0.0
	func _ready() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var q := Vector2(sin(_t * 13.0) * 1.6 * duwt, sin(_t * 2.6) * 1.5) if not Hoofd.rust else Vector2.ZERO
		for i in 3: draw_rect(Rect2(q - Vector2(10, 11), Vector2(20, 22)).grow(3.0 + i * 3.0 + sin(_t * 5.0)), Color(1.0, 0.85, 0.35, 0.26 - i * 0.07))
		draw_rect(Rect2(q - Vector2(10, 11), Vector2(20, 22)).grow(1.2), Color("9a7450"))
		draw_rect(Rect2(q - Vector2(10, 11), Vector2(20, 22)), Color("fffaf0"))
		var b := Stijl.LEES_VET.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		draw_string(Stijl.LEES_VET, q + Vector2(-b * 0.5, 7), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("4b3f52"))
		for x: float in [-4.0, 4.0]:
			draw_circle(q + Vector2(x, -11), 3.2, Color("9a7450"))
			draw_circle(q + Vector2(x, -11), 2.6, Color.WHITE)
			draw_circle(q + Vector2(x - 0.8, -11), 1.2, Color("4b3f52"))

func _letter_wil() -> void:
	if not r.op_plek(): return
	r.stap("letter_wil")
	r.hoor("rommel", -6.0)
	var f := Zweef.new()
	r.zet_erbij("letter_f", f, _dier("speler").voet() - Vector2(0, 40), Rect2(-16, -19, 32, 36), 3150)
	r.hoor("plop_los")
	await r.klank("f")
	var bij_b := _punt("bij_de_b")
	await _vlieg(f, bij_b - Vector2(-4, 26), 1.3, 46.0)
	Staat.geef("letter/f")
	await r.zeg(["letter_wil_naar_het_bord", "lees_het_bord_nog_eens"])
	await r.lees("een beest op het plein.")
	if not r.op_plek(): return
	await _vlieg(f, bij_b, 0.6, 4.0)
	await r.woord("feest")
	r.doe("das", "blij", 900)
	await r.zeg(["ik_hing_het_zelf_op", "wind_maakte_een_beest"])
	if not r.op_plek(): return
	r.stap("dun")                                            # de f duwt tegen de b, en het beest wordt dun als glas
	f.duwt = 1.0
	r.eigen["bord1"].schud()
	r.hoor("knars", -4.0)
	r.doe("beest", "sip", 4000)
	if not Hoofd.rust: _dier("beest").create_tween().tween_property(_dier("beest"), "modulate:a", 0.28, 1.6)
	await r.pauze(1.0)
	_wieg_bord(f)
	await _oe("beest_oe_stil", _punt("beest") - Vector2(-16, 84))
	r.doe("maatje", "schrik", 1000)
	await r.zeg("pak_hem_terug")
	await r.tik("letter_f", ["hint_letter_bij_het_bord"], "pak_hem_terug")
	if not r.op_plek(): return
	r.hoor("zwiep")
	f.duwt = 0.0
	await _vlieg(f, _dier("speler").voet() - Vector2(0, 18), 0.6, 40.0)
	r.hoor("tas_in")
	r.haal_weg("letter_f")
	r.pak_letter("f")
	if not r.op_plek(): return
	if not Hoofd.rust: _dier("beest").create_tween().tween_property(_dier("beest"), "modulate:a", 1.0, 0.7)
	_dier("beest").modulate.a = 1.0 if Hoofd.rust else _dier("beest").modulate.a
	r.hoor("ster")
	await r.pauze(0.8)
	r.doe("beest", "blij", 1000)
	await r.zeg(["dan_is_het_beest_weg", "ik_wil_een_feest", "en_ik_wil_het_beest"])

## Zolang de f duwt schudt het vel.
func _wieg_bord(f: Zweef) -> void:
	while is_instance_valid(f) and f.duwt > 0.0 and r.op_plek() and not Hoofd.rust:
		r.eigen["bord1"].schud()
		await r.pauze(0.6)

# ------------------------------------------------------------------ een tweede bord: twee klanken schrijven

func _hang_tweede(hoe: String) -> Blad:
	var b := _hang_blad("bord2", ["een      st" if hoe == "leeg" else "een feest", "op het", "plein."])
	b.verkreukt = true
	return b

func _tweede_bord() -> void:
	if not r.op_plek(): return
	r.stap("tweede_bord")
	_ga("vos", Vector2(198, 328), 3)                         # Das komt naar voren: zo zie je wat hij uit zijn jas haalt
	await _ga("das", Vector2(236, 342), 3)
	r.doe("das", "sip", 1000)
	r.hoor("ritsel")
	await r.pauze(0.5)
	var b := _hang_tweede("leeg")
	var naar := b.position
	b.position = Draagt.waar(_dier("das"), "bek") + Vector2(0, 10)
	b.scale = Vector2(0.4, 0.4)
	if not Hoofd.rust: b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.9)
	else: b.scale = Vector2.ONE
	await r.zeg("ik_had_er_twee")
	await _vlieg(b, naar, 0.8, 16.0)
	r.hoor("klop")
	b.schud()
	await r.zeg("in_mijn_zak_gevallen")
	r.stap("schrijf_f")
	await r.toon_blad("een", "feest", "op het plein.", [0, 1])
	r.hoor("rommel", -6.0)
	await r.vul_letter(0, "f", _in_de_zak("f"), {"moet": "feest", "hoor": false, "vang": ["letter_in_je_zak", "pak_hem_maar"], "zak": true, "ander": "luister_nog_eens", "vast": ["gevangen"], "nu": ""})
	Staat.geef("letter/f")                                  # hij staat nu op het bord, en niet meer in je zak
	r.stap("schrijf_ee")
	await r.vul_letter(1, "ee", ["oe", "aa", "eu", "o"], {"moet": "feest", "vraag": "welke_midden", "vast": ["schrijf_ze_allebei"], "nu": ""})
	if not r.op_plek(): return
	r.eigen["bord2"].zet(["een feest", "op het", "plein."])
	await r.pauze(0.5)
	await r.lees("een feest op het plein.", "wat_staat_er_nu")
	await r.sluit_bord()

## Wat er nog meer in de zak zit, zonder de goede: hoogstens vier, en altijd genoeg om te moeten luisteren.
func _in_de_zak(goed: String) -> Array:
	var uit: Array = []
	for d: String in Staat.gegevens["tas"] + ["letter/k", "letter/n", "letter/o", "letter/m"]:
		var k := d.get_file()
		if d.begins_with("letter/") and k != goed and not k in ["v", "s", "z", "h"] and not k in uit and uit.size() < 4: uit.append(k)
	return uit

# ------------------------------------------------------------------ de lampjes gaan aan

func _feest_staat_er() -> void:
	_hang_tweede("feest")
	r.wereld.zet_beeld("slinger", "slinger#aan")
	_dek_de_tafel()
	_koe(_punt("koe_feest"), 0)
	_zet_soep()

## Er staat feest, dus er is feest: een lange tafel met een kom voor iedereen, en iedereen schuift aan.
func _dek_de_tafel() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("slee", false)
	var z: int = r.wereld.laag(_punt("tafel"))
	_plaat("tafel", _punt("tafel"), z)
	for i in p["kommen"].size(): _plaat("kom", Vector2(p["kommen"][i][0], p["kommen"][i][1]), z + 1, "kom%d" % i)
	for q: Array in [["speler", "kat_feest", 0], ["maatje", "punt_feest", 0], ["vos", "vos_feest", 3], ["das", "das_feest", 3]]:
		var n := _dier(q[0])
		if n == null: continue
		n.zet_neer(_voxel(_punt(q[1])))
		n.draai(q[2])

func _zet_soep() -> void:
	var z: int = r.wereld.laag(_punt("tafel")) + 2
	_plaat("karpan", _punt("pan_feest"), z)
	r.aanwijs["pan"] = Rect2(_punt("pan_feest") - Vector2(20, 22), Vector2(40, 24))
	var d := _plaat("damp#0", _punt("pan_feest") + Vector2(-2, -15), z + 1, "damp")
	d.set_script(Damp)
	d.set_process(true)
	r.vondst("pan", "karpan", func() -> void:               # de deksel wipt omhoog, en er kijkt een wortel uit
		var w := _plaat("wortel_op", r.eigen["karpan"].position + Vector2(-2, -2), r.eigen["karpan"].z_index - 1)
		r.hoor("plop")
		await _vlieg(w, w.position - Vector2(0, 13), 0.3, 4.0)
		await r.pauze(1.0)
		await _vlieg(w, w.position + Vector2(0, 14), 0.3, 0.0)
		r.haal_weg("wortel_op"))

class Damp extends Sprite2D:
	func _process(_d: float) -> void: texture = Platen.plaat("winter", "damp#%d" % (int(Time.get_ticks_msec() / 260.0) % 4)).tex

func _feest() -> void:
	if not r.op_plek(): return
	r.stap("feest")
	r.hoor("lichtjes")
	for i in 3:                                              # een voor een
		if not r.op_plek(): return
		r.wereld.zet_beeld("slinger", ["slinger#aan", "slinger#aan2", "slinger#aan"][i])
		r.wereld.deeltjes().strooi("ster", Vector2(50 + i * 84, 130), 8, 30.0)
		Geluid.toon("tinkel", [0, 4, 7][i], -6.0)
		await r.pauze(0.45)
	r.hoor("poef")
	for i in 5: r.wereld.deeltjes().strooi("ster", Vector2(50 + i * 44, 320), 6, 16.0)
	await r.pauze(0.2)
	_dek_de_tafel()
	r.hoor("juich", -4.0)
	r.doe("beest", "blij", 1600)
	r.doe("vos", "juich", 1200)
	_koe(Vector2(-70, _punt("koe_feest").y), 0)
	_ga("koe", _punt("koe_feest"), 0)
	_zet_soep()
	if not Hoofd.rust:                                       # zij komt binnen met de pan, en zet hem op tafel
		for n: String in ["karpan", "damp"]:
			var s: Node2D = r.eigen[n]
			var naar := s.position
			s.position -= Vector2(120, 0)
			s.create_tween().tween_property(s, "position", naar, 1.9)
		await r.pauze(2.0)
		r.hoor("klop")
	_wissel_lampjes()
	await r.zeg("soep_in_een_pan")
	if not r.op_plek(): return
	_dier("maatje").kijk_naar(_punt("bord1"))
	await r.zeg("allebei")
	if r.op_plek(): _dier("maatje").draai(0)

## De lampjes wiegen: om en om een ander plaatje.
func _wissel_lampjes() -> void:
	var i := 0
	while r.op_plek() and not Hoofd.rust and r._stap != "druppel":
		i += 1
		r.wereld.zet_beeld("slinger", "slinger#aan2" if i % 2 else "slinger#aan")
		await r.pauze(0.7)

# ------------------------------------------------------------------ vier kaartjes, een voor een

func _vier_kaartjes() -> void:
	if not r.op_plek(): return
	r.stap("vest")
	r.doe("beest", "schrik", 1200)                           # het rilt
	r.wereld.deeltjes().strooi("sneeuw", _punt("beest") - Vector2(0, 60), 16, 44.0)
	r.hoor("sneeuwbal")
	await r.pauze(0.6)
	_haal_vest_tevoorschijn()
	await r.zeg(["ik_weet_voor_wie", "lees_jij_het_voor", "wat_je_leest_gebeurt"])
	await r.lees("een vlok op de stoep.")
	await _val_vlok(_punt("vlok_stoep"))
	r.doe("vos", "wijs", 800)
	await r.lees("een vlok in de soep.")
	await _val_vlok(_punt("vlok_soep"))
	r.hoor("plonsje")
	r.doe("vos", "schrik", 800)
	await r.zeg("he_mijn_soep")
	var waar := await r.kies(["een beest in een vest.", "een beest in een nest."])
	if not r.op_plek(): return
	r.stap("warm")
	r.hoor("wapper")
	if r.eigen.has("vest"): await _vlieg(r.eigen["vest"], _punt("beest") - Vector2(0, 30), 0.7, 46.0, 1.0)      # het vest vliegt open
	r.haal_weg("vest")
	r.hoor("doek")
	r.wereld.deeltjes().strooi("ster", _punt("beest") - Vector2(0, 40), 20, 50.0)
	await r.pauze(0.3)
	if waar == 1:                                            # het nest: drie rondjes op het vest, en dan gaat het liggen
		for k: int in [1, 2, 3, 0]:
			_dier("beest").draai(k)
			await r.pauze(0.28)
	_zet("beest", "beest@vest", _punt("beest"), 0, "zit" if waar == 0 else "slaapt")
	_verlicht()
	for i in 2:
		r.hoor("plop")
		await r.pauze(0.3)
	if waar == 0: r.doe("beest", "blij", 1400)
	await _oe("beest_oe_blij", _punt("beest") - Vector2(-16, 84))
	await r.zeg("vest_heeft_het_gevangen")
	await r.lees("dat feest was het best.")

## Das haalt het vest tevoorschijn: opgevouwen ligt het voor hem op tafel, en het wipt even.
func _haal_vest_tevoorschijn() -> void:
	if not r.op_plek() or not Platen.heeft_ding("waslijntuin", "vestpak#0"): return
	var q := Platen.ding("waslijntuin", "vestpak#0")
	var s := Sprite2D.new()
	s.centered = false
	s.texture = q.tex
	s.offset = q.schuif
	r.zet_erbij("vest", s, _punt("das_feest") + Vector2(-14, 46), Rect2(), r.wereld.laag(_punt("tafel")) + 3)
	r.hoor("doek")
	r.doe("das", "blij", 900)
	_vlieg(s, _punt("das_feest") + Vector2(-16, 19), 0.5, 14.0)

func _val_vlok(naar: Vector2) -> void:
	var v := _plaat("vlok", naar - Vector2(0, 150), 3100, "dikke_vlok")
	if v == null: return
	if not Hoofd.rust:
		var t := v.create_tween()
		t.tween_method(func(g: float) -> void: v.position = Vector2(naar.x + sin(g * 9.0) * 14.0 * (1.0 - g), lerpf(naar.y - 150.0, naar.y, g)), 0.0, 1.0, 1.3)
		await t.finished
	r.hoor("plof", -8.0)
	if r.op_plek(): r.wereld.deeltjes().strooi("sneeuw", naar, 8, 10.0)
	await r.pauze(0.3)
	r.haal_weg("dikke_vlok")

# ------------------------------------------------------------------ iedereen aan tafel; en dan begint het te druppen

func _slot() -> void:
	if not r.op_plek(): return
	r.stap("tafel")
	if _dier("vos") != null:
		r.hoor("snurk", -8.0)
		_dier("vos").houding = "slaapt"                       # met zijn neus in zijn kom: hij ligt half op tafel
		_dier("vos").position = _punt("vos_feest") - Vector2(-6, 7)
		_dier("vos").z_index = r.wereld.laag(_punt("tafel")) + 1
		if r.eigen.has("kom2"):
			r.eigen["kom2"].position = _punt("vos_feest") + Vector2(-16, 4)
			r.eigen["kom2"].z_index = _dier("vos").z_index + 1
	r.doe("beest", "blij", 1600)
	r.hoor("zucht", -6.0)
	await r.pauze(1.8)
	r.stap("druppel")
	for i in 3:
		r.hoor("druppel")
		r.wereld.deeltjes().strooi("druppel", _punt("bord2") + Vector2(-24 + i * 22, -24), 3, 4.0)
		await r.pauze(0.6)
	if not r.op_plek(): return
	var b: Blad = r.eigen["bord2"]
	if not Hoofd.rust: b.create_tween().tween_property(b, "open_hoek", 1.0, 0.8)
	r.hoor("papier", -4.0)
	KijkRing.op(r.wereld, _punt("bord2") + Vector2(24, 14), 22.0)
	await r.pauze(0.8)
	r.hoor("giechel")
	await r.pauze(0.9)
	_rond()
	await r.zeg("wie_lacht_daar")
	await r.pauze(0.9)

func _rond() -> void:
	for k: int in [3, 0, 3]:
		if _dier("maatje") == null: return
		_dier("maatje").draai(k)
		await r.pauze(0.5)
