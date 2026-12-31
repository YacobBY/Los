// SPDX-License-Identifier: GPL-3.0-or-later
// Is het spel echt te horen? Meet wat er uit de luidspreker komt, zin voor zin.   node gereedschap/spel/hoorbaar.mjs [map of adres] [seconden] [--echt = met de microfoon aan]
import { createRequire } from 'module';
const require = createRequire(import.meta.url), pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require('./serveer.js');
const waar = process.argv[2] || 'tmp/uit', max = +(process.argv[3] || 30) * 1000, s = /^http/.test(waar) ? { url: waar } : await serveer({ map: waar });
const br = process.env.MOTOR === 'webkit' ? await pw.webkit.launch() : await pw.chromium.launch({ args: ['--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist', '--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream', ...(process.argv.includes('--echt') ? ['--use-file-for-fake-audio-capture=' + process.cwd() + '/tmp/oor/boom.wav'] : [])] }), ctx = await br.newContext({ viewport: { width: 360, height: 640 }, serviceWorkers: 'block', ...(process.env.MOTOR !== 'webkit' && { permissions: ['microphone'] }) }), p = await ctx.newPage(), mis = [];
await p.addInitScript(() => {                                      // tap wat er naar de luidspreker gaat
  const echt = AudioNode.prototype.connect; window.hard = 0;
  AudioNode.prototype.connect = function (naar, ...r) {
    if (naar instanceof AudioDestinationNode && !this._tap) { const a = this._tap = this.context.createAnalyser(); a.fftSize = 2048; echt.call(this, a); const d = new Float32Array(2048);
      setInterval(() => { a.getFloatTimeDomainData(d); let q = 0; for (const x of d) q += x * x; window.hard = Math.max(window.hard, Math.sqrt(q / 2048)); }, 40); }
    return echt.call(this, naar, ...r);
  };
});
p.on('console', (m) => { if (/is er niet|ERROR|Error/.test(m.text())) mis.push(m.text().slice(0, 160)); });
const echt = process.argv.includes('--echt'); await p.goto(`${s.url}?${echt ? '' : 'oor=nep&mic=ja&'}vanaf=${process.env.VANAF || 1}`);
const t0 = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)); let zin = '', rij = [];
while (Date.now() - t0 < max) {
  const st = await p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({})), k = st.knoppen ?? {}, w = st.regie?.wacht ?? {}, hard = await p.evaluate(() => { const h = window.hard; window.hard = 0; return h; }).catch(() => 0);
  if (st.regie?.zin) { if (st.regie.zin !== zin) { zin = st.regie.zin; rij.push([zin, 0]); } rij.at(-1)[1] = Math.max(rij.at(-1)[1], hard); } else zin = '';
  if (st.scherm === 'titel' && (!echt || st.oor === 'klaar')) { const v = k.mag ?? k.hoofdstuk1 ?? k.speel; if (v) await p.mouse.click(v[0] + v[2] / 2, v[1] + v[3] / 2); await slaap(300); }
  if (w.soort === 'tik' && k.doel) { await p.mouse.click(k.doel[0] + k.doel[2] / 2, k.doel[1] + k.doel[3] / 2); await slaap(300); }
  await slaap(60);
}
for (const [z, h] of rij) console.log(h > 0.02 ? 'hoorbaar ' : 'STIL     ', z, h.toFixed(3));
console.log([...new Set(mis)].slice(0, 6).join('\n') || 'geen meldingen'); await br.close(); process.exit(0);
