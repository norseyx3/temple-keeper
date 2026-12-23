// Draws the built-in picture for every card and saves it to assets/art/<id>.webp.
// Usage: node tools/build_art.js [card-id ...]     (no ids = every card)
// Needs Playwright. Players never need this; the finished pictures ship with the bot.
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const ROOT = path.join(__dirname, '..');
const W = 640, H = 900, CX = 320, CY = 325;

// sky top, sky bottom, far land, near land, figure light, figure shade, accent
const PAL = {
  copper: ['#2b1a24', '#c46a3d', '#7d3b32', '#2a1520', '#ffe3bd', '#e0884f', '#f7b267'],
  plum: ['#1d1033', '#8f3f7f', '#56265c', '#1c0f2b', '#ffe0ee', '#d983b8', '#f3a5c9'],
  storm: ['#0e1626', '#5b7391', '#33465f', '#0f1826', '#f2f7ff', '#9db7d6', '#ffe08a'],
  verdant: ['#0b2420', '#6b9a4e', '#2f5f3c', '#0c211b', '#f6fbd0', '#a9cf6c', '#f0d56a'],
  blood: ['#1c0910', '#b13434', '#6a1a26', '#1d0910', '#ffe4d1', '#ee7a5a', '#ffb35c'],
  ember: ['#25101a', '#e06a2c', '#8c2f22', '#260e14', '#fff0c4', '#ffa94a', '#ffd166'],
  sand: ['#4b3445', '#e8b878', '#b67c4f', '#4a2c2e', '#fff6df', '#edc98f', '#ffe3a1'],
  frost: ['#12233f', '#9cc6d9', '#5a86a6', '#16283f', '#ffffff', '#b8dcec', '#e6f4ff'],
  jade: ['#06252b', '#3fa08a', '#1f625f', '#062126', '#eafff2', '#86dcb7', '#ffe59a'],
  violet: ['#120b2e', '#6a4bc0', '#3b2a7a', '#110a28', '#f4eaff', '#b79cf2', '#ffd37a'],
  gold: ['#2a1630', '#e9a83a', '#94512f', '#2b1424', '#fffbe0', '#ffd45e', '#fff0a8'],
  abyss: ['#040f22', '#1f6f92', '#12405f', '#040d1c', '#e2fbff', '#6fc6dd', '#a6f0e6'],
  bone: ['#1f2028', '#a59d90', '#615d5f', '#1d1d25', '#fffdf4', '#d6cbb6', '#f2dfae'],
  night: ['#05071a', '#3a4684', '#1f2755', '#050616', '#f3f4ff', '#a3aee8', '#ffe9a6'],
  rose: ['#2d1030', '#ea8f8f', '#97496a', '#2b1029', '#fff1ea', '#ffb6a8', '#ffdca3'],
  dusk: ['#1b1a40', '#e58a6b', '#6f4a78', '#1b1736', '#fff0de', '#f5b48c', '#ffd9a0'],
};
const RARITY = { mortal: 0, blessed: 1, heroic: 2, divine: 3, primordial: 4 };

function rng(s) { let h = 2166136261; for (const c of s) h = Math.imul(h ^ c.charCodeAt(0), 16777619);
  return () => { h = Math.imul(h ^ (h >>> 15), 2246822507); h = Math.imul(h ^ (h >>> 13), 3266489909); h ^= h >>> 16; return (h >>> 0) / 4294967296; }; }
const f = n => n.toFixed(1);
function mix(a, b, t) { const p = s => [1, 3, 5].map(i => parseInt(s.slice(i, i + 2), 16)), A = p(a), B = p(b);
  return '#' + A.map((v, i) => Math.round(v + (B[i] - v) * t).toString(16).padStart(2, '0')).join(''); }

function ridge(r, base, amp, step, jag) { let d = `M0 ${H} L0 ${f(base)}`;
  for (let x = 0; x <= W + step; x += step) { const y = base - r() * amp; d += jag ? ` L${x} ${f(y)}` : ` Q${x - step / 2} ${f(base - r() * amp * 1.3)} ${x} ${f(y)}`; }
  return d + ` L${W} ${H} Z`; }

