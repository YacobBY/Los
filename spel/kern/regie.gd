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
##   await r.schuif_open(1)                                     er viel een letter tussenuit (soep - stoep): het bord breekt open, en de wind fluit door het gat
##   await r.vul_letter(1, "t", ["k", "m", "r", "f"], {...})    die letter vangen, in het gat schrijven, en het nieuwe woord lezen (schuift het bord zelf open als dat nog niet gebeurd is)
##   await r.dikke_letter(0, "l", "bloem", zinnen, hints)       achter de eerste letter zit er nog een: een tik, en hij springt eruit en rent weg (daarna vul_letter met "schuil")
##   await r.tik_eraf(["er_sprong_een_letter_voor"], hints)     er sprong een letter voor het woord die er niet hoort: een tik, en sproing, weg is hij
##   await r.spring_ervoor("z", "tegel", ["k", "m"])            een letter neemt een aanloop en gaat vooraan zitten; wie er nog meer rondspringt kijkt toe
##   await r.schrijf_woord("vos", zinnen)                       een leeg bordje: het kind schrijft het hele woord, klank voor klank, en leest het
##   var k := await r.kies_letter("welke_letter_van_jou")       het kind kiest zelf een hoofdletter
##   r.zet_erbij("kaart", sprite, waar)                         iets van het hoofdstukje zelf op de plek: het is te tikken en aan te wijzen zoals een ding van de plek
##   r.vondst("wortel", vlak, f)                                iets kleins om te vinden: f() speelt als het kind erop tikt terwijl het verhaal toch wacht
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
var _vroeg := []                        ## [kunstpixel, ms]: de laatste tik toen er nog niets te tikken viel
var _letters_nu: Array[String] = []     ## de letters die in dit hoofdstukje in de zak kwamen
var bord: WoordBord
var vlak: TekenVlak
var wind: LetterWind
var rek: LetterRek
var borden := {}                        ## ding -> NaamBord
var eigen := {}                         ## id -> Node2D: wat het hoofdstukje zelf op de plek zette (zet_erbij); zijn meta "vlak" is waar je kunt tikken, vanaf zijn plaats
var aanwijs := {}                       ## naam -> punt of vlak in kunstpixels: waar een zin over gaat als het geen ding, dier of bordje is ("gat in de sneeuw")
var stappen: Array[String] = []         ## alles wat al geweest is, voor proeven
var gelezen: Array[String] = []         ## en alles wat het kind las: "boom:goed", "boot:vinger"
var _boven := Control.new()
var _stap := ""
var _wacht := {"soort": "", "wat": ""}
var _spreekt := ""
var _beurt := 0
var _letter_tik := 0                    ## zo vaak tikte het kind een losse letter aan (zie zeg)
var _getikt := ""
var _stil := 0.0
var _laatste := ""                      ## de laatste vraag: een tik op de ballon of op Punt zegt hem nog eens
var _helpt := false                     ## er wordt nu een woord voorgedaan
var _vondsten := {}                     ## id -> [vlak (Rect2 of f() -> Rect2), f]: kleine dingen om te vinden
var _vindt := ""                        ## het kind vond net iets: het verhaal wacht even
var _geschreven := 0                    ## zoveel letters schreef het kind in dit hoofdstukje
var _script: RefCounted

func speel(hoofdstuk: int) -> void:
	nummer = hoofdstuk
	PratendPortret.gewoon()                                  # wie in een ander hoofdstukje iets op had is hier weer zichzelf
	_script = (load(Hoofd.hoofdstuk(hoofdstuk)) as GDScript).new()
	await _script.speel(self)

func stop() -> void:
	if gestopt: return
	gestopt = true
	_wacht = {"soort": "", "wat": ""}
	Oor.stop()
	Geluid.zwijg()
	Geluid.lus("")                                           # wat er tikte of floot houdt op, ook als het kind halverwege teruggaat
	get_tree().create_timer(4.0).timeout.connect(queue_free)      # wie nog op een tel wacht ziet dan dat het klaar is

func stand() -> Dictionary: return {"hoofdstuk": nummer, "stap": _stap, "wacht": _wacht, "zin": _spreekt, "gelezen": gelezen, "pen": _pen(), "schreef": _geschreven, "vindt": _vindt, "vondsten": _vondsten.keys()}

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
	for v: String in _vondsten:
		var q := _vlak_px(v)
		if q.has_area(): uit["vondst:" + v] = Rect2(wereld.op_scherm(q.position), q.size * wereld.maat())
	if vlak != null and is_instance_valid(vlak): uit["vlak"] = vlak.get_global_rect()
	if rek != null and is_instance_valid(rek):
		uit["kies_m"] = rek.vak_van("m")
		uit["potlood"] = rek.potlood()
		if rek.mag_klaar: uit["vinkje"] = rek.vinkje()
	return uit

func _vlak_van(w: String) -> Rect2:
	if w == "dikke_letter" and bord != null and bord.dik >= 0: return bord.vak(bord.dik)
	if w == "springer" and bord != null and bord.hurkt >= 0: return bord.vak(bord.hurkt)
	var d: Node2D = wereld.dier(w)
	if d != null and d.gezicht().has_area(): return Rect2(wereld.op_scherm(d.gezicht().position), d.gezicht().size * wereld.maat())
	if d != null or eigen.has(w) or aanwijs.has(w): return Rect2(wereld.op_scherm(_vlak_px(w).position), _vlak_px(w).size * wereld.maat())
	return wereld.ding_vlak(w)

