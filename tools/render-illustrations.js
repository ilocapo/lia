// Renders the illustration kit (assets/illustrations/src/*.svg) to PNG with
// Playwright: 512 px objects and five 720 px guide panels cut from the strip.
// Then convert to lossless WebP into assets/illustrations (see docs/MARQUE.md).
// Usage: NODE_PATH=$(npm root -g) node tools/render-illustrations.js
const { chromium } = require('playwright'); const fs = require('fs');
const SRC = '/home/user/lia/packages/lia_core/assets/illustrations/src';
const OUT = '/tmp/claude-0/illus-png'; fs.mkdirSync(OUT, { recursive: true });
(async () => {
  const b = await chromium.launch();
  const render = async (svg, name, max) => {
    const vb = svg.match(/viewBox="([^"]+)"/)[1].split(/\s+/).map(Number);
    const w = vb[2] >= vb[3] ? max : Math.round(max * vb[2] / vb[3]);
    const h = vb[2] >= vb[3] ? Math.round(max * vb[3] / vb[2]) : max;
    const p = await b.newPage({ viewport: { width: w, height: h } });
    await p.setContent(`<body style="margin:0;background:transparent">${svg.replace('<svg ', `<svg width="${w}" height="${h}" `)}</body>`);
    await p.screenshot({ path: `${OUT}/${name}.png`, omitBackground: true, clip: { x: 0, y: 0, width: w, height: h } });
    await p.close(); console.log(name, w, h);
  };
  for (const f of fs.readdirSync(SRC)) {
    if (f === 'guide-5-etapes.svg') continue;
    await render(fs.readFileSync(`${SRC}/${f}`, 'utf8'), f.replace('.svg', ''), 512);
  }
  // The 5-step strip: one panel per guide step (the thread runs through all of them).
  const strip = fs.readFileSync(`${SRC}/guide-5-etapes.svg`, 'utf8');
  const [x, y, w, h] = strip.match(/viewBox="([^"]+)"/)[1].split(/\s+/).map(Number);
  const pw = w / 5;
  for (let i = 0; i < 5; i++) {
    const panel = strip.replace(/viewBox="[^"]+"/, `viewBox="${x + i * pw} ${y} ${pw} ${h}"`);
    await render(panel, `guide-${i + 1}`, 720);
  }
  await b.close();
})();
