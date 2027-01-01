# SPDX-License-Identifier: GPL-3.0-or-later
extends Lente
## Hoofdstukje 15, het slot van verhaal 3. Wie is de wind? Een heel klein vosje, dat nog niet kan lezen. Samen maken we van wind een kind, en dan krijgt hij zijn eerste eigen bordje.
## Wat het kind leest: wind · kind · vos · wie is de wind? · een vos, heel klein. · hij blaast. ik lees. · dat is wel fijn. / weg is de trein.
## Het schrijft de K, en zelf een heel woord: VOS. Wind en kind zegt het bord alleen heel (Klanken.heel). De punten van de plek staan in plekken/molenberg/molenberg.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("molenberg")
	var delen: Array[Callable] = [_gevonden, _te_klein, _staat_er_iets, _wind, _kind, _bordje, _rijm, _wit]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=3 begint bij het woord wind
	await r.begin("molenberg", {"staplek": "speler"}, _zet_klaar)
	if van > 1 and r.op_plek(): _zet("vos", "vos@hoed", _punt("vos"), 0)
	if van in [1, 5, 6, 7]: _kijk_neer()
	if van == 4 and r.op_plek(): r.borden["wind"].zet(" ind")
	if van > 4 and r.op_plek(): _met_muts()
	if van > 5 and r.op_plek(): _eigen_bordje()
	for d in delen.slice(van): await d.call()
	await r.klaar()

const DAK := 1500                       ## z: op het dak van de wagon, en achter de kist
var _slag := 0

func _zet_klaar() -> void:
	_lente(["kwast", "kast", "sokken", "sok", "stapjes", "schaduw", "verfpot", "sjaal", "wolk"])
	_kijk_op()
	var kleur: String = Staat.gegevens.get("deur", "")
	r.wereld.zet_beeld("deur", "deur#" + (kleur if kleur in ["geel", "groen"] else "geel"))
	r.wereld.zet_beeld("verf", "verf#streep")
	for q: Array in [["wagon", "wagon"], ["meel", "meel"], ["kist", "kist"], ["stootblok", "stootblok"]]:
		r.wereld.zet_beeld(q[0], q[1])
		r.wereld.toon_ding(q[0], true)
	for q: Array in [["speler", "speler15"], ["maatje", "maatje15"]]: if _dier(q[0]) != null: _dier(q[0]).zet_neer(_voxel(_punt(q[1])))
	_zet_op("vosje", "vosje", _punt("vosje"), 3, DAK, "zitblaastA")      # hij houdt zijn adem in: zijn wangen zijn bol
	r.hang_bordje("wind", "wind", _punt("bord_wind"))
	_wieken(300.0)
	r.vondst("wieken", Rect2(150, 60, 50, 90), _nog_een_slag)
	r.vondst("sjaal", func() -> Rect2: return Rect2(_dier("vosje").voet() + Vector2(8, -26), Vector2(22, 24)) if _dier("vosje") != null else Rect2(), _rondje)
	r.vondst("kist", "kist", _kiekeboe)

func _wieken(ms: float) -> void: r.wereld.ding("wieken")["ms"] = ms

## Hij blaast: bolle wangen, en dan een wolk. Wat het doet staat in `f`.
func _pfff(ms := 1100, hard := 0.6) -> void:
	var n := _dier("vosje")
	if n == null: return
	var was: String = n.houding
	n.houding = "zit" if was.begins_with("zit") or was == "" else was
	r.doe("vosje", "blaast", ms)
	await r.pauze(0.45)
	r.hoor("windvlaag", -4.0 + 6.0 * hard)
	if r.op_plek(): r.wereld.waai(hard)
	await r.pauze(0.35)

# ------------------------------------------------------------------ kleine dingen om te vinden

## Het vosje blaast de wieken een slag verder. Na vier keer is hij buiten adem.
func _nog_een_slag() -> void:
	_slag += 1
	if _slag % 5 == 0:
		if _dier("vosje") != null: _dier("vosje").houding = "zit"
		r.hoor("zucht")
		r.doe("vosje", "sip", 1200)
		await r.pauze(1.3)
		return
	await _pfff(900, 0.3)
	_wieken(60.0)
	await r.pauze(0.9)
	_wieken(300.0)

