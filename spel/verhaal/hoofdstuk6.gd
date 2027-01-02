# SPDX-License-Identifier: GPL-3.0-or-later
extends Winter
## Hoofdstukje 6, het begin van verhaal 2 (winter). Op het plein staat Vos tot zijn enkels in een plas soep, want op het bordje van de stoep viel een letter tussenuit.
## Wat het kind leest: een beest op het plein. · soep · kok · vos eet met een pen. / vos eet uit een pan. · ik eet soep. · de soep is op. · stoep
## De punten van de plek staan in plekken/dorpsplein/dorpsplein.json.
const KAR := Vector2(52, 62)            ## waar de kar staat, vanaf de voet van Koe

func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dorpsplein")
	var delen: Array[Callable] = [_post, _vos_roept, _soep, _koe_komt, _opeten, _stoep, _das]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=2 begint bij het bordje soep
	await r.begin("dorpsplein", {"staplek": "speler"}, _zet_klaar)
	if van > 2 and van <= 5 and r.op_plek() and r.borden.has("soep"): r.borden["soep"].zet("s  oep")      # wie terugkomt na het gat ziet het gat ook weer op het bordje, net als toen hij wegging (schuif_open)
	if van > 3 and r.op_plek(): _koe_staat_er()
	if van > 4 and r.op_plek(): _leeg()
	if van > 5 and r.op_plek(): _al_een_stoep()
	await r.speel_delen(delen, van)
	await r.klaar()

func _zet_klaar() -> void:
	_plein(["stoep", "staart", "klokken", "poten"])
	_zet("vos", "vos", _punt("vos"), 3)
	_enkels(true)
	r.hang_bordje("soep", "soep", _punt("bord_soep"))
	var w := _plaat("wortel", _punt("soep_van"))
	w.set_script(Drijver)
	w.leg(_punt("soep_van"), _punt("soep_tot"), _dier("vos").z_index - 1)
	r.vondst("wortel", "wortel", _wortel_duikt)
	r.vondst("blad", "bord1", _lees_het_blad, true)

# ------------------------------------------------------------------ wat er in de soep drijft, en wie erin staat

## Een wortel die langzaam heen en weer drijft over de plas.
class Drijver extends Sprite2D:
	var van := Vector2.ZERO
	var tot_ := Vector2.ZERO
	var g := 0.1
	var kant := 1.0
	var stil := false
	var _t := 0.0
	func leg(a: Vector2, b: Vector2, z: int) -> void:
		van = a
		tot_ = b
		z_index = z
		set_process(true)
	func _process(delta: float) -> void:
		_t += delta
		if not stil and not Hoofd.rust: g += kant * delta * 0.05
		if g > 0.97 or g < 0.03: kant = -1.0 if g > 0.5 else 1.0
		g = clampf(g, 0.0, 1.0)
		flip_h = kant > 0.0
		position = (van.lerp(tot_, g) + Vector2(0, sin(_t * 2.3) * 1.2 if not stil and not Hoofd.rust else 0.0)).round()

## De soep staat hem tot zijn enkels: een randje soep over zijn poten heen, met een kring eromheen.
class Randje extends Node2D:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var k := 1.5 * sin(_t * 2.0) if not Hoofd.rust else 0.0
		for q: Array in [[27.0 + k, 9.0, Color("fbdf9f")], [25.0 + k, 7.6, Color("efae5d")], [23.0, 6.6, Color("f4bc68")]]:
			for y in range(-int(q[1]), int(q[1]) + 1):
				var b := roundf(q[0] * sqrt(maxf(0.0, 1.0 - y * y / (q[1] * q[1]))))
				draw_rect(Rect2(-b, y, b * 2.0, 1), q[2])

func _enkels(ja: bool) -> void:
	r.haal_weg("enkels")
	if not ja or _dier("vos") == null: return
	r.zet_erbij("enkels", Randje.new(), _dier("vos").voet() + Vector2(2, 6), Rect2(-27, -9, 54, 18), _dier("vos").z_index + 1)

## Elke tik duikt hij onder, en komt ergens anders weer boven. Na drie keer zit hij achter het oor van Vos.
var _keren := 0
func _wortel_duikt() -> void:
	var w: Sprite2D = r.eigen["wortel"]
	_keren += 1
	r.hoor("blub")
	r.wereld.deeltjes().strooi("druppel", w.position, 6, 8.0)
	w.hide()
	w.stil = true
	await r.pauze(0.7)
	if not r.op_plek(): return
	if _keren >= 3 and _dier("vos") != null:
		r.vondst("wortel")
		r.haal_weg("wortel")
		r.hoor("plop")
		Draagt.op(_dier("vos"), "wortel_op", "oor", Vector2(3, 9), -1)
		r.doe("vos", "schrik", 900)
		await r.pauze(0.9)
		return
	w.g = fmod(w.g + 0.43, 0.94) + 0.03
	w.stil = false
	w.show()
	r.hoor("plop")
	await r.pauze(0.4)