const SCENES = {
  mountains(r, c) { let s = '';
    for (let l = 0; l < 3; l++) { const base = 560 + l * 70, col = c(l / 2); for (let i = 0; i < 5; i++) { const x = -60 + i * 170 + r() * 80, h = 260 - l * 60 + r() * 90, w = 170 + r() * 60;
      s += `<path d="M${f(x - w)} ${H} L${f(x)} ${f(base - h)} L${f(x + w)} ${H}Z" fill="${col}"/><path d="M${f(x)} ${f(base - h)} l${f(w * .22)} ${f(h * .33)} l-${f(w * .13)} -8 l-${f(w * .07)} 26 l-${f(w * .1)} -28 l-${f(w * .1)} 12Z" fill="#fff" opacity="${.32 - l * .1}"/>`; } } return s; },
  sea(r, c) { let s = ''; for (let l = 0; l < 6; l++) { const y = 520 + l * 55, w = 64 + l * 14, o = r() * w; let d = `M${f(-o - w)} ${H} V${y}`;
      for (let x = -o - w; x < W + w; x += w) d += ` q${f(w * .25)} ${-26 - l * 3} ${f(w * .62)} -10 q-${f(w * .22)} 2 -${f(w * .16)} 14 q${f(w * .22)} 12 ${f(w * .54)} -4`;
      s += `<path d="${d} V${H}Z" fill="${c(l / 5)}" stroke="#fff" stroke-opacity=".28" stroke-width="2.5"/>`; } return s; },
  forest(r, c) { let s = ''; for (let l = 0; l < 3; l++) { const n = 11 - l * 2; for (let i = 0; i <= n; i++) { const x = i * W / n + (r() - .5) * 40, h = 330 - l * 45 + r() * 110, b = 640 + l * 90, w = 34 + l * 12 + r() * 10; let d = '';
        for (let k = 0; k < 5; k++) { const y = b - h + k * h * .17, ww = w * (.4 + k * .22); d += `M${f(x)} ${f(y - 10)} L${f(x + ww)} ${f(y + h * .24)} L${f(x - ww)} ${f(y + h * .24)}Z `; }
        s += `<path d="${d}" fill="${c(l / 2)}"/><rect x="${f(x - 4)}" y="${f(b - 20)}" width="8" height="300" fill="${c(l / 2)}"/>`; }
      s += `<rect y="${650 + l * 80}" width="${W}" height="400" fill="${c(l / 2)}"/>`; } return s; },
  temple(r, c) { let s = `<path d="M-20 215 L320 60 L660 215 V262 H-20Z" fill="${c(.15)}" opacity=".85"/><path d="M50 206 L320 86 L590 206Z" fill="${c(0)}" opacity=".7"/>`;
    for (const x of [14, 104, 466, 556]) { s += `<rect x="${x - 8}" y="258" width="86" height="22" fill="${c(.35)}"/><rect x="${x}" y="280" width="70" height="420" fill="${c(.2)}"/>`; for (let k = 0; k < 5; k++) s += `<rect x="${x + 6 + k * 13}" y="280" width="5" height="420" fill="${c(.6)}" opacity=".6"/>`; }
    for (let k = 0; k < 5; k++) s += `<rect y="${640 + k * 38}" x="${40 - k * 22}" width="${W - 80 + k * 44}" height="300" fill="${c(.3 + k * .17)}"/><rect y="${640 + k * 38}" x="${40 - k * 22}" width="${W - 80 + k * 44}" height="3" fill="#fff" opacity=".22"/>`; return s; },
  storm(r, c) { let s = ''; for (let l = 0; l < 3; l++) for (let i = 0; i < 9; i++) s += `<circle cx="${f(i * 84 + r() * 30 - 20)}" cy="${f(40 + l * 44 - l * l * 8 + r() * 26)}" r="${f(58 + r() * 26 - l * 8)}" fill="${c(.75 - l * .3)}" opacity=".8"/>`;
    for (let i = 0; i < 3; i++) { let x = [70, 560, 470][i], y = 150, d = `M${x} ${y}`; for (let k = 0; k < 8; k++) { x += (r() - .5) * 70; y += 48; d += ` L${f(x)} ${f(y)}`; } s += `<path d="${d}" fill="none" stroke="#fff" stroke-width="${6 - i}" opacity=".8" stroke-linejoin="bevel"/><path d="${d}" fill="none" stroke="#fff" stroke-width="20" opacity=".14"/>`; }
    for (let i = 0; i < 70; i++) { const x = r() * W, y = r() * 700; s += `<path d="M${f(x)} ${f(y)} l-9 34" stroke="#fff" stroke-width="1.6" opacity=".22"/>`; }
    return s + `<path d="${ridge(r, 660, 90, 70, true)}" fill="${c(.6)}"/><path d="${ridge(r, 730, 70, 50, true)}" fill="${c(1)}"/>`; },
  desert(r, c) { let s = `<path d="M40 640 L170 440 L300 640Z" fill="${c(.1)}"/><path d="M170 440 L300 640 H215Z" fill="${c(.45)}"/><path d="M400 640 L520 470 L650 640Z" fill="${c(.1)}"/><path d="M520 470 L650 640 H560Z" fill="${c(.45)}"/>`;
    [[610, .25], [670, .55], [740, 1]].forEach(([y, t], i) => { const d = `M0 ${y} C${160 + i * 60} ${y - 80 + i * 30} ${330 - i * 80} ${y + 60} ${W} ${y - 40 + i * 20} V${H} H0Z`; s += `<path d="${d}" fill="${c(t)}"/><path d="${d}" fill="none" stroke="#fff" stroke-width="2.5" opacity=".25"/>`; }); return s; },
  underworld(r, c) { let s = ''; for (let i = 0; i < 13; i++) { const x = i * 54 - 10 + r() * 20, h = 90 + r() * 170; s += `<path d="M${f(x - 34)} 0 L${f(x)} ${f(h)} L${f(x + 34)} 0Z" fill="${c(.5 + r() * .5)}"/>`; }
    for (let i = 0; i < 11; i++) { const x = i * 64 + r() * 20, h = 110 + r() * 150; s += `<path d="M${f(x - 44)} ${H} L${f(x)} ${f(760 - h)} L${f(x + 44)} ${H}Z" fill="${c(.3 + r() * .5)}"/>`; }
    for (let i = 0; i < 5; i++) s += `<path d="M0 ${700 + i * 24} Q160 ${680 + i * 24} 320 ${700 + i * 24} T640 ${700 + i * 24}" stroke="#fff" stroke-width="3" fill="none" opacity=".2"/>`; return s; },
  cave(r, c) { let d = `M0 0H${W}V${H}H0Z M`; const n = 26; for (let i = 0; i <= n; i++) { const a = -i / n * Math.PI * 2, k = 1 + r() * .16; d += `${i ? 'L' : ''}${f(CX + Math.cos(a) * 285 * k)} ${f(360 + Math.sin(a) * 350 * k)} `; }
    return `<path d="${ridge(r, 600, 60, 80, false)}" fill="${c(.35)}"/><path d="${d}Z" fill="${c(.8)}" fill-rule="evenodd"/><path d="${ridge(r, 720, 60, 60, true)}" fill="${c(1)}"/>`; },
  ice(r, c) { let s = `<path d="${ridge(r, 600, 110, 90, true)}" fill="${c(.1)}"/>`; for (let i = 0; i < 16; i++) { const x = r() * W, h = 120 + r() * 230, w = 18 + r() * 30, t = (r() - .5) * 60; s += `<path d="M${f(x - w)} ${H} L${f(x + t)} ${f(790 - h)} L${f(x + w)} ${H}Z" fill="${c(.2 + r() * .6)}"/><path d="M${f(x)} ${H} L${f(x + t)} ${f(790 - h)} L${f(x + w)} ${H}Z" fill="#fff" opacity=".16"/>`; }
    for (let i = 0; i < 80; i++) s += `<circle cx="${f(r() * W)}" cy="${f(r() * 700)}" r="${f(1 + r() * 3.6)}" fill="#fff" opacity="${f(.3 + r() * .6)}"/>`; return s; },
  marsh(r, c) { let s = `<path d="${ridge(r, 560, 60, 110, false)}" fill="${c(.15)}"/><rect y="600" width="${W}" height="300" fill="${c(.45)}"/>`; for (let i = 0; i < 9; i++) s += `<ellipse cx="${f(r() * W)}" cy="${f(620 + i * 20)}" rx="${f(50 + r() * 80)}" ry="4" fill="#fff" opacity=".18"/>`;
    for (let i = 0; i < 30; i++) { const x = i < 15 ? r() * 190 : 450 + r() * 190, h = 190 + r() * 220, t = (r() - .5) * 50; s += `<path d="M${f(x)} ${H} Q${f(x)} ${f(800 - h / 2)} ${f(x + t)} ${f(780 - h)}" stroke="${c(.6 + r() * .4)}" stroke-width="5" fill="none"/>`; if (i % 2) s += `<rect x="${f(x + t - 6)}" y="${f(768 - h)}" width="12" height="46" rx="6" fill="${c(.8)}"/>`; } return s; },
  moon(r, c) { let s = stars(r, 60) + `<circle cx="${CX}" cy="${CY}" r="236" fill="#fff" opacity=".16"/>`; for (let i = 0; i < 7; i++) s += `<circle cx="${f(CX - 160 + r() * 320)}" cy="${f(CY - 160 + r() * 320)}" r="${f(12 + r() * 30)}" fill="${c(.3)}" opacity=".16"/>`;
    for (let i = 0; i < 4; i++) s += `<path d="${ridge(r, 620 + i * 45, 50, 130, false)}" fill="${c(i / 3)}"/>`; return s; },
  stars(r, c) { let s = stars(r, 150); const p = []; for (let i = 0; i < 11; i++) p.push([30 + r() * 580, 30 + r() * 560]); p.sort((a, b) => a[0] - b[0]); s += `<path d="M${p.map(q => q.map(f).join(' ')).join('L')}" fill="none" stroke="#fff" stroke-width="1.6" opacity=".4"/>` + p.map(q => `<path transform="translate(${f(q[0])} ${f(q[1])})" d="M0-12L2.5-2.5L12 0L2.5 2.5L0 12L-2.5 2.5L-12 0L-2.5-2.5Z" fill="#fff"/>`).join('');
    for (let i = 0; i < 3; i++) s += `<path d="${ridge(r, 640 + i * 50, 50, 160, false)}" fill="${c(.3 + i * .35)}"/>`; return s; },
  sky(r, c) { let s = ''; for (let l = 0; l < 5; l++) for (let i = 0; i < 8; i++) s += `<circle cx="${f(i * 95 - 20 + r() * 40)}" cy="${f(640 + l * 48 + r() * 30)}" r="${f(56 + r() * 34)}" fill="${mix('#ffffff', c(.6), .3 + l * .17)}" opacity=".7"/>`;
    for (const [x, y] of [[90, 130], [540, 90], [580, 460], [60, 480]]) for (let k = 0; k < 4; k++) s += `<ellipse cx="${x + k * 24 - 36}" cy="${y + (k % 2) * -14}" rx="38" ry="17" fill="#fff" opacity=".28"/>`; return s; },
  fire(r, c) { let s = ''; for (let l = 0; l < 4; l++) for (let i = 0; i < 9 - l; i++) { const x = i * 80 + r() * 40 - 10, h = 330 - l * 55 + r() * 120, w = 52 + r() * 20, col = l < 2 ? mix('#ffb03a', c(.5), .55 - l * .3) : c(.5 + (l - 2) * .5); s += `<path d="M${f(x - w)} ${H} C${f(x - w)} ${f(900 - h * .7)} ${f(x + w * .4)} ${f(900 - h * .8)} ${f(x)} ${f(860 - h)} C${f(x + w * 1.3)} ${f(900 - h * .7)} ${f(x + w)} ${f(900 - h * .3)} ${f(x + w)} ${H}Z" fill="${col}" opacity=".9"/>`; }
    for (let i = 0; i < 60; i++) s += `<circle cx="${f(r() * W)}" cy="${f(r() * 640)}" r="${f(1 + r() * 3.4)}" fill="#ffe2a0" opacity="${f(.4 + r() * .6)}"/>`; return s; },
  sunrise(r, c) { let s = ''; for (let i = 0; i < 28; i++) { const a = Math.PI * 2 * i / 28, b = a + Math.PI / 28; s += `<path d="M${CX} ${CY} L${f(CX + Math.cos(a) * 900)} ${f(CY + Math.sin(a) * 900)} L${f(CX + Math.cos(b) * 900)} ${f(CY + Math.sin(b) * 900)}Z" fill="#fff" opacity=".13"/>`; }
    for (let i = 0; i < 4; i++) s += `<path d="${ridge(r, 600 + i * 50, 60, 120, false)}" fill="${c(.1 + i * .3)}"/>`; return s; },
  city(r, c) { let s = ''; for (let l = 0; l < 3; l++) { let x = -20; while (x < W) { const w = 50 + r() * 70, h = 150 + r() * 200 - l * 50, y = 720 + l * 40 - h; s += `<rect x="${f(x)}" y="${f(y)}" width="${f(w)}" height="700" fill="${c(l / 2)}"/>`; for (let k = 0; k < 3; k++) s += `<rect x="${f(x + k * w / 3 + 2)}" y="${f(y - 13)}" width="${f(w / 5)}" height="14" fill="${c(l / 2)}"/>`;
        for (let k = 0; k < 4; k++) if (r() > .45) s += `<rect x="${f(x + 10 + r() * (w - 26))}" y="${f(y + 20 + k * 34)}" width="9" height="15" rx="4" fill="#ffe29a" opacity=".75"/>`; x += w + 3; } } return s; },
};
function stars(r, n) { let s = ''; for (let i = 0; i < n; i++) s += `<circle cx="${f(r() * W)}" cy="${f(r() * 640)}" r="${f(.7 + r() * 2.2)}" fill="#fff" opacity="${f(.35 + r() * .65)}"/>`; return s; }