## Trek je aan zijn lange sjaal, dan draait hij een rondje.
func _rondje() -> void:
	r.hoor("zwiep")
	for k: int in [0, 1, 2, 3]:
		if _dier("vosje") == null: return
		_dier("vosje").draai(k)
		await r.pauze(0.13)
	r.hoor("giechel", -2.0)
	r.doe("vosje", "blij", 600)
	await r.pauze(0.6)

## De letters duiken weg in de kist, en kijken een voor een weer over de rand.
func _kiekeboe() -> void:
	var hier: Vector2 = r.wereld.ding_px("kist") - Vector2(2, 20)
	r.hoor("klop")
	r.wereld._schok(r.wereld.ding("kist"))
	await r.pauze(0.4)
	for i in 3:
		var l := LetterKop.new()
		l.letter = ["m", "r", "z"][i]
		r.zet_erbij("kop%d" % i, l, hier + Vector2(-12 + i * 12, 4), Rect2(-6, -8, 12, 12), r.wereld.ding("kist")["s"].z_index + 1)
		r.hoor("plop", -6.0)
		_vlieg(l, l.position - Vector2(0, 9), 0.2, 2.0)
		await r.pauze(0.3)
	await r.pauze(0.7)
	for i in 3: r.haal_weg("kop%d" % i)

class LetterKop extends Node2D:
	var letter := "m"
	func _ready() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	func _draw() -> void:
		draw_rect(Rect2(-6, -7, 12, 13), Color("9a7450"))
		draw_rect(Rect2(-5, -6, 10, 11), Color("fffaf0"))
		draw_string(Stijl.LEES_VET, Vector2(-Stijl.LEES_VET.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x * 0.5, 4), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("4b3f52"))
		for x: float in [-2.5, 2.5]:
			draw_circle(Vector2(x, -7), 2.0, Color.WHITE)
			draw_circle(Vector2(x, -7), 0.9, Color("4b3f52"))

# ------------------------------------------------------------------ daar zit hij

func _gevonden() -> void:
	r.stap("vosje")
	await r.pauze(0.6)
	await r.zeg("daar_zit_hij")
	await r.tik("vosje", ["hint_op_de_wagon", "tik_op_die_kleine"], "tik_op_die_kleine")
	_kijk_neer()
	await _pfff(1300, 1.0)
	r.doe("maatje", "schrik", 1200)                          # al zijn stekels plat naar achteren
	r.wereld.beef(Vector2(1, 0), 0.5)
	await r.pauze(0.5)
	if _dier("vosje") != null: _dier("vosje").houding = "zit"
	r.hoor("giechel", 2.0)
	await r.pauze(0.5)
	r.doe("vosje", "blij", 800)
	await r.zeg("jullie_hebben_mij")

# ------------------------------------------------------------------ overal te klein voor; maar blazen kan hij

