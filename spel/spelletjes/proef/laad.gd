# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Laadt alle scripts van de spelletjes: een fout staat dan in het log.
func _initialize() -> void:
	await process_frame
	for m: String in ["gemeen", "bord", "trap", "molen", "vissen", "proef"]: for f in DirAccess.get_files_at("res://spelletjes/" + m): if f.ends_with(".gd"): load("res://spelletjes/%s/%s" % [m, f])
	for f in DirAccess.get_files_at("res://schermen/spelletjes"): if f.ends_with(".gd"): load("res://schermen/spelletjes/" + f)
	print("GELADEN")
	quit()