function draw(card, icons) {
  const r = rng(card.id), P = PAL[card.palette], tier = RARITY[card.rarity || 'primordial'], c = t => mix(P[2], P[3], Math.max(0, Math.min(1, t)));
  const main = icons[card.icon], acc = icons[card.accent];
  let halo = '', R = 246, n = [0, 24, 36, 48, 72][tier];
  for (let i = 0; i < n; i++) { const L = i % 2 ? 26 + tier * 9 : 14 + tier * 4; halo += `<path d="M-4 ${-R - 8} L0 ${-R - 8 - L} L4 ${-R - 8}Z" transform="rotate(${360 * i / n})" fill="${P[6]}"/>`; }
  halo += `<circle r="${R}" fill="url(#disc)"/><circle r="${R}" fill="none" stroke="${P[6]}" stroke-width="${3 + tier}"/>`;
  if (tier) halo += `<circle r="${R - 52}" fill="none" stroke="${P[6]}" stroke-width="2" opacity=".8"/>`;
  const m = 12; for (let i = 0; i < m; i++) halo += `<g transform="rotate(${360 * i / m}) translate(-17 ${-R + 9}) scale(.0664)" fill="${P[6]}" opacity="${tier ? .95 : .6}">${acc}</g>`;
  const S = 372, k = S / 512;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}"><defs>
  <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${P[0]}"/><stop offset=".72" stop-color="${P[1]}"/><stop offset="1" stop-color="${P[1]}"/></linearGradient>
  <radialGradient id="disc"><stop offset="0" stop-color="${P[1]}"/><stop offset=".62" stop-color="${mix(P[1], P[0], .55)}"/><stop offset="1" stop-color="${P[0]}"/></radialGradient>
  <linearGradient id="fig" x1=".15" y1="0" x2=".7" y2="1"><stop offset="0" stop-color="${P[4]}"/><stop offset=".5" stop-color="${mix(P[4], P[5], .45)}"/><stop offset="1" stop-color="${P[5]}"/></linearGradient>
  <pattern id="hatch" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(38)"><rect width="7" height="2.6" fill="${P[2]}"/></pattern>
  <linearGradient id="fade" x1=".25" y1=".1" x2=".85" y2="1"><stop offset=".42" stop-color="#000"/><stop offset="1" stop-color="#fff"/></linearGradient>
  <mask id="hm"><rect width="512" height="512" fill="url(#fade)"/></mask>
  <clipPath id="ic">${main}</clipPath>
  <radialGradient id="vig" cx=".5" cy=".38" r=".8"><stop offset=".5" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".6"/></radialGradient>
  <filter id="soft" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="13"/></filter>
  <filter id="grain" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".75" numOctaves="2" seed="4"/><feColorMatrix values="0 0 0 0 .5  0 0 0 0 .5  0 0 0 0 .5  1.6 0 0 0 -.62"/></filter></defs>
  <rect width="${W}" height="${H}" fill="url(#sky)"/>${SCENES[card.scene](r, c)}
  <g transform="translate(${CX} ${CY})">${halo}</g>
  <g transform="translate(${CX - S / 2} ${CY - S / 2 + 6}) scale(${k})">
   <g fill="${P[3]}" opacity=".85" filter="url(#soft)" transform="translate(10 20)">${main}</g>
   <g fill="${P[3]}" stroke="${P[3]}" stroke-width="20" stroke-linejoin="round">${main}</g>
   <g fill="url(#fig)">${main}</g>
   <g clip-path="url(#ic)"><rect width="512" height="512" fill="url(#hatch)" mask="url(#hm)" opacity=".75"/></g></g>
  <rect width="${W}" height="${H}" fill="url(#vig)"/><rect width="${W}" height="${H}" filter="url(#grain)" opacity=".28" style="mix-blend-mode:overlay"/></svg>`;
}

function cards() { // small CSV reader: quoted fields, no line breaks inside a field
  const dir = path.join(ROOT, 'data/cards'), out = [];
  const files = fs.readdirSync(dir).filter(x => x.endsWith('.csv')).map(x => path.join(dir, x)).concat(path.join(ROOT, 'data/bosses.csv'));
  for (const file of files) {
    const rows = fs.readFileSync(file, 'utf8').replace(/^\ufeff/, '').split(/\r?\n/).filter(Boolean).map(l => {
      const v = []; l.replace(/("((?:[^"]|"")*)"|[^,]*)(,|$)/g, (m, a, q) => { v.push(q !== undefined ? q.replace(/""/g, '"') : a); return ''; }); return v; });
    rows.slice(1).forEach(v => out.push(Object.fromEntries(rows[0].map((h, i) => [h, v[i]]))));
  } return out; }

(async () => {
  const icons = JSON.parse(fs.readFileSync(path.join(ROOT, 'tools/icons.json'), 'utf8'));
  const want = process.argv.slice(2), list = cards().filter(c => !want.length || want.includes(c.id));
  const b = await chromium.launch(), p = await b.newPage();
  for (const c of list) {
    for (const i of [c.icon, c.accent]) if (!icons[i]) throw new Error(`${c.id}: no icon ${i} (run tools/fetch_icons.py)`);
    if (!PAL[c.palette] || !SCENES[c.scene]) throw new Error(`${c.id}: unknown palette or scene`);
    const url = await p.evaluate(async ({ svg, W, H }) => { const im = new Image(); im.src = URL.createObjectURL(new Blob([svg], { type: 'image/svg+xml' })); await im.decode();
      const cv = document.createElement('canvas'); cv.width = W; cv.height = H; cv.getContext('2d').drawImage(im, 0, 0); return cv.toDataURL('image/webp', .88); }, { svg: draw(c, icons), W, H });
    fs.writeFileSync(path.join(ROOT, 'assets/art', c.id + '.webp'), Buffer.from(url.split(',')[1], 'base64'));
  }
  await b.close(); console.log('drew', list.length);
})();
