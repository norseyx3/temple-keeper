// Turns a JSON list of {svg, out, w, h} into PNGs with Playwright's Chromium.
// Used by portraits.py and places.py:  node raster.js jobs.json
const { chromium } = require('playwright');
const jobs = JSON.parse(require('fs').readFileSync(process.argv[2], 'utf8'));
(async () => {
  const b = await chromium.launch();
  const work = async () => {
    const pg = await b.newPage();
    for (let j; (j = jobs.pop());) {
      await pg.setViewportSize({ width: j.w, height: j.h });
      await pg.setContent(`<body style="margin:0;background:transparent">${j.svg}`);
      await pg.screenshot({ path: j.out, omitBackground: true });
    }
  };
  await Promise.all([work(), work(), work()]);
  await b.close();
})();
