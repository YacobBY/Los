# SPDX-License-Identifier: GPL-3.0-or-later
extends Winter
## Hoofdstukje 7. Das draagt een bil op zijn neus, want er viel een letter uit zijn bril. Met de bril op zie je dat de kuilen in de sneeuw geen kuilen zijn.
## Wat het kind leest: bil · bril · ik zet de bril op. · poot · de poot is groot. · kat wil mee. / kat wil weg.
## De punten van de plek staan in plekken/dorpsplein/dorpsplein.json.
func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dorpsplein")
	var delen: Array[Callable] = [_dag_lantaarn, _bil, _kuil, _poot, _mee_of_weg, _klokjes]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=2 begint bij de kuil
	await r.begin("dorpsplein", {"staplek": "speler"}, _zet_klaar)
	if van > 1 and r.op_plek(): _al_een_bril()
	if van > 2 and r.op_plek(): _zie_de_poot()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _zet_klaar() -> void:
	_plein(["soep", "staart", "klokken", "poten"])
	_zet("vos", "vos", _punt("vos_stoep"), 0)
	_zet("das", "das", _punt("das"), 0)
	Draagt.op(_dier("das"), "bil", "oog", Vector2(3, 3), 2)
	r.aanwijs["bil"] = Rect2(Draagt.waar(_dier("das"), "oog") - Vector2(16, 12), Vector2(32, 26))
	_plaat("kuil", _punt("kuil"), 2)
	for i in p["kuilen"].size(): _plaat("kuiltje", Vector2(p["kuilen"][i][0], p["kuilen"][i][1]), 2, "kuiltje%d" % i)
	r.aanwijs["afdrukken"] = Rect2(112, 190, 76, 90)
	_plaat("afdruk_punt", _punt("afdruk_punt"), 2)
	r.vondst("bil", func() -> Rect2: return r.aanwijs["bil"] if r.aanwijs.has("bil") else Rect2(), func() -> void:
		r.hoor("pfft")
		r.doe("das", "schrik", 500)
		await r.pauze(0.5)
		await r.zeg("dat_was_ik_niet"))
	r.vondst("lantaarn", "lantaarn", _sneeuw_van_de_lantaarn)
	r.vondst("afdruk_punt", "afdruk_punt", func() -> void:
		await _ga("maatje", _punt("afdruk_punt") + Vector2(2, 0), 3)
		r.hoor("plop")
		r.doe("maatje", "blij", 900)
		await r.zeg("die_is_van_mij")
		await _ga("maatje", _thuis("maatje"), 2))

var _bril := false
## De sneeuw glijdt van de kap van de lantaarn, op Das.
func _sneeuw_van_de_lantaarn() -> void:
	if _dier("das") == null: return
	r.hoor("schuif")
	var s := Regie.plaatje("winter", "vlok")
	s.z_index = 3100
	s.position = Vector2(246, 150)
	s.scale = Vector2(1.4, 1.0)
	r.wereld.toneel().add_child(s)
	await _vlieg(s, Draagt.waar(_dier("das"), "kop") - Vector2(0, 4), 0.5, 8.0)
	if is_instance_valid(s): s.queue_free()
	if not r.op_plek(): return
	r.hoor("plof")
	r.wereld.deeltjes().strooi("sneeuw", Draagt.waar(_dier("das"), "kop"), 14, 16.0)
	r.doe("das", "wuif", 900)                                # met de bril op buigt hij alleen
	if not _bril: await r.zeg("dank_je_vos")
	else: await r.pauze(0.8)

# ------------------------------------------------------------------ Das praat met een lantaarn

func _dag_lantaarn() -> void:
	r.stap("lantaarn")
	r.doe("das", "praat", 900)
	await r.zeg("wat_sta_je_stil")
	r.doe("vos", "juich", 1000)
	await r.zeg("ik_sta_hier")
	if not r.op_plek(): return
	_dier("das").draai(2)
	r.doe("das", "wuif", 900)
	await r.zeg("dag_vos_toren")
	if r.op_plek(): _dier("das").draai(3)

# ------------------------------------------------------------------ bil -> bril