## Het vel op het aanplakbord, van dichtbij.
func _lees_het_blad() -> void:
	await r.toon_blad("een", "beest", "op het plein.")
	await r.lees("een beest op het plein.")
	await r.sluit_bord()
	await r.zeg("daar_hangt_hij_ook")

# ------------------------------------------------------------------ er komt post aanwaaien

func _post() -> void:
	r.stap("post")
	r.hoor("windvlaag")
	r.wereld.waai(0.5)
	var k := _plaat("kaart", Vector2(40, 40), 3100)
	if k != null and not Hoofd.rust:
		var naar := Draagt.waar(_dier("maatje"), "rug")
		var t := k.create_tween()
		t.tween_method(func(g: float) -> void:
			k.position = Vector2(lerpf(20.0, naar.x, g) + sin(g * 15.0) * 24.0 * (1.0 - g), lerpf(30.0, naar.y, g))
			k.rotation = sin(g * 15.0 + 1.2) * 0.5 * (1.0 - g), 0.0, 1.0, 2.2)
		await t.finished
	if not r.op_plek(): return
	r.hoor("papier")
	r.haal_weg("kaart")
	Draagt.op(_dier("maatje"), "kaart", "rug", Vector2(0, 3), 2)
	r.aanwijs["kaart"] = Rect2(Draagt.waar(_dier("maatje"), "rug") - Vector2(13, 20), Vector2(26, 24))
	r.doe("maatje", "schrik", 900)
	await r.zeg("post_op_mijn_rug")
	if not r.op_plek(): return
	r.doe("speler", "wijs", 900)
	Draagt.af(_dier("maatje"), "kaart")
	var s := _plaat("kaart", r.aanwijs["kaart"].get_center() + Vector2(0, 8), 3100)
	r.hoor("zwiep", -6.0)
	await _vlieg(s, _dier("speler").voet() + Vector2(20, -10), 0.5, 26.0)
	await r.zeg("lees_jij_hem_voor")
	r.haal_weg("kaart")
	await r.lees("een beest op het plein.")
	r.stap("geen_beest")
	r.doe("maatje", "schrik", 1000)
	await r.zeg("een_beest_hier")
	_rondkijken("maatje")
	await r.zeg("ik_zie_geen_beest")

func _rondkijken(id: String) -> void:
	for k: int in [3, 0, 3, 0]:
		if _dier(id) == null: return
		_dier(id).draai(k)
		await r.pauze(0.6)

# ------------------------------------------------------------------ Vos zakte door de stoep

func _vos_roept() -> void:
	if not r.op_plek(): return
	r.stap("vos")
	r.doe("vos", "juich", 1400)
	await r.zeg("mijn_poten_zijn_warm")
	await r.tik("vos", ["hint_bij_de_huizen"], "tik_op_vos")

func _soep() -> void:
	if not r.op_plek(): return
	r.stap("soep")
	r.doe("vos", "sip", 900)
	await r.zeg("ik_zakte_erin")
	if r.eigen.has("wortel"): r.eigen["wortel"].g = 0.62                # hij drijft net langs zijn poot
	await r.zeg("er_zwemt_een_wortel")
	r.aanwijs["soep"] = Rect2(138, 170, 126, 74)             # Vos staat erin en het bord ervoor: alles wat bij de plas hoort is raak
	await r.zeg("tik_op_de_plas")
	await r.tik("soep", ["hint_waar_vos_staat"], "tik_op_de_plas")
	r.aanwijs.erase("soep")
	await r.lees_bord("soep", "wat_staat_er")
	await r.zeg(["dus_is_het_soep", "gisteren_een_stoep"])
	r.stap("gat")
	await r.schuif_open(1, ["hier_zit_een_gat", "letter_uit_gevallen"], "soep")
	await r.pauze(0.4)
	await r.sluit_bord()
	_naar_huis()                                             # opzij, want daar komt iemand aan

# ------------------------------------------------------------------ de kok, met haar kar en haar lepel

func _maak_kar(px: Vector2) -> void:
	for n: String in ["kar", "karpan", "karpen"]: _plaat(n, px)
	_kar_op(px)

func _koe_staat_er() -> void:
	_koe(_punt("koe"), 0)
	_maak_kar(_punt("koe") + KAR)
	_koks_bordje()

func _koks_bordje() -> void:
	r.hang_bordje("koe", "kok", _punt("bord_kok")).spat = 0
	r.vondst("koksbordje", func() -> Rect2: return r.borden["koe"].vlak(), func() -> void:
		await _bordje_draait()
		await r.zeg("ja_ja"))

