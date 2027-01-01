# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het menuutje van de losse spelletjes, en het huis waar ze in spelen.
##   await Hoofd.nu.ga("spelletjes")                        vier plaatjes om uit te kiezen
##   await Hoofd.nu.ga("spelletjes", {"spel": "bord"})      meteen een spelletje
const SPELLEN: Array[String] = ["bord", "trap", "molen", "vissen"]
const Spelletje := preload("res://spelletjes/gemeen/spelletje.gd")
var spel: Spelletje
var _menu: Control

func begin(g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var s := str(g.get("spel", Brug.uit_adres("spel")))
	if s in SPELLEN: open(s)
	else: toon_menu()

func _maak(naam: String) -> Spelletje: return (load("res://spelletjes/%s/%s.gd" % [naam, naam]) as GDScript).new()

func open(naam: String) -> void:
	_ruim()
	spel = _maak(naam)
	spel.name = naam
	add_child(spel)
	spel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spel.terug_graag.connect(toon_menu)
	spel.begin({})

func toon_menu() -> void:
	_ruim()
	if not ResourceLoader.exists("res://schermen/spelletjes/menu.gd"): return
	_menu = (load("res://schermen/spelletjes/menu.gd") as GDScript).new()
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.gekozen.connect(open)
	_menu.klaar_graag.connect(func() -> void: Hoofd.nu.naar_titel())
	_menu.begin({})

## Wat er speelde mag nog even uitlopen: wie op een zin wacht moet kunnen zien dat het klaar is.
func _ruim() -> void:
	for q: Control in [spel, _menu]:
		if q == null or not is_instance_valid(q): continue
		if q.has_method("weg"): q.weg()
		q.hide()
		if q.get_parent() != null: q.get_parent().remove_child.call_deferred(q)
		(Engine.get_main_loop() as SceneTree).create_timer(4.0).timeout.connect(q.queue_free)
	spel = null
	_menu = null

func _exit_tree() -> void: _ruim()

func terug() -> bool:
	if spel == null: return false
	toon_menu()
	return true

func stand() -> Dictionary: return spel.stand() if spel != null else {"spel": ""}
func vlakken() -> Dictionary: return spel.vlakken() if spel != null else _menu.vlakken() if _menu != null and _menu.has_method("vlakken") else {}