## Waar iets is, in kunstpixels: een dier, iets van het hoofdstukje zelf, een vondst, een ding van de plek, of een plaats die het hoofdstukje een naam gaf. Leeg = nergens.
func _vlak_px(w: String) -> Rect2:
	if not op_plek(): return Rect2()
	if eigen.has(w):
		var n: Node2D = eigen[w]
		return Rect2(n.position + (n.get_meta("vlak") as Rect2).position, (n.get_meta("vlak") as Rect2).size) if is_instance_valid(n) and n.visible else Rect2()
	if _vondsten.has(w) and not (_vondsten[w][0] is String): return _vondsten[w][0].call() if _vondsten[w][0] is Callable else _vondsten[w][0]
	if _vondsten.has(w) and _vondsten[w][0] != w: return _vlak_px(_vondsten[w][0])
	if wereld.dier(w) != null: return wereld.dier(w).vlak()
	if aanwijs.has(w): return aanwijs[w] if aanwijs[w] is Rect2 else Rect2(aanwijs[w] - Vector2(14, 14), Vector2(28, 28))
	return wereld.vlak_van(w)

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
	eigen = {}
	aanwijs = {}
	_vondsten = {}
	_boven.name = "boven"
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paneel = Paneel.new()
	paneel.toont = _mag_onderin
	wereld.hang_op(_boven)
	wereld.hang_op(paneel)
	_boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paneel.getikt.connect(_op_paneel)
	wereld.resized.connect(_leg)
	if not Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.connect(_leg)
	wereld.getikt.connect(_op_tik)
	wereld.dier_getikt.connect(_op_tik)
	wereld.eerst = _eerst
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
	var klein := vlak != null and is_instance_valid(vlak) or wind != null and is_instance_valid(wind) or rek != null and is_instance_valid(rek)
	var b := minf(v.size.x - 36.0, 420.0)
	var hoog := 0.42 if not bord.blad else 0.5
	bord.size = Vector2(b * (0.62 if klein else 1.0), (b * hoog) * (0.62 if klein else 1.0)) if not (klein and bord.blad) else Vector2(b * 0.78, b * 0.36)
	bord.pivot_offset = bord.size * 0.5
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
	var op := bord.position.y + bord.size.y + 14.0 if bord != null and is_instance_valid(bord) else v.position.y      # hangt er een bord, dan staat het rek eronder
	var hoog := v.end.y - op
	rek.size = Vector2(minf(v.size.x - 24.0, 440.0), minf(hoog - (40.0 if op == v.position.y else 14.0), 420.0))
	rek.position = Vector2((v.size.x - rek.size.x) * 0.5, op + (maxf(16.0, (hoog - rek.size.y) * 0.6) if op == v.position.y else 0.0))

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

## Van dichtbij kijken: twee keer zo groot, met dit punt (kunstpixels) in het midden. Zonder punt weer gewoon.
func dichtbij(waar := Vector2.INF) -> void:
	if not op_plek(): return
	if waar == Vector2.INF:
		wereld.van_dichtbij(1.0)
		return
	var hoog: float = paneel.position.y / wereld.maat() if wereld.maat() > 0.0 else 320.0      # zoveel rijen zijn er vrij, op gewone grootte
	var meer: float = wereld._meer
	wereld.van_dichtbij(2.0, waar.x, clampf(waar.y + meer * 0.5 - hoog * 0.25, 0.0, maxf(0.0, 360.0 + meer * 0.5 - hoog * 0.5)))      # nooit voorbij de onderrand

# ------------------------------------------------------------------ praten

func zeg(ids: Variant) -> void:
	var tik := _letter_tik
	for id: String in (ids if ids is Array else [ids]):
		if gestopt or tik != _letter_tik: return             # het kind tikte intussen een letter aan: die zegt nu zijn klank, en de rest van dit rijtje komt er niet meer doorheen ("Pak hem er maar uit", als hij al gepakt is)
		await _zeg_een(id)

func _zeg_een(id: String) -> void:
	await tot(func() -> bool: return not _helpt or _vindt != "")
	if gestopt: return
	_beurt += 1
	var b := _beurt
	var z := Zinnen.van(id)
	_spreekt = id
	paneel.zeg(z["wie"] if not z.get("uit_beeld", false) else "", str(z.get("gevoel", "neutraal")), z["tekst"])      # wie er niet is, zie je ook niet in de balk
	var d: Node2D = wereld.dier("maatje" if z["wie"] == "punt" else z["wie"])
	if d != null:                                            # wie breed op een ei zit of omhoog kijkt, praat ook zo
		var hoe: String = d.houding.trim_suffix("B") + "_praat"
		d.doe(hoe if d.houding != "" and d.heeft(hoe + "A") else "praat", 600 if d.houding == "" else 900)
	if d != null and z["wie"] != "punt": d.zet_wolk(true)      # zo zie je wie er praat
	if d == null and not wereld.ding(z["wie"]).is_empty() and z["wie"] != "spook": _ding_praat(z["wie"], id)      # het spook ligt onder een trein: dat doet het hoofdstukje zelf
	if z.has("kijk"): wijs(z["kijk"])
	await _klink("nl/" + id, func() -> bool: return b != _beurt)
	if is_instance_valid(d) and z["wie"] != "punt": d.zet_wolk(_wacht["soort"] == "tik" and _wacht["wat"] == z["wie"])
	if gestopt or b != _beurt: return
	await pauze(ADEM_S)
	if b == _beurt: _spreekt = ""

## Een ding dat praat (de vent aan de waslijn): het wipt zolang het wat zegt.
func _ding_praat(ding: String, id: String) -> void:
	while op_plek() and _spreekt == id and not Hoofd.rust:
		wereld._schok(wereld.ding(ding))
		await pauze(0.5)

## Hier gaat het over: een ring om het ding of het dier, zijn bordje wiebelt, en Kat en Punt kijken erheen. Een kind dat "kijk" hoort moet meteen zien wat er bedoeld wordt.
func wijs(wat: String) -> void:
	if not op_plek(): return
	if wat == "borden":
		for n: NaamBord in borden.values(): if is_instance_valid(n) and n.visible: n.schud()
		for n: Variant in eigen.values(): if is_instance_valid(n) and n is Blad:      # de vellen op de aanplakborden, om de beurt
			n.schud()
			KijkRing.op(wereld, n.position, 34.0)
			await pauze(1.0)
			if not op_plek(): return
		return
	var waar := Vector2.INF
	var straal := 24.0
	var dier: Node2D = wereld.dier("speler" if wat == "kat" else wat)
	if dier != null:
		var g: Rect2 = dier.gezicht()
		waar = g.get_center()
		if wat != "kat": dier.doe("wuif", 1100)
	elif wat in ["gat", "bordje"] and bord != null and is_instance_valid(bord):      # het grote bord hangt ervoor: dan gaat het daarover
		bord.wijs_gat()
		return
	elif eigen.has(wat) or aanwijs.has(wat) or not wereld.ding(wat).is_empty():
		var v := _vlak_px(wat)
		if not v.has_area(): return
		waar = v.get_center()
		straal = clampf(maxf(v.size.x, v.size.y) * 0.62, 20.0, 52.0)
		if eigen.has(wat) and eigen[wat] is Blad: eigen[wat].schud()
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
	var oud := [1 if Geluid.zegt() == id else 0]             # dezelfde stem klinkt nog (de m die net geschreven is, en nu de m van m-aa-n): zijn einde komt eerst binnen, en dat is niet het onze. Anders was de nieuwe meteen "klaar" en bleef er van de eerste klank een tikje over
	var af := func(uit: String) -> void:
		if uit != id: return
		if oud[0] > 0: oud[0] -= 1
		else: klaar[0] = true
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
	if gestopt or _vindt != "": return
	_getikt = id
	_stil = 0.0
	if id == "maatje" and _wacht["soort"] == "tik" and _wacht["wat"] != "maatje": herhaal()