func _bil() -> void:
	if not r.op_plek(): return
	r.stap("bil")
	_dier("das").draai(3)
	r.aanwijs["bil"] = Rect2(Draagt.waar(_dier("das"), "oog") - Vector2(16, 12), Vector2(32, 26))
	r.hang_bordje("bil", "bil", _punt("bord_bil"))
	await r.zeg("tik_op_zijn_neus")
	await r.tik("bil", ["hint_bij_de_lantaarn"], "tik_op_zijn_neus")
	await r.lees_bord("bil", "wat_staat_er")
	await r.zeg(["er_staat_bil", "pardon"])
	if not r.op_plek(): return
	r.doe("vos", "juich", 1600)
	r.hoor("giechel")
	await r.zeg("zo_zacht_zat")
	await r.sluit_bord()
	if not r.op_plek(): return
	r.borden["bil"].hide()
	await _ga("das", _punt("das_bord"), 3)                   # en dan loopt hij tegen het aanplakbord
	if not r.op_plek(): return
	r.hoor("bonk")
	r.eigen["bord1"].schud()
	r.wereld.beef(Vector2(1, 0), 0.3)
	r.wereld.deeltjes().strooi("sneeuw", Vector2(66, 226), 10, 20.0)
	r.doe("das", "schrik", 700)
	await r.pauze(0.5)
	await r.zeg("pardon_mevrouw")
	r.stap("ruil_r")
	await r.toon_bord("bil")
	await r.schuif_open(1, "hier_zit_een_gat")
	await r.vul_letter(1, "r", ["n", "k", "s", "f"], {"moet": "bril", "vast": ["gevangen"]})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("bril")
	var d := _dier("das")
	r.hoor("poef")
	r.wereld.deeltjes().strooi("ster", Draagt.waar(d, "oog"), 12, 16.0)
	r.hoor("plop")
	_al_een_bril()
	_dier("das").draai(0)
	for i in 3:
		r.doe("das", "knipper", 160)
		await r.pauze(0.3)
	r.doe("das", "blij", 1100)
	await r.zeg("dag_kat_dag_punt")
	if not r.op_plek(): return
	_dier("das").kijk_naar(Vector2(246, 180), true)
	await r.pauze(0.9)
	await r.zeg("jij_bent_een_lantaarn")
	await r.pauze(0.8)

func _al_een_bril() -> void:
	if not r.op_plek(): return
	_bril = true
	var d := _dier("das")
	Draagt.af(d, "bil")
	Draagt.op(d, "bril", "oog", Vector2(0, 1), 2)
	r.aanwijs.erase("bil")
	r.vondst("bil")
	r.aanwijs["bril"] = Rect2(Draagt.waar(d, "oog") - Vector2(18, 10), Vector2(36, 22))
	if r.borden.has("bil"): r.borden["bil"].hide()
	if d.position.distance_to(_punt("das")) < 4.0: _zet_das_midden()

func _zet_das_midden() -> void:
	_zet("das", "das", _punt("das_midden"), 3)
	Draagt.op(_dier("das"), "bril", "oog", Vector2(0, 1), 2)

# ------------------------------------------------------------------ Kat staat in een kuil, en door de bril zie je wat het is

func _kuil() -> void:
	if not r.op_plek(): return
	r.stap("kuil")
	await _ga("das", _punt("das_midden"), 3)
	_ga("maatje", Vector2(188, 336), 3)
	await _ga("speler", _punt("kuil") - Vector2(0, 16), 0)
	if not r.op_plek(): return
	r.doe("das", "sip", 1000)
	await r.zeg(["waar_sta_jij_in", "in_een_kuil"])
	r.doe("das", "wijs", 1000)
	await r.zeg(["kijk_door_mijn_bril", "lees_wat_je_doet"])
	await r.lees("ik zet de bril op.")
	if not r.op_plek(): return
	r.stap("glazen")
	await _door_de_glazen()

