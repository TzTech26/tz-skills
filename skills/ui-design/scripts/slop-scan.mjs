#!/usr/bin/env node
// slop-scan: counts the code-visible "AI slop" tells in a web project (HTML, CSS, JSX/TSX, Vue, Svelte, Astro).
// Usage: node slop-scan.mjs <dir> [--json]    node slop-scan.mjs --self-test
// A flag is a question, not a verdict: fix it or write down why it stays. Exit code 1 when anything is flagged.
import { readdirSync, readFileSync, statSync, mkdtempSync, writeFileSync, rmSync } from 'node:fs';
import { join, extname, relative } from 'node:path';
import { tmpdir } from 'node:os';

const EXT = new Set(['.html', '.css', '.scss', '.js', '.jsx', '.ts', '.tsx', '.vue', '.svelte', '.astro', '.mdx']);
const MARKUP = new Set(['.html', '.jsx', '.tsx', '.vue', '.svelte', '.astro', '.mdx']);
const SKIP = new Set(['node_modules', 'dist', 'build', '.git', '.next', '.astro', 'coverage', 'vendor']);

// max = how many hits are fine before it is a flag. Thresholds are deliberately loose: one instance is rarely slop.
const RULES = [
  { id: 'gradient', tell: 1, max: 1, re: /\bbg-gradient-to-[trbl]{1,2}\b|\blinear-gradient\(|\bradial-gradient\(/g },
  { id: 'glow', tell: 18, max: 1, re: /box-shadow\s*:[^;]*\b0(?:px)?\s+0(?:px)?\s+\d{2,}px[^;]*(?:rgba?\(\s*(?!0\s*,\s*0\s*,\s*0)|#(?!000)[0-9a-f]{3,8})|\bshadow-\[0_0_|text-shadow\s*:[^;]*\b0(?:px)?\s+0(?:px)?\s+\d+px/gi },
  { id: 'heavy-shadow', tell: 3, max: 2, re: /\bshadow-(?:xl|2xl)\b/g, also: heavyShadows },
  { id: 'emoji', tell: 2, max: 0, markupOnly: true, re: /\p{Extended_Pictographic}/gu },
  { id: 'glass', tell: 7, max: 2, re: /\bbackdrop-filter\s*:|\bbackdrop-blur(?:-[a-z0-9]+)?\b/g },
  { id: 'side-border', tell: 16, max: 2, re: /\bborder-[lr]-(?:[3-8]|\[\d+px\])\b|\bborder-(?:left|right)(?:-width)?\s*:\s*[3-9]px/g },
  { id: 'idle-motion', tell: 17, max: 0, re: /\banimate-(?:bounce|pulse|ping)\b|animation(?:-iteration-count)?\s*:[^;]*\binfinite\b/g },
  { id: 'transition-all', tell: 17, max: 0, re: /\btransition-all\b|transition\s*:\s*all\b/g },
  { id: 'purple-default', tell: 13, max: 0, re: /\b(?:bg|text|from|via|to|border|ring|fill|stroke)-(?:indigo|violet|purple)-\d{2,3}\b|#(?:6366f1|4f46e5|8b5cf6|a855f7|7c3aed|667eea|764ba2)\b/gi },
  { id: 'default-font', tell: 10, max: 0, re: /font-family\s*:\s*["']?(?:Inter|Roboto|Arial|Open Sans|Geist|Space Grotesk|Instrument Serif)\b|fonts\.googleapis\.com\/css2?\?family=(?:Inter|Roboto|Open\+Sans|Geist|Space\+Grotesk|Instrument\+Serif)\b|\bfont-\[?(?:inter|geist)\]?\b/gi },
  { id: 'orb', tell: 14, max: 0, re: /\bblur-3xl\b|filter\s*:\s*blur\(\s*(?:[4-9]\d|\d{3,})px\s*\)/g },
  { id: 'fake-stat', tell: 5, max: 1, markupOnly: true, re: />\s*[+~]?\d{1,3}(?:[.,]\d+)?\s*(?:%|x|k\+|K\+|M\+|\+)\s*</g },
  { id: 'filler-cta', tell: 5, max: 2, markupOnly: true, re: />\s*(?:Learn more|Get started|Discover more)\s*</gi },
  { id: 'radius-variety', tell: 8, max: 4, distinct: /\brounded(?:-[trbl]{1,2})?-(none|sm|md|lg|xl|2xl|3xl|full|\[[^\]]+\])|border-radius\s*:\s*([^;}"']+)/g },
  { id: 'off-scale-space', tell: 9, max: 2, also: offScaleSpacing },
];

function heavyShadows(text) {
  const hits = [];
  for (const m of text.matchAll(/box-shadow\s*:\s*([^;}"']+)/g)) {
    for (const layer of m[1].split(/,(?![^(]*\))/)) {
      // offset-x offset-y blur [spread] color: drop the colour and keywords, read the third length
      const nums = layer.replace(/(?:rgba?|hsla?|oklch|color-mix)\([^)]*\)|#[0-9a-f]+|\binset\b|var\([^)]*\)/gi, ' ')
        .trim().split(/\s+/).map((t) => parseFloat(t)).filter((n) => !Number.isNaN(n));
      if (nums.length >= 3 && Math.abs(nums[2]) >= 24) { hits.push(m.index); break; }
    }
  }
  return hits;
}

function offScaleSpacing(text) {
  const hits = [];
  for (const m of text.matchAll(/(?:^|[;{\s"'])(?:padding|margin|gap|row-gap|column-gap)(?:-(?:top|right|bottom|left|inline|block))?\s*:\s*([^;}"']+)/g)) {
    for (const n of m[1].matchAll(/(\d*\.?\d+)px/g)) {
      const v = parseFloat(n[1]);
      if (v > 2 && v % 4 !== 0) { hits.push(m.index); break; }
    }
  }
  return hits;
}

function* files(dir) {
  for (const name of readdirSync(dir)) {
    if (SKIP.has(name)) continue;
    const p = join(dir, name);
    const s = statSync(p);
    if (s.isDirectory()) yield* files(p);
    else if (EXT.has(extname(name))) yield p;
  }
}

const lineOf = (text, i) => text.slice(0, i).split('\n').length;

export function scan(dir) {
  const res = Object.fromEntries(RULES.map((r) => [r.id, { tell: r.tell, max: r.max, count: 0, where: [], values: new Set() }]));
  for (const f of files(dir)) {
    const text = readFileSync(f, 'utf8');
    const rel = relative(dir, f);
    for (const r of RULES) {
      if (r.markupOnly && !MARKUP.has(extname(f))) continue;
      const out = res[r.id];
      const idx = [];
      if (r.re) for (const m of text.matchAll(r.re)) idx.push(m.index);
      if (r.also) idx.push(...r.also(text));
      if (r.distinct) for (const m of text.matchAll(r.distinct)) out.values.add((m[1] || m[2]).trim());
      for (const i of idx) { out.count++; if (out.where.length < 5) out.where.push(`${rel}:${lineOf(text, i)}`); }
    }
  }
  for (const r of RULES) if (r.distinct) res[r.id].count = res[r.id].values.size;
  const flags = Object.entries(res).filter(([, v]) => v.count > v.max).map(([id]) => id);
  return { res, flags };
}

function print({ res, flags }) {
  for (const [id, v] of Object.entries(res)) {
    if (!v.count) continue;
    const mark = v.count > v.max ? 'FLAG' : 'ok  ';
    const extra = v.values.size ? ` values: ${[...v.values].slice(0, 8).join(', ')}` : '';
    console.log(`${mark} ${id.padEnd(16)} tell #${String(v.tell).padEnd(2)} count ${v.count} (fine up to ${v.max})${extra}`);
    for (const w of v.where) console.log(`       ${w}`);
  }
  console.log(flags.length ? `\n${flags.length} flagged: ${flags.join(', ')}` : '\nNo flags. Still do the screenshot review.');
}

function runSelfTest() {
  const root = mkdtempSync(join(tmpdir(), 'slop-scan-'));
  const slop = mkdtempSync(join(root, 'slop-'));
  const clean = mkdtempSync(join(root, 'clean-'));
  writeFileSync(join(slop, 'Hero.tsx'), `
    <section className="text-center">
      <button className="bg-gradient-to-r from-indigo-500 to-purple-600 shadow-xl rounded-2xl animate-pulse">Get started</button>
      <button className="bg-gradient-to-r from-pink-500 to-orange-400 rounded-full">Learn more</button>
      <div className="backdrop-blur-lg rounded-3xl border-l-4">🚀 Launch</div>
      <div className="backdrop-blur-md rounded-xl border-l-4">✨ New</div>
      <div className="backdrop-blur-sm rounded-lg border-l-4">Glass</div>
      <span>+40%</span><span>+98%</span><span>10K+</span>
      <div className="absolute blur-3xl rounded-md"></div>
    </section>`);
  writeFileSync(join(slop, 'site.css'), `
    body { font-family: "Inter", sans-serif; }
    .card { box-shadow: 0 20px 60px rgba(0,0,0,.3); padding: 13px 22px; transition: all .3s; border-radius: 10px; }
    .glow { box-shadow: 0 0 80px rgba(120,80,200,.6); }
    .neon { text-shadow: 0 0 20px #00ffff; }
    .card2 { box-shadow: 0 25px 50px rgba(0,0,0,.25); margin: 18px; border-radius: 6px; }
    .card3 { box-shadow: 0 30px 70px rgba(0,0,0,.2); gap: 27px; }`);
  writeFileSync(join(clean, 'Page.tsx'), `
    <main className="grid grid-cols-12 gap-6">
      <h1 className="text-4xl">Fresh cuts on Main Street</h1>
      <a className="bg-[var(--accent)] rounded-md px-4 py-2">Book a cut</a>
      <a className="underline">See prices</a>
    </main>`);
  writeFileSync(join(clean, 'site.css'), `
    body { font-family: "Fraunces", serif; }
    .menu { box-shadow: 0 2px 4px rgba(0,0,0,.08); padding: 16px 24px; border-radius: 8px; }
    .btn { transition: background-color 150ms ease-out; margin: 8px; }`);
  try {
    const bad = scan(slop); const good = scan(clean);
    const expect = ['gradient', 'glow', 'heavy-shadow', 'emoji', 'glass', 'side-border', 'idle-motion', 'transition-all',
      'purple-default', 'default-font', 'orb', 'fake-stat', 'radius-variety', 'off-scale-space'];
    const missing = expect.filter((id) => !bad.flags.includes(id));
    if (missing.length) throw new Error(`slop sample not flagged for: ${missing.join(', ')}`);
    if (good.flags.length) throw new Error(`clean sample wrongly flagged: ${good.flags.join(', ')}`);
    console.log(`self-test PASS: slop sample flagged ${bad.flags.length} rules, clean sample none`);
  } finally { rmSync(root, { recursive: true, force: true }); }
}

const args = process.argv.slice(2);
if (args.includes('--self-test')) runSelfTest();
else if (args[0]) {
  const r = scan(args[0]);
  if (args.includes('--json')) console.log(JSON.stringify({ flags: r.flags, res: Object.fromEntries(Object.entries(r.res).map(([k, v]) => [k, { ...v, values: [...v.values] }])) }, null, 2));
  else print(r);
  process.exitCode = r.flags.length ? 1 : 0;
} else {
  console.log('usage: node slop-scan.mjs <dir> [--json] | --self-test');
}
