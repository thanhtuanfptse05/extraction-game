// Run from the repository root with Node 24, sharp, Playwright and Chrome.
// Rasterize the approved offline preview. Keep badges, item art and the moving thumb independent.
const { chromium } = require('playwright');
const { pathToFileURL } = require('node:url');
const fs = require('node:fs');
const zlib = require('node:zlib');
const sharp = require('sharp');

async function artwork() {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await browser.newPage();
    await page.context().setOffline(true);
    await page.goto(pathToFileURL('docs/design/GD4/ui15/hud-precision/index.html').href);
    return await page.evaluate(() => {
      const layers = {};
      function add(key, d, shapes) {
        const source = svg(d, d, defs + group(d / 2, d / 2, 1, shapes));
        if (/<image|<text/.test(source)) throw Error(key);
        layers[key] = { source, side: Math.ceil(d * 1.5) /* largest HUD size */ };
      }
      if (style !== 'Precision') throw Error('Expected the approved Precision preset');
      for (const id of ids) {
        if (id === 'stick') continue;
        add(id, size[id], button(id, false, true, true));
        add(id + 'On', size[id], button(id, true, true, true));
      }
      const stick = new DOMParser().parseFromString(svg(96,96,button('stick')), 'image/svg+xml');
      const parts = Array.from(stick.documentElement.children, n => n.outerHTML);
      if (parts.length !== 4) throw Error('Review the new stick geometry');
      add('stick', 96, parts.slice(0,2).join(''));
      add('knob', 42, parts.slice(2).join(''));
      add('fallback', 40, glyph('quick', 0, -1.7, 24.8));
      // The countdown is localized at runtime and the sweep follows the actual cooldown.
      const base = button('roll').replace(glyph('roll', 0, 0, size.roll * .71), '');
      if (base === button('roll')) throw Error('Review the roll artwork');
      add('cooldown', size.roll, base);
      for (const k of ['undo','redo','bounds','tune','reset','move','close']) {
        add(k, 20, glyph(k, 0, 0, 20));
      }
      return layers;
    });
  } finally {
    await browser.close();
  }
}

async function pack() {
  const layers = await artwork();
  const width = 512, gap = 3;
  const skyline = new Array(width).fill(0);
  const entries = Object.entries(layers).sort((a,b) => b[1].side - a[1].side);
  for (const [, layer] of entries) {
    const d = layer.side + 2 * gap;
    let x = 0, y = Infinity;
    for (let i = 0; i + d <= width; i++) {
      const top = Math.max(...skyline.slice(i, i + d));
      if (top < y) { x = i; y = top; }
    }
    layer.x = x + gap;
    layer.y = y + gap;
    skyline.fill(y+d, x, x+d);
  }
  const height = Math.max(...skyline);
  if (height > 512) throw Error('Atlas exceeds 1 MiB');
  const pixels = Buffer.alloc(width * height * 4);
  const lines = ['--!strict', '-- Generated from the approved SVG controls by scripts/pack-precision.cjs.', 'return {',
    '\twidth = ' + width + ',', '\theight = ' + height + ',', '\tframes = {'];
  for (const [key, {x, y, side, source}] of entries) {
    const rgba = await sharp(Buffer.from(source), {density: 288}).resize(side,side).ensureAlpha().raw().toBuffer();
    for (let i = 0; i < side; i++) {
      rgba.copy(pixels, ((i+y)*width+x)*4, i*side*4, (i+1)*side*4);
    }
    lines.push('\t\t' + key + ' = { ' + [x,y,side].join(', ') + ' },');
  }
  const data = zlib.zstdCompressSync(pixels, {params:{[zlib.constants.ZSTD_c_compressionLevel]:16}});
  if (!zlib.zstdDecompressSync(data).equals(pixels)) throw Error('Invalid compressed atlas');
  lines.push('\t},', '\tdata = "' + data.toString('base64') + '",', '}', '');
  fs.writeFileSync('src/Client/UI/Touch/PrecisionPixels.luau', lines.join('\n'));
  console.log(entries.length, 'sprites', width, height, pixels.length, 'bytes RGBA', data.length, 'bytes packed');
}
pack().catch(error => { console.error(error); process.exitCode = 1; });
