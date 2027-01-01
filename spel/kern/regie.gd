# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regie
extends Node
## Speelt een hoofdstukje. verhaal/hoofdstuk<nr>.gd zegt wat er na elkaar gebeurt; hier staat hoe elk ding gaat.  (Naar het idee van Baab, met een eigen, kleinere uitvoering.)
##   await r.begin("plas", {...}, klaarzet)                     naar de plek
##   await r.zeg(["wat_een_wind", "letters_los"])               iemand zegt iets (verhaal/zinnen.json); verder als de stem klaar is
##   await r.tik("vos", ["hint_steiger"], "tik_op_vos")         wacht op een tik op dit dier of ding; blijft het stil, dan komen de hints
##   await r.lees("ik ben kat.")                                een zin in de balk, en het kind leest hem voor
##   await r.lees_bord("boom")                                  een groot bord met een woord in blokjes, en het kind leest het voor
##   var nr := await r.kies(["vos eet kaas.", "kat eet kaas."]) wat het kind voorleest, dat gebeurt
##   await r.wissel_letter(2, "t", ["m", "s", "p"], {...})      een letter van het bord eraf, de goede vangen in de wind, hem vastschrijven, en het nieuwe woord lezen
##   var k := await r.kies_letter("welke_letter_van_jou")       het kind kiest zelf een hoofdletter
##   var s := await r.spring_in("vos", waar, "doos", 26.0)      een dier springt ergens in
## Lezen kan op drie manieren, en het gaat altijd verder: het oor hoort het; het oor hoort een stem maar verstaat hem niet (de tweede keer is dat goed); of er is geen
## microfoon, en dan veegt het kind met zijn vinger langs de woorden. Nooit zegt iemand dat iets fout was, en nooit komt het verder door het goede antwoord aan te tikken.
## Elke stap houdt meteen op als het verhaal gestopt is (`gestopt`).

const HINT_S := 9.0
const ADEM_S := 0.18
const GENOEG := 0.6                     ## zoveel van de woorden gehoord: dan is de zin gelezen
const KLANK_S := 0.55                   ## een klank zonder opname duurt zo lang

var gestopt := false
var nummer := 1
var wereld: Scherm
var paneel: Paneel
var bord: WoordBord
var vlak: TekenVlak
var wind: LetterWind
var rek: LetterRek
var borden := {}                        ## ding -> NaamBord
var stappen: Array[String] = []         ## alles wat al geweest is, voor proeven
var gelezen: Array[String] = []         ## en alles wat het kind las: "boom:goed", "boot:vinger"
var _boven := Control.new()
var _stap := ""
var _wacht := {"soort": "", "wat": ""}
var _spreekt := ""
var _beurt := 0
var _getikt := ""
var _stil := 0.0
var _laatste := ""                      ## de laatste vraag: een tik op de ballon of op Punt zegt hem nog eens
var _helpt := false                     ## er wordt nu een woord voorgedaan
var _script: RefCounted

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk
	_script = (load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript).new()
	await _script.speel(self)

func stop() -> void:
	if gestopt: return
	gestopt = true
	_wacht = {"soort": "", "wat": ""}
	Oor.stop()
	Geluid.zwijg()
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

func stand() -> Dictionary: return {"hoofdstuk": nummer, "stap": _stap, "wacht": _wacht, "zin": _spreekt, "gelezen": gelezen, "pen": _pen()}

## Voor de proefspeler: waar de streken van de letter op het vlak liggen, als deel van het vlak.
func _pen() -> Array:
	var uit := []
	if _wacht["soort"] != "schrijf" or vlak == null or not is_instance_valid(vlak): return uit
	for n in vlak._streek.size():
		while uit.size() <= vlak._streek[n]: uit.append([])
		if n % 3 == 0 or n + 1 == vlak._streek.size() or vlak._streek[n + 1] != vlak._streek[n]: uit[vlak._streek[n]].append([snappedf(vlak._punt[n].x / vlak.size.x, 0.001), snappedf(vlak._punt[n].y / vlak.size.y, 0.001)])
	return uit

func vlakken() -> Dictionary:
	var uit := {}
	if not op_plek(): return uit
	if _wacht["soort"] == "tik":
		var w: String = _wacht["wat"]
		uit["doel"] = _vlak_van(w)
	if _wacht["soort"] in ["lees", "kies"]:
		for i in paneel.kaarten.size(): for n in paneel.kaarten[i].zin.get_child_count(): uit["woord:%d:%d" % [i, n]] = paneel.kaarten[i].zin.woord_vlak(n)
		if bord != null: for i in bord.klanken.size(): uit["blok:%d" % i] = bord.vak(i)
	if vlak != null and is_instance_valid(vlak): uit["vlak"] = vlak.get_global_rect()
	if rek != null and is_instance_valid(rek):
		uit["kies_m"] = rek.vak_van("m")
		uit["potlood"] = rek.potlood()
	return uit

func _vlak_van(w: String) -> Rect2:
	var d: Node2D = wereld.dier(w)
	if d != null: return Rect2(wereld.op_scherm(d.gezicht().position), d.gezicht().size * wereld.maat())
	return wereld.ding_vlak(w)

func op_plek() -> bool: return not gestopt and wereld != null and is_instance_valid(wereld) and wereld.is_inside_tree()

