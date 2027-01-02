# Los: wat een kind leert, en hoe

**Los** (werktitel) is een leesavontuur voor groep 3, op het niveau van AVI-1. Het is het Nederlandse zusje van Leesspel en Baab. Van Baab komt het rondlopen, de regie en het schrijven met je vinger; van Leesspel het oor dat Nederlands verstaat en de zinnen die meekleuren.

## Het idee

In dit dorp hangt aan alles een bordje, en **wat er op staat, dat is het**. Vannacht waaide het zo hard dat alle letters los raakten. Er landden er een paar verkeerd. Op het bordje van de boot staat nu *boom*, en dus drijft daar een boom. Jij bent Kat, en met Punt de egel zet je de letters weer goed.

Zo is lezen nooit een oefening die naast het spel staat: een letter anders is een ander woord, en een ander woord is een ander ding.

## Een wissel, stap voor stap

1. **Lezen wat er staat:** *boom*. Dus is het een boom.
2. **Horen wat er moet staan:** b - oo - t. Een letter zit los en waait weg.
3. **Vangen:** de letters waaien rond, of ze hebben zich verstopt en je ziet alleen hun ogen. Welke klank hoorde je? Tik je een andere aan, dan zegt die zijn eigen klank.
4. **Vastschrijven:** met je vinger, in dezelfde kleine letter die je leest. De letter kijkt vanaf de rand toe: een tik, en hij zegt zijn klank.
5. **Lezen wat er nu staat:** *boot*. En dan wordt de boom een boot.

Eerst verandert de laatste letter (boom - boot), dan de eerste (tak - zak), en pas daarna de klinker in het midden (vis - vos): dat is de moeilijkste.

In verhaal 2 valt er een letter **tussenuit** (soep - stoep). Het bord breekt open, je kijkt door het gat heen, en de wind fluit erdoor. Het kind luistert wat het erbij hoort, vangt die letter, en schrijft hem in het gat.

In verhaal 3 zit er een **achter** een andere letter verstopt (boem - bloem). Die letter is te dik en wiebelt; een tik, en de ander springt eruit en rent weg.

## Wat een kind leest: de regels van AVI-1

De oude AVI-1 heet nu AVI-Start, met een beetje M3. De regels staan als code in `spel/kern/klanken.gd` (`Klanken.mis`), en `spel/tests/leestekst.gd` houdt elke leeszin ertegen.

- Korte, klankzuivere woorden: mk, km of mkm (*zee, ik, boom*). Je leest precies wat er staat.
- Niet: *hond* (klinkt als hont), *beer* (de ee klinkt anders), *ja* (de a klinkt lang), en woorden als *stoel* en *kast*.
- Hoogstens vijf woorden in een zin, een zin per kaartje, en altijd een punt aan het eind. Tot en met hoofdstukje 15 staat er geen enkele hoofdletter; vanaf 16 begint een zin ermee, en een naam ook (zie `KEUZES.md`). Daar zit Punt.
- Een paar woordjes die je als plaatje kent: *de, een, het, je, we*.
- Alleen letters die in de meest gebruikte leesmethode tot en met kern 4 aan de beurt zijn geweest.

Dat is verhaal 1. Vanaf hoofdstukje 6 is het M3 (`Klanken.FASEN`): de letters van kern 5 en 6 erbij, hoogstens zes woorden, en twee medeklinkers naast elkaar mag, vooraan of achteraan (*stoep, beest*); vanaf hoofdstukje 8 ook allebei (*staart*). Nog steeds een lettergreep, en geen sch, ng, nk, ch, aai, ooi, oei, eeuw of uw. Vanaf hoofdstukje 13 komt er een stukje E3 bij: drie medeklinkers naast elkaar (*streep*), ch, en eer, oor, eur (*deur, spoor*). Een g aan het eind (*dag, weg*) mag: die klinkt daar zoals altijd.

## Hoe het klinkt

- **Klanken, geen letternamen.** De m is "mmm" en niet "em". Niemand in het spel zegt ooit een letternaam.
- Een tweetekenklank (*oo, aa, oe, ij*) is een klank, en dus een blokje.
- Een tik op een woord: elk blokje zegt zijn klank, en dan klinkt het hele woord (hakken en plakken).
- Wat Punt en Vos zeggen hoor je. Het staat klein en grijs in de ballon, want het is te moeilijk om zelf te lezen. Wat het kind leest is groot en zwart.

## Vanuit het kind

De eigenaar (31 december 2026): kijk bij alles vanuit wie er speelt. Een kind van zes kan alleen doen wat het zelf ziet, of duidelijk hoort.