func _te_klein() -> void:
	if not r.op_plek(): return
	r.stap("te_klein")
	_zet("vos", "vos@hoed", Vector2(-34, 322), 0)
	for q: Array in [["speler", "speler15"], ["maatje", "maatje15"]]: _ga(q[0], _punt(q[1]), 0)
	await _ga("vos", [Vector2(110, 344), _punt("vos")], 0)
	r.doe("vos", "sip", 800)
	await r.zeg("daar_ben_je")
	if not r.op_plek(): return
	_dier("vosje").houding = ""
	r.hoor("boing")
	await _hop("vosje", Vector2(160, 288), 1700, 34.0, 0.55)
	r.aanwijs["deur"] = Rect2(126, 230, 26, 52)
	for i in 2:                                              # hij springt naar de klink, en komt er niet bij
		if _dier("vosje") == null: return
		_dier("vosje").kijk_naar(Vector2(146, 250), true)
		await r.pauze(0.3)
		r.hoor("boing", -3.0)
		await _hop("vosje", Vector2(154, 284) if i == 0 else Vector2(160, 288), 1700, 22.0, 0.45)
		r.hoor("tik", -4.0)
	if _dier("vosje") != null: _dier("vosje").draai(3)
	await r.zeg("te_klein")
	r.doe("vosje", "blij", 600)
	await r.zeg("blazen_kan_ik_wel")
	if not r.op_plek(): return
	_dier("vosje").houding = "blaastA"                       # hij houdt zijn adem vast
	await r.tik("vosje", ["tik_op_die_kleine"], "tik_op_die_kleine")
	if not r.op_plek(): return
	_dier("vosje").houding = ""
	r.doe("vosje", "blaast", 1500)
	await r.pauze(0.45)
	r.hoor("windvlaag", 5.0)
	r.wereld.waai(1.0)
	_wieken(45.0)
	r.wereld.zet_beeld("meelpootjes", "meelpootjes")         # zijn afdrukjes houden op, zomaar
	r.wereld.toon_ding("meelpootjes", true)
	r.hoor("zwiep", 3.0)
	await _hop("vosje", _punt("vosje"), DAK, 110.0, 1.1)     # en hij schiet er zelf van achteruit, een eind door de lucht
	if not r.op_plek(): return
	_dier("vosje").houding = "zit"
	_dier("vosje").draai(3)
	r.hoor("plof")
	await r.pauze(0.8)
	_wieken(300.0)

# ------------------------------------------------------------------ "staat er dan iets?"

func _staat_er_iets() -> void:
	if not r.op_plek(): return
	r.stap("letters")
	await r.zeg("was_jij_dat")
	_kijk_op()
	await r.pauze(0.5)
	await _pfff(900, 0.4)
	r.borden["wind"].schud()
	r.hoor("wapper")
	r.aanwijs["bordje"] = _vak("bordje_molen")
	await r.zeg(["ze_vliegen_zo_mooi", "dan_staat_er_iets_anders"])
	if _dier("vosje") != null: _dier("vosje").houding = "kijkop"
	await r.pauze(0.7)
	await r.zeg("staat_er_dan_iets")
	await r.pauze(0.6)

# ------------------------------------------------------------------ wind

func _wind() -> void:
	if not r.op_plek(): return
	r.stap("wind")
	await r.zeg("kat_leest_het_voor")
	await r.lees_bord("wind")
	if not r.op_plek(): return
	_dier("vosje").houding = "zit"
	r.doe("vosje", "juich", 900)
	await r.zeg("dat_doe_ik")
	await _pfff(1100, 1.0)                                   # hij blaast van trots
	if r.gestopt or r.bord == null: return
	r.hoor("plop_los", 3.0)
	r.bord.probeer(0, "")
	r.borden["wind"].zet(" ind")
	_letter("w", _punt("bord_wind") - Vector2(14, 0), Vector2(300, -40), 1.2)
	await r.pauze(0.6)
	_wieken(99999.0)                                         # de wieken vallen stil
	await r.pauze(0.7)
	r.doe("vosje", "sip", 1200)
	await r.zeg("o_klein")

# ------------------------------------------------------------------ wind -> kind: zeg maar een klank

