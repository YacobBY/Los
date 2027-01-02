# Hoofdstukje 6 tot en met 10: verhaal 2, de winter

De tekst staat zin voor zin in de Leesreeks (`verhalen/uitgeschreven/los-2.md`). Hier staat hoe het gebouwd is. Wat het kind leest staat **vet**.

| | plek | wissel | leest | schrijft |
|---|---|---|---|---|
| 6 | `dorpsplein` | soep - s**t**oep | **een beest op het plein.** · **soep** · **kok** · **vos eet met een pen.** / **vos eet uit een pan.** · **ik eet soep.** · **de soep is op.** · **stoep** | t |
| 7 | `dorpsplein` | bil - b**r**il | **bil** · **bril** · **ik zet de bril op.** · **poot** · **de poot is groot.** · **kat wil mee.** / **kat wil weg.** | r |
| 8 | `dorpsplein` | klok - **v**lok | **klok** · **de klok tikt.** · **vlok** · **een vlok op mijn neus.** · **staart** · **ik trek aan de staart.** / **ik klim op de staart.** | v |
| 9 | `waslijntuin` | vent - ve**s**t | **vent** · **vest** · **ik pak het vest.** · **het vest is van kat.** / **het vest is van das.** (om te vinden: **sok**, **muts**) | s |
| 10 | `dorpsplein`, avond | f..st - f**ee**st | **dag beest.** · **een beest op het plein.** · **een feest op het plein.** · **een vlok op de stoep.** · **een vlok in de soep.** · **een beest in een vest.** / **een beest in een nest.** · **dat feest was het best.**  | f, en dan e e |

## Wat er nieuw is
- **De letter die ertussenuit viel.** Het bord breekt open, de blokjes schuiven uit elkaar, je kijkt door het gat heen en de wind fluit erdoor: `r.schuif_open(1)`. Dan `r.vul_letter(1, "t", ["k", "m", "r", "f"], {"moet": "stoep"})`: het bord zegt het woord, het kind vangt de klank die erbij kwam, schrijft hem in het gat, en leest het nieuwe woord. Alles wat bij `wissel_letter` geldt geldt hier ook: niets is fout, blijft het stil dan klinkt het woord nog eens (nu heel langzaam), en daarna gloeit de goede.
- **Een vel van het aanplakbord van dichtbij**, met een woord in blokjes: `r.toon_blad("een", "feest", "op het plein.", [0, 1])`; de twee nummers zijn de vakken die nog leeg zijn. Van een klank met twee letters (ee) staat de eerste er al terwijl je de tweede schrijft.
- **Kleine dingen om te vinden:** `r.vondst("wortel", waar, f)`. Ze doen het als het verhaal toch wacht (op een tik of op lezen), en daarna gaat het verder waar het was. Ze staan boven in elk hoofdstukje, in `_zet_klaar`.
- **Spullen van het hoofdstukje zelf** (de kar, de kaart, de bril): `beeld/winter.json`, getekend in `gereedschap/kunst/onderdelen/winter.gd` (`bak.sh winter`). `r.zet_erbij` zet ze op de plek; `Draagt.op(dier, "bril", "oog")` laat ze met een dier meebewegen (waar zijn kop zit: `gereedschap/kunst/meetkop.py`).
- **Moeilijker lezen, per hoofdstukje:** `Klanken.FASEN`. Verhaal 1 is zo streng als het was.
- **Geluid:** de wind door het gat, de grote klok, het tikken en het "oe" van het beest komen uit `gereedschap/spel/wintergeluid.py`.

## Wat er nog moet
- **De stemmen.** Alle nieuwe zinnen staan in `zinnen.json` en `regie.json`, en de nieuwe leeswoorden in `spreek.py`; er is nog niets van ingesproken. Zonder opname staat de zin in de balk, ongeveer zo lang als hij zou duren. Koe, de vent en het beest hebben nog geen stem in `wie.json`. Het beest klinkt tot die tijd met `geluid/oe.ogg`.
- **Losse klanken** die er nog niet zijn: f, g, ui en eu (`gereedschap/stem/klank.py`; hoe ze gezegd moeten worden staat erin). De ei is dezelfde opname als de ij.
- `gereedschap/spel/test.sh` zegt daarom nog FOUT bij `leestekst`. Met `-- zonder-stem` erachter telt alleen de leestekst zelf.
