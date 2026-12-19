// Chụp từng .board trong các trang HTML ra PNG (deviceScaleFactor 2).
// node render.js <trang.html> <thư mục ra> [scale]
const { chromium } = require("playwright");
const path = require("path");
(async () => {
  const [page_, out, scale] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1760, height: 1000 }, deviceScaleFactor: Number(scale || 2) });
  page.on("console", (m) => console.log("console:", m.text()));
  page.on("pageerror", (e) => console.log("pageerror:", e.message));
  await page.goto("file://" + path.resolve(page_));
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(400);
  const boards = await page.$$(".board");
  for (const b of boards) {
    const id = await b.getAttribute("id");
    await b.screenshot({ path: path.join(out, id + ".png") });
    console.log("ok", id);
  }
  await browser.close();
})();
