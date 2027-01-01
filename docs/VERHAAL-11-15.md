# Hoofdstukje 11 tot en met 15: verhaal 3, de lente

De tekst staat zin voor zin in de Leesreeks (`verhalen/uitgeschreven/los-3.md`; wat de redactie veranderde: `redactie-los.md`). Hier staat hoe het gebouwd is. Wat het kind leest staat **vet**.

| | plek | wissel | leest | schrijft |
|---|---|---|---|---|
| 11 | `erf` | **v**est - **n**est | **nest** · **vest** · **kip zit op het vest.** · **nest** · **ei** · **kip zit op het ei.** / **kip zit op de bak.** · **poot** · **de poot is klein.** | N, en het woord EI |
| 12 | `lentewei` | boem - b**l**oem | **boem** · **bloem** · **vos ruikt aan de bloem.** / **das ruikt aan de bloem.** · **muts** · **de muts is van vos.** / **de muts is van punt.** | L |
| 13 | `molenberg` | kast - k**w**ast | **kast** · **kwast** · **de kwast maakt een streep.** · **de deur is geel.** / **de deur is groen.** · **wie blaast daar?** | W |
| 14 | `spoorlijn` | spoo**k** - spoo**r** | **spook** · **het spook zegt au.** · **spoor** · **de trein stopt.** · **ik kijk in de kist.** / **ik kijk in de zak.** · **ik hoor je wel.** | R |
| 15 | `molenberg` | **w**ind - **k**ind | **wind** · **kind** · **vos** · **wie is de wind?** · **een vos, heel klein.** · **hij blaast. ik lees.** · **dat is wel fijn.** / **weg is de trein.** | K, en het woord VOS |

## Wat er nieuw is
- **De letter die zich achter een ander verstopt.** Een letter op het bord is te dik en wiebelt: er steekt een randje van een ander uit. `r.dikke_letter(0, "l", zinnen, hints)`: een tik, en de andere springt eruit, zegt zijn klank en rent weg. Daarna `r.vul_letter(1, "l", [...], {"open": [], "breek": false, "schuil": ...})`.
- **Een heel woord zelf schrijven:** `r.schrijf_woord("ei")`. Het bordje is leeg, het bord zegt het woord, en het kind schrijft het klank voor klank.
- **De kist van het vosje:** `r.blaas_letter("k", ["r", "m", "p", "z"], 0, "kind", ...)`. Het kind zegt een klank of tikt op een letter; het vosje blaast hem op het bord, en je hoort wat er staat. Geen woord? Dan waait hij er weer af, en mag er nog een. Het oor verstaat geen losse klanken: het luistert mee naar het hele woord, en wijst anders de kist aan.
- **Woorden die het bord alleen heel zegt** (`Klanken.heel`): *wind* en *kind* (de d klinkt als een t), en alles op eer, oor en eur (*spoor, deur*).
- **Moeilijker lezen vanaf hoofdstukje 13:** halverwege E3 (`Klanken.FASEN`): drie medeklinkers naast elkaar (*streep*), ch, en eer, oor, eur.
- **Wie iets op heeft of een zwarte snuit:** `PratendPortret.kleed("das", "das@roet")` voor zijn hoofd in de balk; op de plek is het een eigen dier (`das@roet`). Elk hoofdstukje begint weer gewoon.
- **Een liggend tablet** laat niet de hele molen zien. Gaat het om het bord op het dak, dan `_kijk_op()`; daarna weer `_kijk_neer()`, naar wie er op de grond staat. Op een telefoon verandert er niets.
- De kleur die het kind de molendeur geeft in hoofdstukje 13 is in hoofdstukje 15 nog zo (`Staat.gegevens["deur"]`).
- De spullen staan in `beeld/los_spul3.json` (getekend in de Leesreeks, `productie/gaten-los.md`). Wat de hoofdstukjes delen staat in `spel/verhaal/lente.gd`.

## Wat er nog moet
- **De stemmen:** Kip, het spook en het vosje hebben nog geen stem in `wie.json`, en van de lente is nog niets ingesproken. De nieuwe leeswoorden staan in `spreek.py`; *rind, mind, pind, zind* zegt alleen het bord.
- **Losse klanken** die er nog niet zijn: f, g, ui, eu en ch.
- **Kleine dingen die anders zijn dan in de tekst:** op `lentewei` is geen vijver en geen schuurtje. Het eind van de lange sjaal glipt daar weg achter de boom; de vis is er niet.
- De spelletjes uit de tekst (de woordtrap, de zinnenmolen) zijn niet gebouwd.
