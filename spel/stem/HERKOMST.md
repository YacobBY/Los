# De stemmen
Alles komt uit de computer: **[Humaneness Voice Large 1.7](https://huggingface.co/laion/Humaneness-Voice-Large-1.7)** (versie GP-DPO-6k) van **LAION**, licentie [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Het geluid gaat door
de MOSS Audio Tokenizer v2 van OpenMOSS (Apache-2.0). Wat wij ermee deden: de regie geschreven, uit een paar pogingen gekozen, de stiltes eraf geknipt en alles even hard gezet.

De stemmen zijn door het programma zelf bedacht, uit een beschrijving in woorden. Er is geen mens opgenomen of nagedaan. Het rekent op een eigen computer, dus er gaat geen tekst naar buiten.

| map | wat | gemaakt met |
|---|---|---|
| `nl/` | wat de dieren zeggen (`spel/verhaal/zinnen.json`) | `gereedschap/stem/spreek.py`; hoe elke zin gespeeld wordt staat in `regie.json`, wie welke stem heeft in `wie.json` |
| `woord/` | de losse leeswoorden, door Punt | hetzelfde |
| `klank/` | de losse klanken, door Punt: elk een eigen opname met stilte eromheen ("Luister goed. ... oo ... Oor!"), niet uit een woord geknipt en niet gerekt | `klank.py`; waar elke klank vandaan komt staat in `klanken.json` |

Tot 31 december 2026 kwamen ze van VoxCPM2, en even van Canora Dutch. De eigenaar vond die robotisch, en koos met zijn oren de stem van Punt die er nu is.
Daarna hoorde hij dat niemand de r op zijn Nederlands zei. Zinnen met een r na een klinker zijn daarom in zes spellingen ingesproken, en een klankenherkenner (`klankoor.py`) koos mee. Vos en Das koos hij ook zelf.
De losse w komt uit Canora Dutch (EmpirioLabs, Apache-2.0) en is met Chatterbox (Resemble AI, MIT) omgezet naar de stem van Punt: Humaneness zei hem als een Zuid-Afrikaanse w.