func stap(naam: String) -> void:
	if gestopt or naam == _stap: return
	_stap = naam
	stappen.append(naam)
	print("[proef] stap ", naam)

# ------------------------------------------------------------------ wachten

## Wacht tot `klaar` waar is, of zoveel tellen. false = te lang, of het verhaal stopte.
func tot(klaar: Callable, seconden := INF) -> bool:
	var t := 0.0
	var was := Time.get_ticks_usec()
	while not gestopt and not klaar.call():
		if t >= seconden: return false
		await get_tree().process_frame
		var nu := Time.get_ticks_usec()
		t += minf((nu - was) / 1000000.0, 0.5) if not Hoofd.rust else 0.25
		was = nu
	return not gestopt

func pauze(s: float) -> void: await tot(func() -> bool: return false, s)

# ------------------------------------------------------------------ de plek

func begin(plek: String, gegevens := {}, klaarzet := Callable()) -> void:
	if gestopt: return
	var g := {"plek": plek, "speler": "poes@speler", "maatje": Stipje.PLAAT}
	g.merge(gegevens, true)
	Staat.plek = plek
	wereld = await Hoofd.nu.ga("wereld", g)
	if gestopt: return
	_boven = Control.new()                                   # die van de vorige plek ging met haar mee weg
	borden = {}
	_boven.name = "boven"
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paneel = Paneel.new()
	wereld.hang_op(_boven)
	wereld.hang_op(paneel)
	_boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paneel.getikt.connect(_op_paneel)
	wereld.resized.connect(_leg)
	if not Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.connect(_leg)
	wereld.getikt.connect(_op_tik)
	wereld.dier_getikt.connect(_op_tik)
	_leg()
	if klaarzet.is_valid(): klaarzet.call()

func _leg() -> void:
	if not op_plek() or paneel == null: return
	var over := paneel.leg(wereld.size, wereld.lucht_erbij())      # op een lange telefoon komt er lucht boven de plek, en blijft de balk klein
	wereld.zet_meer(over)
	wereld.zet_vrij(paneel.position.y)
	if bord != null and is_instance_valid(bord): _leg_bord()
	if vlak != null and is_instance_valid(vlak): _leg_vlak()
	if wind != null and is_instance_valid(wind): _leg_wind()
	if rek != null and is_instance_valid(rek): _leg_rek()

func _vrij() -> Rect2: return Rect2(0, Hoofd.randen[1], wereld.size.x, paneel.position.y - Hoofd.randen[1])
func _leg_bord() -> void:
	if bord == null or not is_instance_valid(bord): return
	var v := _vrij()
	var klein := vlak != null and is_instance_valid(vlak) or wind != null and is_instance_valid(wind)
	var b := minf(v.size.x - 36.0, 420.0)
	bord.size = Vector2(b * (0.62 if klein else 1.0), (b * 0.42) * (0.62 if klein else 1.0))
	bord.position = Vector2((v.size.x - bord.size.x) * 0.5, v.position.y + (30.0 if klein else v.size.y * 0.2))
func _leg_vlak() -> void:
	var v := _vrij()
	var op := bord.position.y + bord.size.y + 12.0 if bord != null and is_instance_valid(bord) else v.position.y + 40.0
	var zij := minf(minf(v.size.x - 36.0, v.end.y - op - 10.0), 440.0)
	vlak.size = Vector2(zij, zij)
	vlak.position = Vector2((v.size.x - zij) * 0.5, op)
func _leg_wind() -> void:
	var op := bord.position.y + bord.size.y + 4.0 if bord != null and is_instance_valid(bord) else _vrij().position.y
	wind.position = Vector2(0, op)
	wind.size = Vector2(wereld.size.x, paneel.position.y - op)

func _leg_rek() -> void:
	var v := _vrij()
	rek.size = Vector2(minf(v.size.x - 24.0, 440.0), minf(v.size.y - 40.0, 420.0))
	rek.position = Vector2((v.size.x - rek.size.x) * 0.5, v.position.y + maxf(16.0, (v.size.y - rek.size.y) * 0.6))

## Hangt een bordje aan een ding of dier: `waar` in kunstpixels.
func hang_bordje(ding: String, woord: String, waar: Vector2) -> NaamBord:
	if borden.has(ding) and is_instance_valid(borden[ding]): borden[ding].queue_free()
	var n := NaamBord.maak(woord)
	n.position = waar
	wereld.toneel().add_child(n)
	borden[ding] = n
	return n

func hoor(naam: String, db := 0.0) -> void: if not gestopt: Geluid.speel(naam, db)

func loop(id: String, waar: Variant) -> void: if op_plek(): await wereld.loop(id, waar)
func doe(id: String, wat: String, ms := 900) -> void:
	if op_plek() and wereld.dier(id) != null: wereld.dier(id).doe(wat, ms)

## Het ene ding wordt het andere: een wolkje, en het is het.
func wordt(oud: String, nieuw: String) -> void:
	if not op_plek(): return
	var px: Vector2 = wereld.ding_px(oud) - Vector2(0, 14)
	hoor("poef")
	wereld.deeltjes().strooi("stof", px, 14, 26.0)
	wereld.deeltjes().strooi("ster", px - Vector2(0, 12), 10, 24.0)
	await pauze(0.16)
	if not op_plek(): return
	wereld.toon_ding(oud, false)
	wereld.toon_ding(nieuw, true)
	hoor("ster")
	await pauze(0.5)

