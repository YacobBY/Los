# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/proef/foto.gd"
## Zoals foto.gd, met een stap erbij: "vang:o" = volg die vis met de haak tot hij bijt ("vang:*" = de eerste de beste).
func doe(s: String) -> void:
	if not s.begins_with("vang:"):
		await super(s)
		return
	var k := s.get_slice(":", 1)
	var m: Node = h.scherm.spel
	for i in 900:
		if not m._bezig and not m.helpt: break
		await process_frame
	muis(m._haak + Vector2(0, 26), true)
	var was: Vector2 = m._haak + Vector2(0, 26)
	for i in 500:
		if m._bezig: break
		var l: Array = m._vissen.filter(func(v: Dictionary) -> bool: return (v["k"] == k or k == "*") and v["nieuw"] == "")
		if l.is_empty():
			print("[proef] geen vis ", k)
			break
		var naar: Vector2 = l[0]["p"] + Vector2(0, 18)
		was = was.move_toward(naar, 7.0)
		muis(was, null)
		await process_frame
		if i == 30: await super("foto:zoekt")
	muis(was, false)
	print("[proef] gevangen ", m.gedaan.slice(-3))