func _kind() -> void:
	if not r.op_plek(): return
	r.stap("klank")
	if r.bord == null:
		await r.toon_bord("wind")
		r.bord.probeer(0, "")
	if _dier("vosje") != null: _dier("vosje").houding = "zit"
	await r.zeg("zeg_jij_het_maar")
	await r.blaas_letter("k", ["r", "m", "p", "z"], 0, "kind", func() -> void: await _pfff(800, 0.3),
		{"hints": ["zeg_maar_een_klank", "of_tik_op_een_letter"], "geen_woord": "dat_is_geen_woord", "nog_een": "nog_een", "leeg": "die_heb_ik_niet"})
	if r.gestopt: return
	await r.schrijf("k", 0, ["gevangen"])
	if r.gestopt or r.bord == null: return
	r.stap("kind")
	r.borden["wind"].zet("kind")
	await r._hak(r.bord)
	await r.lees_bord("", "wat_staat_er_nu")
	await r.sluit_bord()
	if not r.op_plek(): return
	_wieken(300.0)
	_dier("vosje").houding = "kijkop"                        # hij kijkt naar het bord, en dan naar zijn poten
	await r.pauze(0.9)
	_dier("vosje").houding = "poten"
	await r.pauze(0.7)
	await r.zeg("dat_ben_ik")
	if not r.op_plek(): return
	_kijk_neer()
	# Vos zegt niets. Hij haalt de kleine muts uit de kist, en zet hem die op.
	await _ga("vos", Vector2(166, 334), 0)
	r.wereld.zet_beeld("kist", "kist#mutsje")
	r.hoor("plop")
	await r.pauze(0.5)
	if not r.op_plek(): return
	var q := Platen.ding("lentewei", "mutsje#0")
	r.wereld.zet_beeld("kist", "kist")
	if q != null:
		var m := Sprite2D.new()
		m.centered = false
		m.texture = q.tex
		m.offset = q.schuif
		r.zet_erbij("mutsje", m, r.wereld.ding_px("kist") - Vector2(0, 28), Rect2(), 3150)
		await _vlieg(m, _punt("vosje") - Vector2(4, 24), 0.8, 30.0)
		r.haal_weg("mutsje")
	_met_muts()
	r.hoor("plop")
	r.wereld.deeltjes().strooi("ster", _punt("vosje") - Vector2(0, 24), 10, 14.0)
	r.doe("vosje", "blij", 1000)
	await r.pauze(1.0)

func _met_muts() -> void:
	if not r.op_plek(): return
	r.borden["wind"].zet("kind")
	PratendPortret.kleed("vosje", "vosje@muts")
	_zet_op("vosje", "vosje@muts", _punt("vosje"), 3, DAK, "zit")

# ------------------------------------------------------------------ zijn eerste eigen bordje

func _eigen_bordje() -> NaamBord:
	var b := r.hang_bordje("bordje_vosje", "vos", _punt("vosje") + Vector2(-6, 12))
	return b

