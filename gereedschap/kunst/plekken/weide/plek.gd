# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De wei van het lege bord: veel gras om op te wonen, bomen aan de kant, het dorp in de verte. Alleen achter.png wordt gebruikt (spel/spelletjes/bord/achter.png).

func gegevens() -> Dictionary:
	return {"naam": "De wei", "gebied": "dorp", "geluid": "wind", "avond": false, "vloer": [[40, 60], [110, 60], [110, 130], [40, 130]], "staan": {"speler": [70, 90, 0]}, "uitgangen": [], "grapjes": [], "verstop": []}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 60))
	lucht("dag", 92, {"zon": Vector2i(44, 26), "maan": Vector2i(-90, -90)})
	wolk(118, 20, 46, 3)
	wolk(214, 38, 40, 5)
	wolk(70, 52, 26, 4)
	verte("bergen", 82, 28, {"nevel": 0.5, "zaad": 4, "schuif": 60})
	verte("heuvels/ver", 84, 26, {"nevel": 0.25, "zaad": 3})
	verte("heuvels/velden", 90, 24, {"zaad": 5, "nevel": 0.06, "schuif": 20})
	verte("huizen/toren", 88, 26, {"zaad": 7, "schuif": 120, "nevel": 0.06})
	verte("bos", 95, 12, {"zaad": 3, "schuif": 40})
	grond("gras", 88, {"golf": 3.0})
	pad([[96, -10], [70, 20], [66, 52], [90, 84], [84, 120], [60, 150]], 11)
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 230, {"op": ["gras"]})
	strooi(["madelief_klein", "boterbloem", "klaproos"], overal(), 34, {"op": ["gras"], "groep": 3})
	strooi(["kiezel", "kiezels"], overal(), 22, {"op": ["zand", "aarde"]})
	zet("loofboom", 2, 46, {"p": {"zaad": 3, "maat": 0.85}})
	zet("loofboom", 92, -32, {"p": {"zaad": 8, "maat": 0.8}})
	zet("den", 76, -40, {"p": {"zaad": 4, "maat": 0.7}})
	zet("struik", 20, 58, {"p": {"zaad": 7, "maat": 0.7}})
	zet("struik", 104, -16, {"p": {"zaad": 3, "maat": 0.7, "bloem": Palet.ROZE[1]}})
	zet("bloempol", 30, 70, {"los": false, "blok": false})
	zet("bloempol", 110, 2, {"los": false, "blok": false})