# ------------------------------------------------------------------ praten

func zeg(ids: Variant) -> void:
	for id: String in (ids if ids is Array else [ids]):
		if gestopt: return
		await _zeg_een(id)

func _zeg_een(id: String) -> void:
	await tot(func() -> bool: return not _helpt)
	if gestopt: return
	_beurt += 1
	var b := _beurt
	var z := Zinnen.van(id)
	_spreekt = id
	paneel.zeg(z["wie"], str(z.get("gevoel", "neutraal")), z["tekst"])
	var d: Node2D = wereld.dier("maatje" if z["wie"] == "punt" else z["wie"])
	if d != null: d.doe("praat", 600)
	if d != null and z["wie"] != "punt": d.zet_wolk(true)      # zo zie je wie er praat
	if z.has("kijk"): wijs(z["kijk"])
	await _klink("nl/" + id, func() -> bool: return b != _beurt)
	if is_instance_valid(d) and z["wie"] != "punt": d.zet_wolk(_wacht["soort"] == "tik" and _wacht["wat"] == z["wie"])
	if gestopt or b != _beurt: return
	await pauze(ADEM_S)
	if b == _beurt: _spreekt = ""

## Hier gaat het over: een ring om het ding of het dier, zijn bordje wiebelt, en Kat en Punt kijken erheen. Een kind dat "kijk" hoort moet meteen zien wat er bedoeld wordt.
func wijs(wat: String) -> void:
	if not op_plek(): return
	if wat == "borden":
		for n: NaamBord in borden.values(): if is_instance_valid(n) and n.visible: n.schud()
		return
	var waar := Vector2.INF
	var straal := 24.0
	var dier: Node2D = wereld.dier("speler" if wat == "kat" else wat)
	if dier != null:
		var g: Rect2 = dier.gezicht()
		waar = g.get_center()
		if wat != "kat": dier.doe("wuif", 1100)
	elif not wereld.ding(wat).is_empty():
		var v: Rect2 = wereld.vlak_van(wat)
		waar = v.get_center()
		straal = clampf(maxf(v.size.x, v.size.y) * 0.62, 20.0, 52.0)
	for q: String in borden: if is_instance_valid(borden[q]) and (q == wat or borden[q].woord == wat):
		borden[q].schud()
		if waar == Vector2.INF: waar = borden[q].position - Vector2(0, 30)
	if waar == Vector2.INF: return
	KijkRing.op(wereld, waar, straal)
	for wie: String in ["maatje", "speler"]: if wereld.dier(wie) != null and wie != wat and not wereld.dier(wie).loopt(): wereld.dier(wie).kijk_naar(waar)

## Een opname, met de mond die erbij hoort; klaar als hij uit is.
func _klink(id: String, weg := Callable()) -> void:
	if Hoofd.vlug:
		await pauze(0.1)
		return
	var klaar := [false]
	var af := func(uit: String) -> void: if uit == id: klaar[0] = true
	Geluid.stem_klaar.connect(af)
	Geluid.stem(id)
	paneel.hoofd.praat = id.begins_with("nl/")
	await tot(func() -> bool: return klaar[0] or weg.is_valid() and weg.call(), 9.0)
	Geluid.stem_klaar.disconnect(af)
	if is_instance_valid(paneel): paneel.hoofd.praat = false

## Een klank zegt zichzelf: "mmm", niet "em". Zonder opname blijft het even lang stil, en licht hij alleen op.
func klank(k: String) -> void:
	if Hoofd.vlug:
		await pauze(0.08)
		return
	if ResourceLoader.exists("res://stem/klank/%s.ogg" % k): await _klink("klank/" + k)
	else: await pauze(KLANK_S)

func woord(w: String) -> void:
	if Hoofd.vlug: return
	var id := "woord/" + Klanken.kaal(w)
	if ResourceLoader.exists("res://stem/%s.ogg" % id): await _klink(id)
	else: await pauze(0.6)

func _op_paneel(wat: String) -> void:
	match wat:
		"terug": Hoofd.nu.naar_titel()
		"ballon": herhaal()
		"oor": if not Oor.kan() and not Oor.bezig(): Oor.probeer(true)

## De laatste vraag nog eens, als er niemand praat.
func herhaal() -> void: if _spreekt == "" and _laatste != "" and not Oor.bezig() and not _helpt: zeg(_laatste)

# ------------------------------------------------------------------ tikken

func _op_tik(id: String) -> void:
	if gestopt: return
	_getikt = id
	_stil = 0.0
	if id == "maatje" and _wacht["soort"] == "tik" and _wacht["wat"] != "maatje": herhaal()

## Wacht op een tik op een dier of een ding van de plek. Blijft het stil, dan komen de hints; daarna wijst Punt het aan (het gloeit).
func tik(wat: String, hints: Array = [], vraag := "") -> void:
	if gestopt: return
	_wacht = {"soort": "tik", "wat": wat}
	if vraag != "": _laatste = vraag
	_getikt = ""
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(true)
	else:
		wereld.gegevens["tikbaar"] = [wat]
		wereld.maak_tikbaar()
	var nr := 0
	while not gestopt and _getikt != wat:
		if await tot(func() -> bool: return _getikt == wat, HINT_S): break
		if gestopt: return
		if nr < hints.size(): await zeg(hints[nr])
		elif vraag != "": await zeg(vraag)
		if op_plek() and wereld.dier(wat) == null: wereld.gloei([wat])
		if borden.has(wat): borden[wat].schud()
		nr += 1
	if gestopt: return
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(false)
	wereld.gloei([])
	_wacht = {"soort": "", "wat": ""}
	hoor("kies")

