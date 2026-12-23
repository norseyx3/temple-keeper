// Opens the exported web build in Chromium and saves pictures:  node tests/web.js build/web /tmp/web
const { chromium } = require('playwright'), http = require('http'), fs = require('fs'), path = require('path');
const [dir, out] = process.argv.slice(2);
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm' };
const srv = http.createServer((q, r) => {
  const f = path.join(dir, q.url === '/' ? 'index.html' : q.url.split('?')[0]);
  if (!fs.existsSync(f)) { r.writeHead(404); return r.end(); }
  r.writeHead(200, { 'Content-Type': types[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r);
}).listen(0, async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  const pg = await b.newPage({ viewport: { width: 844, height: 390 }, hasTouch: true });
  pg.on('console', m => m.type() === 'error' && console.log('console:', m.text()));
  pg.on('pageerror', e => console.log('page error:', e.message));
  await pg.goto(`http://localhost:${srv.address().port}/`);
  await pg.waitForSelector('#wait', { state: 'detached', timeout: 60000 });
  await pg.waitForTimeout(1500); await pg.screenshot({ path: out + '/1.png' });
  // 1600x900 fitted into 844x390: scale .4333, left margin 75
  const tap = async (x, y) => { await pg.touchscreen.tap(75 + x * .4333, y * .4333); await pg.waitForTimeout(900); };
  await tap(360, 375); await pg.screenshot({ path: out + '/2.png' });
  await tap(480, 600); await pg.screenshot({ path: out + '/3.png' });
  await tap(800, 760); await tap(800, 760); await pg.screenshot({ path: out + '/4.png' });
  // Held upright, the game lies on its side: game (x, y) is at screen (w - y, x), with a margin top and bottom.
  const up = await b.newPage({ viewport: { width: 390, height: 844 }, hasTouch: true });
  up.on('pageerror', e => console.log('page error (upright):', e.message));
  await up.goto(`http://localhost:${srv.address().port}/`);
  await up.waitForSelector('#wait', { state: 'detached', timeout: 60000 }); await up.waitForTimeout(1500);
  await up.touchscreen.tap(390 - 375 * .4333, 75 + 360 * .4333); await up.waitForTimeout(900);
  await up.screenshot({ path: out + '/5.png' });
  await b.close(); srv.close();
});
