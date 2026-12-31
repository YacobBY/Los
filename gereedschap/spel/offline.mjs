// SPDX-License-Identifier: GPL-3.0-or-later
// Toetst een uitgave zoals een toestel hem krijgt:  node gereedschap/spel/offline.mjs [map]
//   eerste bezoek (met service worker), het oor met meer draden, en daarna nog eens zonder internet
import { createRequire } from 'module';
const require = createRequire(import.meta.url), { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require('./serveer.js');
const { srv, url } = await serveer({ map: process.argv[2] || 'tmp/online' });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist', '--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream'] });
const ctx = await br.newContext({ viewport: { width: 360, height: 700 }, permissions: ['microphone'] }), p = await ctx.newPage(), t0 = Date.now(), tijd = () => ((Date.now() - t0) / 1000).toFixed(1);
let staat = 0, oor = ''; const fout = [];
p.on('console', (m) => { const t = m.text(); if (/spel staat/.test(t)) staat++; if (/oor geladen/.test(t)) oor = t; if (m.type() === 'error') fout.push(t.slice(0, 200)); });
p.on('pageerror', (e) => fout.push(e.message));
const wacht = async (f, s) => { const tot = Date.now() + s * 1000; while (!f() && Date.now() < tot) await new Promise((ok) => setTimeout(ok, 100)); return f(); };
await p.goto(url); await wacht(() => staat > 0 && oor, 25);
console.log(`eerste bezoek: spel ${staat > 0 ? 'staat' : 'STAAT NIET'}, ${oor || 'GEEN OOR'}, geisoleerd=${await p.evaluate(() => self.crossOriginIsolated)} (${tijd()} s)`);
staat = 0; oor = ''; srv.close(); srv.closeAllConnections?.(); await ctx.setOffline(true);
await p.goto(url).catch((e) => fout.push('offline: ' + e.message)); await wacht(() => staat > 0 && oor, 25);
console.log(`zonder internet: spel ${staat > 0 ? 'staat' : 'STAAT NIET'}, ${oor || 'GEEN OOR'} (${tijd()} s)`);
console.log(fout.length ? 'FOUTEN\n' + [...new Set(fout)].slice(0, 5).join('\n') : 'geen fouten');
await br.close(); process.exit(staat > 0 && oor ? 0 : 1);
