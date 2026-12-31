// node tools/stills.mjs '{"draft":true}' 0.5 1.3 ... : one small picture per second given, from one bundle
import {bundle} from '@remotion/bundler'; import {selectComposition, renderStill, openBrowser} from '@remotion/renderer';
const [,, p, ...ts] = process.argv, inputProps = JSON.parse(p), ex = '/opt/pw-browsers/chromium';
const serveUrl = await bundle({entryPoint: 'src/index.tsx'});
const b = await openBrowser('chrome', {browserExecutable: ex});
const composition = await selectComposition({serveUrl, id: 'Reel', inputProps, puppeteerInstance: b, browserExecutable: ex});
for (const t of ts) await renderStill({composition, serveUrl, frame: Math.round(t * 30), output: `out/s/${String(t).padStart(6, '0')}.png`, inputProps, scale: .4, puppeteerInstance: b, browserExecutable: ex});
await b.close({silent: true});
