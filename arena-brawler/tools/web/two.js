// two.js url folder seconds : two browsers ask for a casual match and should meet; pictures and what they printed land in the folder
const { chromium } = require('playwright'); const [url, out, secs] = process.argv.slice(2);
(async () => {
	const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] }), t0 = Date.now();
	const at = {}; const go = async (name, late) => {
		const p = await (await b.newContext({ viewport: { width: 512, height: 288 } })).newPage(), W = 512 / 1280;
		p.on('console', m => /GL Driver|AudioContext/.test(m.text()) || console.log(name, ((Date.now() - t0) / 1000).toFixed(1), m.text().slice(0, 300)));
		p.on('pageerror', e => console.log(name, 'PAGEERROR', e.message));
		const snap = k => p.screenshot({ path: `${out}/${name}${k}.jpg`, type: 'jpeg', timeout: 60000 }).catch(e => console.log(name, 'no picture'));
		await p.waitForTimeout(late); await p.goto(url); await p.waitForFunction(() => !document.getElementById('play').disabled, null, { timeout: 90000 });
		await p.uncheck('#full'); await p.click('#play'); await p.waitForFunction(() => !document.getElementById('cover'), null, { timeout: 120000 });
		await p.mouse.click(254 * W, 281 * W); await p.waitForTimeout(3000); await p.mouse.click(254 * W, 300 * W);   // Play, Casual; further down: Start with bots now, Lock in
		for (let k = 0; Date.now() - t0 < secs * 1000; k++) { await p.waitForTimeout(9000); await snap(k); if (late === 0 && at.b && !at.s) { at.s = 1; await p.waitForTimeout(6000); await p.mouse.click(709 * W, 499 * W) } if (at.s && k % 2) await p.mouse.click(654 * W, 589 * W); if (late) at.b = 1 }
	};
	await Promise.all([go('a', 0), go('b', 4000)]); await b.close();
})();
