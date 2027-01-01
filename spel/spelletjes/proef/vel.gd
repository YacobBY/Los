# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Een vel met beestjes, om te zien of er geen lelijke tussen zit.   xvfb-run -a godot --path spel --script res://spelletjes/proef/vel.gd -- <uit.png> [woord woord ...]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1200, 900)
	root.content_scale_size = Vector2i(600, 450)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	await process_frame
	var Pluisje: GDScript = load("res://spelletjes/gemeen/pluisje.gd")
	var f := ColorRect.new()
	f.color = Color("a8d58c")
	f.size = Vector2(600, 450)
	root.add_child(f)
	var n := Node2D.new()
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(n)
	var w: Array = Array(a.slice(1)) if a.size() > 1 else ["miep", "zoot", "bap", "kes", "lun", "toos", "wim", "saar", "pif", "dok", "moel", "rik", "joep", "naak", "vets", "hup", "sem", "noor", "daan", "mila", "jusuf", "lina", "fin", "zoe", "bram", "adam", "julia", "zizi", "poem", "kluk",
		"ba", "bab", "baba", "trol", "snif", "ploes", "kees", "wups", "gerk", "nop", "rup", "tij", "blub", "spoek", "mol", "das", "oema", "ikke", "zaz", "hoem", "jaap", "lol", "sijs", "vrot", "dwijl", "pluis", "kwak", "eep", "ros", "tut"]
	for i in w.size():
		var p: Node2D = Pluisje.maak(w[i], Vector2(30 + (i % 10) * 60, 62 + (i / 10) * 72))
		n.add_child(p)
		var l := Label.new()
		l.text = w[i]
		l.add_theme_font_size_override("font_size", 11)
		l.add_theme_color_override("font_color", Color("4b3f52"))
		l.position = p.position + Vector2(-16, 3)
		n.add_child(l)
	for i in 400: await process_frame
	root.get_texture().get_image().save_png(a[0])
	quit()
