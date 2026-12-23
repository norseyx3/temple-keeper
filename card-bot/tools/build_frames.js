// Draws the card frames, foil overlays, card back and small symbols into assets/ui/.
// Usage: node tools/build_frames.js      (needs Playwright; players never need this)
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const ROOT = path.join(__dirname, '..'), OUT = path.join(ROOT, 'assets/ui'), W = 640, H = 900;
const icons = JSON.parse(fs.readFileSync(path.join(__dirname, 'icons.json'), 'utf8'));
const FR = { // light, mid, dark metal colours
  mortal: ['#e3b995', '#a9764f', '#5a3826'], blessed: ['#eefaff', '#93b9c6', '#3f6070'], heroic: ['#fff0b0', '#e0a83a', '#7d4d14'],
  divine: ['#fbe6ff', '#c07df0', '#5a2a94'], primordial: ['#ffffff', '#7ff0dc', '#ff8fc7'] };
const svg = (w, h, defs, body) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><defs>${defs}</defs>${body}</svg>`;

function frame(name, i) {
  const [a, b, d] = FR[name];
  const stops = name === 'primordial' ? ['#fff6d0', '#ffc46b', '#ff8fc7', '#a68bff', '#7ff0dc', '#fff6d0'] : [a, b, d, b, a, b, d];
  const defs = `<linearGradient id="m" x1="0" y1="0" x2="1" y2="1">${stops.map((s, k) => `<stop offset="${k / (stops.length - 1)}" stop-color="${s}"/>`).join('')}</linearGradient>
   <linearGradient id="p" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0d0a18" stop-opacity="0"/><stop offset=".16" stop-color="#0d0a18" stop-opacity=".86"/><stop offset="1" stop-color="#0d0a18" stop-opacity=".95"/></linearGradient>
   <linearGradient id="t" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0d0a18" stop-opacity=".7"/><stop offset="1" stop-color="#0d0a18" stop-opacity="0"/></linearGradient>`;
  let s = `<path d="M24 24H616V120H24Z" fill="url(#t)"/><path d="M24 560H616V876H24Z" fill="url(#p)"/>`;
  // border: thick metal band with a dark seam
  s += `<path fill-rule="evenodd" d="M34 0H606A34 34 0 0 1 640 34V866A34 34 0 0 1 606 900H34A34 34 0 0 1 0 866V34A34 34 0 0 1 34 0ZM42 22A20 20 0 0 0 22 42V858A20 20 0 0 0 42 878H598A20 20 0 0 0 618 858V42A20 20 0 0 0 598 22Z" fill="#15101f"/>`;
  s += `<rect x="9" y="9" width="622" height="882" rx="27" fill="none" stroke="url(#m)" stroke-width="7"/><rect x="21" y="21" width="598" height="858" rx="18" fill="none" stroke="url(#m)" stroke-width="2.5"/>`;
  // corners grow with rarity
  const corner = [`<path d="M21 74 Q40 40 74 21" fill="none" stroke="url(#m)" stroke-width="3"/>`,
    `<path d="M21 100 Q26 48 58 58 Q48 26 100 21" fill="none" stroke="url(#m)" stroke-width="4"/>`,
    `<path d="M21 126 Q30 60 62 62 Q60 30 126 21 L21 21Z" fill="#15101f"/><path d="M21 126 Q30 60 62 62 Q60 30 126 21" fill="none" stroke="url(#m)" stroke-width="5"/><path d="M40 26 L54 40 L40 54 L26 40Z" fill="url(#m)"/>`,
    `<path d="M21 160 Q26 84 66 66 Q84 26 160 21 L21 21Z" fill="#15101f"/><path d="M21 160 Q26 84 66 66 Q84 26 160 21 M21 128 Q30 92 54 54 Q92 30 128 21" fill="none" stroke="url(#m)" stroke-width="4"/><path d="M42 22 L62 42 L42 62 L22 42Z" fill="url(#m)"/>`,
    `<path d="M21 190 Q22 112 48 96 Q40 70 74 74 Q70 40 96 48 Q112 22 190 21 L21 21Z" fill="#15101f"/><path d="M21 190 Q22 112 48 96 Q40 70 74 74 Q70 40 96 48 Q112 22 190 21 M21 138 Q34 98 56 56 Q98 34 138 21" fill="none" stroke="url(#m)" stroke-width="4.5"/><path d="M42 16 L49 35 L68 42 L49 49 L42 68 L35 49 L16 42 L35 35Z" fill="url(#m)"/>`][i];
  // the symbol medallion sits in the top corners, so big corners only go on the bottom there
  s += `<g transform="translate(0 900) scale(1 -1)">${corner}</g><g transform="translate(640 900) scale(-1 -1)">${corner}</g>`;
  const top = i > 1 ? `<path d="M200 21 Q300 ${26 + i * 5} 320 ${32 + i * 7} Q340 ${26 + i * 5} 440 21Z" fill="#15101f"/><path d="M200 21 Q300 ${26 + i * 5} 320 ${32 + i * 7} Q340 ${26 + i * 5} 440 21" fill="none" stroke="url(#m)" stroke-width="4"/><path d="M320 12 l10 13 l-10 13 l-10 -13Z" fill="url(#m)"/>` : '';
  s += top + `<circle cx="66" cy="66" r="35" fill="#15101f" stroke="url(#m)" stroke-width="5"/>`;
  // rarity gems and divider
  s += `<path d="M70 706H${290 - i * 11}M${350 + i * 11} 706H570" stroke="url(#m)" stroke-width="2"/>`;
  for (let k = 0; k <= i; k++) { const x = 320 + (k - i / 2) * 24; s += `<path d="M${x} 696 l9 10 l-9 10 l-9 -10Z" fill="url(#m)" stroke="#15101f" stroke-width="1"/>`; }
  // stat wells
  for (const x of [130, 320, 510]) s += `<rect x="${x - 76}" y="806" width="152" height="52" rx="26" fill="#1c1630" stroke="url(#m)" stroke-width="2.5"/>`;
  return svg(W, H, defs, s);
}
const shape = 'M34 0H606A34 34 0 0 1 640 34V866A34 34 0 0 1 606 900H34A34 34 0 0 1 0 866V34A34 34 0 0 1 34 0Z';
const gilded = svg(W, H, `<linearGradient id="g" x1="0" y1="0" x2="1" y2="1">${[0, 1, 2, 3, 4, 5, 6, 7, 8].map(k => `<stop offset="${k / 8}" stop-color="${k % 2 ? '#fff3b8' : '#d08a1c'}" stop-opacity="${k % 2 ? .5 : .16}"/>`).join('')}</linearGradient>`,
  `<path d="${shape}" fill="url(#g)"/><rect x="5" y="5" width="630" height="890" rx="30" fill="none" stroke="#ffe08a" stroke-width="9"/><rect x="29" y="29" width="582" height="842" rx="13" fill="none" stroke="#ffe9a8" stroke-width="2" opacity=".8"/>`);
