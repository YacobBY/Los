# SPDX-License-Identifier: GPL-3.0-or-later
extends Zomer
## Hoofdstukje 20, het slot van Los. Er is geen letter meer over, en geen bordje. Het kind schrijft het hele woord egel, en daarna een woord dat het zelf kiest. Dat gaat in een fles, de beek af.
## Wat het kind leest: egel · ik was een tegel en een zegel. · ik was een kegel in een rij. · nu ben ik weer een echte egel. · ik ben weer ik. en jij bent jij. · de fles gaat in de beek. · dag fles. · voor jou.
## De punten van de plek staan in plekken/plas/plas.json.
const RIJM := [["rijm_1", "ik was een tegel en een zegel."], ["rijm_2", "ik was een kegel in een rij."], ["rijm_3", "nu ben ik weer een echte egel."], ["rijm_4", "ik ben weer ik. en jij bent jij."]]

func speel(regie: Regie) -> void:
	r = regie
	p = Platen.punten("plas")
	var delen: Array[Callable] = [_ben_jij_dat, _inkt, _het_hele_woord, _rijm, _van_jou, _fles, _reiger, _brief]
	var van := r.vanaf()                                # voor proeven en foto's: ?vanaf=4 begint bij het eigen woord
	await r.begin("plas", {"staplek": "speler"}, _zet_klaar.bind(van))
	await r.speel_delen(delen, van)
	await r.klaar()

func _zet_klaar(van: int) -> void:
	_zomer(["boom", "kaas", "zak", "tak"], "beek")
	_dier("speler").zet_neer(_voxel(_punt("speler")))
	_dier("speler").draai(0)
	_op_de_steiger("egel@grijs0" if van < 3 else "egel@punt")
	_zet("reiger", "reiger@brief" if van < 7 else "reiger", _punt("reiger"), 0)
	r.hang_bordje("boot", "boot", _punt("bord_boot"))
	r.vondst("boot", Rect2(50, 170, 70, 44), func() -> void:
		r.hoor("klop")
		await r.zeg("die_zit_vast"))
	r.vondst("reiger", "reiger", _nog_niet)
	if van > 0: _zet("vos", "vos", _punt("vos"), 0)
	if van > 1:
		PratendPortret.kleed("das", "das@pan")
		_zet("das", "das@pan", _punt("das"), 3)
		r.vondst("inkt", "das", _bel)
	if van > 2: _zijn_bordje()

func _op_de_steiger(plaat: String) -> void:
	var n := _punt_weer(_punt("punt"), 3, plaat)
	if n != null and plaat != "egel@punt": n.modulate.a = 0.86      # een beetje doorzichtig

func _zijn_bordje() -> void:
	_om_zijn_nek("egel", _punt("bord") - _punt("punt"))
	r.vondst("bordje", func() -> Rect2: return Rect2(r.borden["bordje"].position - Vector2(26, 9), Vector2(52, 18)) if r.borden.has("bordje") and is_instance_valid(r.borden["bordje"]) else Rect2(), _lege)

# ------------------------------------------------------------------ kleine dingen om te vinden

## De reiger draait zijn kop weg, met het briefje. Nog niet.
func _nog_niet() -> void:
	r.hoor("vleugels", -12.0)
	if _dier("reiger") != null: _dier("reiger").draai(3)
	await r.pauze(0.9)
	if _dier("reiger") != null: _dier("reiger").draai(0)

## Blub: er komt een blauwe bel uit de pan, die op de neus van Das knapt.
func _bel() -> void:
	r.hoor("blub")
	var b := _spul("inktbel#0", _punt("das") + Vector2(-16, -22), 3200, "inktbel")
	await r.pauze(0.25)
	_beeld(b, "inktbel#1")
	await _vlieg(b, _punt("das") + Vector2(-10, -46), 0.9, 6.0)
	_beeld(b, "inktbel#2")
	r.hoor("plop")
	r.doe("das", "blij", 700)
	await r.pauze(0.3)
	r.haal_weg("inktbel")

## Een zuchtje wind draait zijn bordje helemaal rond, en de laatste letter komt vooraan. Er staat lege.
func _lege() -> void:
	var b: NaamBord = r.borden.get("bordje")
	if b == null: return
	r.hoor("windvlaag", -6.0)
	r.hoor("wapper")
	if not Hoofd.rust:
		var t := b.create_tween()
		t.tween_property(b, "scale:x", 0.05, 0.25)
		await t.finished
	if not is_instance_valid(b): return
	b.zet("lege")
	if not Hoofd.rust: b.create_tween().tween_property(b, "scale:x", 1.0, 0.25)
	r.hoor("pruttel", -4.0)                                   # zijn buik knort
	await r.zeg("lege_dat_klopt")
	if not is_instance_valid(b): return
	r.hoor("wapper", -4.0)
	b.zet("egel")