- **Eerst zien of horen, dan praten.** Een dier zegt alleen iets over wat er op dat moment echt te zien of goed te horen is. Niet "hoor je dat?" bij iets zachts, niet "kijk, de maan" voor hij er staat.
- **Een zin wijst aan waar hij over gaat.** In `zinnen.json` staat dat bij `kijk`: er gaat een ring omheen, zijn bordje wiebelt, en Kat en Punt kijken erheen.
- **Je ziet wie er praat:** zijn hoofd in de balk, en een wolkje boven hem op de plek.
- **Op een knop staat wat het kind zegt of doet,** niet wat het spel doet. Vraagt Punt "Mag ik naar je luisteren?", dan staat er "Ja, luister naar mij!" en "Nee, ik lees met mijn vinger", en niet "Luister mee". (De eigenaar, 31 december 2026.)
- **Doe voor wat je vraagt.** Bij "veeg met je vinger" glijdt er een vinger over het woord; bij "tik op het oor" staat er een oor.

## Regels van het spel

- **Verder kom je door te lezen, te vangen en te schrijven. Nooit door het goede antwoord aan te tikken.**
- **Niets is fout.** Geen kruis, geen rood, geen punten, geen klok, en je zit nooit vast.
- **Verstaat het oor het kind niet,** dan ligt dat aan het oor. De eerste keer lezen Punt en het kind het samen; de tweede keer is het goed.
- **Geen microfoon?** Dan leest het kind met zijn vinger, zoals op school: van woord naar woord, niet vlugger dan je kunt lezen.
- **Wat je leest, dat gebeurt.** *vos eet kaas.* of *kat eet kaas.*: wie het kind voorleest krijgt de kaas.
- Rustige beelden, hoogstens twee dieren naast jou en Punt. Geen varkens, en niemand is jarig.
- Het geluid van het kind blijft op het toestel.

## Verhaal 1: de haan is de maan

| | plek | wissel | wat er nog gebeurt |
|---|---|---|---|
| 1 | de plas | boom - boot, tak - zak | **gebouwd.** Aan het eind hangt er een haan in de lucht |
| 2 | de weg | bos - bus, tas - jas | **gebouwd.** De letters verstoppen zich; *in* de bus of *op* de bus; aan het eind is Kat een mat (`VERHAAL-2.md`) |
| 3 | het huis | mat - kat, pen - pan | **gebouwd.** Je kiest en schrijft je eigen eerste letter |
| 4 | de tuin | vis - vos, doos - roos | **gebouwd.** Wie in de doos gaat zitten, zit straks op een roos |
| 5 | het dak | haan - maan | **gebouwd.** De m uit hoofdstukje 1 zat al die tijd in je zak; je leest iedereen in slaap |

Hoofdstukje 3, 4 en 5 staan in `VERHAAL-3-4-5.md`.

## Verhaal 2: het beest op het plein (winter)

| | plek | wissel | wat er nog gebeurt |
|---|---|---|---|
| 6 | het plein | soep - stoep | **gebouwd.** Vos staat tot zijn enkels in de soep; een letter valt ertussenuit |
| 7 | het plein | bil - bril | **gebouwd.** Door de bril van Das zijn de kuilen afdrukken van een poot |
| 8 | het plein, bij de toren | klok - vlok | **gebouwd.** Uit de toren hangt een staart; in de strik zit de f |
| 9 | de tuin met de waslijn | vent - vest | **gebouwd.** Het vest past niemand |
| 10 | het plein, avond | f..st - feest | **gebouwd.** Twee borden naast elkaar: een beest en een feest, allebei |

Hoe het gebouwd is staat in `VERHAAL-6-10.md`.

## Verhaal 3: wie is de wind? (lente)

| | plek | wissel | wat er nog gebeurt |
|---|---|---|---|
| 11 | het erf | est - nest | **gebouwd.** Het kind schrijft zelf een heel woord: ei |
| 12 | de bloemenwei | boem - bloem | **gebouwd.** Achter een dikke letter zit er nog een |
| 13 | de molen | kast - kwast | **gebouwd.** Het kind kiest de kleur van de deur, en die blijft |
| 14 | het spoor | spook - spoor | **gebouwd.** Iemand giechelt op de laatste wagon |
| 15 | de molen | wind - kind | **gebouwd.** Het vosje kan nog niet lezen, en krijgt zijn eerste eigen bordje |

Hoe het gebouwd is staat in `VERHAAL-11-15.md`. De stemmen van verhaal 2 en 3 moeten nog (voor een deel) ingesproken worden. Verhaal 4 (zomer) staat uitgeschreven in de Leesreeks (`verhalen/uitgeschreven/los-4.md`).
