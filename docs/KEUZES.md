# Wat er zonder de eigenaar gekozen is

Alles hier is om te zetten. Achter elke keuze staat wat het andere was.

| keuze | waarom | het andere, en hoe je het omzet |
|---|---|---|
| **De naam: Los** | de letters zijn los, en een kind op dit niveau leest het zelf | Punt, Boom of boot. In `project.godot`, `web/shell.html`, `web/manifest.json` en `titel.gd` |
| **Het maatje: Punt, een egel** | hij zit op de punt aan het eind van de zin. Komma en Stip zijn al van de andere spellen | een ander dier: `los/stipje.gd` en `ui/portret.gd` |
| **Je speelt Kat** | *kat* is het eerste woord dat je zelf leest | zelf een dier kiezen, zoals in Leesspel. Dan moet elk dier een klankzuivere naam hebben |
| **Lezen en schrijven in kleine letters, hoofdletters pas aan het eind** | de eigenaar, 2 januari 2027, nadat hij zag dat groot schrijven en klein lezen door elkaar liep (eerst, 31 december 2026, vroeg hij om schrijven in hoofdletters). Zo doet school het: in groep 3 leest en schrijft een kind een half jaar alleen kleine letters, hoofdletters komen bij het lezen vanaf ongeveer kern 7 (eerst in namen en aan het begin van een zin), boekjes op AVI-Start en M3 hebben er geen, en hoofdletters schrijven is van groep 4 (Zwijsen; Kennisrotonde, juli 2026). Hele zinnen in hoofdletters wees hij af: die lezen moeilijker en komen in geen boekje voor | hoofdstukje 1 tot en met 15: geen hoofdletter. 16 tot en met 20: het begin van een zin en een naam (Vos, Das, Kat, Punt; niet: de vos), en twee borden helemaal in hoofdletters, zoals in het echt: SPOOR (17) en KERMIS (18). Een tik op zo'n woord laat het in kleine letters zien, klank voor klank. `Klanken.mis` en `tests/leestekst.gd` bewaken het. De eigen letter in hoofdstukje 3 blijft een hoofdletter: het is de eerste van je naam. De stip op de i en de j is een tik zonder schuiven: die telde eerst niet (`ui/tekenvlak.gd`) |
| **De stemmen** | Humaneness Voice Large 1.7 van LAION, een vrij programma dat gemaakt is om te acteren. De eigenaar koos zelf Punt (stem H1) en Vos (een lieve opa met een krakende stem), 31 december 2026; VoxCPM2 en Canora vond hij robotisch. Elke zin heeft een eigen regie | `gereedschap/stem/regie.json` (hoe een zin gespeeld wordt), `wie.json` (welke stem), `keus.json` (welke poging), dan `spreek.py` |
| **Hoe streng het oor is** | een woord telt als het oor het hoort, en anders bij de tweede keer lezen. Leest een kind *boom* waar *boot* staat, dan kan het zijn dat het oor dat goed vindt | `kern/regie.gd`, `lees_bord` |
| **Kat wordt een mat** (eind van hoofdstukje 2) | het is een grapje dat alleen werkt als je leest, en het maakt nieuwsgierig. Kat slaapt niet en heeft geen pijn; Punt stelt gerust | vindt een kind het eng, dan wordt Das de mat: `hoofdstuk2.gd`, `_mat` |
| **De eigen letter** (hoofdstukje 3) | met de inkt uit de pan schrijft het kind een hoofdletter die het zelf kiest: de eerste van zijn naam, of een mooie. Die hangt daarna boven het vuur, en blijft op het toestel | alleen `Staat.gegevens["eigen"]`; er wordt geen naam gevraagd of bewaard |
| **De m zat al in je zak** (hoofdstukje 5) | het kind bewaarde hem in hoofdstukje 1, bij *boom*; nu past hij bij *maan*. Hij wordt dus niet gevangen maar gepakt | `vang(..., zak = true)` in `kern/regie.gd` |
| **Het slot is een versje dat iedereen in slaap leest** | het past precies bij de klanken die een kind dan kent, en het is stil | de vier regels staan in `verhaal/hoofdstuk5.gd` |
| **Het beginscherm: een plankje per verhaal** | tien knopjes op een rij passen niet, en een kind dat "winter" niet kan lezen ziet het beest. Is verhaal 1 uit, dan is het op het beginscherm ook winter | `schermen/titel/titel.gd`, `VERHALEN` |
| **Hoofdstukje 9 speelt in de tuin met de waslijn** | in de tekst staat `geitwei`, maar die is groen; `waslijntuin` is voor dit hoofdstukje getekend, in de sneeuw | `verhaal/hoofdstuk9.gd` |
| **Vos heeft in hoofdstukje 6 geen hoed op** | zo is hij getekend. De wortel zit na drie keer dus achter zijn oor, en niet in zijn hoed | `hoofdstuk6.gd`, `_wortel_duikt` |
| **De wolk met bolle wangen is weg bij de molen** (hoofdstukje 13 en 15) | hij blies, en dan raadt een kind dat de wolk de wind is. Dat is het vosje | `plekken/molenberg/molenberg.json`, `weg` |
| **Het kind mag in hoofdstukje 15 ook tikken in plaats van een klank zeggen** | het oor verstaat woorden, geen losse klanken. Hoort het een stem en verstaat het die niet, dan wijst Punt op de kist. Niemand zegt dat het fout was | `kern/regie.gd`, `blaas_letter` |
| **Rechtsonder staat een huisje, en het vraagt eerst** (1 januari 2027) | een proefspeler dacht dat het pijltje "verder" betekende, en was met een tik het hoofdstukje kwijt. Nu komen er twee grote knoppen: het huisje en verder spelen | `ui/paneel.gd`, `_vraag_huis` |
| **Een tik vult geen letter** | met vijf tikjes was de T bijna af. Nu loopt de gleuf pas vol als de vinger schuift | `ui/tekenvlak.gd`, `VEEG`; de proef is `tests/tikjes.gd` |
| **Na een verkeerde letter luisteren de letters even mee** | wie overal tikte had de goede ook. Ze hangen nu stil tot het bord het woord nog eens gezegd heeft. Er is nog steeds niets fout | `kern/regie.gd`, `vang` |
| **Een hoofdstukje eindigt met zijn eigen knopje, groot in beeld** | het was opeens klaar. Het knopje wordt paars, net als daarna op het plankje | `ui/slotfeest.gd` |
| **Onderin staan alleen letters van dit verhaal, van voor dit hoofdstukje** | wie 6 nog eens speelde zag letters uit 8 en 9 | `kern/regie.gd`, `pak_letter` |
| **Woorden van twee stukken in verhaal 4, en alleen een vast rijtje** | *egel, tegel, zegel, kegel* is het hele grapje van de zomer. Elk stuk krijgt een boogje en wordt apart gezegd | het rijtje staat in `Klanken.GREPEN` |
| **In hoofdstukje 16 en 17 schrijft het kind niet** | de letters zijn te vlug: ze springen zelf. Daardoor is het schrijven in 18, 19 en 20 weer iets bijzonders | `hoofdstuk16.gd`, `hoofdstuk17.gd` |
| **Het eigen woord in hoofdstukje 20 mag alles zijn** | niemand zegt of het klopt; de letters zeggen hun klank. Het blijft op het toestel | `kern/regie.gd`, `schrijf_eigen_woord` |
| **De kamer van Das is in hoofdstukje 19 overdag** | bij avond zag je de spijker en de hamer niet goed. Buiten is het daarna gewoon avond | `hoofdstuk19.gd`, `_naar_binnen` |
| **De plekken worden getekend in de Leesreeks** | daar tekenen we voor alle spellen tegelijk; `gereedschap/kunst/neem.py` haalt een plek hierheen | zelf tekenen kan ook, zoals `plas` en `weg` |
| **De dieren** | Kat, Vos, Das en de haan komen uit Leesspel en Baab, Punt kreeg een eigen sjaal. De plas is nieuw | eigen dieren tekenen met `gereedschap/kunst/` |

