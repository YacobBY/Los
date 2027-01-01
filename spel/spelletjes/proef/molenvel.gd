# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Alle plekken van de zinnenmolen op een vel, om te zien of iedereen goed zit.   ... --script res://spelletjes/proef/molenvel.gd -- <uit.png> [0 kat, 1 vos, 2 das, 3 haan, 4 beestje] [houding]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://molenvel.json"
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 4: await process_frame
	h.ga("spelletjes", {"spel": "molen"})
	await create_timer(0.5).timeout
	var m: Node = h.scherm.spel
	m.gestopt = true
	var wie: Array = (m.WIE + [["zoot", "pluis:zoot"]])[int(a[1]) if a.size() > 1 else 0]
	var deel := Vector2i(root.size.x, int(root.size.y * m._vloer / m.size.y))
	var vel := Image.create_empty(deel.x * 6 / 2, deel.y * ceili(m.WAAR.size() / 6.0) / 2, false, Image.FORMAT_RGB8)
	for i in m.WAAR.size():
		m.zet_neer(wie, ["", a[2] if a.size() > 2 else "zit"], m.WAAR[i])
		if "houding" in m._speler: m._speler.houding = a[2] if a.size() > 2 else "zit"
		for k in 3: await process_frame
		var b := root.get_texture().get_image()
		b.convert(Image.FORMAT_RGB8)
		b = b.get_region(Rect2i(Vector2i.ZERO, deel))
		b.resize(deel.x / 2, deel.y / 2)
		vel.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i((i % 6) * deel.x / 2, (i / 6) * deel.y / 2))
	vel.save_png(a[0])
	quit()