# ------------------------------------------------------------------ Punt? Ben jij dat?

func _ben_jij_dat() -> void:
	r.stap("grijs")
	await r.pauze(0.8)
	r.doe("maatje", "sip", 1600)
	_zet("vos", "vos", Vector2(-34, 318), 0)
	await _ga("vos", [Vector2(40, 306), _punt("vos")], 0)
	await r.zeg("punt_ben_jij_dat")
	r.doe("maatje", "sip", 1000)
	await r.zeg("ik_denk_het")

func _inkt() -> void:
	if not r.op_plek(): return
	r.stap("inkt")
	await r.zeg("geen_letter_meer")
	PratendPortret.kleed("das", "das@pan")
	_zet("das", "das@pan", Vector2(304, 334), 3)
	await _ga("das", _punt("das"), 3)
	r.vondst("inkt", "das", _bel)
	r.aanwijs["pan"] = Rect2(_punt("das") - Vector2(30, 26), Vector2(30, 22))
	await r.zeg(["ik_heb_nog_inkt", "het_hele_woord"])

# ------------------------------------------------------------------ e, g, e, l: bij elke letter krijgt Punt een stuk kleur terug

func _het_hele_woord() -> void:
	if not r.op_plek(): return
	r.stap("schrijf_egel")
	await r.toon_bord("egel")
	if not _bord_er(): return
	r.bord.leeg(range(4))
	await r.zeg("e_gel")
	for i in 4:
		await r.schrijf("egel"[i], i, ["begin_met_de_e"] if i == 0 else [])
		if not r.op_plek(): return
		r.hoor("glinster", -4.0)
		r.wereld.deeltjes().strooi("ster", _punt("punt") - Vector2(0, 16), 8, 16.0)
		_op_de_steiger("egel@grijs%d" % (i + 1) if i < 3 else "egel@punt")      # zijn neus, zijn stekels, zijn buik, zijn poten
	r.stap("egel")
	if _bord_er(): r.bord.zet("egel")
	await r.lees_bord("", "wat_staat_er_nu")
	await r.sluit_bord()
	if not r.op_plek(): return
	r.doe("vos", "blij", 900)
	r.hoor("bord_neer")
	_zijn_bordje()
	r.doe("maatje", "juich", 1300)
	await r.pauze(0.7)
	await r.zeg(["dat_ben_ik_punt", "waait_niet_weg"])

# ------------------------------------------------------------------ het rijm: wat er staat zie je in het water

func _rijm() -> void:
	if not r.op_plek(): return
	r.stap("rijm")
	r.aanwijs["water"] = Rect2(90, 120, 130, 50)
	await r.zeg("lees_je_met_mij_mee")
	for i in 4:
		if not r.op_plek(): return
		_in_het_water(["spiegel_tegel", "spiegel_kegels", "spiegel_punt", "spiegel_samen"][i])
		await r.zeg(RIJM[i][0])
		match i:
			0: await r.lees("ik was een tegel en een zegel.")
			1: await r.lees("ik was een kegel in een rij.")
			2: await r.lees("nu ben ik weer een echte egel.")
			3: await r.lees("ik ben weer ik. en jij bent jij.")
		if i == 0:
			_in_het_water("spiegel_zegel")
			await r.pauze(1.2)
		r.haal_weg("spiegel")

func _in_het_water(wat: String) -> void:
	if not r.op_plek(): return
	r.haal_weg("spiegel")
	var s := r.zet_erbij("spiegel", Regie.plaatje("los_spiegel", wat + "#0"), _punt("spiegel"), Rect2(), 3) as Sprite2D
	r.hoor("plonsje", -10.0)
	if not Hoofd.rust: s.create_tween().tween_property(s, "modulate:a", 0.92, 0.7).from(0.0)
	var i := 0
	while is_instance_valid(s) and r.op_plek() and not Hoofd.rust:
		var q := Platen.plaat("los_spiegel", "%s#%d" % [wat, i % 2])
		s.texture = q.tex
		s.offset = q.schuif
		i += 1
		await r.pauze(0.42)

# ------------------------------------------------------------------ dit is van jou. Schrijf maar wat je wilt

func _van_jou() -> void:
	if not r.op_plek(): return
	r.stap("eigen_woord")
	await r.zeg(["nog_een_bordje", "schrijf_wat_je_wilt"])
	await r.schrijf_eigen_woord(["woord_dat_je_mooi_vindt", "je_naam_mag_ook"])
	r.hoor("ster")
	await r.zeg("dat_heb_jij_gemaakt")
	await r.sluit_bord()

# ------------------------------------------------------------------ de fles gaat in de beek

