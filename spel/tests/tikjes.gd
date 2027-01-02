# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Wie alleen maar tikt schrijft geen letter (de proefspeler, 1 januari 2027): honderd tikjes op de t vullen niets (alleen de stip op een i), en daarna is hij gewoon te schrijven.
func _initialize() -> void:
	await process_frame
	var v: Control = load("res://ui/tekenvlak.gd").new()
	root.add_child(v)
	v.size = Vector2(300, 320)
	for t: String in ["t", "r", "s", "k", "g", "i", "T"]:
		v.vraag(t, "over")
		await process_frame
		for i in 100:
			var p: Vector2 = v._punt[(i * 7) % v._punt.size()]
			v._neer(p, 0)
			v._sleep(p + Vector2(3, 2))
			v._op()
		var vol: int = v._raak.count(1)
		for nr in v._streek[-1] + 1: if v._streek.count(nr) == 1: vol -= v._raak[v._streek.find(nr)]      # de stip op de i is een tikje: die mag
		if vol > 0 or v._fase != "schrijft" or (not t in ["i", "j"] and not v._lijnen.is_empty()): return _mis("%s: honderd tikjes vulden %d van de %d punten (%s, %d lijnen)" % [t, vol, v._punt.size(), v._fase, v._lijnen.size()])
		for nr in v._streek[-1] + 1:
			var eerste := true
			for i in v._punt.size():
				if v._streek[i] != nr: continue
				if eerste: v._neer(v._punt[i], 0)
				else: v._sleep(v._punt[i])
				eerste = false
			v._op()
		if not v._vol() and v._fase == "schrijft": return _mis("%s: netjes geschreven, en toch niet vol" % t)
	for t: String in ["i", "j"]:                            # de stip is een tik zonder schuiven: die telt wel (de proef, 2 januari 2027)
		v.vraag(t, "over")
		await process_frame
		for nr in v._streek[-1] + 1:
			var eerste := true
			for i in v._punt.size():
				if v._streek[i] != nr: continue
				if eerste: v._neer(v._punt[i], 0)
				else: v._sleep(v._punt[i])
				eerste = false
			v._op()
		if not v._vol() and v._fase == "schrijft": return _mis("%s: geschreven met een tik op de stip, en toch niet vol" % t)
	print("TIKJES: goed")
	quit(0)
func _mis(wat: String) -> void:
	print("MIS ", wat)
	quit(1)