func _koe_komt() -> void:
	if not r.op_plek(): return
	r.stap("koe")
	_koe(Vector2(-70, _punt("koe").y), 0)
	_maak_kar(Vector2(-70, _punt("koe").y) + KAR)
	await _rij_kar(_punt("koe"), KAR, 0)
	if not r.op_plek(): return
	Draagt.op(_dier("koe"), "lepel", "bek", Vector2(4, 16), 2)
	for i in 3:
		r.hoor("lepel_tinkt")
		r.doe("koe", "wijs", 260)
		await r.pauze(0.34)
	r.doe("vos", "schrik", 700)
	await r.zeg(["af_blijven", "en_wie_ben_jij"])
	if not r.op_plek(): return
	_koks_bordje()
	r.borden["koe"].schud()
	r.hoor("lepel_tinkt")
	await r.tik("koe", [], "en_wie_ben_jij")
	await r.lees_bord("kok")
	await r.sluit_bord()
	if not r.op_plek(): return
	_naar_huis()
	r.stap("kok")
	r.hoor("windvlaag")
	r.wereld.waai(0.8)
	await _bordje_draait()
	await r.zeg("he")
	await r.pauze(0.7)
	r.doe("koe", "praat", 700)
	await r.zeg("ik_merk_niks")

## De letters van het bordje rollen langzaam over elkaar: de laatste komt vooraan. Er staat weer kok; alleen de spat soep zit nu aan de andere kant.
func _bordje_draait() -> void:
	if not r.op_plek(): return
	var b: NaamBord = r.borden["koe"]
	r.hoor("zwiep")
	if not Hoofd.rust:
		var t := b.create_tween()
		t.tween_property(b, "rol", 1.0, 2.2).from(0.0).set_trans(Tween.TRANS_SINE)
		await t.finished
	if not is_instance_valid(b): return
	b.spat = 2 - b.spat
	b.rol = 0.0
	r.hoor("bord_neer")

# ------------------------------------------------------------------ soep gooi je niet weg

func _opeten() -> void:
	if not r.op_plek(): return
	r.stap("eten")
	await r.zeg(["eerst_opeten", "ik_heb_geen_lepel"])
	if not r.op_plek(): return
	r.hang_bordje("karpan", "pan", Vector2.ZERO)
	r.hang_bordje("karpen", "pen", Vector2.ZERO)
	_kar_op(_punt("koe") + KAR)
	r.hoor("bord_neer")
	await r.zeg(["waar_eet_vos_mee", "wat_je_leest_gebeurt"])
	var waar := await r.kies(["vos eet met een pen.", "vos eet uit een pan."])
	if not r.op_plek(): return
	await _vos_eet("karpen" if waar == 0 else "karpan")
	if not r.op_plek(): return
	r.stap("lepel")
	await _ga("speler", _punt("kat_soep"), 1)
	if not r.op_plek(): return
	Draagt.af(_dier("koe"), "lepel")
	var l := _plaat("lepel", _dier("koe").voet() + Vector2(34, 0), 3100)
	r.hoor("zwiep", -4.0)
	await _vlieg(l, _dier("speler").voet() + Vector2(14, 4), 0.5, 26.0)
	r.haal_weg("lepel")
	if not r.op_plek(): return
	_dier("speler").draai(0)
	Draagt.op(_dier("speler"), "lepel", "bek", Vector2(4, 12), 2)
	await r.zeg("lees_wat_je_doet")
	await r.lees("ik eet soep.")
	if not r.op_plek(): return
	_zakt()
	for i in 2:
		r.hoor("slurp", -3.0)
		r.doe("speler", "blij", 700)
		await r.pauze(0.9)
	await r.zeg("is_het_op")
	await r.lees("de soep is op.")
	if not r.op_plek(): return
	r.hoor("slurp", 2.0)
	r.doe("vos", "blij", 900)
	await r.pauze(0.8)
	_leeg()
	r.hoor("plop")
	await r.pauze(0.5)
	r.doe("koe", "blij", 900)
	await r.zeg("nu_mag_het")
	r.vondst("koksbordje")
	for b: String in ["koe", "karpan", "karpen"]: if r.borden.has(b): r.borden[b].hide()
	if not r.op_plek(): return
	_dier("koe").draai(3)
	_ga("speler", _thuis("speler"), 1)
	Draagt.af(_dier("speler"), "lepel")
	await _rij_kar(Vector2(-80, _punt("koe").y), KAR, 3)
	_ruim_koe_op()
	r.doe("vos", "tril", 1400)
	await r.zeg("geen_soep_geen_stoep")

func _ruim_koe_op() -> void:
	if not r.op_plek(): return
	r.wereld.haal_weg("koe")
	for n: String in ["kar", "karpan", "karpen"]: r.haal_weg(n)