## Alles wordt donker, op twee ronde glazen na; die glijden van Kat naar de toren. En overal waar een kuil was staan nu tenen.
class Glazen extends Control:
	var midden := Vector2.ZERO
	var straal := 0.0
	var donker := 0.0
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		if straal < 2.0: return
		var kleur := Color(0.16, 0.13, 0.22, 0.86 * donker)
		var ver := straal * 0.74                                 # de glazen staan dicht bij elkaar: waar het om gaat zie je door allebei
		var l := midden - Vector2(ver, 0)
		var q := midden + Vector2(ver, 0)
		var stap := 3.0
		var y := 0.0
		while y < size.y:                                        # per strook: donker, glas, donker
			var dy := absf(y + stap * 0.5 - midden.y)
			var h := sqrt(maxf(0.0, straal * straal - dy * dy))
			if h <= 0.0: draw_rect(Rect2(0, y, size.x, stap), kleur)
			else:
				draw_rect(Rect2(0, y, maxf(0.0, l.x - h), stap), kleur)
				draw_rect(Rect2(l.x + h, y, maxf(0.0, (q.x - h) - (l.x + h)), stap), kleur)
				draw_rect(Rect2(q.x + h, y, maxf(0.0, size.x - q.x - h), stap), kleur)
			y += stap
		var knik := acos(clampf(ver / straal, -1.0, 1.0))        # het montuur loopt om de twee glazen samen heen
		for c: Array in [[l, knik, TAU - knik], [q, PI + knik, PI + TAU - knik]]:
			draw_circle(c[0], straal, Color(0.8, 0.93, 1.0, 0.07))
			draw_arc(c[0], straal + 5.0, c[1], c[2], 72, Color("8a6038"), 15.0)
			draw_arc(c[0], straal + 4.0, c[1], c[2], 72, Color("edb952"), 10.0)
			draw_arc(c[0], straal - 13.0, -2.5 if c[0] == l else -1.4, -1.75 if c[0] == l else -0.65, 12, Color(1, 1, 1, 0.7), 6.0)

