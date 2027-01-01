# SPDX-License-Identifier: GPL-3.0-or-later
extends Winter
## Hoofdstukje 8. Het sneeuwt klokken, en ze tikken allemaal. Als het weer vlokken zijn hangt er een staart uit de toren, met een strik erin. En in die strik zit een letter: de f.
## Wat het kind leest: klok · de klok tikt. · vlok · een vlok op mijn neus. · staart · ik trek aan de staart. / ik klim op de staart.
## De punten van de plek staan in plekken/dorpsplein/dorpsplein.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dorpsplein")
	var delen: Array[Callable] = [_het_tikt, _vlok, _staart, _strik, _van_ver]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij de staart
	await r.begin("dorpsplein", {"staplek": "speler"}, _zet_klaar)
	if van > 1 and r.op_plek():
		_geen_klokken()
		r.wereld.toon_ding("staart", true)
	for d in delen.slice(van): await d.call()
	await r.klaar()

var _klok := true                       ## het sneeuwt nog klokken

func _zet_klaar() -> void:
	_plein(["soep", "staart", "vlokken"])
	r.wereld.kijk_omhoog(true, true, 56.0)                   # op een liggend tablet vallen de klok en het raam anders buiten beeld
	_zet("das", "das", _punt("das_midden"), 3)
	Draagt.op(_dier("das"), "bril", "oog", Vector2(0, 1), 2)
	var k := _plaat("klokje#0", _punt("klokje"), 0, "klokken")
	k.set_script(Tikker)
	k.begin(4)
	r.hang_bordje("klokken", "klok", _punt("bord_klok"))
	Geluid.lus("tikken", 5.0)
	r.aanwijs["raam"] = Rect2(_punt("raam") - Vector2(14, 16), Vector2(28, 30))
	r.vondst("grote_klok", Rect2(86, 62, 76, 40), _grote_klok)
	r.vondst("raam", "raam", _ogen)
	r.vondst("bril", func() -> Rect2: return Rect2(Draagt.waar(_dier("das"), "oog") - Vector2(18, 10), Vector2(36, 22)) if _dier("das") != null else Rect2(), _vlok_op_de_bril)

## Een klokje dat tikt: de wijzer verspringt, en het schudt een beetje.
class Tikker extends Sprite2D:
	var n := 4
	var snel := 1.0
	var _t := 0.0
	func begin(n_: int) -> void:
		n = n_
		set_process(true)
	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta * snel
		var q := Platen.plaat("winter", "klokje#%d" % (int(_t * 2.0) % n))
		texture = q.tex
		rotation = sin(_t * TAU) * 0.09 * snel

# ------------------------------------------------------------------ kleine dingen om te vinden

## De wijzers draaien een rondje en de grote klok slaat; zolang het klokken sneeuwt geven de kleintjes antwoord.
func _grote_klok() -> void:
	for i in [1, 2, 3, 0]:
		r.hoor("klok_tik")
		if r.op_plek(): r.wereld.laat_zien(r.wereld.ding("klok"), "klok#%d" % i)
		await r.pauze(0.16)
	_bong(-3.0)
	await r.pauze(0.9)
	if _klok: r.hoor("tingting")
	await r.pauze(1.2)

## In het donkere raam zitten twee ogen, half achter haar. Ze knijpen dicht.
class Ogen extends Node2D:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		if _t > 2.4 or Hoofd.rust: queue_free()
		queue_redraw()
	func _draw() -> void:
		var open := clampf(_t * 4.0, 0.0, 1.0) * (1.0 if _t < 1.5 else clampf(1.0 - (_t - 1.5) * 7.0, 0.1, 1.0))
		for x: float in [-6.0, 6.0]:
			draw_rect(Rect2(x - 3.0, -4.0 * open, 6.0, maxf(1.0, 8.0 * open)), Color("fffaf0"))
			if open > 0.5: draw_rect(Rect2(x - 1.0, -1.0, 3.0, 3.0), Color("413c5b"))
		for i in 5: draw_rect(Rect2(-11 + i * 5, -7.0, 3.0, 5.0 + (i % 2) * 2.0), Color("8fa5cf"))

func _ogen() -> void:
	var o := Ogen.new()
	o.position = _punt("raam")
	o.z_index = r.wereld.ding("staart")["s"].z_index + 1
	r.wereld.toneel().add_child(o)
	r.hoor("piep", -12.0)
	await r.pauze(2.5)