## Vos slurpt door de pen, of hij schept met de hele pan.
func _vos_eet(waarmee: String) -> void:
	var v := _dier("vos")
	if v == null: return
	var s: Sprite2D = r.eigen[waarmee]
	r.borden["karpan"].hide()
	r.borden["karpen"].hide()
	r.hoor("zwiep", -4.0)
	s.z_index = 3100
	await _vlieg(s, Draagt.waar(v, "bek") + Vector2(-14, 6), 0.6, 34.0)
	r.haal_weg(waarmee)
	if not r.op_plek(): return
	Draagt.op(v, waarmee, "bek", Vector2(6, 9), 2)
	r.aanwijs["pen" if waarmee == "karpen" else "pan"] = Rect2(Draagt.waar(v, "bek") - Vector2(16, 12), Vector2(32, 26))
	for i in 3:
		r.hoor("slurp" if waarmee == "karpen" else "hap", -3.0)
		r.doe("vos", "blij" if waarmee == "karpan" else "praat", 600)
		r.wereld.deeltjes().strooi("kruimel", Draagt.waar(v, "bek"), 5, 8.0)
		await r.pauze(0.75)
	if not r.op_plek(): return
	Draagt.af(v, waarmee)
	if waarmee == "karpen": Draagt.op(v, "inkt", "bek", Vector2(-1, 1), 2)
	else:
		r.hoor("plonsje")
		Draagt.op(v, "spat", "kop", Vector2(0, 4), 2)
	await r.zeg("smaakt_naar_inkt" if waarmee == "karpen" else "zo_gaat_het_vlug")

## De plas zakt: je ziet de rand al.
func _zakt() -> void:
	if not r.op_plek(): return
	var s: Sprite2D = r.wereld.ding("soep")["s"]
	_plaat("soep_laag", s.position, s.z_index)
	r.wereld.toon_ding("soep", false)

func _leeg() -> void:
	if not r.op_plek(): return
	var s: Sprite2D = r.wereld.ding("soep")["s"]
	r.haal_weg("soep_laag")
	_plaat("geul", s.position, s.z_index)
	r.wereld.toon_ding("soep", false)
	_enkels(false)
	if r.eigen.has("wortel"):                                # er ligt nog een wortel
		r.eigen["wortel"].stil = true
		r.eigen["wortel"].g = 0.34
	r.vondst("wortel")

# ------------------------------------------------------------------ soep -> stoep

func _stoep() -> void:
	if not r.op_plek(): return
	r.stap("ruil_t")
	await r.toon_bord("soep")
	await r.schuif_open(1, [], "soep")
	await r.vul_letter(1, "t", ["k", "m", "r", "f"], {"moet": "stoep"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("stoep")
	r.borden["soep"].zet("stoep")
	r.hoor("krak")
	r.wereld.beef(Vector2(0, 1), 0.4)
	for i in 5: r.wereld.deeltjes().strooi("stof", _punt("soep_van").lerp(_punt("soep_tot"), i / 4.0), 7, 12.0)
	await r.pauze(0.25)
	_al_een_stoep()
	r.hoor("ster")
	for i in 4:
		r.hoor("klik", -4.0)
		await r.pauze(0.16)
	r.doe("maatje", "juich", 1000)
	await r.zeg("weer_een_stoep")
	r.doe("vos", "blij", 1000)
	await r.zeg("zo_hoort_het")

func _al_een_stoep() -> void:
	if not r.op_plek(): return
	r.haal_weg("geul")
	r.haal_weg("wortel")
	r.wereld.toon_ding("soep", false)
	r.wereld.toon_ding("stoep", true)
	_enkels(false)
	r.borden["soep"].zet("stoep")
	r.borden["soep"].position = _punt("bord_stoep")
	_zet("vos", "vos", _punt("vos"), 3)

# ------------------------------------------------------------------ Das komt eraan, en er zit iets op zijn neus

func _das() -> void:
	if not r.op_plek(): return
	r.stap("das")
	r.borden["soep"].hide()
	await _ga("vos", _punt("stoep_vos"), 0)
	_zet("das", "das", Vector2(300, _punt("das").y), 3)
	Draagt.op(_dier("das"), "bil", "oog", Vector2(3, 3), 2)
	await _ga("das", _punt("das"), 0)
	if not r.op_plek(): return
	r.doe("das", "wuif", 900)
	await r.zeg("goedemorgen_lantaarn")
	if not r.op_plek(): return
	r.stap("neus")
	_dier("das").draai(3)                                    # nu kijkt hij naar ons, en zie je het
	r.dichtbij(Draagt.waar(_dier("das"), "oog"))
	r.doe("maatje", "schrik", 900)
	await r.zeg("wat_zit_er_op_je_neus")
	await r.pauze(0.9)