## Iets van het hoofdstukje zelf op de plek: `n` hangt dan in het toneel op `waar` (kunstpixels), en is te tikken en aan te wijzen. `vlak` = waar je kunt tikken, vanaf `waar`; zonder vlak
## is het de plaat van een Sprite2D. `z` = hoe ver naar voren (0 = zoals een ding dat daar staat).
func zet_erbij(id: String, n: Node2D, waar: Vector2, vlak := Rect2(), z := 0) -> Node2D:
	if not op_plek():
		n.queue_free()
		return null
	if eigen.has(id) and is_instance_valid(eigen[id]) and eigen[id] != n: eigen[id].queue_free()
	if not vlak.has_area() and n is Sprite2D and n.texture != null: vlak = Rect2(n.offset, n.texture.get_size())
	n.position = waar
	n.z_index = z if z != 0 else wereld.laag(waar)
	n.set_meta("vlak", vlak)
	if n.get_parent() == null: wereld.toneel().add_child(n)
	if n is Sprite2D and n.material == null: n.material = wereld.licht_voor(false)      # in de avond wordt het mee donker
	eigen[id] = n
	return n
func haal_weg(id: String) -> void:
	if eigen.has(id) and is_instance_valid(eigen[id]): eigen[id].queue_free()
	eigen.erase(id)

