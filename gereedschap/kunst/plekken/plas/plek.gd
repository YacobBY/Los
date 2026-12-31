# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De plas, de ochtend na de storm (hoofdstukje 1). Een lange steiger het water in; aan het eind ligt wat er op het bordje staat: een boom, of een boot.
## Van achter naar voren: lucht, heuvels, het dorp met de molen, de overkant, het water met de steiger, het gras vol blad.

func gegevens() -> Dictionary:
	return {
		"naam": "De plas", "gebied": "water", "geluid": "water", "avond": true, "vloer_op_water": true,
		"vloer": [[34, 134], [58, 112], [62, 98], [60, 78], [60, 40], [77, 40], [77, 82], [96, 88], [122, 70], [150, 92], [96, 158], [60, 160]],
		"staan": {"speler": [92, 128, 0], "maatje": [112, 112, 3], "vos": [68, 56, 3], "steiger": [68, 78, 0], "steiger_punt": [69, 94, 0], "midden": [84, 116, 0]},
		"uitgangen": [],
		"grapjes": [
			{"id": "eend", "ding": "eend", "geluid": "kwak",
				"doet": [{"beeld": "eend#1", "ms": 350}, {"geluid": "plons"}, {"beeld": "eend#2", "ms": 700}, {"deeltjes": "druppel"}, {"beeld": "eend#3", "ms": 200}, {"schud": 2}, {"beeld": "eend#0", "ms": 100}]},
			{"id": "blad", "ding": "blad", "geluid": "blaadjes", "doet": [{"schud": 3}, {"deeltjes": "blad"}, {"wacht": 200}, {"schud": 2}]},
			{"id": "riet", "ding": "riet_voor", "geluid": "blaadjes", "doet": [{"schud": 3}, {"wacht": 200}, {"schud": 2}]}],
		"verstop": [],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg
	lucht("dag", 112, {"zon": Vector2i(212, 30), "maan": Vector2i(-90, -90)})
	wolk(60, 22, 52, 2)
	wolk(150, 52, 34, 7)
	wolk(20, 62, 26, 4)
	verte("bergen", 100, 34, {"nevel": 0.5, "zaad": 9, "schuif": 20})
	verte("heuvels/ver", 102, 30, {"nevel": 0.25, "zaad": 12})
	verte("heuvels/velden", 110, 32, {"zaad": 8, "nevel": 0.06, "schuif": 70})
	verte("huizen/toren", 107, 30, {"zaad": 11, "schuif": 10, "nevel": 0.06})
	verte("bos", 114, 14, {"zaad": 5, "schuif": 90})
	# --- de grond
	grond("gras", 106, {"golf": 3.0})
	var plas := ovaal(24, 40, 66, 50).ruw(5.0, 20.0, 7)
	vlak(plas, "gras/nat", {"rand": "gras/bos", "randbreed": 7.0, "rafel": 0.5})
	water(plas, {"diep": 6, "oeverbreed": 3.0})
	pad([[150, 60], [124, 84], [98, 104], [78, 106], [68, 98]], 13)
	pad([[98, 104], [84, 128], [62, 146], [40, 170]], 12)
	# --- planten en stenen op de grond
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 190, {"op": ["gras"]})
	strooi(["madelief_klein", "boterbloem"], overal(), 16, {"op": ["gras"], "groep": 3})
	strooi(["kiezel", "kiezels"], overal(), 26, {"op": ["zand", "aarde"]})
	# --- de overkant
	zet("den", 66, -26, {"p": {"zaad": 4, "maat": 0.8}})
	zet("loofboom", 84, -14, {"p": {"zaad": 3, "maat": 0.85}})
	zet("struik", 98, 14, {"p": {"zaad": 7, "maat": 0.8}})
	zet("struik", 58, -22, {"p": {"zaad": 3, "maat": 0.6}})
	# --- in en om het water
	for q in [[-34, 44, 1], [-26, 62, 2], [88, 46, 3]]: ding("riet%d" % q[2], "riet", q[0], q[1], 4, {"p": {"zaad": q[2], "hoog": 13, "n": 12}, "als": "riet_%d" % q[2], "ms": 260 + q[2] * 30, "y": -2, "blok": false})
	ding("riet_voor", "lisdodde", 36, 96, 4, {"p": {"zaad": 6}, "als": "lisdodde_voor", "ms": 340, "y": -1})
	for q in [[-14, 62, 4.0, ""], [-8, 72, 3.0, "wit"], [2, 78, 3.6, ""], [54, 6, 4.0, ""], [46, 0, 3.0, "wit"]]:
		zet("lelie", q[0], q[1], {"y": -3, "p": {"maat": q[2], "bloem": q[3]}, "schaduw": false, "spiegel": false})
	zet("steiger", 68, 66, {"p": {"lang": 56, "breed": 15, "diep": 6, "draai": 1}, "blok": false, "los": false})
	# --- op de wei
	zet("bankje", 142, 84)
	zet("lantaarn", 112, 66)
	zet("bladerhoop", 126, 132, {"p": {"maat": 0.7, "zaad": 6}, "los": false, "blok": false})
	ding("blad", "bladerhoop", 52, 128, 1, {"p": {"maat": 0.8, "zaad": 2}, "als": "blad", "blok": false})
	zet("paddengroep", 146, 116, {"p": {"maat": 0.7}, "los": false, "blok": false})
	zet("struik", 118, 162, {"p": {"zaad": 9}})
	# --- wat beweegt, en wat je kunt aantikken
	ding("boot", "roeiboot", 34, 60, 4, {"als": "boot", "lus": false, "y": -5, "deint": 1, "ms": 300, "d": -2, "blok": false})
	ding("boom", "drijfboom", 34, 60, 4, {"als": "boom", "lus": true, "y": -5, "deint": 1, "ms": 300, "d": -2, "blok": false})
	ding("eend", "eend", 0, 30, 4, {"lus": false, "y": -3, "blok": false, "schaduw": false, "spiegel": true})
	ding("tak", "tak", 82, 86, 1, {"als": "tak", "lus": false, "blok": false})
	ding("zak", "zak", 82, 86, 1, {"als": "zak", "lus": false, "blok": false})
	ding("kaas", "kaasje", 82, 86, 1, {"als": "kaas", "lus": false, "blok": false})
	for i in 4: ding("rimpel%d" % i, "rimpel", [-10, 30, 48, 6][i], [50, 26, 14, 82][i], 6, {"ver": true, "y": -3, "ms": [240, 300, 270, 330][i]})
	for i in 5: ding("glans%d" % i, "glans", [-20, 14, 34, 50, 10][i], [30, 14, 38, 30, 66][i], 4, {"ver": true, "y": -3, "ms": [380, 460, 420, 510, 440][i]})
	# --- helemaal vooraan
	vooraan("gras_voor", -14, 366, {"zaad": 2, "breed": 24})
	vooraan("gras_voor", 200, 367, {"zaad": 6, "breed": 26})
	# --- 's avonds
	lichtje(112, 66, 33, 70)
	lichtje(112, 66, 0, 60)
