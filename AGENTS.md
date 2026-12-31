# Werken aan Los

Lees eerst `docs/ONTWERP.md` (wat een kind leert, en alle regels) en `docs/KEUZES.md` (wat zonder de eigenaar gekozen is).

## Wat vaststaat
- Voor kinderen van groep 3 (6 en 7 jaar), op AVI-1. Een kind kan nog geen uitleg lezen: die wordt gezegd of getoond.
- Alles wat een kind leest past door `Klanken.mis` (`spel/kern/klanken.gd`). Klanken, nooit letternamen.
- **Schrijven gaat alleen in hoofdletters, in blokschrift** (de eigenaar, 31 december 2026). Lezen in kleine letters.
- Verder komen door te lezen, te vangen en te schrijven, nooit door het goede antwoord aan te tikken. Niets is fout, en niemand zit vast.
- Geen varkens, geen kerstmutsen, geen verjaardagen (de eigenaar, bij Leesspel en Baab).
- Leesspel en Baab zijn eigen projecten: daar alleen lezen. Neem over wat je nodig hebt, met de licentieregel erboven.
- Geluid van een kind blijft op het toestel, en komt nooit in git. Er gaat niets online voor de eigenaar ja zegt.

## Hoe het werkt
- Een hoofdstukje is `spel/verhaal/hoofdstuk<nr>.gd` met `func speel(r: Regie)`. Alles wat een kind doet gaat via `r` (`spel/kern/regie.gd`): `r.zeg`, `r.tik`, `r.lees`, `r.lees_bord`, `r.kies`, `r.wissel_letter`.
- Een nieuwe zin: zet hem in `spel/verhaal/zinnen.json` en draai `gereedschap/stem/maak.py`. Een nieuw leeswoord: bij `WOORDEN` in `gereedschap/stem/klanken.py`.
- Een nieuwe plek: `gereedschap/kunst/plekken/<naam>/plek.gd`, dan `gereedschap/kunst/bak.sh <naam>`. Kijk hoe `plas` het doet.
- Voor je iets af noemt: `gereedschap/spel/test.sh`, en bekijk foto's met `node gereedschap/spel/speel.mjs --foto tmp/foto/x` (`--vanaf 3` begint bij de kaas, `--oor geen` speelt zonder microfoon). `gereedschap/spel/oorproef.mjs` laat het echte oor naar een geluidsbestand luisteren.