## Een plaatje uit een atlas (beeld/<atlas>.json) als Sprite2D, met zijn voetpunt op (0, 0).
static func plaatje(atlas: String, naam: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	var q := Platen.plaat(atlas, naam)
	if q != null:
		s.texture = q.tex
		s.offset = q.schuif
	return s

## Iets kleins om te vinden. Het kind tikt erop terwijl het verhaal op een tik of op lezen wacht, en dan speelt `f`; daarna gaat het verhaal verder waar het was. `waar` = een Rect2 in
## kunstpixels, een f() -> Rect2, of de naam van een dier of ding. Met `leest` leest het kind er iets bij: dat kan alleen als het verhaal op een tik wacht. Zonder f is hij weer weg.
func vondst(id: String, waar: Variant = null, f := Callable(), leest := false) -> void:
	if f.is_valid(): _vondsten[id] = [waar, f, leest]
	else: _vondsten.erase(id)

func _vind(id: String) -> void:
	var v: Array = _vondsten[id]
	_vindt = id
	_stil = 0.0
	var was := _wacht
	var vraag := _laatste
	var luistert: bool = was["soort"] in ["lees", "kies"]
	if luistert:
		_helpt = true                                        # het oor houdt op, en begint straks opnieuw: dit telt niet als een poging
		if Oor.bezig(): Oor.stop()
	stappen.append("vondst:" + id)
	await v[1].call()
	_laatste = vraag
	if gestopt: return
	_wacht = was
	_vindt = ""
	if luistert:
		paneel.hoofd.zet("punt", "blij")
		_helpt = false

## Eerst kijken of een tik voor iets van het hoofdstukje zelf is. `op_ding` = de vinger ligt op een ding van de plek.
func _eerst(px: Vector2, _op_ding: bool) -> bool:
	if gestopt or _vindt != "": return true
	if _wacht["soort"] == "": _vroeg = [px, Time.get_ticks_msec()]
	var wil: String = _wacht["wat"] if _wacht["soort"] == "tik" else ""
	if (eigen.has(wil) or aanwijs.has(wil)) and _vlak_px(wil).grow(7.0).has_point(px):
		_op_tik(wil)
		return true
	if not _wacht["soort"] in ["tik", "lees", "kies"] or _spreekt != "" or _helpt: return false
	var mag: Array = _vondsten.keys().filter(func(v: String) -> bool: return v != wil and (_wacht["soort"] == "tik" or not _vondsten[v][2]) and _vlak_px(v).grow(4.0).has_point(px))
	if mag.is_empty(): return false
	if wil != "" and wereld.dier(wil) != null and wereld.dier(wil).vlak().grow(-3.0).has_point(px): return false      # waar het verhaal op wacht gaat voor
	mag.sort_custom(func(a: String, b: String) -> bool: return _vlak_px(a).get_area() < _vlak_px(b).get_area())
	_vind(mag[0])
	return true

## Wacht op een tik op een dier of een ding van de plek. Blijft het stil, dan komen de hints; daarna wijst Punt het aan (het gloeit).
func tik(wat: String, hints: Array = [], vraag := "") -> void:
	if gestopt: return
	_wacht = {"soort": "tik", "wat": wat}
	if vraag != "": _laatste = vraag
	_getikt = ""
	var zelf := eigen.has(wat) or aanwijs.has(wat)
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(true)
	elif not zelf:
		wereld.gegevens["tikbaar"] = [wat]
		wereld.maak_tikbaar()
	if not _vroeg.is_empty() and Time.get_ticks_msec() - _vroeg[1] < 4000 and _vlak_px(wat).grow(7.0).has_point(_vroeg[0]): _getikt = wat      # het kind tikte al terwijl Punt het nog vroeg: dat telt ook
	_vroeg = []
	var nr := 0
	while not gestopt and _getikt != wat:
		if not await tot(func() -> bool: return _getikt == wat or _vindt != "", HINT_S * 0.4) and not gestopt: _gloei(wat)      # wie niet weet waar, ziet het nog eens
		if await tot(func() -> bool: return _getikt == wat or _vindt != "", HINT_S * 0.6):
			if _getikt == wat: break
			await tot(func() -> bool: return _vindt == "")      # even iets anders gevonden
			if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(true)
			continue
		if gestopt: return
		if nr < hints.size(): await zeg(hints[nr])
		elif vraag != "": await zeg(vraag)
		_gloei(wat)
		if borden.has(wat): borden[wat].schud()
		nr += 1
	if gestopt: return
	if wereld.dier(wat) != null: wereld.dier(wat).zet_wolk(false)
	wereld.gloei([])
	_wacht = {"soort": "", "wat": ""}
	hoor("kies")

func _gloei(wat: String) -> void:
	if not op_plek(): return
	if eigen.has(wat) or aanwijs.has(wat): _gloei_zelf(wat)
	elif wereld.dier(wat) == null: wereld.gloei([wat])
	else: KijkRing.op(wereld, wereld.dier(wat).voet() - Vector2(0, 16), 26.0)

## Iets van het hoofdstukje zelf gloeit, tot erop getikt is.
func _gloei_zelf(wat: String) -> void:
	KijkRing.op(wereld, _vlak_px(wat).get_center(), 26.0)
	if Hoofd.rust or not eigen.has(wat): return
	var n: Node2D = eigen[wat]
	while is_instance_valid(n) and op_plek() and _wacht["soort"] == "tik" and _wacht["wat"] == wat:
		n.self_modulate = Color.WHITE.lerp(Color(1.34, 1.28, 1.1), 0.5 - 0.5 * cos(Time.get_ticks_msec() * 0.0034))
		await get_tree().process_frame
	if is_instance_valid(n): n.self_modulate = Color.WHITE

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
	if not blijft: s.queue_free()
	elif is_instance_valid(k) and is_instance_valid(s):      # gaat straks met het kaartje mee weg. Niet los in het kaartje: dat is een doos, en die rekt hem uit tot hij het hele kaartje vult (een bruine veeg over de zin)
		var hier := s.global_position
		var houder := Control.new()
		houder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.add_child(houder)
		s.reparent(houder)
		await get_tree().process_frame                       # de doos legt de houder nu pas neer
		if is_instance_valid(s): s.global_position = hier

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
	if Klanken.GREPEN.has(b.woord) and not "gat" in b.stand:      # e - gel: stuk voor stuk, en dan het hele woord
		var i := 0
		for n: int in Klanken.GREPEN[b.woord]:
			if gestopt or not is_instance_valid(b): return
			b.licht_op(i, i + n - 1)
			await _stuk(b.woord, int(i > 0))
			await pauze(0.14)
			i += n
		if is_instance_valid(b): b.licht_op(-1)
		await pauze(0.1)
	if Klanken.heel(b.woord) and not "gat" in b.stand:       # spoor, wind: dat woord zegt het bord alleen heel
		b.gelezen = true
		await woord(b.woord)
		if is_instance_valid(b): b.gelezen = false
		return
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

## Een stuk van een lang woord: 0 = "e", 1 = "gel".
func _stuk(w: String, nr: int) -> void:
	if Hoofd.vlug: return
	var id := "woord/%s_%d" % [w, nr + 1]
	if ResourceLoader.exists("res://stem/%s.ogg" % id): await _klink(id)
	else: await pauze(0.5)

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

## Een vel van het aanplakbord, van dichtbij: een zin met een woord erin dat uit blokjes bestaat. `leeg` = welke blokjes er nog niet zijn.
func toon_blad(voor: String, woord_: String, na: String, leeg: Array = []) -> void:
	if not op_plek(): return
	await sluit_bord()
	if not op_plek(): return
	bord = WoordBord.new()
	bord.name = "bord"
	_boven.add_child(bord)
	bord.getikt.connect(_op_blokje)
	bord.zet_blad(voor, woord_, na)
	bord.leeg(leeg)
	_leg_bord()
	hoor("papier")
	if Hoofd.rust: return
	bord.pivot_offset = bord.size * 0.5
	bord.scale = Vector2(0.2, 0.2)
	var t := create_tween()
	t.tween_property(bord, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

func sluit_bord() -> void:
	Geluid.lus("")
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
	if not gestopt and bord != null and bord.dik >= 0 and _wacht["wat"] == "dikke_letter" and i == bord.dik:
		_op_tik("dikke_letter")
		return
	if not gestopt and bord != null and bord.hurkt >= 0 and i == bord.hurkt and _wacht["wat"] == "springer":
		_op_tik("springer")
		return
	if gestopt or _helpt or _spreekt != "" or bord == null: return
	_helpt = true
	if Oor.bezig(): Oor.stop()
	var b := bord
	if i >= 0 and i == b.hurkt and b.plakt:                  # deze wil er best af, maar hij plakt: er rekt een draad lijm uit, en hij floept terug
		hoor("zwiep", -4.0)
		b.trek()
		await klank(b.klanken[i])
		hoor("plop")
	elif i >= 0 and b.stand[i] != "gat" and Klanken.GREPEN.has(b.woord) and b.hurkt < 0:      # in een lang woord zegt een blokje het stuk waar het in zit
		var eerste: int = Klanken.GREPEN[b.woord][0]
		b.licht_op(0 if i < eerste else eerste, eerste - 1 if i < eerste else b.klanken.size() - 1)
		await _stuk(b.woord, int(i >= eerste))
		if is_instance_valid(b): b.licht_op(-1)
	elif i >= 0 and b.stand[i] != "gat":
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
	pak_letter(oud)
	await zeg("luister_boot")
	await _maak_af(b, i, goed, anderen, {"vraag": "welke_eind"}.merged(zinnen, true))

## Er viel een letter tussenuit. Het bord met het woord dat er nog staat hangt er al; het breekt open voor blokje `i`, en de wind fluit door het gat. `bordje` = het kleine bordje op de plek
## dat meedoet: "s  oep".
func schuif_open(i: int, zinnen: Variant = ["hier_zit_een_gat", "letter_uit_gevallen"], bordje := "", breek := true) -> void:
	if gestopt or bord == null: return
	var b := bord
	hoor("krak" if breek else "schuif")
	if borden.has(bordje):
		var k := b.klanken.duplicate()
		k.insert(i, "  ")
		borden[bordje].zet("".join(k))
		borden[bordje].schud()
	if breek: Geluid.lus("windgat", 4.0)
	await b.schuif_open(i, breek)
	await zeg(zinnen)

## De letter die in het gat hoort: het bord zegt het woord zoals het moet zijn, het kind vangt de klank die erbij kwam, schrijft hem in het gat, en leest wat er nu staat.
## zinnen: net als bij wissel_letter, en "tussen": f() = wat er nog gebeurt tussen het horen en het vangen, "moet" = het hele woord, als er meer gaten zijn; "hoor": false = het bord zegt het niet voor; "nu": "" = er wordt niet meteen gelezen;
func vul_letter(i: int, goed: String, anderen: Array, zinnen := {}) -> void:
	if gestopt or bord == null: return
	if not "gat" in bord.stand: await schuif_open(i, zinnen.get("open", ["hier_zit_een_gat", "letter_uit_gevallen"]), zinnen.get("bordje", ""), zinnen.get("breek", true))
	if gestopt or bord == null: return
	await _maak_af(bord, i, goed, anderen, {"vraag": "wat_hoor_je_erbij", "traag": true}.merged(zinnen, true))

## Achter letter `i` heeft zich een andere verstopt: er steekt een randje uit, en hij wiebelt. Het kind tikt erop: de andere springt tevoorschijn, zegt zijn klank en rent de plek in.
## Daarna staan er minder letters dan je hoort: vul_letter(i + 1, klank, ...) maakt het woord af. `hints` = wat er gezegd wordt als het stil blijft.
func dikke_letter(i: int, klank_: String, zinnen: Variant, hints: Array = []) -> void:
	if gestopt or bord == null: return
	var b := bord
	b.zet_dik(i, klank_)
	hoor("ritsel")
	await zeg(zinnen)
	if gestopt: return
	_wacht = {"soort": "tik", "wat": "dikke_letter"}
	_getikt = ""
	var nr := 0
	while not gestopt and _getikt != "dikke_letter":
		if await tot(func() -> bool: return _getikt == "dikke_letter", HINT_S): break
		if gestopt: return
		await zeg(hints[mini(nr, hints.size() - 1)] if not hints.is_empty() else (zinnen if zinnen is String else zinnen[-1]))
		VeegWijzer.op(_boven, b.vak(i))
		nr += 1
	if gestopt: return
	_wacht = {"soort": "", "wat": ""}
	var vak := b.vak(i)
	b.zet_dik(-1)
	b.licht_op(i)
	hoor("plop_los")
	var l := LetterDier.maak(klank_, 64.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.add_child(l)
	l.global_position = vak.get_center() - l.size * 0.5
	l.praat = true
	if not Hoofd.rust:
		var op := l.position
		var t := create_tween()
		t.tween_method(func(g: float) -> void: l.position = op + Vector2(70.0 * g, 90.0 * g * g - 70.0 * sin(g * PI)), 0.0, 1.0, 0.5)
		await t.finished
	await klank(klank_)
	l.praat = false
	hoor("zwiep")
	if not Hoofd.rust:                                       # en weg is hij, met kleine sprongetjes
		var van := l.position
		var naar := Vector2(wereld.size.x + 90.0, paneel.position.y - 130.0)
		var t := create_tween()
		t.tween_method(func(g: float) -> void: l.position = van.lerp(naar, g) - Vector2(0, absf(sin(g * PI * 4.0)) * 34.0), 0.0, 1.0, 0.95)
		await t.finished
	l.queue_free()

## Een letter die ervoor sprong en er niet hoort: hij zit gehurkt vooraan, en wiebelt. Een tik, en sproing, weg is hij; wat er overblijft is het woord zelf. `bordje` = het kleine bordje dat meedoet.
func tik_eraf(zinnen: Variant, hints: Array, bordje := "") -> void:
	if gestopt or bord == null: return
	var b := bord
	b.stand[0] = "los"
	b.hurkt = 0
	b.queue_redraw()
	hoor("ritsel")
	await zeg(zinnen)
	if gestopt: return
	_wacht = {"soort": "tik", "wat": "springer"}
	_getikt = ""
	var nr := 0
	while not gestopt and _getikt != "springer":
		if await tot(func() -> bool: return _getikt == "springer", HINT_S): break
		if gestopt: return
		await zeg(hints[mini(nr, hints.size() - 1)])
		VeegWijzer.op(_boven, b.vak(0))
		nr += 1
	if gestopt or not is_instance_valid(b): return
	_wacht = {"soort": "", "wat": ""}
	var k := b.klanken[0]
	var vak := b.vak(0)
	hoor("boing", 2.0)
	b.eraf(0)
	if borden.has(bordje):
		borden[bordje].zet("".join(b.klanken.slice(1)) if b.klanken[0] == "" else b.woord)
		borden[bordje].schud()
	var l := LetterDier.maak(k, 58.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.add_child(l)
	l.global_position = vak.get_center() - l.size * 0.5
	klank(k)
	await _springt_naar(l, Vector2(wereld.size.x + 80.0, paneel.position.y - 120.0), 3, 1.0)
	l.queue_free()

## Hij springt als een sprinkhaan: in zoveel sprongen naar een punt (links boven in `_boven`).
func _springt_naar(l: LetterDier, naar: Vector2, sprongen: int, s: float, hoog := 64.0) -> void:
	if Hoofd.rust:
		l.position = naar
		return
	var van := l.position
	for i in sprongen:
		var a := van.lerp(naar, float(i) / sprongen)
		var z := van.lerp(naar, float(i + 1) / sprongen)
		if i > 0: hoor("boing", -12.0)
		var t := create_tween()
		t.tween_method(func(g: float) -> void:
			if not is_instance_valid(l): return
			l.position = a.lerp(z, g) - Vector2(0, sin(g * PI) * hoog)
			l.rotation = sin(g * PI) * 0.2, 0.0, 1.0, s / sprongen)
		await t.finished
		if gestopt or not is_instance_valid(l): return
		await pauze(0.06)

## Een letter neemt een aanloop, en plop: hij zit vooraan op het bord. `mee` = de andere letters die rondspringen: die blijven nog even kijken en springen dan weg.
func spring_ervoor(k: String, bordje := "", mee: Array = [], plakt := true) -> void:
	if gestopt or bord == null: return
	var b := bord
	var grond := paneel.position.y - 96.0
	var rest: Array[LetterDier] = []
	for i in mee.size() + 1:
		var l := LetterDier.maak(k if i == 0 else mee[i - 1], 52.0)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boven.add_child(l)
		l.position = Vector2(wereld.size.x + 30.0, grond)
		rest.append(l)
		_dan(_springt_naar.bind(l, Vector2(wereld.size.x * (0.74 - 0.16 * i), grond - (i % 2) * 26.0), 3 + i % 2, 1.1 + 0.1 * i))
		await pauze(0.12)
	await pauze(1.3)
	if gestopt or not is_instance_valid(b): return
	var s := rest[0]
	hoor("zwiep", -6.0)
	await _springt_naar(s, s.position + Vector2(26, 0), 1, 0.3, 12.0)      # een aanloop: eerst een stapje terug
	hoor("boing", 2.0)
	await _springt_naar(s, b.vak(0).get_center() - Vector2(b.vak(0).size.x * 0.9, 0) - s.size * 0.5, 1, 0.5, 90.0)
	if gestopt or not is_instance_valid(b): return
	s.queue_free()
	hoor("plop")
	b.erbij(0, k)
	b.plakt = plakt
	if borden.has(bordje):
		borden[bordje].zet(b.woord)
		borden[bordje].schud()
	await klank(k)
	for l in rest.slice(1): _dan(func() -> void:
		await _springt_naar(l, Vector2(-90.0, grond), 4, 1.2)
		if is_instance_valid(l): l.queue_free())
	await pauze(0.2)

## De letters liggen klaar in een kist. Het kind zegt een klank, of tikt er een aan; `blaast` (een f()) blaast hem op plaats `i` van het bord, en dan hoor je wat er staat. Is het geen woord,
## dan waait hij er weer af, en mag er nog een. Het oor luistert mee naar het hele woord; verstaat het niets, dan wijst Punt op de kist.
func blaas_letter(goed: String, anderen: Array, i: int, moet: String, blaast: Callable, zinnen: Dictionary) -> void:
	if gestopt or bord == null: return
	var b := bord
	var k := LetterZak.open(goed, anderen)
	k.kist = true
	wind = k
	_boven.add_child(wind)
	_leg_bord()
	_leg_wind()
	hoor("knars", -6.0)
	var keus: Array = [null, false]                          # de letter, en: hoorde het oor een stem die het niet verstond?
	k.getikt.connect(func(l: LetterDier, _ja: bool) -> void: if keus[0] == null: keus[0] = l)
	k.gemist.connect(func() -> void: if _spreekt == "" and keus[0] == null and zinnen.has("leeg"): zeg(zinnen["leeg"]))
	_wacht = {"soort": "vang", "wat": goed}
	while not gestopt:
		_klank_gehoord(moet, goed, k, keus)
		var tikken: int = zinnen["hints"].size() - 1          # de laatste hint: of tik er een aan
		var nr := 0 if Oor.kan() else tikken
		while not gestopt and keus[0] == null:
			await tot(func() -> bool: return keus[0] != null or keus[1] and nr < 3, HINT_S)
			if gestopt: return
			if keus[0] != null: break
			if keus[1]: nr = maxi(nr, tikken)                 # het kind zei een klank, en het oor verstaat er geen een los: zeg dan meteen dat tikken ook mag
			keus[1] = false
			await zeg(zinnen["hints"][mini(nr, zinnen["hints"].size() - 1)])
			nr += 1
			if nr >= 3: k.wijs()
		if gestopt: return
		if Oor.bezig(): Oor.stop()
		var l: LetterDier = keus[0]
		await _zeg_letter(l)
		if gestopt or not is_instance_valid(b): return
		if l.klank == goed: break
		await blaast.call()
		if gestopt or not is_instance_valid(b): return
		l.modulate.a = 0.0                                   # hij is uit de kist, en zit op het bord
		b.probeer(i, l.klank)
		hoor("plop")
		await pauze(0.3)
		await woord("".join(b.klanken))
		await zeg(zinnen["geen_woord"])
		await blaast.call()
		if gestopt or not is_instance_valid(b): return
		b.probeer(i, "")
		hoor("zwiep")
		l.modulate.a = 1.0
		await zeg(zinnen["nog_een"])
		keus[0] = null
	if gestopt: return
	_wacht = {"soort": "", "wat": ""}
	await blaast.call()
	if gestopt or not is_instance_valid(b): return
	hoor("ster")
	await wind.vang(keus[0], b.vak(i).get_center())
	wind.queue_free()
	wind = null

## Het oor luistert ernaast. Hoort het het hele woord, dan telt dat als de goede klank.
func _klank_gehoord(moet: String, goed: String, k: LetterZak, keus: Array) -> void:
	await tot(func() -> bool: return _spreekt == "")
	while not gestopt and Oor.kan() and keus[0] == null and is_instance_valid(k) and wind == k:
		var u := await _luister([moet], func(_s: Dictionary) -> void: pass)
		if gestopt or keus[0] != null or not is_instance_valid(k): return
		if u["soort"] == "goed":
			for l in k.letters: if l.klank == goed: keus[0] = l
			return
		if u["soort"] == "geen": return
		if u["soort"] == "stem": keus[1] = true
		await tot(func() -> bool: return _spreekt == "" and not keus[1] or keus[0] != null)
		await pauze(0.6)

## Een leeg bordje: het bord zegt het woord, en het kind schrijft het helemaal zelf, klank voor klank. Dan leest het wat er staat.
func schrijf_woord(w: String, zinnen: Variant = [], nu := "wat_staat_er_nu") -> void:
	if gestopt: return
	await toon_bord(w)
	if gestopt or bord == null: return
	var b := bord
	var k := b.klanken.duplicate()
	b.leeg(range(k.size()))
	await woord(w)
	if k.size() > 1:
		for i in k.size():
			if gestopt or not is_instance_valid(b): return
			b.licht_op(i)
			await klank(k[i])
			await pauze(0.1)
		b.licht_op(-1)
	for i in k.size():
		await schrijf(k[i], i, (zinnen if zinnen is Array else [zinnen]) if i == 0 else [])
		if gestopt or not is_instance_valid(b): return
	await _hak(b)
	b.gelezen = false
	if nu != "": await lees_bord("", nu)

## Het gat is er. Het woord klinkt, dan komt de vraag; vangen, schrijven, en lezen wat er nu staat.
func _maak_af(b: WoordBord, i: int, goed: String, anderen: Array, zinnen: Dictionary) -> void:
	if gestopt: return
	var heel := b.klanken.duplicate()
	heel[i] = goed
	var moet: String = zinnen.get("moet", "".join(heel))
	if zinnen.has("tussen"):                                 # er gebeurt eerst nog iets op de plek, en dan klinkt het woord nog eens
		await _hoor_het_woord(b, moet, i)
		await zinnen["tussen"].call()
	if gestopt: return
	if zinnen.get("hoor", true):
		await _hoor_het_woord(b, moet, i)
		await zeg(zinnen["vraag"])
	if gestopt: return
	await vang(goed, anderen, zinnen.get("vang", "vang_hem"), func() -> void: await _hoor_het_woord(b, moet, i, zinnen.get("traag", false)), zinnen.get("schuil", []), zinnen.get("ander", "hoort_ergens_anders"), zinnen.get("zak", false), i)
	Geluid.lus("")
	if gestopt: return
	await schrijf(goed, i, zinnen.get("vast", ["gevangen", "waait_niet_weg"]))
	if gestopt or not is_instance_valid(b): return
	if zinnen.has("bordje") and borden.has(zinnen["bordje"]):      # op het kleine bordje in de plek staat hij er nu ook: anders staat daar nog "est" terwijl het grote al "nest" zegt
		borden[zinnen["bordje"]].zet("".join(b.klanken))
		borden[zinnen["bordje"]].schud()
	if zinnen.get("nu", "-") == "": return
	await _hak(b)
	b.gelezen = false
	await lees_bord("", zinnen.get("nu", "wat_staat_er_nu"))

## Het woord dat er moet komen, eerst heel en dan in klanken; waar het gat is hoor je de klank, en zie je het gat. `traag` = nog eens, heel langzaam.
func _hoor_het_woord(b: WoordBord, moet: String, i: int, traag := false) -> void:
	var klinkt := Klanken.van(moet)
	var tik := _letter_tik                                   # tikt het kind intussen een letter aan, dan houdt het voordoen op: die letter praat nu, en wie de goede ving hoeft niet te wachten tot het woord uit is
	await woord(moet)
	if tik != _letter_tik: return
	await pauze(0.25 if not traag else 0.5)
	if Klanken.heel(moet):                                   # spoor: eerst heel, en dan alleen het eind
		if gestopt or not is_instance_valid(b) or tik != _letter_tik: return
		b.licht_op(i)
		b.wijs_gat()
		await klank(klinkt[i] if i < klinkt.size() else "")
		if is_instance_valid(b): b.licht_op(-1)
		return
	for n in b.klanken.size():
		if gestopt or not is_instance_valid(b): return
		if tik != _letter_tik: break
		b.licht_op(n)
		if n == i: b.wijs_gat()
		await klank(klinkt[n] if n < klinkt.size() else b.klanken[n])
		if tik != _letter_tik: break
		await pauze(0.1 if not traag else 0.45)
	if is_instance_valid(b): b.licht_op(-1)

## Deze letter gaat in de zak van het kind. Onderin staan alleen de letters die het in dit hoofdstukje kreeg, of eerder in dit verhaal: wie een oud hoofdstukje nog eens speelt, ziet
## geen letters die pas later komen.
func pak_letter(k: String) -> void:
	var d := "letter/" + k
	if not d in _letters_nu: _letters_nu.append(d)
	var van: Array = Staat.gegevens["van"].get(d, [])
	if not nummer in van: van.append(nummer)
	Staat.gegevens["van"][d] = van
	Staat.pak(d)

func _mag_onderin(d: String) -> bool:
	return d in _letters_nu or Staat.gegevens["van"].get(d, []).any(func(n: Variant) -> bool: return int(n) < nummer and (int(n) - 1) / 5 == (nummer - 1) / 5)

## Een letter die ergens in zat (een strik): hij zegt zijn klank, en springt in de zak van het kind. `waar` in kunstpixels van de plek.
func letter_mee(k: String, waar: Vector2) -> void:
	if not op_plek(): return
	pak_letter(k)
	var l := LetterDier.maak(k, 62.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boven.add_child(l)
	l.global_position = wereld.op_scherm(waar) - l.size * 0.5
	hoor("plop")
	l.gloeit = true
	l.praat = true
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(l, "scale", Vector2.ONE, 0.35).from(Vector2(0.2, 0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await t.finished
	await klank(k)
	await pauze(0.5)
	if gestopt: return
	l.praat = false
	var hier := l.global_position + l.size * 0.5
	l.queue_free()
	await _waai_van_het_bord(k, hier)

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
func vang(goed: String, anderen: Array, zin: Variant, nog_eens := Callable(), schuil: Array = [], ander_zin := "hoort_ergens_anders", zak := false, gat := -1) -> void:
	if gestopt: return
	wind = LetterZak.open(goed, anderen) if zak else LetterSpring.los(goed, anderen) if springt else LetterWind.maak(goed, anderen) if schuil.is_empty() else LetterZoek.verstop(goed, anderen, schuil, wereld)
	_boven.add_child(wind)
	_leg_bord()
	_leg_wind()
	if zak: hoor("tas_in")
	elif springt: hoor("boing")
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
		if ander[0] != "": wind.stil = true                  # de letters hangen stil en luisteren mee: wie overal tikt is niet sneller dan wie luistert
		if ander[0] != "" and keer == 1: await zeg(ander_zin)
		ander[0] = ""
		if gevangen[0] != null: break
		if nog_eens.is_valid():
			var tik := _letter_tik
			await zeg("luister_nog_eens")
			if tik == _letter_tik: await nog_eens.call()         # tikte het kind al een letter aan, dan praat die, en komt het voordoen er niet doorheen
		if gestopt or wind == null: return
		wind.stil = false
		if keer >= 2: wind.wijs()
	if gestopt: return
	_wacht = {"soort": "", "wat": ""}
	hoor("ster")
	await tot(func() -> bool: return not wind.stil, 2.0)
	await wind.vang(gevangen[0], bord.vak(gat if gat >= 0 else bord.stand.find("gat")).get_center() if bord != null and "gat" in bord.stand else _vrij().get_center())
	wind.queue_free()
	wind = null

var springt := false                    ## het is zomer: losse letters waaien niet, ze springen (ui/letterspring.gd)

func _zeg_letter(l: LetterDier) -> void:
	if wind == null: return
	wind.stil = true
	l.praat = true
	_beurt += 1                                              # wie net iets zei houdt zijn mond: de letter praat
	_letter_tik += 1
	_spreekt = ""
	await klank(l.klank)
	if is_instance_valid(l): l.praat = false
	if wind != null and is_instance_valid(wind): wind.stil = false

## Het kind schrijft de letter met zijn vinger, en dan springt hij in het bord. Schrijven gaat in kleine letters, net als lezen: zo doet school het in groep 3 (de eigenaar,
## 2 januari 2027; eerst waren het hoofdletters). De letter kijkt vanaf de rand van het vlak toe: een tik, en hij zegt zijn klank.
## `groot`: alleen de eigen letter van het kind (hoofdstukje 3) is een hoofdletter, want dat is de eerste van zijn naam.
func schrijf(k: String, i: int, zinnen: Array, groot := false) -> void:
	if gestopt: return
	for n in k.length():                                     # een tweetekenklank (oo) is twee letters schrijven
		var t := k[n]
		vlak = TekenVlak.new()
		vlak.kort = n < k.length() - 1
		_boven.add_child(vlak)
		_leg_bord()
		_leg_vlak()
		var teken := t.to_upper() if groot else t
		vlak.vraag(teken, "over")
		var kleintje := LetterDier.maak(t, 40.0)
		kleintje.name = "kleintje"
		kleintje.position = Vector2(vlak.size.x - kleintje.size.x - 8.0, 6.0)
		kleintje.kijkt = Vector2(-1, 1)
		kleintje.getikt.connect(func(_l: LetterDier) -> void: if _spreekt == "" and not _helpt: klank(k))
		vlak.add_child(kleintje)
		_wacht = {"soort": "schrijf", "wat": teken}
		_laatste = "begin_groene_stip"
		if n == 0:
			var v := vlak
			if not zinnen.is_empty(): _dan(func() -> void: for z: String in zinnen + (["schrijf_hem_groot"] if groot else []) + ["begin_groene_stip"]: if is_instance_valid(v) and v.stil() > 0.0 or z == zinnen[0]: await zeg(z))
			else: _dan(func() -> void:                          # niemand zegt iets; blijft het stil, dan wijst Punt de groene stip aan
				if not await tot(func() -> bool: return not is_instance_valid(v) or v.stil() <= 0.0 and v._fase == "schrijft", HINT_S) and not gestopt and is_instance_valid(v): await zeg("begin_groene_stip"))
		var uit: Array = []
		vlak.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
		await tot(func() -> bool: return not uit.is_empty())
		if gestopt: return
		_wacht = {"soort": "", "wat": ""}
		_geschreven += 1
		Staat.schreef(t)
		if n == k.length() - 1: klank(k)
		await vlak.spring(bord.vak(i) if bord != null else Rect2(_vrij().get_center(), Vector2(40, 40)))
		if gestopt: return
		vlak.queue_free()
		vlak = null
		if n < k.length() - 1 and bord != null:                  # van "ee" staat de eerste e er al; zijn maatje komt zo
			bord.zet_half(i, t)
			hoor("bord_neer")
	if bord != null:
		bord.zet_vast(i, k, groot)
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

## Een leeg bordje waar het kind op zet wat het zelf wil: het kiest een letter, schrijft hem, en kiest de volgende, tot het vinkje. Dan zeggen de letters hun klank. Geeft het woord, klein geschreven.
## Het blijft op dit toestel: het staat alleen in Staat.
func schrijf_eigen_woord(hints: Array, meest := 9) -> String:
	if gestopt: return ""
	await toon_bord("")
	var w := ""
	while not gestopt and bord != null and w.length() < meest:
		rek = LetterRek.new()
		rek.klein = true
		rek.mag_klaar = w != ""
		_boven.add_child(rek)
		_leg_bord()
		_leg_rek()
		hoor("bord_aan", -8.0)
		var uit := ["", false]
		rek.gekozen.connect(func(k: String) -> void: uit[0] = k)
		rek.af.connect(func() -> void: uit[1] = true)
		rek.geraakt.connect(func(k: String) -> void:
			hoor("tik")
			_beurt += 1
			_spreekt = ""
			klank(k))
		_wacht = {"soort": "letter", "wat": w}
		var keer := 0
		while not gestopt and uit[0] == "" and not uit[1]:
			if not await tot(func() -> bool: return uit[0] != "" or uit[1], HINT_S * 1.4) and not gestopt and w == "":
				await zeg(hints[mini(keer, hints.size() - 1)])
				keer += 1
		if gestopt: return w
		_wacht = {"soort": "", "wat": ""}
		hoor("kies")
		rek.queue_free()
		rek = null
		if uit[1]: break
		var n := w.length()
		bord.erbij(n, "")
		bord.hurkt = -1
		bord.stand[n] = "gat"
		await schrijf(uit[0], n, [])
		if gestopt or bord == null: return w
		w += uit[0]
	if gestopt or bord == null: return w
	Staat.gegevens["eigen_woord"] = w
	Staat.bewaar()
	bord.zet(w)                                              # nu als klanken: oo is een blokje
	_leg_bord()
	await pauze(0.4)
	await _hak(bord)
	return w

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

## Het hoofdstukje is uit. `zacht` = iedereen slaapt: dan juicht er niemand.
func klaar(zacht := false) -> void:
	if gestopt: return
	stap("klaar")
	Staat.gegevens["waar"] = {}
	Staat.uit(nummer)
	hoor("einde")
	_boven.add_child(SlotFeest.maak(nummer, zacht))          # dit is uit: dat mag je zien
	if not zacht: for id: String in ["speler", "maatje"]: doe(id, "juich", 2200)
	await pauze(0.5)
	if not zacht: hoor("juich", -5.0)
	await pauze(2.1)
	if gestopt: return
	Hoofd.net_uit = nummer
	Hoofd.nu.naar_titel()
