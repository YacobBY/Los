// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt het spel in een browser zonder scherm, met een nagedaan kind, en maakt foto's.
//   node gereedschap/spel/speel.mjs [--browser webkit|firefox = de browser van een iPad, of Firefox (in een nagedaan scherm)] [--map tmp/uit] [--maat 360x780] [--hoofdstuk 2] [--vanaf 1] [--uit 5 = verhaal 1 is al uit] [--lees 2 = bij een keuze de tweede zin] [--stop vos] [--foto tmp/foto/a] [--oor nep|geen] [--rust] [--echt = met de stemmen op hun eigen tempo] [--max 50] [--video map] [--traag 6 = een trage computer] [--sloom 14 = het kind wacht eerst 14 tellen]
// Elke nieuwe stap en elk nieuw soort wachten geeft een foto; met --zinnen ook elke zin. --vind tikt eerst op alle kleine dingen om te vinden. Eindigt met UIT, of met waar het bleef hangen.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; }, vlag = (n) => a.includes('--' + n);
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb), nooit het echte
const { serveer } = require('./serveer.js');
const [b, h] = opt('maat', '360x780').split('x').map(Number), max = +opt('max', 50) * 1000, foto = opt('foto', ''), oor = opt('oor', 'nep'), video = opt('video', '');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: [...(vlag('zacht') ? ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] : ['--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist']), '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 2), hasTouch: true, ...(video && { recordVideo: { dir: video, size: { width: b, height: h } } }) });
const p = await ctx.newPage(), fouten = [];
if (opt('traag', '')) await (await ctx.newCDPSession(p)).send('Emulation.setCPUThrottlingRate', { rate: +opt('traag', 1) });      // --traag 6: een zes keer zo trage computer
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); if (vlag('praat')) console.log(t); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
await p.addInitScript((n) => { window._lees = n; }, +opt('lees', 1));      // ook als de pagina zichzelf nog een keer laadt
await p.goto(`${url}?oor=${oor}&mic=ja&vanaf=${opt('vanaf', '')}&uit=${opt('uit', '')}${vlag('rust') ? '&rust=1' : ''}${vlag('echt') ? '' : '&vlug=1'}`);
const begin = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const tik = async (v) => { await p.mouse.click(v[0] + v[2] / 2, v[1] + v[3] / 2); };
if (foto) fs.mkdirSync(foto, { recursive: true });
if (vlag('stappen')) console.log('kaart:', await p.evaluate(() => { const g = document.createElement('canvas').getContext('webgl2'), e = g?.getExtension('WEBGL_debug_renderer_info'); return e ? g.getParameter(e.UNMASKED_RENDERER_WEBGL) : 'geen'; }).catch(() => '?'));
let nr = 0, was = '', uit = false, bezigMet = '', speelt = false, sinds = Date.now(); const gevonden = new Set();
const stemmen = [], peil = [];      // --echt: welke stem begon en welke werd afgebroken (uit een proefbouw), en waar het spel op elk moment op wachtte
const maakFoto = async (naam) => { if (foto) await p.screenshot({ timeout: 6000, path: `${foto}/${String(nr++).padStart(2, '0')}-${naam.replace(/[^a-z0-9]+/gi, '_')}.png` }).catch(() => console.log('foto lukt niet:', naam)); };
async function schrijf(vak, streken) {            // de streken van de letter, waar het spel zegt dat ze liggen
  if (vlag('tikt')) {                                 // --tikt: eerst alleen tikjes op de lijn; dat mag niet tellen als schrijven
    for (const st of streken) for (let n = 0; n < st.length; n += Math.max(1, Math.floor(st.length / 6))) { await p.mouse.click(vak[0] + st[n][0] * vak[2], vak[1] + st[n][1] * vak[3]); await slaap(90); }
    await slaap(1500); const na = (await stand()).regie?.wacht?.soort; console.log('na alleen tikken wacht het op:', na, na === 'schrijf' ? '(goed)' : '(FOUT: tikken telde als schrijven)'); await maakFoto('tikt');
  }
  for (const s of streken) {
    const l = s.map(([x, y]) => [vak[0] + x * vak[2], vak[1] + y * vak[3]]);
    await p.mouse.move(...l[0]); await p.mouse.down(); for (const q of l) { await p.mouse.move(...q); await slaap(14); } await p.mouse.up(); await slaap(60);
    if (foto && s === streken[0]) await maakFoto('schrijft');
  }
}
while (Date.now() - begin < max) {
  const s = await stand(), r = s.regie, w = r?.wacht ?? {}, k = s.knoppen ?? {};
  if (s.stemmen?.length) stemmen.push(...s.stemmen); if (s.ms) peil.push([s.ms, w.soort ?? '', r?.stap ?? s.scherm ?? '']);
  const hier = `${s.scherm}-${r?.stap ?? ''}-${w.soort ?? ''}-${w.wat ?? ''}${vlag('zinnen') ? '-' + (r?.zin ?? '') : ''}`;
  if (hier !== was && s.scherm) { was = hier; sinds = Date.now(); await slaap(vlag('rust') ? 60 : 550); await maakFoto(hier); if (vlag('stappen')) console.log(((Date.now() - begin) / 1000).toFixed(1), hier); continue; }
  if (s.scherm === 'titel') { if (r === undefined && speelt) { uit = true; break; } if (s.oor === 'luistert' || s.oor === 'opent') await p.evaluate(() => window.nepOor?.lees(1).catch(() => {})); else if (k.mag) await tik(k.mag); else if (k["hoofdstuk" + opt("hoofdstuk", "1")]) { await tik(k["hoofdstuk" + opt("hoofdstuk", "1")]); } await slaap(400); continue; }
  if (r) speelt = true;
  if (+opt('sloom', 0) && w.soort && Date.now() - sinds < +opt('sloom', 0) * 1000) { await slaap(200); continue; }      // --sloom 14: een kind dat eerst een hele tijd niets doet, zodat de hulp komt
  if (r?.stap === opt('stop', '-')) break;
  const vondst = vlag('vind') && ['tik', 'lees', 'kies'].includes(w.soort) && !r.vindt && !r.zin && Object.keys(k).find((n) => n.startsWith('vondst:') && !gevonden.has(n + w.wat));
  if (vondst) { gevonden.add(vondst + w.wat); await tik(k[vondst]); await slaap(500); await maakFoto(vondst); }
  else if (w.soort === 'tik' && k.doel) { await tik(k.doel); await slaap(300); }
  else if (w.soort === 'vang' && k['letter_' + w.wat]) await tik(k['letter_' + w.wat]);
  else if (w.soort === 'schrijf' && k.vlak && bezigMet !== r.stap + w.wat + r.schreef) { bezigMet = r.stap + w.wat + r.schreef; await schrijf(k.vlak, r.pen); await slaap(900); }
  else if (w.soort === 'letter' && k.vinkje && (w.wat ?? '').length > 2) { await maakFoto('eigen-woord'); await tik(k.vinkje); await slaap(600); }      // een eigen woord van drie letters is genoeg
  else if (w.soort === 'letter' && k.kies_m) { await tik(k.kies_m); await slaap(900); await tik(k.potlood); await slaap(500); }
  else if (['lees', 'kies'].includes(w.soort)) {
    if (oor === 'nep') await p.evaluate((kies) => window.nepOor.lees(kies ? window._lees : 1).catch(() => {}), w.soort === 'kies');
    else { const K = Object.entries(k), W = K.filter(([n]) => n.startsWith('woord:0:')), v = (W.length ? W : K.filter(([n]) => n.startsWith('blok:'))).map(([, q]) => q); /* ligt er een kaartje, dan veegt het kind daarover, en niet eerst over het blad erboven */ if (v.length) { await p.mouse.move(v[0][0] + 4, v[0][1] + v[0][3] / 2); await p.mouse.down(); for (const q of v) { await p.mouse.move(q[0] + q[2] / 2, q[1] + q[3] / 2, { steps: 6 }); await slaap(320); } await p.mouse.up(); } }
  }
  await slaap(vlag('rust') ? 30 : 120);
}
await maakFoto('eind');
if (vlag('echt') && stemmen.length) {                      // wat een kind zou horen: afgebroken zinnen en lange stiltes waarin het spel nergens op wacht
  const af = stemmen.filter(([, wat, , rest]) => wat !== 'begin' && rest >= 0.3), begin = stemmen.filter(([, wat]) => wat === 'begin'), stil = [];
  for (let i = 0; i + 1 < begin.length; i++) { const kapt = stemmen.find(([t, wat]) => wat !== 'begin' && t > begin[i][0] && t <= begin[i + 1][0]), eind = kapt ? kapt[0] : begin[i][0] + begin[i][3] * 1000, gat = (begin[i + 1][0] - eind) / 1000; if (gat >= 4 && !peil.some(([t, soort]) => t > eind && t < begin[i + 1][0] && soort)) stil.push(`${gat.toFixed(1)} s stil na ${begin[i][2]} (bij ${peil.find(([t]) => t >= eind)?.[2] ?? '?'})`); }
  if (foto) fs.writeFileSync(`${foto}/stemmen.json`, JSON.stringify({ stemmen, peil: peil.filter((q, i) => !i || q[1] !== peil[i - 1][1] || q[2] !== peil[i - 1][2]) }));
  console.log(`stemmen: ${begin.length} begonnen, ${af.length} afgebroken met meer dan 0,3 tel te gaan, ${stil.length} stiltes van 4 tellen of meer zonder dat het spel ergens op wacht`);
  for (const [t, wat, id, rest] of af) console.log(`  ${wat}: ${id} (nog ${rest} s) bij ${peil.findLast(([pt]) => pt <= t)?.[2] ?? '?'}`);
  for (const x of stil) console.log('  ' + x);
}
if (!uit && vlag('stappen')) console.log('stand:', JSON.stringify(await stand()).slice(0, 1800));
console.log(uit ? `UIT na ${((Date.now() - begin) / 1000).toFixed(0)} s` : `gestopt bij ${was}`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten');
await ctx.close(); await br.close(); srv.close();
process.exit(0);
