# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een spelletje met beeld en maakt foto's, zonder browser.   xvfb-run -a godot --path spel --script res://spelletjes/proef/foto.gd -- <map> <spel> [stap stap ...]
## Een stap: "tik:rek:k" (een vlak uit vlakken()), "sleep:rek:m:vak:0", "wacht:1.5", "foto:naam", "punt:x:y" (deel van het scherm), "veeg:woord:0", "zet:veld:waarde", "roep:functie:waarde"
var h: Node
var map := ""
var nr := 0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	map = a[0]
	var maat := OS.get_environment("EENHEDEN")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://foto_%s.json" % a[1]
	staat.begin_opnieuw()
	staat.gegevens["instellingen"] = {}
	if OS.get_environment("PLUIZEN") != "": staat.gegevens["instellingen"]["pluizen"] = Array(OS.get_environment("PLUIZEN").split(" "))
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	if maat != "": root.content_scale_size = Vector2i(int(maat), 640)
	for i in 4: await process_frame
	h.ga("spelletjes", {"spel": a[1]} if a[1] != "menu" else {})
	await create_timer(0.5).timeout
	for s in a.slice(2): await doe(s)
	print("[proef] KLAAR ", h.scherm.stand())
	quit()

func vlak(naam: String) -> Rect2:
	var v: Dictionary = h.scherm.vlakken()
	if not v.has(naam): print("[proef] geen vlak ", naam, " wel ", v.keys().slice(0, 40))
	return v.get(naam, Rect2(100, 100, 10, 10))

func muis(p: Vector2, neer: Variant) -> void:
	var t := root.get_screen_transform()
	if neer == null:
		var m := InputEventMouseMotion.new()
		m.position = t * p
		m.global_position = m.position
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(m)
		return
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = t * p
	e.global_position = e.position
	Input.parse_input_event(e)

func sleep(van: Vector2, naar: Vector2, n := 14) -> void:
	muis(van, true)
	for i in n + 1:
		muis(van.lerp(naar, float(i) / n), null)
		await process_frame
		await process_frame

func doe(s: String) -> void:
	var d := s.split(":")
	match d[0]:
		"wacht": await create_timer(float(d[1])).timeout
		"foto":
			await process_frame
			await process_frame
			root.get_texture().get_image().save_png("%s/%02d-%s.png" % [map, nr, d[1]])
			nr += 1
		"tik":
			var p := vlak(":".join(d.slice(1))).get_center()
			muis(p, true)
			await create_timer(0.06).timeout
			muis(p, false)
			await create_timer(0.12).timeout
		"punt":
			var p: Vector2 = Vector2(float(d[1]), float(d[2])) * (h.size as Vector2)
			muis(p, true)
			await create_timer(0.06).timeout
			muis(p, false)
		"sleep":
			var naar := ":".join(d.slice(3))
			await sleep(vlak(":".join(d.slice(1, 3))).get_center(), vlak(naar).get_center())
			muis(vlak(naar).get_center(), false)
		"houd":                                   # slepen, en vasthouden
			await sleep(vlak(":".join(d.slice(1, 3))).get_center(), Vector2(float(d[3]), float(d[4])) * h.size)
		"laat": muis(Vector2(float(d[1]), float(d[2])) * h.size, false)
		"trek":
			await sleep(Vector2(float(d[1]), float(d[2])) * h.size, Vector2(float(d[3]), float(d[4])) * h.size, int(d[5]) if d.size() > 5 else 14)
			muis(Vector2(float(d[3]), float(d[4])) * h.size, false)
		"veeg":                                   # met de vinger lezen: langs alle vlakken die zo beginnen
			var v: Dictionary = h.scherm.vlakken()
			var l: Array = v.keys().filter(func(k: String) -> bool: return k.begins_with(":".join(d.slice(1)) + ":")).map(func(k: String) -> Rect2: return v[k])
			if l.is_empty(): print("[proef] niets om te vegen ", s, " ", v.keys())
			else:
				var p: Vector2 = l[0].position + Vector2(2, l[0].size.y * 0.5)
				muis(p, true)
				await process_frame
				for r: Rect2 in l:
					var q := r.get_center() + Vector2(r.size.x * 0.2, 0)
					for i in 8:
						muis(p.lerp(q, (i + 1) / 8.0), null)
						await process_frame
					p = q
					await create_timer(0.33).timeout
				muis(p, false)
		"zet": h.scherm.spel.set(d[1], str_to_var(d[2]))
		"roep": h.scherm.spel.callv(d[1], [str_to_var(d[2])] if d.size() > 2 else [])
		"druk": print("[proef] ", h.scherm.stand())