let sp = ''; let h = 7; const rnd = () => (h = (h * 48271) % 2147483647) / 2147483647;
for (let i = 0; i < 60; i++) { const x = rnd() * W, y = rnd() * 600, z = 4 + rnd() * 13; sp += `<path transform="translate(${x} ${y}) scale(${z / 12})" d="M0-12L2-2L12 0L2 2L0 12L-2 2L-12 0L-2-2Z" fill="#fff" opacity="${.4 + rnd() * .6}"/>`; }
const starlit = svg(W, H, `<linearGradient id="g" x1="0" y1="0" x2="1" y2=".8">${['#ff5fa8', '#ffd35f', '#6bffb8', '#5fc9ff', '#b06bff', '#ff5fa8', '#ffd35f', '#6bffb8', '#5fc9ff'].map((c, k) => `<stop offset="${k / 8}" stop-color="${c}"/>`).join('')}</linearGradient>`,
  `<path d="${shape}" fill="url(#g)" opacity=".24"/>${sp}<rect x="5" y="5" width="630" height="890" rx="30" fill="none" stroke="url(#g)" stroke-width="10"/><rect x="5" y="5" width="630" height="890" rx="30" fill="none" stroke="#fff" stroke-width="10" opacity=".35"/>`);
let rays = ''; for (let i = 0; i < 48; i++) rays += `<path d="M-3 -190 L0 ${i % 2 ? -250 : -290} L3 -190Z" transform="rotate(${i * 7.5})" fill="url(#m)"/>`;
const back = svg(W, H, `<linearGradient id="m" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff0b0"/><stop offset=".5" stop-color="#d99a3a"/><stop offset="1" stop-color="#fff0b0"/></linearGradient><radialGradient id="b"><stop offset="0" stop-color="#5a3a8c"/><stop offset="1" stop-color="#150d2b"/></radialGradient>
  <pattern id="w" width="48" height="48" patternUnits="userSpaceOnUse"><path d="M24 0L48 24L24 48L0 24Z M24 12L36 24L24 36L12 24Z" fill="none" stroke="#d99a3a" stroke-width="1.4" opacity=".4"/></pattern>`,
  `<path d="${shape}" fill="url(#b)"/><path d="${shape}" fill="url(#w)"/><circle cx="320" cy="450" r="300" fill="url(#b)" opacity=".9"/><rect x="12" y="12" width="616" height="876" rx="26" fill="none" stroke="url(#m)" stroke-width="8"/><rect x="34" y="34" width="572" height="832" rx="14" fill="none" stroke="url(#m)" stroke-width="2.5"/>
  <g transform="translate(320 450)">${rays}<circle r="188" fill="#1b1136" stroke="url(#m)" stroke-width="6"/><g transform="translate(-140 -140) scale(.547)" fill="url(#m)">${icons['ui:back']}</g></g>`);

(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  const save = async (name, src, w, h) => { const url = await p.evaluate(async ({ src, w, h }) => { const im = new Image(); im.src = URL.createObjectURL(new Blob([src], { type: 'image/svg+xml' })); await im.decode(); const c = document.createElement('canvas'); c.width = w; c.height = h; c.getContext('2d').drawImage(im, 0, 0, w, h); return c.toDataURL('image/png'); }, { src, w, h }); fs.writeFileSync(path.join(OUT, name + '.png'), Buffer.from(url.split(',')[1], 'base64')); };
  let i = 0; for (const n of Object.keys(FR)) await save('frame_' + n, frame(n, i++), W, H);
  await save('finish_gilded', gilded, W, H); await save('finish_starlit', starlit, W, H); await save('back', back, W, H);
  await save('mask', svg(W, H, '', `<path d="${shape}" fill="#fff"/>`), W, H);
  for (const k of Object.keys(icons).filter(k => k.startsWith('ui:'))) await save('sym_' + k.slice(3), svg(512, 512, '', `<g fill="#fff">${icons[k]}</g>`), 96, 96);
  await b.close();
})();
