# Hoofdstukje 16 tot en met 20: verhaal 4, de zomer

De tekst staat zin voor zin in Vlot, de Leesreeks (`verhalen/uitgeschreven/los-4.md`). Hier staat hoe het gebouwd is. Wat het kind leest staat **vet**.

| | plek | wissel | leest | schrijft |
|---|---|---|---|---|
| 16 | `zomerstoep` | **t**egel - egel - **z**egel | **tegel** · **de tegel zegt au.** · **egel** · **zegel** · **de zegel plakt op vos.** / **de zegel plakt op kat.** | niets: de letters zijn te vlug |
| 17 | `beekweg`, dan `dashal` | **z**egel - egel - **k**egel | **aan das.** · **in het huis bij de beek.** · **de slak is niet vlug.** · **wij gaan langs de put.** / **wij gaan langs de beek.** · **dag das.** · **kom je ook naar de kermis?** · **vos.** · **egel** · **kegel** | niets |
| 18 | `dorpskermis` | **k**egel - egel, en **t**afel met **w**afel | **kegel** · **egel** · **regel** · **vlegel** · **zegel** · **vogel** · **tafel** · **wafel** · **vos eet de wafel op.** / **kat eet de wafel op.** | W en T |
| 19 | `dashuis`, dan `nachtdak` | **k**amer - **h**amer, adder - **l**adder | **kamer** · **das slaat met een kamer.** · **hamer** · **das slaat met de hamer.** · **adder** · **ik klim op de adder.** / **ik aai de adder.** · **ladder** · **ik klim op de ladder.** · **ik zet de vlag op het dak.** | H en L |
| 20 | `plas` | geen: er is geen letter meer over | **egel** · **ik was een tegel en een zegel.** · **ik was een kegel in een rij.** · **nu ben ik weer een echte egel.** · **ik ben weer ik. en jij bent jij.** · **de fles gaat in de beek.** · **dag fles.** · **voor jou.** | EGEL, en een woord dat het zelf kiest |

## Wat er nieuw is
- **De letter die ervoor springt.** `r.springt = true` (dat doet `_zomer`): kiest het kind een letter, dan hangen ze niet stil maar springen ze rond als sprinkhanen (`ui/letterspring.gd`). `r.tik_eraf(zinnen, hints, bordje)`: de eerste letter zit gehurkt en wiebelt; een tik, en hij springt weg. `r.spring_ervoor("z", "bordje", ["k", "m"])`: een letter neemt een aanloop en zit ervoor.
- **Lange woorden met een boogje.** Woorden van twee stukken alleen uit `Klanken.GREPEN`. Het bord zet onder elk stuk een boogje en zegt ze na elkaar: `stem/woord/tegel_1.ogg` en `tegel_2.ogg`, daarna het hele woord. Het bord hakt ze nooit in losse klanken: de e in *gel* klinkt anders dan hij eruitziet. De stukken staan in `spel/stem/brokken.json`, en worden gemaakt met `stemmen/brok.py` van Vlot.
- **Punt is even iets anders.** `_punt_is("tegel")` en `_punt_weer(...)`: hij praat door, met een ander hoofd in de balk (`egel@tegel`, `egel@zegel`, `egel@kegel`, `egel@grijs0` tot `grijs2`).
- **Een woord dat het kind zelf kiest:** `r.schrijf_eigen_woord(hints)`. Het kiest een letter uit het rek, schrijft hem, en kiest de volgende, tot het vinkje. Niemand zegt of het een goed woord is; de letters zeggen alleen hun klank. Het blijft op het toestel (`Staat`).
- **Moeilijker lezen vanaf hoofdstukje 16:** hoogstens acht woorden in een zin, en *nu* en *aai* mogen (`Klanken.FASEN`).
- **De brief in hoofdstukje 17** gaat mee met de slak. Het is niet ver, het is alleen lang: elk duwtje van Kat is een stuk weg, en onderweg wordt het nacht.
- **De brief van de reiger** in hoofdstukje 20 gaat naar de spellen verderop aan de rivier (Bron). Op de envelop staan twee woorden die het kind leest: *voor jou.*
- De spullen staan in `beeld/los_spul4.json` (getekend in Vlot, `productie/gaten-los.md`, "Verhaal 4"). Wat de hoofdstukjes delen staat in `spel/verhaal/zomer.gd`.

## Wat er nog moet
- **De stem van de slak** is voorlopig die van Krul uit Hup (`wie.json`, `slak`): de eigenaar hoorde hem nog niet.
- **De klank uu** (*nu*) is nieuw en nog niet met oren gekozen.
- **Het spelletje letters vissen** staat bij de spelletjes (`spel/spelletjes/vissen/`), met borden die uit alle woorden met een plaatje worden uitgerekend. De vaste lijst van de schrijver (Vos aan zijn staart, de bus die toetert) en de hengel op de steiger zitten er niet in. Op `dashuis` is het in hoofdstukje 19 dag, want bij avond zag je de spijker en de hamer niet goed.
