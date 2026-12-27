'use strict';

const assert = require('node:assert/strict');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const { createHash } = require('node:crypto');
const { chromium } = require('playwright-core');

const [, , html, output] = process.argv;
assert(html && output && process.env.CHROME_BIN, 'Expected CHROME_BIN and arguments: HTML, screenshot directory');

async function inspect(browser, name, width, height, mobile) {
  const context = await browser.newContext({
    offline: true,
    viewport: { width, height },
    isMobile: mobile, hasTouch: mobile, deviceScaleFactor: 1,
    reducedMotion: 'reduce',
  });
  const page = await context.newPage();
  page.setDefaultTimeout(7500);
  const errors = [];
  page.on('pageerror', err => errors.push(err.message));
  page.on('console', msg => {
    if (msg.type() === 'error') errors.push(msg.text().slice(0, 300));
  });
  page.on('requestfailed', req => errors.push(req.url().slice(0, 160)));
  page.on('request', req => {
    if (/^https?:/.test(req.url())) errors.push('External resource: ' + req.url().slice(0, 160));
  });

  const press = (locator, options) => mobile ? locator.tap(options) : locator.click(options);
  const slider = page.locator('#split');
  const buttons = page.locator('#places button');
  const pair = page.locator('#compare img#before, #compare img#after');
  const trail = page.locator('#trail img');

  async function checkLayout() {
    const metrics = await page.evaluate(() => {
      const doc = document.documentElement;
      const frame = document.querySelector('#compare').getBoundingClientRect();
      return { viewport: doc.clientWidth, content: doc.scrollWidth, left: frame.left, right: frame.right };
    });
    assert.equal(metrics.viewport, width, name + ' viewport');
    assert(metrics.content <= width + 1 && metrics.left >= -1 && metrics.right <= width + 1,
      name + ' horizontal overflow: ' + JSON.stringify(metrics));
  }

  async function checkSplit(min, max = min) {
    await page.waitForFunction(([lo, hi]) => {
      const value = document.querySelector('#split').valueAsNumber;
      const split = getComputedStyle(document.querySelector('#compare')).getPropertyValue('--split').trim();
      return split.endsWith('%') && value >= lo && value <= hi && Math.abs(parseFloat(split) - value) < 0.1;
    }, [min, max]);
  }

  async function frames(images, expected) {
    assert.equal(await images.count(), expected);
    const data = await images.evaluateAll(nodes => Promise.all(nodes.map(async img => {
      await img.decode();
      return [img.naturalWidth, img.naturalHeight, img.currentSrc];
    })));
    return data.map(([w, h, src]) => {
      assert.deepEqual([w, h], [1152, 648], name + ' decoded frame resolution');
      assert(src.length > 0, 'Missing image source');
      return createHash('sha256').update(src).digest('hex');
    });
  }

  try {
    await page.goto(pathToFileURL(path.resolve(html)).href, { waitUntil: 'load' });
    await page.evaluate(() => document.fonts.ready.then(() => undefined));
    assert.equal(await page.evaluate(() => navigator.onLine), false);
    assert.equal(await buttons.count(), 17);
    assert.equal(await slider.getAttribute('type'), 'range');
    assert.equal(await slider.evaluate(input => Number(input.min || 0)), 0);
    assert.equal(await slider.evaluate(input => Number(input.max || 100)), 100);
    await checkSplit(50);
    await frames(pair, 2);
    await checkLayout();
    await page.screenshot({ path: path.join(output, name + '.png'), animations: 'disabled' });

    const box = await slider.boundingBox();
    assert(box && box.width > 0 && box.height > 0, 'Missing range control');
    await press(slider, { position: { x: box.width * 0.78, y: box.height / 2 } });
    await checkSplit(65, 95);
    for (const [id, value] of [['old', 100], ['new', 0], ['half', 50]]) {
      await press(page.locator('#' + id));
      await checkSplit(value);
    }

    const names = new Set();
    const seen = new Set();
    for (let i = 0; i < 17; i++) {
      await press(buttons.nth(i));
      const subject = (await page.locator('#subject').innerText()).trim();
      assert(subject && !names.has(subject), name + ' repeated or missing heading at scene ' + (i + 1));
      names.add(subject);
      for (const digest of await frames(pair, 2)) {
        assert(!seen.has(digest), name + ' repeated frame in ' + subject);
        seen.add(digest);
      }
      await checkLayout();
    }
    await press(page.locator('.skip'));
    assert.equal(await page.locator('#spring').count(), 1);
    assert.equal(await page.locator('#log').count(), 1);
    assert.equal(await page.locator('#pier').count(), 1);
    assert.equal(await page.locator('#water').count(), 1);
    assert.equal(await page.evaluate(() => location.hash), '#water');
    assert.equal(await trail.count(), 46);
    for (let i = 0; i < 46; i++) await trail.nth(i).scrollIntoViewIfNeeded();
    await frames(trail, 46);
    await checkLayout();
    assert.deepEqual(errors, [], name + ' browser errors');
    console.log(name, width + 'x' + height, 'offline: 17 pairs, 46 trail images, slider and presets OK');
  } finally {
    await context.close();
  }
}

async function main() {
  const browser = await chromium.launch({ executablePath: process.env.CHROME_BIN, headless: true });
  try {
    await inspect(browser, 'mobile', 390, 844, true);
    await inspect(browser, 'desktop', 1280, 800, false);
  } finally {
    await browser.close();
  }
}

main().catch(err => {
  console.error(err);
  process.exitCode = 1;
});
