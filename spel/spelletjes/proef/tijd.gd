# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Hoe lang duurt het rekenen: het net van de trap, een paar kiezen, en een beestje tekenen.
func _initialize() -> void:
	await process_frame
	var Net: GDScript = load("res://spelletjes/trap/net.gd")
	var P: GDScript = load("res://spelletjes/gemeen/plaatjes.gd")
	var B: GDScript = load("res://spelletjes/gemeen/pluisje.gd")
	var t := Time.get_ticks_usec()
	var meet := func(wat: String) -> void:
		print("%-28s %6.1f ms" % [wat, (Time.get_ticks_usec() - t) / 1000.0])
		t = Time.get_ticks_usec()
	P.woorden()
	meet.call("plaatjes")
	t = Time.get_ticks_usec()
	var n: RefCounted = Net.new(7, P.heeft, [], true)
	meet.call("net, de eerste keer")
	t = Time.get_ticks_usec()
	n = Net.new(7, P.heeft, [], true)
	meet.call("net, daarna")
	t = Time.get_ticks_usec()
	var w: String = n.begin()
	for i in 7:
		var q: Array = n.paar(w)
		w = q[0]
		n.koos(w, q[2])
	meet.call("zeven keer een paar")
	t = Time.get_ticks_usec()
	for k: String in ["zoot", "miep", "bap", "kees"]: B.beeld(k)
	meet.call("vier beestjes tekenen")
	quit()