func _bordje() -> void:
	if not r.op_plek(): return
	r.stap("bordje")
	await r.zeg("nog_geen_eigen_bordje")
	r.stap("schrijf_vos")
	await r.schrijf_woord("vos", [], "")
	await r.sluit_bord()
	if not r.op_plek(): return
	r.stap("vos")
	var b := _eigen_bordje()
	b.op_zijn_kop = PI if not Hoofd.rust else 0.0            # hij houdt het op zijn kop, en kijkt er lang naar
	r.hoor("bord_neer")
	_dier("vosje").houding = "poten"
	await r.pauze(1.8)
	if not is_instance_valid(b): return
	r.doe("vos", "wijs", 900)
	r.hoor("zwiep", -4.0)
	if not Hoofd.rust: b.create_tween().tween_property(b, "op_zijn_kop", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await r.pauze(0.7)
	await r.lees_bord("vos")
	await r.sluit_bord()
	if not r.op_plek(): return
	_dier("vosje").houding = "zit"
	r.doe("vosje", "juich", 1200)
	await r.zeg("staat_dat_er_echt")

# ------------------------------------------------------------------ wie is de wind?

func _rijm() -> void:
	if not r.op_plek(): return
	r.stap("rijm")
	await r.zeg(["lees_jij_het_voor", "wat_je_leest_gebeurt"])
	await r.lees("wie is de wind?")
	r.doe("vosje", "blaast", 700)
	await r.pauze(0.7)
	await r.lees("een vos, heel klein.")
	if not r.op_plek(): return
	_dier("vosje").houding = "poten"                         # hij buigt
	await r.pauze(0.9)
	_dier("vosje").houding = "zit"
	await r.lees("hij blaast. ik lees.")
	await _pfff(900, 0.3)
	if not r.op_plek(): return
	await _letter("a", r.wereld.ding_px("kist") - Vector2(0, 30), _dier("speler").voet() - Vector2(-8, 24), 1.3)
	r.hoor("ster")
	r.doe("speler", "juich", 700)
	await r.pauze(0.5)
	var eind := await r.kies(["dat is wel fijn.", "weg is de trein."])
	if not r.op_plek(): return
	if eind == 0:
		await _pfff(1300, 0.2)
		for i in 5:
			if not r.op_plek(): return
			r.wereld.deeltjes().strooi("blad", Vector2(40 + i * 48, 150 + (i % 2) * 60), 10, 40.0)
			_bloesem(8)
			r.hoor("glinster", -8.0)
			await r.pauze(0.4)
		r.doe("maatje", "blij", 1000)
		await r.pauze(0.8)
	else:
		await _pfff(1300, 1.0)
		r.hoor("kar_kraakt")
		if not r.op_plek(): return
		var w: Dictionary = r.wereld.ding("wagon")
		_hop("vosje", Vector2(200, 288), 1700, 40.0, 0.6)
		if r.borden.has("bordje_vosje"): r.borden["bordje_vosje"].position = Vector2(194, 300)
		r.wereld.zet_beeld("wagon", "wagonrijdt", true)
		if not Hoofd.rust:
			var t := r.create_tween()
			t.tween_method(func(x: float) -> void: if r.op_plek(): r.wereld.schuif_op(w, Vector2(x, -x * 0.5).round()), 0.0, 150.0, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await t.finished
		if not r.op_plek(): return
		r.wereld.toon_ding("wagon", false)
		r.hoor("klik", 3.0)
		r.hoor("toeter")
		_ga("vos", Vector2(262, 300), 0)
		await r.zeg("mijn_wagon_alweer")

## Witte blaadjes die over het hele beeld naar beneden dwarrelen.
class Bloesem extends Node2D:
	var v := Vector2(14, 26)
	var _t := randf() * 6.0
	func _process(delta: float) -> void:
		_t += delta
		position += (v + Vector2(sin(_t * 2.4) * 18.0, 0)) * delta
		rotation = sin(_t * 3.0)
		if position.y > 372.0 or position.x > 290.0: queue_free()
	func _draw() -> void:
		draw_rect(Rect2(-2, -1, 4, 3), Color("fff3f6"))
		draw_rect(Rect2(-1, -2, 2, 1), Color("f7c6d0"))

func _bloesem(n: int, hard := 1.0) -> void:
	if Hoofd.rust or not r.op_plek(): return
	for i in n:
		var b := Bloesem.new()
		b.position = Vector2(randf_range(-20, 270), randf_range(-20, 120))
		b.v = Vector2(randf_range(8, 30), randf_range(22, 44)) * hard
		b.z_index = 3120
		r.wereld.toneel().add_child(b)

# ------------------------------------------------------------------ nog een letter, en alles is wit

func _wit() -> void:
	if not r.op_plek(): return
	r.stap("nog_een")
	r.doe("vosje", "juich", 900)
	await r.zeg("ik_kan_nog_een_letter")
	if not r.op_plek(): return
	_dier("vosje").houding = "zitblaastA"
	await r.zeg("nee_wacht")
	await _pfff(1600, 1.0)
	r.hoor("windvlaag", 6.0)
	_wieken(40.0)
	for i in 9:                                              # de kist waait leeg: alle letters vliegen de heuvel af
		_letter("amsoekipr"[i], r.wereld.ding_px("kist") - Vector2(0, 26) if r.op_plek() else Vector2.ZERO, Vector2(300 if i % 2 else -30, 20 + i * 34), 1.1)
		_bloesem(6, 3.0)
		r.hoor("zwiep", -6.0)
		await r.pauze(0.12)
	if not r.op_plek(): return
	r.stap("wit")
	var w := ColorRect.new()                                 # het hele beeld is wit van de bloesem
	w.color = Color("fff7f9")
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.wereld.hang_op(w)
	w.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not Hoofd.rust:
		w.modulate.a = 0.0
		w.create_tween().tween_property(w, "modulate:a", 1.0, 0.9)
	await r.pauze(1.5)
	await r.zeg("ik_voel_me_zo_plat")
	await r.pauze(1.0)