func _fles() -> void:
	if not r.op_plek(): return
	r.stap("fles")
	var f := _spul("fles_staat", _punt("fles"), 0, "fles")      # Vos heeft een lege fles van de kermis. Het bordje gaat erin, de kurk erop
	r.hoor("klop")
	await r.pauze(0.8)
	_beeld(f, "fles_vol")
	r.hoor("plop")
	await r.pauze(0.6)
	await r.zeg("lees_wat_je_doet")
	await r.lees("de fles gaat in de beek.")
	if not r.op_plek(): return
	r.hoor("zwiep")
	if f != null and is_instance_valid(f): f.z_index = 3200
	await _vlieg(f, _punt("water"), 0.9, 50.0)
	r.hoor("plons")
	if not r.op_plek(): return
	r.wereld.deeltjes().strooi("druppel", _punt("water"), 16, 24.0)
	r.haal_weg("fles")
	var d := _spul("fles#0", _punt("water"), 4, "fles")
	_lus(d, "fles", 3, 420)
	r.stap("dag_fles")
	await r.lees("dag fles.")
	if not r.op_plek(): return
	for id: String in ["speler", "vos", "maatje"]: r.doe(id, "wuif", 1500)
	if d != null and is_instance_valid(d) and not Hoofd.rust:      # hij draait een keer om, en drijft weg, de bocht om
		var t := d.create_tween().set_parallel()
		t.tween_property(d, "position", _punt("bocht"), 4.2).set_trans(Tween.TRANS_SINE)
		t.tween_property(d, "scale", Vector2(0.3, 0.3), 4.2)
	await r.pauze(1.6)
	await r.zeg("waar_gaat_hij_heen")
	await r.zeg("naar_klaverdal")
	await r.pauze(0.8)
	r.haal_weg("fles")
	if r.op_plek(): _spul("fles_ver", _punt("bocht"), 4, "fles")

# ------------------------------------------------------------------ het briefje. Dat had hij al de hele tijd

func _reiger() -> void:
	if not r.op_plek(): return
	r.stap("reiger")
	r.vondst("reiger")
	var k := _dier("reiger")
	if k == null: return
	r.doe("reiger", "kijk", 1200)
	await r.pauze(1.2)
	_punt_komt_erbij()
	for q: Vector2 in [Vector2(132, 168), _punt("reiger_geeft")]:      # hij zet zijn andere poot neer, en komt door het water naar de steiger
		r.hoor("plonsje")
		await _ga("reiger", q, 0)
	if not r.op_plek(): return
	_dier("reiger").houding = "geeft"                          # hij buigt zijn lange nek
	await r.pauze(0.9)
	if not r.op_plek(): return
	_zet("reiger", "reiger", _punt("reiger_geeft"), 0)
	var b := _spul("briefje#0", _punt("reiger_geeft") + Vector2(16, -30), 3200, "briefje")
	_lus(b, "briefje", 3, 130)
	r.hoor("papier", -4.0)
	await _vlieg(b, _punt("briefje"), 1.5, 10.0)
	r.haal_weg("briefje")
	_spul("briefje_dicht", _punt("briefje"), 3000, "briefje")
	_ga("speler", _punt("briefje") + Vector2(-34, 18), 0)
	await r.zeg("dat_had_hij_al")
	await r.lees("voor jou.")

## De reiger komt naar de steiger, precies waar Punt zit. Punt maakt plaats en komt bij de anderen staan, naast waar het briefje straks ligt: hij leest het voor.
## Deed hij dat niet zelf, dan zette de wereld hem opzij, helemaal onderaan: zijn bordje viel dan achter de balk.
func _punt_komt_erbij() -> void:
	if _dier("maatje") == null: return
	await _ga("maatje", _punt("punt_leest"))
	if r.op_plek() and _dier("maatje") != null: _dier("maatje").kijk_naar(_punt("briefje"))

func _brief() -> void:
	if not r.op_plek(): return
	r.stap("brief")
	if not r.eigen.has("briefje"): _spul("briefje_dicht", _punt("briefje"), 3000, "briefje")
	r.hoor("papier")
	r.haal_weg("briefje")
	_spul("briefje_open", _punt("briefje"), 3000, "briefje")
	await r.pauze(0.5)
	await r.zeg(["ik_lees_het_voor", "brief_1", "brief_2", "brief_3"])
	if not r.op_plek(): return
	r.stap("weg")
	if _dier("vos") != null: _dier("vos").kijk_naar(_punt("bocht"))
	await r.zeg("fles_is_net_weg")
	var k := _dier("reiger")
	if k == null: return
	for id: String in ["speler", "vos", "das", "maatje"]: if _dier(id) != null: _dier(id).kijk_naar(k.voet())      # iedereen kijkt naar de reiger. De reiger kijkt naar de lucht
	r.doe("reiger", "kijk", 1400)
	await r.pauze(1.5)
	r.hoor("vleugels", 4.0)
	r.wereld.vlieg_weg("reiger", Vector2(-190, -170), 2.6)      # en hij vliegt weg, tegen de beek in
	await r.pauze(3.0)