func _door_de_glazen() -> void:
	if not r.op_plek(): return
	r.hoor("tover", -4.0)
	if Hoofd.rust:
		_zie_de_poot()
		return
	var g := Glazen.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.wereld.hang_op(g)
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var s: float = r.wereld.maat()
	var straal := 50.0 * s                                     # hij past er helemaal in, ook van onderen: anders is het een hartje
	var hier: Vector2 = r.wereld.op_scherm(_punt("kuil") - Vector2(-4, 42))
	hier.y = minf(hier.y, r.paneel.position.y - straal - 10.0)
	var daar: Vector2 = r.wereld.op_scherm(Vector2(144, 226))
	g.midden = hier
	var t := g.create_tween()
	t.tween_property(g, "straal", straal, 0.7).from(20.0 * s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(g, "donker", 1.0, 0.5)
	t.tween_callback(func() -> void:
		r.hoor("ster")
		_zie_de_poot())
	t.tween_interval(1.5)
	t.tween_callback(func() -> void: r.hoor("zwiep", -6.0))
	t.tween_property(g, "midden", daar, 1.5).set_trans(Tween.TRANS_SINE)
	t.tween_interval(1.2)
	t.tween_property(g, "midden", hier, 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.4)
	t.tween_property(g, "straal", 420.0 * s, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(g, "donker", 0.0, 0.6)
	await t.finished
	if is_instance_valid(g): g.queue_free()

## De kuilen krijgen tenen: het zijn afdrukken, en ze lopen naar de toren.
func _zie_de_poot() -> void:
	if not r.op_plek(): return
	r.haal_weg("kuil")
	_plaat("afdruk", _punt("kuil"), 2, "kuil")
	r.eigen["kuil"].set_meta("vlak", Rect2(-60, -74, 120, 76))
	for i in p["kuilen"].size(): _plaat("afdrukje", Vector2(p["kuilen"][i][0], p["kuilen"][i][1]), 2, "kuiltje%d" % i)
	r.hang_bordje("poot", "poot", _punt("bord_poot"))

# ------------------------------------------------------------------ een poot zo groot als een bad

func _poot() -> void:
	if not r.op_plek(): return
	r.stap("poot")
	r.doe("maatje", "schrik", 900)
	await r.zeg("dat_is_geen_kuil")
	await r.tik("kuil", ["hint_waar_kat_staat"], "tik_op_de_kuil")
	await r.lees_bord("poot", "wat_staat_er")
	await r.sluit_bord()
	await r.zeg("nu_een_zin")
	await r.lees("de poot is groot.")
	if not r.op_plek(): return
	r.borden["poot"].hide()
	r.hoor("plof")
	_zet("speler", "poes@speler", _punt("kuil") + Vector2(-20, -16), 0, "lig")      # hij gaat er languit in liggen, en het past
	await r.pauze(0.9)
	await _ga("vos", [Vector2(176, 250), _punt("kuil") + Vector2(28, -12)], 3)
	if not r.op_plek(): return
	r.hoor("plof")
	_dier("vos").houding = "lig"
	await r.zeg("hier_kunnen_we_in_wonen")
	if not r.op_plek(): return
	r.doe("das", "wijs", 1400)
	await r.zeg("ze_lopen_naar_de_toren")

# ------------------------------------------------------------------ mee of weg

func _mee_of_weg() -> void:
	if not r.op_plek(): return
	r.stap("mee")
	_dier("speler").houding = ""
	_dier("vos").houding = ""
	await _ga("vos", [Vector2(176, 250), _punt("vos_stoep")], 0)
	await r.zeg(["ik_blijf_hier", "en_kat_lees_maar"])
	var wat := await r.kies(["kat wil mee.", "kat wil weg."])
	if not r.op_plek(): return
	if wat == 0:
		for q: Array in p["kuilen"].slice(0, 3):                 # van afdruk naar afdruk
			r.hoor("boing", -6.0)
			await _spring("speler", Vector2(q[0], q[1]) - Vector2(0, 2))
		_ga("maatje", [Vector2(120, 300), _punt("punt_toren")], 1)
		if _dier("maatje") != null: _dier("maatje").tempo(1.3)
		await r.zeg("ik_loop_achteraan")
		await _ga("das", [Vector2(150, 290), _punt("bij_toren")], 1)
	else:
		await _ga("speler", _punt("das_midden") + Vector2(18, -6), 3)
		await r.zeg("goed_idee")
		await _ga("das", _punt("das_midden") + Vector2(34, -10), 3)
		await _ga("maatje", [Vector2(128, 300), Vector2(150, 268)], 0)
		await r.zeg("kom_nou")
		_ga("speler", [Vector2(160, 300), _punt("kat_toren")], 1)
		_ga("das", [Vector2(170, 306), _punt("bij_toren")], 1)
		await _ga("maatje", _punt("punt_toren"), 1)
		await r.pauze(0.8)
	await _ga("speler", _punt("kat_toren"), 0)

## Een sprong, in een boog.
func _spring(id: String, naar: Vector2) -> void:
	var n := _dier(id)
	if n == null: return
	n.draai(n.richting(naar - n.voet(), n.kijkt))
	if not Hoofd.rust:
		var van: Vector2 = n.position
		var t := n.create_tween()
		t.tween_method(func(g: float) -> void: n.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 22.0), 0.0, 1.0, 0.42)
		await t.finished
	if not is_instance_valid(n) or not r.op_plek(): return
	n.zet_neer(_voxel(naar))
	r.wereld.deeltjes().strooi("sneeuw", naar, 6, 12.0)

# ------------------------------------------------------------------ bij de toren: het sneeuwt, maar het tikt

func _klokjes() -> void:
	if not r.op_plek(): return
	r.stap("toren")
	if _dier("das").position.distance_to(_punt("bij_toren")) > 30.0: _zet("das", "das", _punt("bij_toren"), 0)
	if _dier("das").lijf().get_node_or_null("bril") == null: Draagt.op(_dier("das"), "bril", "oog", Vector2(0, 1), 2)
	_dier("das").draai(0)
	for i in 4:
		var k := Regie.plaatje("winter", "klokje#%d" % (i % 4))
		k.z_index = 3100
		k.position = Vector2(126 + [6, -60, 62, -20][i], -20)
		r.wereld.toneel().add_child(k)
		var naar := Draagt.waar(_dier("das"), "oog") + Vector2(0, 6) if i == 0 else Vector2([0, 78, 178, 150][i], [0, 262, 268, 290][i])
		_laat_vallen(k, naar, i == 0)
		await r.pauze(0.9 if i == 0 else 0.35)
		if not r.op_plek(): return
		r.hoor("tik" if i == 0 else "klok_tik")
		if i == 0: r.doe("das", "schrik", 700)
	Geluid.lus("tikken")
	await r.pauze(0.7)
	await r.zeg("het_sneeuwt_maar_het_tikt")
	await r.pauze(1.0)
	Geluid.lus("")

func _laat_vallen(k: Sprite2D, naar: Vector2, kaatst: bool) -> void:
	if not Hoofd.rust:
		var van := k.position
		var t := k.create_tween()
		t.tween_method(func(g: float) -> void:
			k.position = Vector2(lerpf(van.x, naar.x, g) + sin(g * 9.0) * 8.0 * (1.0 - g), lerpf(van.y, naar.y, g))
			k.rotation = sin(g * 9.0) * 0.3 * (1.0 - g), 0.0, 1.0, 0.9)
		if kaatst: t.tween_method(func(g: float) -> void: k.position = naar + Vector2(30.0 * g, 46.0 * g * g - 26.0 * sin(g * PI)), 0.0, 1.0, 0.6)
		await t.finished
	if is_instance_valid(k) and r.op_plek(): r.wereld.deeltjes().strooi("sneeuw", k.position, 6, 10.0)