# ------------------------------------------------------------------ luisteren

## Laat het oor een keer luisteren. {"soort": "goed" | "stem" | "stil" | "geen", "keuze": welke zin}. `kleur`: f(stand) krijgt elke tussenstand.
func _luister(zinnen: Array, kleur: Callable) -> Dictionary:
	if gestopt or not Oor.kan(): return {"soort": "geen", "keuze": -1}
	await tot(func() -> bool: return not Geluid.praat(), 4.0)
	var uit := {}
	var stem := [false]
	var tussen := func(s: Dictionary) -> void:
		if s["praat"]: stem[0] = true
		if is_instance_valid(paneel): paneel.sterkte = s["sterkte"]
		kleur.call(s)
	var af := func(u: Dictionary) -> void: uit.merge(u, true)
	Oor.tussenstand.connect(tussen)
	Oor.uitslag.connect(af)
	paneel.luistert = true
	var lang: int = zinnen.map(func(z: String) -> int: return z.split(" ").size()).max()
	Oor.luister(PackedStringArray(zinnen), {"stilteS": 1.8 if lang == 1 else 2.6, "maxS": 5.0 + 2.2 * lang})      # een kind dat las en niet verstaan wordt mag niet lang hoeven wachten
	await tot(func() -> bool: return not uit.is_empty() or not Oor.bezig() or _helpt, 40.0)
	if Oor.bezig(): Oor.stop()
	Oor.tussenstand.disconnect(tussen)
	Oor.uitslag.disconnect(af)
	if is_instance_valid(paneel):
		paneel.luistert = false
		paneel.sterkte = 0.0
	if gestopt: return {"soort": "geen", "keuze": -1}
	if uit.is_empty(): return {"soort": "stil" if Oor.kan() else "geen", "keuze": -1, "hulp": _helpt}
	kleur.call(uit)
	var beste := -1
	var hoogst := 0.0
	for i in zinnen.size():
		var deel: float = float(uit["zinnen"][i]["aantal"]) / maxf(1.0, uit["zinnen"][i]["totaal"])
		if deel > hoogst:
			hoogst = deel
			beste = i
	if zinnen.size() > 1: beste = uit["keuze"]
	if beste >= 0 and (hoogst >= GENOEG or zinnen.size() > 1): return {"soort": "goed", "keuze": beste}
	return {"soort": "stem" if stem[0] or hoogst > 0.0 else "stil", "keuze": -1}

# ------------------------------------------------------------------ lezen

## Een zin voorlezen. Geeft hoe het ging: "goed", "stem", "vinger" of "samen".
## `blijft` = het kaartje blijft liggen, met Punt op de punt, tot paneel.weg_met_kaarten(): dan kan hij er iets over zeggen terwijl je het ziet.
func lees(zin: String, vraag := "", blijft := false) -> String:
	if gestopt: return ""
	return (await _lees_kaarten([zin], vraag, blijft))[1]

## Een van deze zinnen voorlezen; geeft welke.
func kies(zinnen: Array, vraag := "") -> int:
	if gestopt: return 0
	return (await _lees_kaarten(zinnen, vraag))[0]

func _lees_kaarten(zinnen: Array, vraag: String, blijft := false) -> Array:
	if vraag != "":
		_laatste = vraag
		await zeg(vraag)
	if gestopt: return [0, ""]
	var kaarten := paneel.toon_kaarten(zinnen)
	hoor("papier")
	paneel.hoofd.zet("punt", "blij")
	for k in kaarten: k.woord_getikt.connect(func(n: int) -> void: help_woord(k.zin.zin.split(" ")[n], k, n))
	_wacht = {"soort": "lees" if zinnen.size() == 1 else "kies", "wat": "|".join(PackedStringArray(zinnen))}
	var hoe := ""
	var nr := -1
	var keer := 0
	while not gestopt and nr < 0:
		var u := await _luister(zinnen, func(s: Dictionary) -> void:
			for i in kaarten.size(): if is_instance_valid(kaarten[i]):
				kaarten[i].zin.kleur(s["zinnen"][i]["raak"])
				kaarten[i].zin.wacht(s["zinnen"][i]["komt"]))
		if gestopt: return [0, ""]
		if _helpt:                                           # het kind tikte op een woord: dat telt niet als een poging
			await tot(func() -> bool: return not _helpt)
			continue
		if u["soort"] == "goed":
			nr = u["keuze"]
			hoe = "goed"
			break
		if u["soort"] == "geen":
			nr = await _met_de_vinger(kaarten)
			hoe = "vinger"
			break
		keer += 1
		if u["soort"] == "stem" and keer >= 2 and zinnen.size() == 1:      # het kind las, en het oor verstond het niet: dat ligt aan het oor
			nr = 0
			hoe = "stem"
		elif keer >= 3:
			nr = await _met_de_vinger(kaarten)
			hoe = "vinger"
		else: await _zeg_bij_lezen("lees_nog_eens" if u["soort"] == "stem" else ["lees_maar_hardop", "tik_op_een_woord"][mini(keer - 1, 1)])
	if gestopt: return [0, ""]
	_wacht = {"soort": "", "wat": ""}
	var k := kaarten[nr]
	k.aan_de_beurt(true)
	await k.zin.veeg()
	for w in k.zin.zin.split(" "): Staat.las(Klanken.kaal(w))
	gelezen.append("%s:%s" % [k.zin.zin, hoe])
	await _punt_erop(k, blijft)
	if gestopt: return [0, ""]
	if not blijft: paneel.weg_met_kaarten()
	return [nr, hoe]