## Uit de antwoorden van de eigenaar (1 januari 2027)

- **Online mag:** hoofdstukje 1 tot en met 5 en de vier spelletjes.
- **Geen poep.** Het woord is uit de spelletjes: in de gekke molen zit het dier nu *in de soep*. Legt een kind het zelf op het lege bord, dan is het een beestje zoals elk ander, zonder plaatje en zonder stem. Voor *mest* geldt hetzelfde (`Plaatjes.NIET`): er stond nog een plaatje van op een vel, en dan kwam het woord ook bij het letters vissen. De opnamen van beide woorden zijn weg; `woordje.py kies ruw` had ze een keer teruggehaald uit oude opnamen.

## Stemmen die de eigenaar nog niet hoorde (1 januari 2027)
- **Koe, de vent, Kip, het spook, het vosje, het beest en de slak** hebben een voorlopige stem, gekozen uit de stemmen die voor Vlot bedacht zijn (`gereedschap/stem/wie.json`, `voorlopig`).
- **De klanken ie, ui, eu, au, g, f en uu** zijn nieuw en nog niet met oren gekozen.
- **Losse woorden** rekte de stem uit: *hop* werd "hoop", *bal* "bol". Zulke woorden zegt `gereedschap/stem/woordje.py` korter, en hij kiest op wat een klankenherkenner per klank hoort.

