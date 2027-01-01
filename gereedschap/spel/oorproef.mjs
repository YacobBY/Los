// SPDX-License-Identifier: GPL-3.0-or-later
// Het echte oor in het echte spel, met een geluidsbestand als microfoon (het klinkt steeds opnieuw).
//   node gereedschap/spel/oorproef.mjs <geluid.wav> [vanaf] [max] [hoofdstuk]      zegt wat het spel ervan maakte: "boom:goed" of "boom:stem"
import { createRequire } from 'module';
import path from 'path';
const require = createRequire(import.meta.url), [wav, vanaf = '1', max = '40', nr = ''] = process.argv.slice(2);
const { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require('./serveer.js');
const { srv, url } = await serveer({ map: 'tmp/uit' });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required', '--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream', '--use-file-for-fake-audio-capture=' + path.resolve(wav)] });
const ctx = await br.newContext({ viewport: { width: 360, height: 640 }, permissions: ['microphone'], hasTouch: true }), p = await ctx.newPage(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms));
p.on('console', (m) => { if (/uitslag|oor geladen|oorfout|oor doet/.test(m.text())) console.log(((Date.now() - t0) / 1000).toFixed(1), m.text()); });
const t0 = Date.now(); await p.goto(`${url}?vlug=1&vanaf=${vanaf}`);
let gelezen = [];
while (Date.now() - t0 < +max * 1000 && gelezen.length < 1) {
  const s = await p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({})), k = s.knoppen ?? {}, w = s.regie?.wacht ?? {};
  if (s.scherm === 'titel' && s.oor === 'klaar') { const v = k.mag ?? (nr ? k['hoofdstuk' + nr] : k.speel); if (v) await p.mouse.click(v[0] + v[2] / 2, v[1] + v[3] / 2); await slaap(500); }
  if (w.soort === 'tik' && k.doel) { await p.mouse.click(k.doel[0] + k.doel[2] / 2, k.doel[1] + k.doel[3] / 2); await slaap(300); }
  gelezen = s.regie?.gelezen ?? []; await slaap(120);
}
console.log('GELEZEN', JSON.stringify(gelezen), ((Date.now() - t0) / 1000).toFixed(1) + ' s');
await br.close(); srv.close(); process.exit(0);