## Punt springt op de punt: de zin is uit. Zo zie je waar een zin ophoudt.
func _punt_erop(k: LeesKaart, blijft := false) -> void:
	hoor("gelukt" if k.zin.get_child_count() > 1 else "goed")
	doe("maatje", "juich", 900)
	doe("speler", "juich", 700)
	if Hoofd.rust: return
	var p := Platen.plaat("dieren", "egel@punt/juich/0") if Platen.heeft("dieren", "egel@punt/juich/0") else Platen.plaat("dieren", "egel@punt/rust/0")
	var s := TextureRect.new()
	s.texture = p.tex
	s.stretch_mode = TextureRect.STRETCH_SCALE
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.size = p.maat() * 0.9
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.z_index = 20
	paneel.add_child(s)
	var naar := k.punt() - paneel.global_position - Vector2(s.size.x * 0.5, s.size.y - 4.0)
	var van := paneel.hoofd.position + Vector2(20, -10)
	var t := create_tween()
	t.tween_method(func(g: float) -> void: s.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 60.0), 0.0, 1.0, 0.42)
	t.tween_callback(func() -> void: hoor("tik"))
	if not blijft: t.tween_interval(0.55)
	await t.finished
	if blijft: s.reparent(k)                                 # gaat straks met het kaartje mee weg
	else: s.queue_free()

func _zeg_bij_lezen(id: String) -> void:
	var z := Zinnen.van(id)
	paneel.hoofd.zet("punt", str(z.get("gevoel", "neutraal")))
	_spreekt = id
	await _klink("nl/" + id)
	_spreekt = ""

## Er is geen oor, of het verstaat dit kind niet: dan leest het met zijn vinger, zoals op school. Geeft welke zin het kind af had.
func _met_de_vinger(kaarten: Array[LeesKaart]) -> int:
	var af := [-1]
	for i in kaarten.size():
		kaarten[i].veegt = true
		kaarten[i].uitgeveegd.connect(func() -> void: if af[0] < 0: af[0] = i)
	VeegWijzer.op(_boven, kaarten[0].get_global_rect())
	await _zeg_bij_lezen("veeg_met_je_vinger")
	while not gestopt and af[0] < 0:
		if not await tot(func() -> bool: return af[0] >= 0, HINT_S * 1.4) and not gestopt and not _helpt: await _zeg_bij_lezen("veeg_met_je_vinger")
	return maxi(0, af[0])

## Hulp bij een woord: het staat groot op een bord, de blokjes zeggen een voor een hun klank, en dan klinkt het hele woord.
func help_woord(w: String, k: LeesKaart = null, n := -1) -> void:
	if gestopt or _helpt or _spreekt != "": return
	_helpt = true
	if Oor.bezig(): Oor.stop()
	var b := WoordBord.new()
	_boven.add_child(b)
	b.tikbaar = false
	b.zet(Klanken.kaal(w))
	var v := _vrij()
	b.size = Vector2(minf(v.size.x - 60.0, 360.0), 130.0)
	b.position = Vector2((v.size.x - b.size.x) * 0.5, v.end.y - b.size.y - 24.0)
	if k != null: k.zin.gloei = n
	await _hak(b)
	await pauze(0.5)
	if k != null and is_instance_valid(k): k.zin.gloei = -1
	b.queue_free()
	_helpt = false

## Hakken en plakken: elk blokje zegt zijn klank, en dan zegt het bord het hele woord.
func _hak(b: WoordBord) -> void:
	for i in b.klanken.size():
		if gestopt or not is_instance_valid(b): return
		if b.stand[i] == "gat": 
			await pauze(0.35)
			continue
		b.licht_op(i)
		await klank(b.klanken[i])
		await pauze(0.12)
	if gestopt or not is_instance_valid(b): return
	b.licht_op(-1)
	if "gat" in b.stand: return
	await pauze(0.15)
	b.gelezen = true
	await woord(b.woord)
	if is_instance_valid(b): b.gelezen = false

# ------------------------------------------------------------------ het grote bord