func _vlok_op_de_bril() -> void:
	var d := _dier("das")
	var v := _plaat("vlok" if not _klok else "klokje#0", Draagt.waar(d, "oog") + Vector2(-4, -70), 3100, "op_de_bril")
	if not Hoofd.rust:
		var t := v.create_tween()
		t.tween_property(v, "position", Draagt.waar(d, "oog") + Vector2(-5, 2), 0.8)
		await t.finished
	r.hoor("tik")
	_dier("maatje").kijk_naar(d.position)
	await r.zeg("dag_lantaarn")
	r.hoor("zwiep", -6.0)
	r.doe("das", "wuif", 700)
	r.haal_weg("op_de_bril")
	await r.pauze(0.5)
	await r.zeg("o_dag_punt")

# ------------------------------------------------------------------ het sneeuwt klokken

func _het_tikt() -> void:
	r.stap("klokken")
	var k := _plaat("klokje#1", _dier("maatje").voet() + Vector2(-20, -160), 3100, "op_punt")
	if not Hoofd.rust:
		var naar := Draagt.waar(_dier("maatje"), "rug")
		var t := k.create_tween()
		t.tween_method(func(g: float) -> void: k.position = Vector2(naar.x + sin(g * 9.0) * 10.0 * (1.0 - g), lerpf(naar.y - 150.0, naar.y + 4.0, g)), 0.0, 1.0, 1.1)
		await t.finished
	r.hoor("klok_tik")
	r.doe("maatje", "schrik", 800)
	await r.zeg("het_sneeuwt_hard")
	r.haal_weg("op_punt")
	if not r.op_plek(): return
	_dier("das").houding = "sip"
	await r.zeg(["het_tikt_overal", "tik_op_zo_een"])
	await r.tik("klokken", ["hint_in_de_sneeuw"], "tik_op_zo_een")
	await r.lees_bord("klok", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg(["dus_tikt_het", "nu_een_zin"])
	await r.lees("de klok tikt.")
	if not r.op_plek(): return
	r.stap("bong")
	r.eigen["klokken"].snel = 2.2
	for i in 6:                                              # nu tikken ze allemaal tegelijk, in de maat, en hard
		r.hoor("klok_tik" if i % 2 else "tik", 4.0)
		r.wereld.beef(Vector2(0, 1), 0.08)
		await r.pauze(0.32)
	r.doe("das", "schrik", 900)
	_bong(2.0)
	await r.pauze(1.3)
	r.hoor("tingting", 2.0)
	r.wereld.deeltjes().strooi("ster", Vector2(135, 250), 16, 90.0)
	await r.pauze(1.5)
	if r.op_plek(): r.eigen["klokken"].snel = 1.0
	await r.zeg("hoe_laat_het_is")

# ------------------------------------------------------------------ klok -> vlok

func _vlok() -> void:
	if not r.op_plek(): return
	r.stap("ruil_v")
	await r.toon_bord("klok")
	await r.wissel_letter(0, "v", ["p", "m", "t", "z"], {"los": ["letter_hoort_niet", "begin_is_anders"], "vraag": "welke_begin", "vast": ["gevangen"], "bordje": "klokken", "moet": "vlok"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("vlok")
	r.borden["klokken"].zet("vlok")
	Geluid.lus("")                                           # midden in een tik
	_geen_klokken()
	r.hoor("glinster")
	r.wereld.deeltjes().strooi("sneeuw", Vector2(135, 200), 30, 120.0)
	await r.pauze(1.8)
	if not r.op_plek(): return
	_dier("das").houding = ""
	await r.zeg(["he_stil", "lees_wat_je_doet"])
	await r.lees("een vlok op mijn neus.")
	if not r.op_plek(): return
	r.borden["klokken"].hide()
	r.haal_weg("klokken")
	var v := _plaat("vlok", Vector2(_dier("speler").voet().x + 20, 150), 3100, "neusvlok")
	if v != null and not Hoofd.rust:
		var naar := Draagt.waar(_dier("speler"), "bek") + Vector2(1, -4)
		var t := v.create_tween()
		t.tween_method(func(g: float) -> void: v.position = Vector2(naar.x + sin(g * 10.0) * 16.0 * (1.0 - g), lerpf(150.0, naar.y, g)), 0.0, 1.0, 1.7)
		await t.finished
	await r.pauze(0.7)
	if not r.op_plek(): return
	r.haal_weg("neusvlok")
	r.hoor("nies", 3.0)
	r.doe("speler", "schrik", 600)
	r.wereld.beef(Vector2(1, 1), 0.5)
	r.wereld.deeltjes().strooi("sneeuw", Draagt.waar(_dier("speler"), "bek"), 12, 10.0)
	await r.pauze(0.7)
	for i in 4:                                              # en van die nies glijdt de sneeuw van de toren
		if r.op_plek(): r.wereld.deeltjes().strooi("sneeuw", Vector2(122, 70 + i * 34), 14, 34.0)
		r.hoor("schuif" if i == 0 else "sneeuwbal", -2.0)
		await r.pauze(0.25)
	if r.op_plek(): r.wereld.toon_ding("staart", true)
	r.hoor("plof")

func _geen_klokken() -> void:
	if not r.op_plek(): return
	_klok = false
	Geluid.lus("")
	r.wereld.toon_ding("klokken", false)
	r.wereld.toon_ding("vlokken", true)
	if r.borden.has("klokken"): r.borden["klokken"].zet("vlok")
	if r.eigen.has("klokken"):
		r.haal_weg("klokken")
		_plaat("vlok", _punt("klokje") - Vector2(0, 10), 0, "klokken")

# ------------------------------------------------------------------ een staart uit de toren

func _staart() -> void:
	if not r.op_plek(): return
	r.stap("staart")
	for n: String in ["klokken"]:
		r.haal_weg(n)
		if r.borden.has(n): r.borden[n].hide()
	r.hang_bordje("staart", "staart", _punt("bord_staart"))
	r.doe("maatje", "schrik", 800)
	for id: String in ["maatje", "das", "speler"]: if _dier(id) != null: _dier(id).kijk_naar(Vector2(150, 150), true)
	await r.zeg("wat_hangt_uit_de_toren")
	await r.tik("staart", ["hint_omhoog"], "wat_hangt_uit_de_toren")
	await r.lees_bord("staart", "wat_staat_er")
	await r.sluit_bord()
	if not r.op_plek(): return
	r.borden["staart"].hide()
	_dier("das").kijk_naar(Vector2(150, 60), true)
	await r.zeg(["zo_lang_als_een_trap", "wat_doet_kat"])
	var wat := await r.kies(["ik trek aan de staart.", "ik klim op de staart."])
	if not r.op_plek(): return
	await _ga("speler", _punt("trap"), 1)
	if not r.op_plek(): return
	if wat == 0: await _trek()
	else: await _klim()

func _trek() -> void:
	var s: Dictionary = r.wereld.ding("staart")
	for i in 3:
		if not r.op_plek(): return
		r.hoor("zwiep", -4.0)
		r.doe("speler", "wijs", 300)
		if not Hoofd.rust:
			s["bezig"] = true
			var t: Tween = s["s"].create_tween()
			t.tween_method(func(g: float) -> void: r.wereld.schuif_op(s, Vector2(0, sin(g * PI) * 7.0)), 0.0, 1.0, 0.34)
			await t.finished
			s["bezig"] = false
	await _oe("beest_oe", _punt("raam") + Vector2(20, -6))
	_bong()
	await r.pauze(0.7)
	if not r.op_plek(): return
	r.hoor("plof", 2.0)
	var hoop := Hoop.new()                                   # en al die sneeuw valt op Punt
	r.zet_erbij("hoop", hoop, _dier("maatje").voet() + Vector2(0, 6), Rect2(-26, -30, 52, 34), _dier("maatje").z_index + 1)
	r.wereld.deeltjes().strooi("sneeuw", _dier("maatje").voet() - Vector2(0, 20), 20, 26.0)
	await r.pauze(0.6)
	await r.zeg("niet_nog_een_keer")
	await r.pauze(0.3)
	r.hoor("sneeuwbal")
	r.haal_weg("hoop")
	if r.op_plek(): r.wereld.deeltjes().strooi("sneeuw", _dier("maatje").voet() - Vector2(0, 14), 16, 26.0)
	r.doe("maatje", "blij", 700)

## Een hoop sneeuw waar alleen een neus uit steekt.
class Hoop extends Node2D:
	func _draw() -> void:
		for q: Array in [[0.0, -8.0, 25.0, 12.0, Color("b7cbe2")], [0.0, -9.5, 24.0, 11.5, Color("f4f8fc")], [-7.0, -19.0, 14.0, 9.0, Color("f4f8fc")], [8.0, -16.0, 13.0, 9.0, Color("ffffff")]]:
			for y in range(-int(q[3]), int(q[3]) + 1):
				var b := roundf(q[2] * sqrt(maxf(0.0, 1.0 - y * y / (q[3] * q[3]))))
				draw_rect(Rect2(roundf(q[0] - b), roundf(q[1] + y), b * 2.0, 1), q[4])
		draw_rect(Rect2(14, -12, 7, 5), Color("f0d6bd"))
		draw_rect(Rect2(19, -13, 4, 4), Color("5b4744"))

## Drie treden omhoog; dan krult de staart om Kat heen, en zet hem zacht weer neer.
func _klim() -> void:
	var k := _dier("speler")
	var z := k.z_index
	k.z_index = r.wereld.ding("staart")["s"].z_index + 2
	var op := _punt("trap") - Vector2(0, 2)
	for i in 3:
		r.hoor("boing", -8.0 + i * 2.0)
		if not Hoofd.rust and is_instance_valid(k):
			var t := k.create_tween()
			t.tween_method(func(g: float) -> void: k.position = op.lerp(op - Vector2(0, 17), g) - Vector2(0, sin(g * PI) * 9.0), 0.0, 1.0, 0.36)
			await t.finished
		op -= Vector2(0, 17)
		await r.pauze(0.25)
	if not r.op_plek(): return
	r.doe("speler", "schrik", 700)
	await _oe("beest_oe_stil", _punt("raam") + Vector2(20, -6))
	if not Hoofd.rust and is_instance_valid(k):
		r.hoor("zwiep", -2.0)
		var naar := _thuis("speler")
		var t := k.create_tween()
		t.tween_method(func(g: float) -> void: k.position = op.lerp(naar, g) + Vector2(sin(g * PI) * 34.0, 0), 0.0, 1.0, 1.6).set_trans(Tween.TRANS_SINE)
		await t.finished
	if not r.op_plek() or not is_instance_valid(k): return
	k.z_index = z
	k.zet_neer(r.wereld.staplek("speler"))
	r.hoor("plof", -6.0)
	r.doe("speler", "blij", 900)
	await r.zeg("zet_je_netjes_terug")

# ------------------------------------------------------------------ de letter in de strik

func _strik() -> void:
	if not r.op_plek(): return
	r.stap("strik")
	r.hoor("zwiep")
	await _staart_omhoog(0, 16, 0.9)                          # hij gaat omhoog, en blijft halverwege hangen
	if not r.op_plek(): return
	var waar := _punt("strik")
	r.aanwijs["strik"] = Rect2(waar - Vector2(24, 16), Vector2(48, 32))
	r.hoor("glinster")
	r.wereld.deeltjes().strooi("ster", waar, 10, 20.0)
	await r.zeg("letter_in_de_strik")
	await r.tik("strik", [], "letter_in_de_strik")
	if not r.op_plek(): return
	await r.letter_mee("f", waar)
	await r.zeg(["letter_gaat_mee", "waar_hij_hoort"])
	if not r.op_plek(): return
	r.hoor("zwiep", -3.0)
	await _staart_omhoog(16, 84, 1.3)                         # en dan glijdt hij het raam in, met strik en al
	if r.op_plek(): r.wereld.toon_ding("staart", false)

## De staart gaat het raam in: van boven verdwijnen er zoveel rijen van het plaatje, en de rest schuift op.
func _staart_omhoog(van: int, naar: int, s: float) -> void:
	var d: Dictionary = r.wereld.ding("staart")
	if d.is_empty(): return
	var sp: Sprite2D = d["s"]
	var heel := Platen.ding("dorpsplein", "staart#0")
	d["bezig"] = true
	var knip := func(g: float) -> void:
		var n := mini(roundi(lerpf(van, naar, g)), int(heel.tex.region.size.y) - 1)      # nooit meer dan het plaatje hoog is
		var a := AtlasTexture.new()
		a.atlas = heel.tex.atlas
		a.region = Rect2(heel.tex.region.position + Vector2(0, n), heel.tex.region.size - Vector2(0, n))
		a.filter_clip = true
		sp.texture = a
		sp.offset = heel.schuif
	if Hoofd.rust: knip.call(1.0)
	else:
		var t := sp.create_tween()
		t.tween_method(knip, 0.0, 1.0, s).set_trans(Tween.TRANS_SINE)
		await t.finished

# ------------------------------------------------------------------ van ver roept iemand

func _van_ver() -> void:
	if not r.op_plek(): return
	r.stap("ver")
	if _dier("speler").position.distance_to(_thuis("speler")) > 30.0: _ga("speler", _thuis("speler"), 1)
	r.doe("maatje", "schrik", 800)
	r.doe("das", "schrik", 800)
	await r.zeg(["haal_mij_eraf_ver", "dat_komt_van_de_wei"])
	await r.pauze(0.6)
