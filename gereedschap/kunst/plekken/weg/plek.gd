# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bushalte aan de landweg, vlak buiten het dorp (hoofdstukje 2). Een ochtend na harde wind: op de weg staat wat er op het bordje staat, een bos of een bus.
## Van achter naar voren: lucht, heuvels, het dorp met de molen, de akker en de wei, de weg (schuin, langs x), de stoep van de halte, het gras.
## Alle plekken staan hier in kunstpixels (270 x 360) en `v` maakt er voxels van.
const Tex := preload("res://plekken/weg/texturen.gd")
const O := Vector2i(135, 96)

const WEG := Vector2(135, 198)                ## het midden van de bus en van het bosje
const BANK := Vector2(66, 208)
const PAAL := Vector2(28, 178)
const MAT := Vector2(150, 282)
const SCHUIL := [["bessen", 201, 153], ["baal", 237, 211], ["postbus", 240, 324], ["boomstronk", 37, 334], ["vat", 32, 264]]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De bushalte", "gebied": "heuvels", "geluid": "wind", "avond": true,
		"vloer": vv([[14, 178], [44, 194], [100, 222], [160, 250], [226, 283], [262, 302], [262, 344], [14, 344]]),
		"staan": {"speler": v(82, 312) + [0], "maatje": v(140, 328) + [3], "das": v(106, 240) + [0], "midden": v(196, 310) + [3], "bij_bus": v(154, 249) + [1], "kat_mat": v(MAT.x, MAT.y) + [0]},
		"uitgangen": [],
		"grapjes": [
			{"id": "stroman", "ding": "stroman", "geluid": "wapper", "doet": b_("stroman", [[1, 420], [0, 200], [1, 420], [0, 100]]) + [{"deeltjes": "blad"}]},
			{"id": "kip", "ding": "kip", "geluid": "klik", "doet": b_("kip", [[1, 200], [0, 160], [1, 200], [0, 300]]) + [{"geluid": "vleugels"}, {"beeld": "kip#2", "ms": 260}, {"beeld": "kip#3", "ms": 200}, {"schud": 2}, {"geluid": "plop"}, {"beeld": "kip#4", "ms": 1600}, {"beeld": "kip#0", "ms": 100}]},
			{"id": "vogel", "ding": "vogel", "geluid": "vleugels", "doet": b_("vogel", [[2, 130], [3, 130], [2, 130], [3, 130], [2, 130], [0, 260]]) + [{"geluid": "noot"}] + b_("vogel", [[1, 300], [0, 160], [1, 400], [0, 100]])},
			{"id": "blad", "ding": "blad", "geluid": "blaadjes", "doet": [{"schud": 3}, {"deeltjes": "blad"}, {"wacht": 200}, {"schud": 2}]}],
		"verstop": [],
	}

## Een ding op een plek in kunstpixels.
func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], op)

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg
	lucht("ochtend", 112, {"zon": Vector2i(212, 34), "maan": Vector2i(-90, -90)})
	wolk(150, 26, 46, 3)
	wolk(34, 44, 30, 7)
	wolk(108, 62, 26, 4)
	verte("bergen", 100, 26, {"nevel": 0.55, "zaad": 9, "schuif": 60})
	verte("heuvels/ver", 102, 26, {"nevel": 0.28, "zaad": 14})
	verte("heuvels/velden", 110, 28, {"zaad": 6, "nevel": 0.08, "schuif": 10})
	verte("huizen/toren", 107, 28, {"zaad": 11, "schuif": 10, "nevel": 0.06})
	verte("bos", 113, 11, {"zaad": 5, "schuif": 40})
	los("molen", "molen", Vector2(44, 108), 6, {"ver": true, "schaduw": false, "blok": false, "ms": 210})
	# --- de grond
	grond("gras", 106, {"golf": 3.0})
	vlak(vak(-8, -40, 120, 8), "aarde/kiem", {"rafel": 0.3})
	vlak(vak(-80, 26, 260, 74), "gras/wei", {"rafel": 0.9})
	vlak(vak(-80, Tex.Z0, 260, Tex.Z1), "eigen/asfalt")
	verhoog(vak(-80, Tex.Z0, 260, Tex.Z1), -2)
	vlak(vak(-20, Tex.Z1 + 1, 92, 87).ruw(0.6, 5.0), "steen/plavei", {"rand": "zand", "randbreed": 1.4, "rafel": 0.1})
	# --- planten, blaadjes en stenen op de grond
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 200, {"op": ["gras"]})
	strooi(["madelief_klein", "boterbloem"], overal(), 18, {"op": ["gras"], "groep": 3})
	strooi(["blad_oranje", "blad_geel", "blad_rood", "blad_goud", "blad_groot", "blad_groot_y"], overal(), 74, {"op": ["gras", "eigen", "steen"]})
	strooi(["takje", "twijgje"], overal(), 9, {"op": ["gras", "eigen", "steen"]})
	# --- de akker met het hek
	vast("hek", Vector2(213, 111), {"p": {"lang": 20, "wit": true}, "blok": false, "los": false})
	los("stroman", "stroman", Vector2(241, 121), 2, {"lus": false, "blok": false})
	los("vogel", "vogeltje", Vector2(217, 113), 4, {"lus": false, "y": 13, "schaduw": false, "blok": false, "d": 4})
	los("kip", "kip", Vector2(211, 191), 5, {"lus": false, "blok": false, "d": -20})
	# --- de vijf dingen waar een letter achter kruipt
	for i in SCHUIL.size(): los("schuil%d" % (i + 1), SCHUIL[i][0], Vector2(SCHUIL[i][1], SCHUIL[i][2]), 1, {"lus": false, "d": -20 if i == 1 else 0})
	# --- op de weg: een bos, of een bus
	los("bos", "bosje", WEG, 1, {"lus": false, "y": -1, "blok": false})
	los("bus", "bus", WEG, 4, {"y": -1, "blok": false, "ms": 110})
	# --- de halte
	vast("bank", BANK, {"los": false})
	los("tas", "schooltas", BANK, 1, {"y": 7, "d": 4, "lus": false, "schaduw": false, "blok": false})
	los("jas", "jas", BANK, 1, {"y": 7, "d": 4, "lus": false, "schaduw": false, "blok": false})
	los("paal", "haltepaal", PAAL, 1, {"lus": false})
	los("mat", "deurmatje", MAT, 1, {"lus": false, "schaduw": false, "blok": false, "d": -30})
	# --- in het gras
	los("blad", "bladerhoop", Vector2(104, 346), 1, {"p": {"maat": 0.7, "zaad": 2}, "lus": false, "blok": false})
	vast("bladerhoop", Vector2(196, 268), {"p": {"maat": 0.34, "zaad": 5}, "los": false, "blok": false})
	# --- helemaal vooraan
	vooraan("gras_voor", 142, 368, {"zaad": 2, "breed": 24})
	vooraan("gras_voor", -30, 369, {"zaad": 6, "breed": 20})
	# --- 's avonds: het lampje op de paal
	lichtje(v(PAAL.x, PAAL.y)[0], v(PAAL.x, PAAL.y)[1], 27, 46)
	lichtje(v(PAAL.x, PAAL.y)[0], v(PAAL.x, PAAL.y)[1], 0, 56)
