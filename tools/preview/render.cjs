// 미리보기 렌더러: build/preview.json 을 three.js 로 그려 PNG 로 저장한다.
// 사용법: node tools/preview/render.cjs <data.json> <outDir> [viewName ...]
const http = require('http');
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const root = __dirname;
const dataPath = path.resolve(process.argv[2] || path.join(root, '../../build/preview.json'));
const outDir = path.resolve(process.argv[3] || path.join(root, '../../docs/preview'));
const only = process.argv.slice(4);
const views = JSON.parse(fs.readFileSync(process.env.VIEWS || path.join(root, 'views.json'), 'utf8'));

function serve() {
  return new Promise((resolve) => {
    const server = http.createServer((req, res) => {
      const url = decodeURIComponent(req.url.split('?')[0]);
      let file;
      if (url === '/data.json') file = dataPath;
      else file = path.join(root, url);
      if (!file.startsWith(root) && file !== dataPath) { res.writeHead(403); return res.end(); }
      fs.readFile(file, (err, buf) => {
        if (err) { res.writeHead(404); return res.end(); }
        const type = file.endsWith('.html') ? 'text/html' : file.endsWith('.js') ? 'text/javascript' : 'application/json';
        res.writeHead(200, { 'Content-Type': type });
        res.end(buf);
      });
    });
    server.listen(0, '127.0.0.1', () => resolve(server));
  });
}

(async () => {
  fs.mkdirSync(outDir, { recursive: true });
  const server = await serve();
  const port = server.address().port;
  const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const names = only.length ? only : Object.keys(views);
  for (const name of names) {
    const v = views[name];
    if (!v) { console.error('unknown view', name); continue; }
    const w = v.w || 1600, h = v.h || 900;
    const page = await browser.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: 1 });
    page.on('console', (m) => { if (m.type() === 'error') console.error('[page]', m.text()); });
    page.on('pageerror', (e) => console.error('[pageerror]', e.message));
    const q = new URLSearchParams({ w, h, cam: JSON.stringify(v) });
    await page.goto(`http://127.0.0.1:${port}/viewer.html?${q}`);
    await page.waitForFunction('window.__done === true', null, { timeout: 600000 });
    const file = path.join(outDir, `${name}.png`);
    await page.locator('canvas').screenshot({ path: file });
    console.log('wrote', file);
    await page.close();
  }
  await browser.close();
  server.close();
})().catch((e) => { console.error(e); process.exit(1); });
