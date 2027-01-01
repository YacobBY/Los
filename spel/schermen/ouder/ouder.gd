# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Voor grote mensen": wat het spel is, de microfoon, wat het kind las, en opnieuw beginnen.
func begin(_g: Dictionary) -> void:
	var fond := ColorRect.new()
	fond.color = Color(Stijl.INKT, 0.55)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var v := veilig()
	var vel := PanelContainer.new()
	vel.position = v.position + Vector2(14, 14)
	vel.size = v.size - Vector2(28, 28)
	add_child(vel)
	var rol := ScrollContainer.new()
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vel.add_child(rol)
	var k := VBoxContainer.new()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.add_theme_constant_override("separation", 10)
	rol.add_child(k)
	_tekst(k, "Voor grote mensen", 24)
	_tekst(k, "Los is een leesspel voor groep 3. Het begint op AVI-Start (vroeger AVI-1) en wordt per verhaal een stapje moeilijker, tot halverwege E3. Je kind leest korte woorden en zinnen hardop voor, en het spel luistert mee.")
	_tekst(k, "Het geluid van je kind wordt op dit toestel verwerkt. Het wordt niet bewaard en gaat nergens heen.")
	_tekst(k, "Letters heten hier zoals op school: de m is \"mmm\" en niet \"em\". Een tik op een woord en Punt helpt.")
	_knop(k, "mic", "Microfoon: " + ("aan" if Oor.kan() else "uit, tik om het te vragen"), func(b: Button) -> void:
		if Oor.kan(): return
		Oor.probeer(true)
		var s: String = await Oor.microfoon
		if is_instance_valid(b): b.text = "Microfoon: " + ("aan" if s == "mag" else "mag nog niet. Kijk bij het slotje van de browser."))
	_knop(k, "achtergrond", "", func(b: Button) -> void:
		Staat.stel_in("achtergrond", not Staat.instelling("achtergrond", true))
		_achtergrond(b))
	_achtergrond(k.get_node("achtergrond"))
	var g: Dictionary = Staat.gegevens["gelezen"]
	_tekst(k, "Zelf gelezen: " + (", ".join(PackedStringArray(g.keys())) if not g.is_empty() else "nog niets") + ".")
	var opnieuw := [false]
	_knop(k, "opnieuw", "Begin opnieuw", func(b: Button) -> void:
		if not opnieuw[0]:
			opnieuw[0] = true
			b.text = "Alles vergeten? Tik nog eens"
			return
		Staat.begin_opnieuw()
		klaar.emit({})
		Hoofd.nu.ga("titel"))
	_tekst(k, "Een probeerversie. De stemmen komen uit de computer: Humaneness Voice van LAION (CC BY 4.0), door ons geregisseerd en geknipt. Het luisteren doet tinyasr (GPL-3.0). Gemaakt met Godot, met stukken van Leesspel en Baab. Licentie: GPL-3.0-or-later.", 14)
	_knop(k, "dicht", "Terug", func(_b: Button) -> void: klaar.emit({}))

func _achtergrond(b: Button) -> void: b.text = "Achtergrondgeluid: " + ("aan" if Staat.instelling("achtergrond", true) else "uit")
func terug() -> bool:
	klaar.emit({})
	return true
func _tekst(k: Control, t: String, maat := 17) -> void:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", maat)
	k.add_child(l)
func _knop(k: Control, naam: String, t: String, f: Callable) -> void:
	var b := Button.new()
	b.name = naam
	b.text = t
	b.theme_type_variation = "Zacht"
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(func() -> void: f.call(b))
	k.add_child(b)
