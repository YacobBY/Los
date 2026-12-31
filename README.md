<img src="spel/web/icoon-192.png" width="96" height="96" alt="">

# Los

Een leesavontuur voor groep 3, op het niveau van AVI-1 (nu AVI-Start). Het zusje van [Leesspel](https://github.com/YacobBY/Leesspel) en [Baab](https://github.com/YacobBY/Baab).

In dit dorp is alles wat er op zijn bordje staat. Vannacht waaiden de letters los, en nu drijft er een **boom** waar een **boot** hoort. Het kind leest hardop, het spel luistert mee, vangt de goede letter en schrijft hem vast.

**[Speel Los](https://yacobby.github.io/Los/)** op een telefoon, tablet of computer.

**Stand (31 december 2026):** hoofdstukje 1 is te spelen, naar schatting vier tot vijf minuten. Een probeerversie: er heeft nog geen kind mee gespeeld, en de stemmen zijn nog door niemand nagehoord.

```
gereedschap/spel/test.sh              # alle proeven, tien tellen
gereedschap/spel/bouw.sh              # de webversie, in tmp/uit
node gereedschap/spel/serveer.js      # en die op http://localhost:8655/ (met --lan ook op een telefoon in huis)
```

| map | wat |
|---|---|
| `spel/` | het spel (Godot 4.7.2). `verhaal/` is wat er gebeurt, `kern/regie.gd` hoe elk ding gaat |
| `oor/` | het luisteren, op het toestel zelf (uit Leesspel) |
| `gereedschap/kunst/` | de plekken tekenen; `gereedschap/stem/` de stemmen en de klanken |
| `docs/ONTWERP.md` | wat een kind leert, en alle regels |
| `docs/KEUZES.md` | wat er zonder de eigenaar gekozen is, en wat nog niet zeker is |

Licentie: GPL-3.0-or-later, net als Leesspel en Baab. De stemmen: VoxCPM2 (OpenBMB, Apache-2.0), uit de computer. Het luisteren: tinyasr (GPL-3.0).
