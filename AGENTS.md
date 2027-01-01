# Werken aan Los

Lees eerst `docs/ONTWERP.md` (wat een kind leert, en alle regels) en `docs/KEUZES.md` (wat zonder de eigenaar gekozen is).

## Wat vaststaat
- Voor kinderen van groep 3 (6 en 7 jaar), op AVI-1. Een kind kan nog geen uitleg lezen: die wordt gezegd of getoond.
- **Kijk vanuit het kind** (de eigenaar, 31 december 2026): een dier zegt alleen iets over wat er op dat moment echt te zien of duidelijk te horen is, en wijst het aan (`docs/ONTWERP.md`, "Vanuit het kind").
- Alles wat een kind leest past door `Klanken.mis` (`spel/kern/klanken.gd`). Klanken, nooit letternamen.
- **Schrijven gaat alleen in hoofdletters, in blokschrift** (de eigenaar, 31 december 2026). Lezen in kleine letters.
- Verder komen door te lezen, te vangen en te schrijven, nooit door het goede antwoord aan te tikken. Niets is fout, en niemand zit vast.
- Geen varkens, geen kerstmutsen, geen verjaardagen (de eigenaar, bij Leesspel en Baab).
- Leesspel en Baab zijn eigen projecten: daar alleen lezen. Neem over wat je nodig hebt, met de licentieregel erboven.
- Geluid van een kind blijft op het toestel, en komt nooit in git. Er gaat niets online voor de eigenaar ja zegt.
- **Wat online mag** (de eigenaar, 1 januari 2027, avond): alles, dus hoofdstukje 1 tot en met 20 en de spelletjes. `main` mag naar GitHub. Online zetten: alle proeven, `git push origin main`, dan `gereedschap/spel/zet-online.sh`. Los staat ook in Vlot (`~/.t3/projects/leesreeks`), dat zijn eigen pagina heeft met alle spellen bij elkaar. Een nieuw hoofdstukje dat hij nog niet zag: vraag eerst.
- **Geen poep** in de spellen, ook niet als grapje, en ook geen mest (de eigenaar, 1 januari 2027). In hoofdstukje 11 waait daarom de n van het bordje: het nest is weg en Kip zit op niks.

## Hoe het werkt
- Een hoofdstukje is `spel/verhaal/hoofdstuk<nr>.gd` met `func speel(r: Regie)`. Alles wat een kind doet gaat via `r` (`spel/kern/regie.gd`): `r.zeg`, `r.tik`, `r.lees`, `r.lees_bord`, `r.kies`, `r.wissel_letter`, en voor een letter die ertussenuit viel `r.schuif_open` en `r.vul_letter`. Hoofdstukje 6 tot en met 10 delen `spel/verhaal/winter.gd` (`docs/VERHAAL-6-10.md`), 11 tot en met 15 ook `spel/verhaal/lente.gd` (`docs/VERHAAL-11-15.md`), en 16 tot en met 20 ook `spel/verhaal/zomer.gd` (`docs/VERHAAL-16-20.md`).
- Een nieuwe zin: zet hem in `spel/verhaal/zinnen.json`, met bij `kijk` waar hij over gaat, en in `gereedschap/stem/regie.json` hoe hij gespeeld wordt (Engels, per stukje). Draai dan `gereedschap/stem/spreek.py` (videokaart, een paar tellen per zin; bovenin `acteur.py` staat wat het nodig heeft). Een nieuw leeswoord: bij `WOORDEN` in `spreek.py`. De stemmen van Punt, Vos en Das koos de eigenaar met zijn oren: verander ze niet zonder te vragen. De stem slikt een r na een klinker in ("botje" voor bordje): draai voor zo'n zin ook `spreek.py r`, en laat `klankoor.py` meeluisteren. `maak.py`, `stem.py` en `klanken.py` zijn van de eerste stem (VoxCPM2). Een los woord wordt ingesproken als "Daar staat: kat." en eruit geknipt in de langste stilte na de aankondiging; bij de laatste stilte knippen gaat mis bij een p, t of k (de eigenaar hoorde "ka", 1 januari 2027). De stem zegt een w aan het begin van een los woord op zijn Engels: die woorden komen van Canora Dutch, omgezet naar de stem van Punt (`spel/stem/HERKOMST.md`); in `gesproken.json` staan ze vast. Na nieuwe leeswoorden: `gereedschap/stem/woordje.py kies ruw <woord>` laat een klankenherkenner het geknipte woord zelf beoordelen, en `stemmen/woordkijk.py` in Vlot loopt alle woorden na.
- Een nieuwe plek: `gereedschap/kunst/plekken/<naam>/plek.gd`, dan `gereedschap/kunst/bak.sh <naam>`. Kijk hoe `plas` het doet. Nieuwe plekken tekenen we in de Leesreeks (`~/.t3/projects/leesreeks`, `kast/`); `gereedschap/kunst/neem.py <naam>` haalt er een hierheen, en wat Los erbij wil (punten, staplekken, geluid) staat in `spel/plekken/<naam>/<naam>.json`.
- Voor je iets af noemt: `gereedschap/spel/test.sh`, en bekijk foto's met `node gereedschap/spel/speel.mjs --foto tmp/foto/x` (`--vanaf 3` begint bij de kaas, `--oor geen` speelt zonder microfoon). `gereedschap/spel/oorproef.mjs` laat het echte oor naar een geluidsbestand luisteren.