func toon_bord(w: String) -> void:
	if not op_plek(): return
	if bord == null or not is_instance_valid(bord):
		bord = WoordBord.new()
		bord.name = "bord"
		_boven.add_child(bord)
		bord.getikt.connect(_op_blokje)
	bord.zet(w)
	_leg_bord()
	hoor("bord_aan")
	if Hoofd.rust: return
	var naar := bord.position.y
	bord.position.y = -bord.size.y - 40.0
	var t := create_tween()
	t.tween_property(bord, "position:y", naar, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

func sluit_bord() -> void:
	if bord == null or not is_instance_valid(bord): return
	var b := bord
	bord = null
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(b, "position:y", -b.size.y - 40.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	if is_instance_valid(b): b.queue_free()                       # ging het kind intussen terug, dan is het bord al weg

## Een tik op een blokje: het zegt zijn klank. Naast de blokjes: het hele woord wordt voorgedaan.
func _op_blokje(i: int) -> void:
	if gestopt or _helpt or _spreekt != "" or bord == null: return
	_helpt = true
	if Oor.bezig(): Oor.stop()
	var b := bord
	if i >= 0 and b.stand[i] != "gat":
		b.licht_op(i)
		await klank(b.klanken[i])
		if is_instance_valid(b): b.licht_op(-1)
	else: await _hak(b)
	_helpt = false

## Het kind leest het woord op het bord. `w` = zet het eerst neer; "" = wat er al hangt.
func lees_bord(w := "", vraag := "") -> String:
	if gestopt: return ""
	if w != "": await toon_bord(w)
	if vraag != "":
		_laatste = vraag
		await zeg(vraag)
	if gestopt or bord == null: return ""
	var b := bord
	_wacht = {"soort": "lees", "wat": b.woord}
	var hoe := ""
	var keer := 0
	while not gestopt and hoe == "":
		var u := await _luister([b.woord], func(_s: Dictionary) -> void: pass)
		if gestopt: return ""
		if _helpt:
			await tot(func() -> bool: return not _helpt)
			continue
		if u["soort"] == "goed": hoe = "goed"
		elif u["soort"] == "geen": hoe = await _bord_met_de_vinger(b)
		else:
			keer += 1
			if u["soort"] == "stem" and keer >= 2: hoe = "stem"
			elif keer >= 3: hoe = await _bord_met_de_vinger(b)
			elif u["soort"] == "stem":
				await _zeg_bij_lezen("samen_lezen")
				if gestopt: return ""
				_helpt = true
				await _hak(b)
				_helpt = false
			else: await _zeg_bij_lezen("lees_maar_hardop" if keer == 1 else "tik_op_een_woord")
	if gestopt: return ""
	_wacht = {"soort": "", "wat": ""}
	b.wijs = 0.0
	b.gelezen = true
	Staat.las(b.woord)
	gelezen.append("%s:%s" % [b.woord, hoe])
	hoor("goed")
	doe("maatje", "juich", 800)
	await woord(b.woord)                                     # het bord zegt het na: zo hoort ook wie twijfelde wat er staat
	await pauze(0.25)
	return hoe

func _bord_met_de_vinger(b: WoordBord) -> String:
	var af := [false]
	b.veegt = true
	b.uitgeveegd.connect(func() -> void: af[0] = true, CONNECT_ONE_SHOT)
	VeegWijzer.op(_boven, b.get_global_rect())
	await _zeg_bij_lezen("veeg_met_je_vinger")
	while not gestopt and not af[0]:
		if not await tot(func() -> bool: return af[0], HINT_S * 1.4) and not gestopt and not _helpt: await _zeg_bij_lezen("veeg_met_je_vinger")
	b.veegt = false
	return "vinger"

# ------------------------------------------------------------------ een letter ruilen

## Het hart van het spel. Het bord hangt er al. Blokje `i` zit los en gaat eraf; het kind hoort het woord dat er moet staan, vangt de goede letter in de wind, schrijft hem vast, en leest
## wat er nu staat. "bordje" = het kleine bordje in de plek dat meedoet, "schuil" = de letters verstoppen zich op deze punten. zinnen: "los" (de letter hoort hier niet), "vraag" (welke klank hoor je?), "vang", "vast" (na het vangen), "nu" (wat staat er nu?).
func wissel_letter(i: int, goed: String, anderen: Array, zinnen := {}) -> void:
	if gestopt or bord == null: return
	var b := bord
	var oud := b.klanken[i]
	b.wiebel(i)
	hoor("plop_los")
	await zeg(zinnen.get("los", "letter_hoort_niet"))
	if gestopt: return
	b.haal_weg(i)
	hoor("zwiep")
	if zinnen.has("bordje") and borden.has(zinnen["bordje"]):      # het kleine bordje in de plek doet mee: nu staat er "boo"
		var rest := b.klanken.duplicate()
		rest[i] = "  " if i > 0 and i < rest.size() - 1 else ""      # midden in het woord zie je een gaatje: "b  s"
		borden[zinnen["bordje"]].zet("".join(rest))
	await _waai_van_het_bord(oud, b.vak(i).get_center())
	if gestopt: return
	Staat.pak("letter/" + oud)
	# welke klank moet er komen: het woord klinkt, en dan de vraag
	var heel := b.klanken.duplicate()
	heel[i] = goed
	var moet := "".join(heel)
	await zeg("luister_boot")
	await _hoor_het_woord(b, moet, i, goed)
	await zeg(zinnen.get("vraag", "welke_eind"))
	if gestopt: return
	await vang(goed, anderen, zinnen.get("vang", "vang_hem"), func() -> void: await _hoor_het_woord(b, moet, i, goed), zinnen.get("schuil", []), zinnen.get("ander", "hoort_ergens_anders"), zinnen.get("zak", false))
	if gestopt: return
	await schrijf(goed, i, zinnen.get("vast", ["gevangen", "waait_niet_weg"]))
	if gestopt: return
	await _hak(b)
	b.gelezen = false
	await lees_bord("", zinnen.get("nu", "wat_staat_er_nu"))

## Het woord dat er moet komen, eerst heel en dan in klanken; waar het gat is hoor je de klank, en zie je het gat.
func _hoor_het_woord(b: WoordBord, moet: String, i: int, goed: String) -> void:
	await woord(moet)
	await pauze(0.25)
	for n in b.klanken.size():
		if gestopt or not is_instance_valid(b): return
		b.licht_op(n)
		await klank(goed if n == i else b.klanken[n])
		await pauze(0.1)
	b.licht_op(-1)

func _waai_van_het_bord(k: String, van: Vector2) -> void:
	if Hoofd.rust: return
	var l := LetterDier.maak(k, 50.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.add_child(l)
	l.global_position = van - l.size * 0.5
	var naar := paneel.hoofd.global_position + Vector2(60, 60)
	var t := create_tween().set_parallel()
	t.tween_property(l, "position:x", naar.x, 0.8)
	t.tween_property(l, "position:y", naar.y, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(l, "rotation", 4.0, 0.8)
	t.tween_property(l, "scale", Vector2(0.4, 0.4), 0.8)
	await t.finished
	hoor("tas_in")
	l.queue_free()

## Letters vangen in de wind. Een andere letter zegt zijn klank en waait door; blijft het stil, dan klinkt het woord nog eens, en daarna gloeit de goede.
## Met `schuil` (punten van de plek) waaien ze niet, maar hebben ze zich verstopt (ui/letterzoek.gd); met `zak` liggen ze in de zak van het kind (ui/letterzak.gd).
func vang(goed: String, anderen: Array, zin: Variant, nog_eens := Callable(), schuil: Array = [], ander_zin := "hoort_ergens_anders", zak := false) -> void:
	if gestopt: return
	wind = LetterZak.open(goed, anderen) if zak else LetterWind.maak(goed, anderen) if schuil.is_empty() else LetterZoek.verstop(goed, anderen, schuil, wereld)
	_boven.add_child(wind)
	_leg_bord()
	_leg_wind()
	if zak: hoor("tas_in")
	elif schuil.is_empty():
		hoor("windvlaag")
		wereld.waai(1.0)
	_laatste = zin if zin is String else zin[-1]
	zeg(zin)
	_wacht = {"soort": "vang", "wat": goed}
	var gevangen: Array = [null]
	var ander: Array = [""]
	wind.getikt.connect(func(l: LetterDier, ja: bool) -> void:
		if ja: gevangen[0] = l
		else: ander[0] = l.klank
		_zeg_letter(l))
	var keer := 0
	while not gestopt and gevangen[0] == null:
		await tot(func() -> bool: return gevangen[0] != null or ander[0] != "", HINT_S)
		if gestopt or gevangen[0] != null: break
		await tot(func() -> bool: return not wind.stil)
		keer += 1
		if ander[0] != "" and keer == 1: await zeg(ander_zin)
		ander[0] = ""
		if gevangen[0] != null: break
		if nog_eens.is_valid():
			await zeg("luister_nog_eens")
			await nog_eens.call()
		if keer >= 2: wind.wijs()
	if gestopt: return
	_wacht = {"soort": "", "wat": ""}
	hoor("ster")
	await tot(func() -> bool: return not wind.stil, 2.0)
	await wind.vang(gevangen[0], bord.vak(bord.stand.find("gat")).get_center() if bord != null and "gat" in bord.stand else _vrij().get_center())
	wind.queue_free()
	wind = null

func _zeg_letter(l: LetterDier) -> void:
	if wind == null: return
	wind.stil = true
	l.praat = true
	_beurt += 1                                              # wie net iets zei houdt zijn mond: de letter praat
	_spreekt = ""
	await klank(l.klank)
	if is_instance_valid(l): l.praat = false
	if wind != null and is_instance_valid(wind): wind.stil = false

## Het kind schrijft de letter met zijn vinger, en dan springt hij in het bord. Schrijven gaat alleen in hoofdletters, als blokletter (de eigenaar, 31 december 2026); lezen blijft in
## kleine letters. Daarom kijkt de kleine letter vanaf de rand van het vlak toe, en wordt de grote op het bord vanzelf weer de kleine: zo ziet een kind dat het dezelfde is.
func schrijf(k: String, i: int, zinnen: Array) -> void:
	if gestopt: return
	for n in k.length():                                     # een tweetekenklank (oo) is twee letters schrijven
		var t := k[n]
		vlak = TekenVlak.new()
		vlak.kort = n < k.length() - 1
		_boven.add_child(vlak)
		_leg_bord()
		_leg_vlak()
		vlak.vraag(t.to_upper(), "over")
		var kleintje := LetterDier.maak(t, 40.0)
		kleintje.name = "kleintje"
		kleintje.position = Vector2(vlak.size.x - kleintje.size.x - 8.0, 6.0)
		kleintje.kijkt = Vector2(-1, 1)
		kleintje.getikt.connect(func(_l: LetterDier) -> void: if _spreekt == "" and not _helpt: klank(k))
		vlak.add_child(kleintje)
		_wacht = {"soort": "schrijf", "wat": t.to_upper()}
		_laatste = "begin_groene_stip"
		if n == 0:
			var v := vlak
			_dan(func() -> void: for z: String in zinnen + ["schrijf_hem_groot", "begin_groene_stip"]: if is_instance_valid(v) and v.stil() > 0.0 or z == zinnen[0]: await zeg(z))
		var uit: Array = []
		vlak.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
		await tot(func() -> bool: return not uit.is_empty())
		if gestopt: return
		_wacht = {"soort": "", "wat": ""}
		Staat.schreef(t)
		if n == k.length() - 1: klank(k)
		await vlak.spring(bord.vak(i) if bord != null else Rect2(_vrij().get_center(), Vector2(40, 40)))
		if gestopt: return
		vlak.queue_free()
		vlak = null
	if bord != null:
		bord.zet_vast(i, k, true)
		hoor("bord_neer")
	_leg_bord()
	await pauze(0.3)

## Het kind kiest zelf een hoofdletter: de eerste van zijn naam, of een die het mooi vindt (`hint`, als het stil blijft). Geeft hem klein geschreven terug: "m".
func kies_letter(vraag: String, hint := "") -> String:
	if gestopt: return ""
	rek = LetterRek.new()
	_boven.add_child(rek)
	_leg_rek()
	hoor("bord_aan")
	_laatste = vraag
	var uit := [""]
	rek.gekozen.connect(func(k: String) -> void: uit[0] = k)
	rek.geraakt.connect(func(k: String) -> void:
		_stil = 0.0
		hoor("tik")
		_beurt += 1
		_spreekt = ""
		klank(k))
	_wacht = {"soort": "letter", "wat": ""}
	_dan(func() -> void: await zeg(vraag))
	var keer := 0
	while not gestopt and uit[0] == "":
		if not await tot(func() -> bool: return uit[0] != "", HINT_S) and not gestopt:
			keer += 1
			if rek.letter == "": await zeg(hint if keer % 2 == 1 and hint != "" else vraag)
	if gestopt: return ""
	_wacht = {"soort": "", "wat": ""}
	hoor("kies")
	rek.queue_free()
	rek = null
	return uit[0]

## Iemand springt ergens in of op (een bus, een doos) en blijft daar zitten, als plaatje boven `ding`. `kop` = zoveel kunstpixels van boven zijn er te zien; 0 = helemaal.
## Geeft het plaatje, met zijn id als meta "wie"; het dier zelf is dan weg.
func spring_in(wie: String, naar: Vector2, ding: String, kop := 0.0) -> Sprite2D:
	if not op_plek() or wereld.dier(wie) == null: return null
	var d: Node2D = wereld.dier(wie)
	hoor("boing")
	if not Hoofd.rust:
		var van: Vector2 = d.position
		var t := d.create_tween()
		t.tween_method(func(g: float) -> void: d.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 30.0), 0.0, 1.0, 0.45)
		await t.finished
	if not op_plek() or not is_instance_valid(d): return null
	var plaat := Platen.dier(d.plaat, "zit", 0)
	var s := Sprite2D.new()
	s.texture = plaat.tex
	s.centered = false
	s.z_index = wereld.ding(ding)["s"].z_index + 1
	if kop > 0.0:                                                # alleen het bovenste stuk van het plaatje: kop en schouders, met zijn kin op de rand
		var a := AtlasTexture.new()
		a.atlas = plaat.tex.atlas
		a.region = Rect2(plaat.tex.region.position, Vector2(plaat.tex.region.size.x, minf(plaat.tex.region.size.y, kop)))
		s.texture = a
		s.offset = Vector2(-a.region.size.x * 0.5, -a.region.size.y + 9.0)
	else: s.offset = plaat.schuif
	s.position = naar
	wereld.toneel().add_child(s)
	s.set_meta("wie", wie)
	wereld.haal_weg(wie)
	hoor("plof")
	return s

## Iets dat ernaast loopt: het verhaal wacht er niet op.
func _dan(f: Callable) -> void: await f.call()

# ------------------------------------------------------------------ het eind

## Bij welk stuk van dit hoofdstukje het begint: vooraan, of waar het kind was toen het wegging (?vanaf=2 voor proeven en foto's).
func vanaf() -> int:
	if Brug.uit_adres("vanaf") != "": return int(Brug.uit_adres("vanaf"))
	var w: Dictionary = Staat.gegevens["waar"]
	return int(w.get("deel", 0)) if int(w.get("hoofdstuk", 0)) == nummer else 0

func speel_delen(delen: Array[Callable], van: int) -> void:
	for i in range(van, delen.size()):
		if gestopt: return
		Staat.gegevens["waar"] = {"hoofdstuk": nummer, "deel": i}
		Staat.bewaar()
		await delen[i].call()

## Het hoofdstukje is uit: even feest (`stil`: niet, want iedereen slaapt), en op het beginscherm springt het knopje aan.
func klaar(stil := false) -> void:
	if gestopt: return
	stap("klaar")
	Staat.gegevens["waar"] = {}
	Staat.uit(nummer)
	hoor("einde")
	if op_plek() and not stil:
		for w: String in ["speler", "maatje"]: if wereld.dier(w) != null: doe(w, "juich", 1600)
		for i in 3: wereld.deeltjes().strooi("ster", Vector2(60 + i * 75, 200 + (i % 2) * 34), 14, 60.0)
	await pauze(0.8 if Hoofd.vlug else 1.9)
	if gestopt: return
	Hoofd.net_uit = nummer
	Hoofd.nu.naar_titel()
