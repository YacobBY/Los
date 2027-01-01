# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterSpring
extends LetterWind
## In de zomer waaien de letters niet meer: ze springen, als sprinkhanen. Tussen twee sprongen zitten ze even stil, en dan pak je ze. Voor de regie werkt het net als LetterWind (getikt, wijs, vang, stil).
##   var w := LetterSpring.los("h", ["z", "t", "n", "p"])
const ZIT := [0.9, 1.7]                  ## s dat hij stilzit
const SPRONG := 0.46                     ## s dat hij in de lucht is
var _sprong := {}                        ## letter -> [van, naar, s sinds hij begon, s dat hij nu zit]

static func los(klank: String, anderen: Array) -> LetterSpring:
	var w := LetterSpring.new()
	w.wil = klank
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alle := anderen.duplicate()
	alle.insert(randi() % (alle.size() + 1), klank)
	for i in alle.size():
		var l := LetterDier.maak(alle[i], 58.0)
		w.letters.append(l)
		l.getikt.connect(func(q: LetterDier) -> void: if not w._weg and not w.stil: w.getikt.emit(q, q.klank == w.wil))
		w.add_child(l)
	return w

## Een plaats op de grond waar nog niemand zit: twee rijen, zodat ze niet over elkaar heen vallen.
func _plaats(l: LetterDier) -> Vector2:
	var hier: Vector2 = l.position
	var beste := hier
	var hoogst := -INF
	for i in 12:
		var p := Vector2(randf_range(6.0, maxf(7.0, size.x - l.size.x - 6.0)), size.y * randf_range(0.42, 0.95) - l.size.y)
		var vrij := 400.0
		for q in letters: if q != l: vrij = minf(vrij, (p - (_sprong[q][1] if _sprong.has(q) else q.position)).length())
		var ver := (p - hier).length()
		var punten := minf(vrij, 84.0) - (absf(ver - 90.0) * 0.25 if _sprong.has(l) else 0.0)
		if punten > hoogst:
			hoogst = punten
			beste = p
	return beste

func _process(delta: float) -> void:
	if _weg or size.x < 20.0: return
	for i in letters.size():
		var l := letters[i]
		if not _sprong.has(l):                               # de eerste keer komen ze van opzij aangesprongen
			if Hoofd.rust: l.position = Vector2(12.0 + i * (size.x - 70.0) / letters.size(), size.y * 0.6)
			else:
				l.position = Vector2(-70.0 if i % 2 else size.x + 20.0, size.y * 0.7)
				var naar := _plaats(l)
				_sprong[l] = [l.position, naar, -i * 0.16, 0.0]
			if Hoofd.rust: continue
		if Hoofd.rust: continue
		var s: Array = _sprong[l]
		if not stil or s[2] < SPRONG and s[2] > 0.0: s[2] += delta      # wie in de lucht is landt eerst
		if s[2] < 0.0: continue
		if s[2] < SPRONG:
			var g: float = s[2] / SPRONG
			l.position = (s[0] as Vector2).lerp(s[1], g) - Vector2(0, sin(g * PI) * 62.0)
			l.rotation = sin(g * PI) * 0.22 * signf(s[1].x - s[0].x)
			l.scale = Vector2(1.0 - 0.08 * sin(g * PI), 1.0 + 0.1 * sin(g * PI))
			l.kijkt = Vector2(signf(s[1].x - s[0].x), -0.3)
			continue
		if s[3] <= 0.0:                                      # geland: even doorzakken
			s[3] = randf_range(ZIT[0], ZIT[1]) * (2.2 if l.gloeit else 1.0)
			l.position = s[1]
			l.rotation = 0.0
		var zit: float = s[2] - SPRONG
		var zak := 0.16 * exp(-7.0 * zit) * cos(zit * 22.0) + (0.1 * smoothstep(s[3] - 0.25, s[3], zit))
		l.scale = Vector2(1.0 + zak * 0.6, 1.0 - zak)
		l.kijkt = Vector2(sin(_t * 1.3 + i * 2.0), 0.1)
		if zit >= s[3]:
			_sprong[l] = [l.position, _plaats(l), 0.0, 0.0]
			if randi() % 3 == 0: Geluid.speel("boing", -20.0)
	if not stil: _t += delta

func vang(l: LetterDier, naar: Vector2) -> void:
	_weg = true
	l.gloeit = true
	if Hoofd.rust: return
	l.rotation = 0.0
	l.scale = Vector2.ONE
	var t := create_tween().set_parallel()
	for i in letters.size():
		var q := letters[i]
		if q == l: continue
		var van := q.position
		var kant := Vector2(-120.0 if i % 2 else size.x + 120.0, van.y)
		t.tween_method(func(g: float) -> void: q.position = van.lerp(kant, g) - Vector2(0, absf(sin(g * PI * 2.0)) * 50.0), 0.0, 1.0, 0.75)
	t.tween_property(l, "global_position", naar - l.size * 0.5, 0.55).set_trans(Tween.TRANS_BACK)
	await t.finished
