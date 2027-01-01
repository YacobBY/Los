<img src="spel/web/icoon-192.png" width="96" height="96" alt="">

# Los

Een leesavontuur voor groep 3, op het niveau van AVI-1 (nu AVI-Start). Het zusje van [Leesspel](https://github.com/YacobBY/Leesspel) en [Baab](https://github.com/YacobBY/Baab).

In dit dorp is alles wat er op zijn bordje staat. Vannacht waaiden de letters los, en nu drijft er een **boom** waar een **boot** hoort. Het kind leest hardop, het spel luistert mee, vangt de goede letter en schrijft hem vast.

**[Speel Los](https://yacobby.github.io/Los/)** op een telefoon, tablet of computer.

**Stand (1 januari 2027):** hoofdstukje 1 tot en met 20 zijn te spelen, naar schatting vier tot vijf minuten per stuk, en er zijn vier losse spelletjes: het lege bord, de woordtrap, de gekke molen en letters vissen. Alle dieren hebben een stem; een paar daarvan zijn voorlopig gekozen. Online staan hoofdstukje 1 tot en met 5 en de spelletjes. Een probeerversie: er heeft nog geen kind mee gespeeld.

```
gereedschap/spel/test.sh              # alle proeven, een halve minuut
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

Licentie: GPL-3.0-or-later, net als Leesspel en Baab. De stemmen komen uit de computer: [Humaneness Voice Large 1.7](https://huggingface.co/laion/Humaneness-Voice-Large-1.7) van LAION ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)); zie `spel/stem/HERKOMST.md`. Het luisteren: tinyasr (GPL-3.0).
