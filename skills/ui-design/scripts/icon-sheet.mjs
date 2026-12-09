#!/usr/bin/env node
// Build a contact sheet that shows game icons, badges and thumbnails the way players see them: at real display
// sizes, cropped the way the platform crops them, on light and dark backgrounds, side by side as a set, plus a
// blurred and a grayscale copy for the squint test. Open the HTML (or screenshot it) and judge from that, never
// from the full-size file.
//
//   node icon-sheet.mjs out.html --icon icon.png --badge a.png b.png --thumb t1.png t2.png [--pass p.png]
//   node icon-sheet.mjs --self-test
//
// The page also checks each file's pixel size against the platform spec and marks mismatches in red.
// No dependencies. Screenshot with Playwright, the browser pane, or any browser.
import { writeFileSync, mkdtempSync, existsSync } from 'node:fs';
import { resolve, relative, dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { tmpdir } from 'node:os';

// Roblox specs (create.roblox.com, checked 2026-12-08). sizes = display sizes in CSS px to preview at.
// Thumbnails are served at most 768x432 and often 384x216; badges at most 150.
export const KINDS = {
  icon: { label: 'Game icon', w: 512, h: 512, crop: 'rounded', sizes: [150, 100, 50] },
  badge: { label: 'Badge', w: 512, h: 512, crop: 'circle', sizes: [150, 64, 40] },
  pass: { label: 'Pass / product', w: 512, h: 512, crop: 'circle', sizes: [150, 64] },
  thumb: { label: 'Thumbnail', w: 1920, h: 1080, crop: 'none', sizes: [768, 384, 256] },
};

export function parseArgs(argv) {
  const out = { file: null, items: [] };
  let kind = null;
  for (const a of argv) {
    if (a.startsWith('--')) {
      kind = a.slice(2);
      if (!KINDS[kind]) throw new Error(`unknown kind --${kind}; use ${Object.keys(KINDS).map((k) => '--' + k).join(' ')}`);
    } else if (!out.file && !kind) out.file = a;
    else if (kind) out.items.push({ kind, path: a });
    else throw new Error(`file before any --kind: ${a}`);
  }
  if (!out.file || !out.items.length) throw new Error('usage: node icon-sheet.mjs out.html --icon a.png --badge b.png ...');
  return out;
}

const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

export function sheet(items, outFile) {
  const base = dirname(resolve(outFile));
  const src = (p) => esc(relative(base, resolve(p)).split('\\').join('/'));
  const groups = Object.keys(KINDS).filter((k) => items.some((i) => i.kind === k));
  const tile = (it, size, extra = '') => {
    const k = KINDS[it.kind];
    const h = Math.round((size * k.h) / k.w);
    return `<img class="${k.crop} ${extra}" src="${src(it.path)}" width="${size}" height="${h}" alt="">`;
  };
  const sections = groups.map((g) => {
    const k = KINDS[g];
    const set = items.filter((i) => i.kind === g);
    const rows = set.map((it) => `
      <div class="row">
        <div class="name"><span data-spec="${k.w}x${k.h}">${esc(it.path)}</span></div>
        ${['dark', 'light'].map((bg) => `<div class="bg ${bg}">${k.sizes.map((s) => tile(it, s)).join('')}</div>`).join('')}
        <div class="bg mid">${tile(it, k.sizes[1] ?? k.sizes[0], 'blur')}${tile(it, k.sizes[1] ?? k.sizes[0], 'gray')}</div>
      </div>`).join('');
    const together = set.length > 1
      ? `<div class="set bg dark">${set.map((it) => tile(it, k.sizes.at(-2) ?? k.sizes[0])).join('')}</div>` : '';
    return `<section><h2>${k.label} <small>${k.w}x${k.h}, ${k.crop} crop; sizes ${k.sizes.join(', ')} px; then blur and grayscale</small></h2>${rows}
      ${together ? `<h3>As a set (should read as one family, each still different at a glance)</h3>${together}` : ''}</section>`;
  }).join('');
  return `<!doctype html><meta charset="utf-8"><title>Icon sheet</title>
<style>
  body{margin:24px;font:14px/1.4 system-ui,sans-serif;background:#e9e7e2;color:#1d1d1f}
  h2{font-size:18px;margin:28px 0 8px} h2 small{font-weight:400;color:#555} h3{font-size:14px;margin:12px 0 6px}
  .row{display:flex;gap:12px;align-items:center;margin:8px 0;flex-wrap:wrap}
  .name{width:220px;overflow-wrap:anywhere;font-size:12px}
  .bg{display:flex;flex-wrap:wrap;gap:14px;align-items:center;padding:12px;border-radius:8px}
  .dark{background:#191b1f}.light{background:#f4f4f2}.mid{background:#7b7f86}
  .set{flex-wrap:wrap}
  img{display:block;object-fit:cover}
  .circle{border-radius:50%} .rounded{border-radius:18%}
  .blur{filter:blur(3px)} .gray{filter:grayscale(1)}
  .bad{color:#c62828;font-weight:600}
</style>
${sections}
<script>
  // Measure the images already on the page (a new Image() fails where the page is shown as a snapshot).
  for (const s of document.querySelectorAll('[data-spec]')) {
    const im = s.closest('.row').querySelector('img');
    const check = () => {
      const got = im.naturalWidth + 'x' + im.naturalHeight;
      const ok = got === s.dataset.spec;
      const msg = im.naturalWidth ? got + (ok ? ' ok' : ' (want ' + s.dataset.spec + ')') : 'missing file';
      s.insertAdjacentHTML('afterend', '<br><span class="' + (ok ? '' : 'bad') + '">' + msg + '</span>');
    };
    if (im.complete) check(); else { im.onload = check; im.onerror = check; }
  }
</script>`;
}

function selfTest() {
  const dir = mkdtempSync(join(tmpdir(), 'icon-sheet-'));
  const a = parseArgs([join(dir, 'out.html'), '--icon', 'i.png', '--badge', 'b1.png', 'b2.png', '--thumb', 't.jpg']);
  if (a.items.length !== 4 || a.items[1].kind !== 'badge') throw new Error('parseArgs');
  let threw = false;
  try { parseArgs(['out.html', '--logo', 'x.png']); } catch { threw = true; }
  if (!threw) throw new Error('unknown kind not rejected');
  const html = sheet(a.items, a.file);
  for (const want of ['class="circle', 'class="rounded', 'As a set', 'grayscale', 'data-spec="1920x1080"', 'b2.png']) {
    if (!html.includes(want)) throw new Error(`sheet missing ${want}`);
  }
  if (html.includes('<script>alert')) throw new Error('escape');
  console.log('SELF-TEST PASS');
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const argv = process.argv.slice(2);
  if (argv[0] === '--self-test') selfTest();
  else {
    const a = parseArgs(argv);
    for (const it of a.items) if (!existsSync(it.path)) console.warn(`warning: ${it.path} not found`);
    writeFileSync(a.file, sheet(a.items, a.file));
    console.log(`wrote ${a.file}: ${a.items.length} images. Screenshot it and review it with references/icons.md (Check).`);
  }
}
