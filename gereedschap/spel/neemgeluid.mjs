// SPDX-License-Identifier: GPL-3.0-or-later
// Neemt op wat er uit de luidspreker komt, om terug te luisteren of te laten verstaan.   node gereedschap/spel/neemgeluid.mjs <uit.webm> [chromium|firefox|webkit] [map of adres] [seconden] [vanaf] [hoofdstuk]
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require('./serveer.js');
const [uit, soort = 'chromium', waar = 'tmp/uit', max = '25', vanaf = '1', nr = '1'] = process.argv.slice(2), s = /^http/.test(waar) ? { url: waar } : await serveer({ map: waar });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist'] } : soort === 'firefox' ? { firefoxUserPrefs: { 'media.autoplay.default': 0, 'webgl.force-enabled': true } } : {});
const p = await (await br.newContext({ viewport: { width: 360, height: 640 } })).newPage();
await p.addInitScript(() => {
  const echt = AudioNode.prototype.connect;
  AudioNode.prototype.connect = function (naar, ...r) {
    if (naar instanceof AudioDestinationNode && !this.context._neem) {
      const d = this.context._neem = this.context.createMediaStreamDestination(); echt.call(this, d); window.stukken = [];
      try { const m = window.opname = new MediaRecorder(d.stream); m.ondataavailable = (e) => window.stukken.push(e.data); m.start(500); } catch (e) { window.opnamefout = String(e); }
    } else if (naar instanceof AudioDestinationNode) echt.call(this, this.context._neem);
    return echt.call(this, naar, ...r);
  };
});
await p.goto(`${s.url}?oor=nep&mic=ja&vanaf=${vanaf}`);
const t0 = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)); const gezegd = [];
while (Date.now() - t0 < +max * 1000) {
  const st = await p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({})), k = st.knoppen ?? {}, w = st.regie?.wacht ?? {};
  if (st.regie?.zin && gezegd.at(-1) !== st.regie.zin) gezegd.push(st.regie.zin);
  if (st.scherm === 'titel') { const v = k.mag ?? k['hoofdstuk' + nr] ?? k.speel; if (v) await p.mouse.click(v[0] + v[2] / 2, v[1] + v[3] / 2); await slaap(300); }
  if (w.soort === 'tik' && k.doel) { await p.mouse.click(k.doel[0] + k.doel[2] / 2, k.doel[1] + k.doel[3] / 2); await slaap(300); }
  await slaap(80);
}
const b64 = await p.evaluate(async () => { if (!window.opname) return ''; window.opname.stop(); await new Promise((ok) => setTimeout(ok, 400)); const b = new Uint8Array(await new Blob(window.stukken).arrayBuffer()); let t = ''; for (let i = 0; i < b.length; i += 8192) t += String.fromCharCode(...b.subarray(i, i + 8192)); return btoa(t); });
fs.writeFileSync(uit, Buffer.from(b64, 'base64')); console.log(soort, fs.statSync(uit).size, 'bytes; het spel zei:', gezegd.join(' '), await p.evaluate(() => window.opnamefout ?? '')); await br.close(); process.exit(0);
