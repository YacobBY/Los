# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 4. De tuin: in de vijver zwemt een vis met de hoed van Vos, en in het bloembed groeit een doos. Als het donker wordt kraait er iets in de lucht.
## Wat het kind leest: vis · vos · kat zit in de doos. / vos zit in de doos. · doos · roos · de roos is van vos.
## De punten van de plek staan in plekken/dorpstuin/dorpstuin.json.
var r: Regie
var p := {}

func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("dorpstuin")
	var delen: Array[Callable] = [_vis_en_vos, _doos_en_roos, _avond]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=1 begint bij de doos
	await r.begin("dorpstuin", {"staplek": "speler"}, _zet_klaar)
	if van > 0 and r.op_plek():
		r.wereld.toon_ding("vis", false)
		r.borden["vis"].hide()
		r.wereld.zet_dier({"id": "vos", "plaat": "vos", "staplek": "vos"})
	if van > 1 and r.op_plek(): _al_een_roos()
	for d in delen.slice(van): await d.call()
	await r.klaar()

func _punt(naam: String) -> Vector2: return Vector2(p[naam][0], p[naam][1])

func _zet_klaar() -> void:
	Geluid.sfeer("water")
	for d: String in p.get("weg", []): r.wereld.toon_ding(d, false)
	r.hang_bordje("vis", "vis", _punt("bord_vis"))
	r.hang_bordje("doos", "doos", _punt("bord_doos"))

func _al_een_roos() -> void:
	r.wereld.toon_ding("doos", false)
	r.wereld.toon_ding("roos", true)
	r.borden["doos"].zet("roos")
	r.borden["doos"].position = _punt("bord_roos")

# ------------------------------------------------------------------ vis -> vos

func _vis_en_vos() -> void:
	r.stap("vis")
	r.hoor("plons")
	await r.zeg(["hier_in_het_water", "vis_met_een_hoed"])
	await r.tik("vis", ["hint_in_de_vijver", "tik_op_de_vis"], "tik_op_de_vis")
	await r.lees_bord("vis", "wat_staat_er")
	r.stap("ruil_o")
	await r.wissel_letter(1, "o", ["a", "e", "u", "ee"], {"los": ["letter_hoort_niet", "nu_in_het_midden"], "vraag": "welke_midden", "vast": ["gevangen"], "bordje": "vis"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("vos")
	r.borden["vis"].zet("vos")
	await r.wordt("vis", "vos")                             # waar de vis was: kringen in het water
	if not r.op_plek(): return
	r.hoor("plons", 3.0)
	r.wereld.zet_dier({"id": "vos", "plaat": "vos", "staplek": "vos"})
	var bij: Vector2 = r.wereld.dier("vos").voet()
	for i in 3: r.wereld.deeltjes().strooi("druppel", bij - Vector2(0, 20.0 + i * 8.0), 10, 22.0)
	r.borden["vis"].position = _punt("bord_vos")
	r.doe("vos", "schrik", 700)
	await r.pauze(0.7)
	r.doe("vos", "tril", 1000)
	r.hoor("druppel")
	await r.zeg(["ik_was_een_vis", "vlieg_gegeten"])
	if r.op_plek(): r.borden["vis"].hide()

# ------------------------------------------------------------------ een doos tussen de bloemen, en wie erin gaat zitten

func _doos_en_roos() -> void:
	if not r.op_plek(): return
	r.stap("doos")
	await r.zeg(["ik_zocht_een_roos", "tussen_de_bloemen"])
	var wie := await r.kies(["kat zit in de doos.", "vos zit in de doos."], "wie_past_erin")
	if not r.op_plek(): return
	var id := "speler" if wie == 0 else "vos"
	await r.loop(id, "doos")
	var zit := await r.spring_in(id, _punt("in_doos"), "doos")
	var rand := _voorkant_van_de_doos()
	await r.zeg("gek_op_dozen" if wie == 0 else "dit_zit_lekker")
	await r.tik("doos", ["hint_bij_de_bloemen", "tik_op_de_doos"], "tik_op_de_doos")
	await r.lees_bord("doos", "wat_staat_er")
	r.stap("ruil_r")
	await r.wissel_letter(0, "r", ["z", "m", "k", "h"], {"los": ["letter_hoort_niet", "begin_is_anders"], "vraag": "welke_begin", "vast": ["gevangen"], "bordje": "doos"})
	r.sluit_bord()
	if r.gestopt: return
	r.stap("roos")
	r.borden["doos"].zet("roos")
	await r.wordt("doos", "roos")
	if not r.op_plek(): return
	r.borden["doos"].position = _punt("bord_roos")
	for w: Node in [zit, rand]: if w != null and is_instance_valid(w): w.queue_free()      # op een roos kun je niet zitten
	r.wereld.zet_dier({"id": id, "plaat": "poes@speler" if wie == 0 else "vos", "staplek": "doos"})
	r.hoor("boing")
	r.doe(id, "schrik", 1200)
	if wie == 0: r.hoor("miauw", 3.0)
	await r.zeg("roos_prikt_kat" if wie == 0 else "roos_prikt_vos")
	await r.loop(id, "speler" if wie == 0 else "vos")
	await r.zeg("doos_wordt_roos")
	await r.lees("de roos is van vos.")
	r.doe("vos", "blij", 1200)

## De voorkant van de doos nog een keer, over wie erin zit: zo zit hij er echt in.
class Voorkant extends Node2D:
	var om := PackedVector2Array()
	var uv := PackedVector2Array()
	var vel: Texture2D
	func _draw() -> void: draw_colored_polygon(om, Color.WHITE, uv, vel)

func _voorkant_van_de_doos() -> Node2D:
	if not r.op_plek(): return null
	var doos: Sprite2D = r.wereld.ding("doos")["s"]
	var plaat: AtlasTexture = doos.texture
	var v := Voorkant.new()
	v.vel = plaat.atlas
	for q: Array in p["doos_voor"]:
		v.om.append(Vector2(q[0], q[1]) - doos.position)
		v.uv.append((v.om[-1] - doos.offset + plaat.region.position) / plaat.atlas.get_size())
	v.position = doos.position
	v.z_index = doos.z_index + 2
	r.wereld.toneel().add_child(v)
	return v

# ------------------------------------------------------------------ het wordt donker, en in de lucht kraait de haan

func _avond() -> void:
	if not r.op_plek(): return
	r.stap("avond")
	r.borden["doos"].hide()
	r.wereld.zet_avond(true)
	Geluid.sfeer("nacht")
	await r.zeg("het_wordt_donker")
	if not r.op_plek(): return
	r.wereld.kijk_omhoog(true, true)                        # op een tablet staat de lucht anders buiten beeld
	r.wereld.toon_ding("haan_lucht", true)
	r.hoor("haan_kraait", 3.0)
	r.doe("maatje", "schrik", 900)
	r.doe("vos", "schrik", 900)
	KijkRing.op(r.wereld, _punt("haan"), 34.0)
	await r.pauze(1.9)                                      # laat hem uitkraaien
	r.stap("haan")
	await r.zeg("haan_denkt_ochtend")
	r.hoor("haan_kraait")
	await r.pauze(1.2)
	await r.zeg(["zo_kan_niemand_slapen", "naar_het_dak"])
