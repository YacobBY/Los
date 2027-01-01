# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De beestjes die bij het kind wonen: hun namen, de oudste vooraan. Bewaard bij de instellingen (kern/staat.gd), dus alleen op dit toestel.
##   Bewoners.alle() -> ["miep", "zoot"]      Bewoners.erbij("zoot") -> wie er op reis gaat ("" = niemand)      Bewoners.woont("zoot")
## Voor het geheim ("je eigen naam zit daarna in elk verhaal ergens op de achtergrond"): zie tmp/opdracht/haakjes.md.
const HOOGSTENS := 12
const SLEUTEL := "pluizen"

static func alle() -> Array:
	var l: Variant = Staat.instelling(SLEUTEL, [])
	return (l as Array).filter(func(n: Variant) -> bool: return n is String and n != "") if l is Array else []

static func woont(naam: String) -> bool: return naam in alle()

static func erbij(naam: String) -> String:
	var l := alle()
	if naam in l: return ""
	l.append(naam)
	var weg := ""
	if l.size() > HOOGSTENS: weg = l.pop_front()
	Staat.stel_in(SLEUTEL, l)
	return weg
