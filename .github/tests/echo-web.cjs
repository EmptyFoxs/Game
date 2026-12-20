// The legacy host serves only echo/. Verify that bookmarks navigate to the new game.
const { chromium } = require('playwright-core');
const fs = require('node:fs');
const assert = require('node:assert/strict');
(async () => {
  const browser = await chromium.launch({executablePath:process.env.CHROME_BIN});
  try {
    const page = await browser.newPage({viewport:{width:393,height:873}});
    const url = 'http://127.0.0.1:8134/';
    // The test server's root is echo/, so serve the real target from its sibling.
    await page.route('**/*', route => {
      const target = route.request().url();
      if(target === url) return route.continue();
      if(target === url+'drumir/') return route.fulfill({path:'drumir/index.html',contentType:'text/html'});
      return route.abort();
    });
    await page.goto(url);
    await page.waitForURL(url+'drumir/');
    await page.getByRole('button',{name:'Играть'}).waitFor();
    assert.match(fs.readFileSync('index.html','utf8'), /href="drumir\/"/);
    await page.screenshot({path:process.env.RUNNER_TEMP+'/screens/redirect.png'});
  } finally { await browser.close(); }
})().catch(err => { console.error(err); process.exitCode = 1; });
