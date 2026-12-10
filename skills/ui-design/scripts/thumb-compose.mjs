#!/usr/bin/env node
// Turn a capture and its mask into finished thumbnails and icons: cut the figures out, outline them, recolour or
// replace the background, draw the words. Uses a headless Chrome or Edge canvas, no packages.
//
//   node thumb-compose.mjs --self-test [out-dir]     runs `example` below on made-up figures
//
// Your own images: write a small script next to the captures (references/icons.md, step 6).
//
//   import { compose } from '<skill>/scripts/thumb-compose.mjs';
//   compose({
//     dir: import.meta.dirname,                       // where the files are read and written
//     images: { pic: 'shot.jpg', mask: 'shot_mask.jpg' },
//     font: 'Display.ttf',                            // optional; used by word()
//     out: { 'thumb.jpg': [1920, 1080, drawThumb], 'icon.png': [512, 512, drawIcon] },
//   });
//
// A draw function is (x, im, k): x = 2D context at the output size, im = loaded images, k = the functions in `kit`.
// It runs inside the browser, so it cannot use variables from your script: keep everything it needs inside it.
// Mask colours (from ThumbStage.luau): hero = magenta, others = green. Take both captures without moving the camera.
import { readFileSync, writeFileSync, mkdtempSync, mkdirSync, rmSync, existsSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { join, resolve, extname } from 'node:path';
import { pathToFileURL } from 'node:url';

// ---------------------------------------------------------------- runs in the browser
function kit() {
  const canvas = (w, h) => Object.assign(document.createElement('canvas'), { width: w, height: h });
  const pixels = (c) => c.getContext('2d').getImageData(0, 0, c.width, c.height);

  // Cut one mask colour ('hero' or 'others') out of the picture. Returns a canvas the size of the picture.
  function cut(pic, mask, who) {
    const w = pic.width, h = pic.height;
    if (mask.width !== w || mask.height !== h) throw new Error(`picture is ${w}x${h} but mask is ${mask.width}x${mask.height}`);
    if (who !== 'hero' && who !== 'others') throw new Error(`cut: who must be 'hero' or 'others', got ${who}`);
    const c = canvas(w, h), x = c.getContext('2d'), m = canvas(w, h);
    x.drawImage(pic, 0, 0); m.getContext('2d').drawImage(mask, 0, 0);
    const p = pixels(c), q = pixels(m).data;
    let found = false;
    for (let i = 0; i < q.length; i += 4) {
      const [r, g, b] = [q[i], q[i + 1], q[i + 2]];
      const key = who === 'hero' ? Math.min(r, b) - g : g - Math.max(r, b);
      p.data[i + 3] = Math.max(0, Math.min(255, (key - 150) * 4)); // strict, or JPEG fringes get their own outline
      found ||= key > 150;
    }
    if (!found) throw new Error(`no ${who === 'hero' ? 'magenta (hero)' : 'green (others)'} in the mask`);
    x.putImageData(p, 0, 0);
    return who === 'hero' ? despeckle(c, 0.02) : c;
  }

  // Drop connected shapes smaller than `keep` times the biggest one (1 = only the biggest stays).
  function despeckle(c, keep) {
    const w = c.width, p = pixels(c), d = p.data, id = new Int32Array(w * c.height), size = [0], stack = [];
    for (let s = 0; s < id.length; s++) {
      if (id[s] || d[s * 4 + 3] < 40) continue;
      const n = size.length; size.push(0); id[s] = n; stack.push(s);
      while (stack.length) {
        const q = stack.pop(), u = q % w; size[n]++;
        for (const v of [u ? q - 1 : -1, u < w - 1 ? q + 1 : -1, q - w, q + w]) {
          if (v >= 0 && v < id.length && !id[v] && d[v * 4 + 3] >= 40) { id[v] = n; stack.push(v); }
        }
      }
    }
    const min = size.reduce((a, b) => Math.max(a, b)) * keep;
    for (let s = 0; s < id.length; s++) if (!id[s] || size[id[s]] < min) d[s * 4 + 3] = 0;
    c.getContext('2d').putImageData(p, 0, 0);
    return c;
  }

  // Bounds of the visible pixels: { x, y, w, h }. Use it to place a figure without measuring by hand.
  function box(c) {
    const d = pixels(c).data, w = c.width;
    let x0 = w, y0 = c.height, x1 = -1, y1 = -1;
    for (let i = 3, s = 0; i < d.length; i += 4, s++) {
      if (d[i] < 40) continue;
      const u = s % w, v = (s - u) / w;
      if (u < x0) x0 = u; if (u > x1) x1 = u; if (v < y0) y0 = v; if (v > y1) y1 = v;
    }
    if (x1 < 0) throw new Error('box: nothing visible');
    return { x: x0, y: y0, w: x1 - x0 + 1, h: y1 - y0 + 1 };
  }

  // A w by h canvas with the figure scaled to `height`, its box centred on cx, its top at `top`. flip mirrors it.
  function place(fig, w, h, { cx, top, height, flip }) {
    const b = box(fig), s = height / b.h, c = canvas(w, h), x = c.getContext('2d');
    x.imageSmoothingQuality = 'high';
    x.translate(cx, top); x.scale(flip ? -s : s, s);
    x.drawImage(fig, b.x, b.y, b.w, b.h, -b.w / 2, 0, b.w, b.h);
    return c;
  }

  // The same shape in one flat colour.
  function solid(fig, color) {
    const c = canvas(fig.width, fig.height), x = c.getContext('2d');
    x.drawImage(fig, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = color; x.fillRect(0, 0, c.width, c.height);
    return c;
  }

  // Draw the figure with an outline r px wide and an optional glow (blur radius in px) behind it.
  function figure(x, fig, { color, r, glow = 0, glowColor = color }) {
    const s = solid(fig, color), o = canvas(fig.width, fig.height), ox = o.getContext('2d');
    for (let a = 0; a < 32; a++) ox.drawImage(s, Math.cos(a * Math.PI / 16) * r, Math.sin(a * Math.PI / 16) * r);
    if (glow) {
      const g = solid(o, glowColor);
      x.save(); x.filter = `blur(${glow}px)`; x.drawImage(g, 0, 0); x.drawImage(g, 0, 0); x.restore();
    }
    x.drawImage(o, 0, 0); x.drawImage(fig, 0, 0);
  }

  // Recolour by brightness. stops = [[0..1, r, g, b], ...] dark to light, mix = 0..1, keep(r, g, b) = true leaves a
  // pixel alone. The result must still look like the game (policy).
  function grade(pic, stops, mix, keep = () => false) {
    const c = canvas(pic.width, pic.height), x = c.getContext('2d'); x.drawImage(pic, 0, 0);
    const p = pixels(c), d = p.data;
    for (let i = 0; i < d.length; i += 4) {
      if (keep(d[i], d[i + 1], d[i + 2])) continue;
      const l = (d[i] * 0.3 + d[i + 1] * 0.55 + d[i + 2] * 0.15) / 255;
      let n = 1; while (n < stops.length - 1 && stops[n][0] < l) n++;
      const a = stops[n - 1], b = stops[n], t = Math.max(0, Math.min(1, (l - a[0]) / (b[0] - a[0])));
      for (let j = 0; j < 3; j++) d[i + j] = d[i + j] * (1 - mix) + (a[j + 1] + (b[j + 1] - a[j + 1]) * t) * mix;
    }
    x.putImageData(p, 0, 0);
    return c;
  }

  // Thin wedges pointing at (cx, cy), starting about `inner` px away. Draw them under the figures.
  function speedLines(x, { cx, cy, color, n = 60, inner, seed = 7 }) {
    const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647, far = 1.2 * Math.hypot(x.canvas.width, x.canvas.height);
    x.save(); x.translate(cx, cy); x.fillStyle = color;
    for (let i = 0; i < n; i++) {
      const a = (i + rnd() * 0.8) / n * Math.PI * 2, w = 0.006 + rnd() * 0.016, r = inner * (0.8 + rnd() * 0.7);
      x.beginPath(); x.moveTo(Math.cos(a) * r, Math.sin(a) * r);
      x.lineTo(Math.cos(a - w) * far, Math.sin(a - w) * far); x.lineTo(Math.cos(a + w) * far, Math.sin(a + w) * far); x.fill();
    }
    x.restore();
  }

  // Darken (or tint) toward the corners.
  function vignette(x, color) {
    const { width: w, height: h } = x.canvas, g = x.createRadialGradient(w / 2, h / 2, w * 0.26, w / 2, h / 2, w * 0.625);
    g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, color); x.fillStyle = g; x.fillRect(0, 0, w, h);
  }

  // Block lettering, back to front: thick slab, short coloured side, gradient face. (px, py) = baseline start, or its
  // end with align 'right'. face = colours top to bottom. Throws if the word leaves the image.
  function word(x, text, { x: px, y: py, size, face, side, slab = '#0a0610', rot = 0, skew = 0, align = 'left' }) {
    x.save(); x.translate(px, py); x.rotate(rot * Math.PI / 180); x.transform(1, 0, skew, 1, 0, 0);
    x.font = `${size}px Display, Impact, sans-serif`; x.textAlign = align; x.lineJoin = 'round';
    const depth = size * 0.085, edge = size * 0.085, t = x.getTransform(), m = x.measureText(text);
    for (const u of [-m.actualBoundingBoxLeft - edge, m.actualBoundingBoxRight + edge + depth / 2]) {
      for (const v of [-m.actualBoundingBoxAscent - edge, m.actualBoundingBoxDescent + edge + depth]) {
        const q = t.transformPoint(new DOMPoint(u, v));
        if (q.x < 0 || q.y < 0 || q.x > x.canvas.width || q.y > x.canvas.height) throw new Error(`"${text}" leaves the image at ${q.x | 0},${q.y | 0}: move it or make it smaller`);
      }
    }
    x.strokeStyle = slab; x.lineWidth = edge * 2;
    for (let i = 0; i <= depth; i += 2) x.strokeText(text, i / 2, i);
    x.fillStyle = x.strokeStyle = side; x.lineWidth = size * 0.012;
    for (let i = depth * 0.75; i > 0; i--) { x.fillText(text, i / 2, i); x.strokeText(text, i / 2, i); }
    const g = x.createLinearGradient(0, -m.actualBoundingBoxAscent, 0, 0);
    face.forEach((c, i) => g.addColorStop(face.length > 1 ? i / (face.length - 1) : 0, c));
    x.fillStyle = g; x.fillText(text, 0, 0);
    x.restore();
  }

  return { canvas, cut, despeckle, box, place, solid, figure, grade, speedLines, vignette, word };
}

// ---------------------------------------------------------------- example: one thumbnail, one icon
// Shows the layer order. The colours, words and layout are placeholders: choose them for your game.
export const example = {
  'thumb.jpg': [1920, 1080, (x, im, k) => {
    const hero = k.cut(im.pic, im.mask, 'hero'), others = k.cut(im.pic, im.mask, 'others'), b = k.box(hero);
    x.drawImage(im.pic, 0, 0);
    k.speedLines(x, { cx: b.x + b.w / 2, cy: b.y + b.h / 2, color: 'rgba(255,255,255,0.18)', inner: b.h });
    k.figure(x, others, { color: '#7a2cff', r: 6, glow: 22 });
    k.vignette(x, 'rgba(0,20,30,0.5)');
    k.word(x, 'TWO WORDS', { x: 70, y: 260, size: 170, rot: -4, skew: -0.1, face: ['#ffffff', '#b8fff0'], side: '#0b7a6b' });
    k.figure(x, hero, { color: '#ffffff', r: 8, glow: 10, glowColor: 'rgba(255,255,255,0.5)' }); // last: may overlap the words
  }],
  'icon.png': [512, 512, (x, im, k) => {
    const g = x.createRadialGradient(256, 210, 40, 256, 210, 380); g.addColorStop(0, '#ffe9a8'); g.addColorStop(1, '#ff8a1f');
    x.fillStyle = g; x.fillRect(0, 0, 512, 512);
    const hero = k.place(k.cut(im.pic, im.mask, 'hero'), 512, 512, { cx: 256, top: 40, height: 600 }); // taller than the icon: cropped at the legs
    k.figure(x, hero, { color: '#ffffff', r: 8 });
  }],
};

// ---------------------------------------------------------------- runs in Node
function browser() {
  const win = [process.env.PROGRAMFILES, process.env['PROGRAMFILES(X86)'], process.env.LOCALAPPDATA].filter(Boolean);
  const found = [
    process.env.CHROME_PATH,
    ...win.map((d) => join(d, 'Google/Chrome/Application/chrome.exe')), ...win.map((d) => join(d, 'Microsoft/Edge/Application/msedge.exe')),
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
    '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser',
  ].find((p) => p && existsSync(p));
  if (!found) throw new Error('no Chrome or Edge found; set CHROME_PATH');
  return found;
}

const MIME = { '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf' };
const mime = (f) => MIME[extname(f).toLowerCase()] ?? (() => { throw new Error(`unsupported file type: ${f}`); })();

// Returns the paths written.
export function compose({ dir = '.', images, font, out }) {
  const data = (f) => `data:${mime(f)};base64,${readFileSync(resolve(dir, f)).toString('base64')}`;
  const src = Object.fromEntries(Object.entries(images).map(([n, f]) => [n, data(f)]));
  const jobs = Object.entries(out).map(([f, [w, h, draw]]) => `[${JSON.stringify(f)},${w},${h},${JSON.stringify(mime(f))},${draw}]`);
  const html = `<!doctype html><meta charset="utf-8"><style>${font ? `@font-face{font-family:Display;src:url(${data(font)})}` : ''}</style><body><script>
document.currentScript.remove(); // so the page text holds only the result
(async () => {
  const k = (${kit})(), im = {}, done = {};
  for (const [n, s] of Object.entries(${JSON.stringify(src)})) {
    // onload, not decode(): the browser's virtual time does not wait for decode()
    await new Promise((res, rej) => { im[n] = new Image(); im[n].onload = res; im[n].onerror = () => rej(new Error('cannot read image ' + n)); im[n].src = s; });
  }
  ${font ? "await document.fonts.load('100px Display');" : ''}
  for (const [f, w, h, type, draw] of [${jobs.join(',')}]) {
    const c = k.canvas(w, h);
    try { await draw(c.getContext('2d'), im, k); } catch (e) { e.message = f + ': ' + e.message; throw e; }
    done[f] = c.toDataURL(type, 0.93).split(',')[1];
  }
  return '@@OK' + JSON.stringify(done) + '@@';
})().catch((e) => '@@ERR' + e.message + '@@').then((t) => { document.body.textContent = t; });
</script>`;
  const tmp = mkdtempSync(join(tmpdir(), 'thumb-'));
  try {
    const page = join(tmp, 'p.html');
    writeFileSync(page, html);
    const dom = execFileSync(browser(), ['--headless=new', '--disable-gpu', `--user-data-dir=${join(tmp, 'u')}`, '--virtual-time-budget=60000', '--dump-dom', pathToFileURL(page).href],
      { maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'ignore'] }).toString();
    const err = dom.match(/@@ERR([\s\S]*?)@@/), ok = dom.match(/@@OK(\{[\s\S]*?\})@@/);
    if (err || !ok) throw new Error(err?.[1] ?? 'the browser returned no image (syntax error in a draw function?)');
    return Object.entries(JSON.parse(ok[1])).map(([f, b]) => { const p = resolve(dir, f); writeFileSync(p, Buffer.from(b, 'base64')); return p; });
  } finally {
    rmSync(tmp, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  }
}

function selfTest(outDir) {
  const dir = outDir ? resolve(outDir) : mkdtempSync(join(tmpdir(), 'thumb-test-'));
  mkdirSync(dir, { recursive: true });
  const fails = (why, args) => {
    try { compose({ dir, ...args }); } catch (e) { if (e.message.includes(why)) return; throw e; }
    throw new Error(`expected an error: ${why}`);
  };
  // Made-up capture: an orange hero and two grey others on a blue field, plus a stray magenta speck in the mask.
  const scene = (flat) => `(x) => {
    const man = (cx, top, s, c) => { x.fillStyle = c; x.strokeStyle = c; x.lineCap = 'round'; x.lineWidth = 60 * s;
      x.beginPath(); x.arc(cx, top + 90 * s, 90 * s, 0, 7); x.fill(); x.fillRect(cx - 80 * s, top + 170 * s, 160 * s, 220 * s);
      for (const d of [-1, 1]) { x.beginPath(); x.moveTo(cx + d * 60 * s, top + 210 * s); x.lineTo(cx + d * 230 * s, top + 90 * s); x.moveTo(cx + d * 45 * s, top + 380 * s); x.lineTo(cx + d * 110 * s, top + 560 * s); x.stroke(); } };
    x.fillStyle = '#2f6fb0'; x.fillRect(0, 0, 1920, 1080); x.fillStyle = '#c9d6e4'; x.fillRect(0, 860, 1920, 220);
    man(700, 420, 0.7, '${flat ? '#00ff00' : '#333344'}'); man(1650, 400, 0.7, '${flat ? '#00ff00' : '#333344'}');
    man(1250, 300, 1, '${flat ? '#ff00ff' : '#e8742c'}');
    ${flat ? "x.fillStyle = '#ff00ff'; x.fillRect(300, 700, 12, 12);" : ''} }`;
  compose({ dir, images: {}, out: { 'pic.png': [1920, 1080, scene(false)], 'mask.png': [1920, 1080, scene(true)] } });
  const images = { pic: 'pic.png', mask: 'mask.png' };
  const made = compose({ dir, images, out: example });
  const size = (b) => `${b.readUInt32BE(16)}x${b.readUInt32BE(20)}`;
  if (size(readFileSync(made[1])) !== '512x512') throw new Error('icon size');
  // Check pixels in the browser, where the images can be read back.
  compose({ dir, images: { ...images, thumb: 'thumb.jpg' }, out: { 'check.png': [8, 8, (x, im, k) => {
    const want = (ok, what) => { if (!ok) throw new Error('self-test: ' + what); };
    want(im.thumb.width === 1920 && im.thumb.height === 1080, 'thumbnail size');
    const hero = k.cut(im.pic, im.mask, 'hero'), b = k.box(hero);
    want(b.x > 900 && b.x + b.w < 1600, 'speck not dropped');
    want(Math.abs(b.h - 590) < 4, 'hero height ' + b.h);
    const p = k.box(k.place(hero, 512, 512, { cx: 256, top: 50, height: 300 }));
    want(Math.abs(p.y - 50) < 3 && Math.abs(p.h - 300) < 4 && Math.abs(p.x + p.w / 2 - 256) < 3, 'place');
    const t = k.canvas(1920, 1080), tx = t.getContext('2d'); tx.drawImage(im.thumb, 0, 0);
    const at = (u, v) => [...tx.getImageData(u, v, 1, 1).data];
    const edge = at(b.x + b.w / 2 | 0, b.y - 4), body = at(1250, 600);
    want(Math.min(...edge) > 225, 'no white outline above the hero: ' + edge);
    want(Math.abs(body[0] - 0xe8) < 12 && Math.abs(body[2] - 0x2c) < 12, 'hero colour changed: ' + body);
    const red = k.grade(im.pic, [[0, 0, 0, 0], [1, 255, 0, 0]], 1, (r, g, bl) => r > 200 && bl < 60).getContext('2d');
    want(red.getImageData(50, 50, 1, 1).data[2] === 0 && red.getImageData(1250, 600, 1, 1).data[2] > 30, 'grade or keep');
  }] } });
  const draw = (f) => ({ images, out: { 'bad.png': [1920, 1080, f] } });
  fails('leaves the image', draw((x, im, k) => k.word(x, 'FAR TOO LONG FOR THIS', { x: 60, y: 300, size: 300, face: ['#fff'], side: '#000' })));
  fails('no magenta', draw((x, im, k) => k.cut(im.pic, im.pic, 'hero')));
  fails('but mask is', draw((x, im, k) => k.cut(im.pic, k.canvas(10, 10), 'hero')));
  if (!outDir) rmSync(dir, { recursive: true, force: true });
  console.log(`SELF-TEST PASS${outDir ? ': ' + made.join(', ') : ''}`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  if (process.argv[2] === '--self-test') selfTest(process.argv[3]);
  else { console.error('usage: node thumb-compose.mjs --self-test [out-dir]   (for your own images, import compose: see the top of this file)'); process.exit(1); }
}