## Het lege bord, na de proefspeler
- Vegen over de letters leest ze voor; er verschuift niets meer. Een letter eraf: trek hem van het bord.
- Is een woord gelezen, dan komt het wolkje naar het bord toe: zo zie je dat je opnieuw kunt beginnen. Leest het kind steeds hetzelfde woord, dan wijst de hand het wolkje aan.

## Na het proefspelen op echt tempo (2 januari 2027)

Gevonden met `speel.mjs --echt` (het spel houdt in een proefbouw bij welke stem begon en welke werd afgebroken) en `--sloom 14` (een kind dat eerst lang niets doet).

- **Een letter die het kind aantikt gaat voor.** Tikt het een letter aan terwijl het woord wordt voorgedaan (b, l, oe, m), dan houdt het voordoen op: anders praatten de letter en het voordoen door elkaar, en telde de goede pas als het woord uit was. Ook de tweede hint ("Pak hem er maar uit") komt er niet meer achteraan als de letter al gepakt is.
- **Dezelfde klank twee keer achter elkaar.** De m die net geschreven is klonk nog als het bord m-aa-n ging zeggen; de nieuwe m was dan meteen "klaar" en er bleef een tikje van over. Nu klinkt hij helemaal.
- **Een zin die het kind zelf afbreekt** door vlug te tikken (de hint "Vang hem maar" als de letter al gevangen is) laten we zo: het kind is verder dan de hint.
- **Vijf tot acht tellen zonder stem** komt voor waar iets te zien is: de letters springen een voor een op het bordje (19), Das loopt naar de toren (7), de fles drijft weg (20). Zo gelaten.
- **Zonder microfoon ligt in hoofdstukje 10 het blad boven het kaartje.** Vegen moet over het kaartje (daar wijst de hand); over het blad vegen doet niets. De proefspeler deed dat, en bleef daar hangen: een kind krijgt na negen tellen de hand weer te zien.

## Wat er nog niet zeker is

- **De losse klanken.** De eigenaar vond "mmm, aa, nnn" goed (31 december 2026). De andere koos de bouwer met twee luisterprogramma's, niet met oren. De v (soms een f) en de p (een heel klein plofje) zijn het minst zeker. Een andere: `gereedschap/stem/klank.py zet`.
- **Er speelde nog geen kind mee.**
- **Het oor is gemeten met opnames van kinderen die zinnen lezen (Leesspel), niet met losse woorden van kinderen uit groep 3.** Los verstaat hij een computerstem goed. Hoe het gaat met een kind dat hakkelt weten we pas als er een speelt.
