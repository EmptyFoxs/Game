// Run against the local export, with no external requests or credentials.
const { chromium } = require('playwright-core');
const { PNG } = require('pngjs');
const assert = require('node:assert/strict');
const url = 'http://127.0.0.1:8134/';
async function check(webgl) {
  const browser = await chromium.launch({
    headless: false,
    executablePath: process.env.CHROME_BIN,
    args: webgl ? ['--use-angle=swiftshader','--enable-unsafe-swiftshader'] : ['--disable-webgl']
  });
  const page = await browser.newPage({ viewport: { width: 640, height: 360 } });
  const errors = [];
  await page.route('**/*', r => r.request().url().startsWith(url) ? r.continue() : r.abort());
  page.on('console', msg => {
    if (['error','warning'].includes(msg.type()) || /Godot Engine|WebGL|OpenGL/.test(msg.text())) console.log(msg.text().slice(0, 500));
    if (webgl && /SCRIPT ERROR|Parse Error|SHADER ERROR|Aborted\(/i.test(msg.text())) errors.push(msg.text());
  });
  page.on('pageerror', err => errors.push(err.message));
  const capture = name => page.screenshot({timeout: 125000, path: process.env.RUNNER_TEMP + '/screens/' + name + '.png'});
  try {
    await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 60000 });
    if (!webgl) {
      const apk = page.getByRole('link', { name: 'Скачать APK' });
      await apk.waitFor({timeout: 15000});
      assert.match(await apk.getAttribute('href'), /echo-apk\/Echo.apk$/);
      assert.match(await page.locator('main').innerText(), /WebGL 2/);
      await capture('android-link');
      console.log('WebGL unavailable -- Android link and instructions OK');
      return;
    }
    if (await page.locator('main').count()) {
      throw Error(await page.locator('main').innerText());
    }
    await page.locator('#status').waitFor({ state: 'detached', timeout: 90000 });
    // The status element disappears before the first 3D frame. Check for the
    // teal start button, then the red health bar and the central pause menu.
    async function waitFrame(label, matches) {
      console.log("Waiting for",label);
      const until = Date.now() + 135000;
      while (Date.now() < until) {
        assert.deepEqual(errors, []);
        const img = PNG.sync.read(await capture(label));
        const rgb = (x,y) => {
          const at = 4 * (Math.round(y * img.height / 720) * img.width + Math.round(x * img.width / 1280));
          return img.data.subarray(at,at+3);
        };
        console.log(label, 'start, HP, pause:', rgb(213,506), rgb(200,68), rgb(500,251));
        if (matches(rgb)) {
          console.log(label + ' rendered ' + img.width + ' x ' + img.height);
          return;
        }
      }
      throw Error('Expected frame not rendered: ' + label);
    }
    await waitFrame('title', rgb => {
      const [r,g,b] = rgb(213,506);
      return g>55 && g>r*2 && b>g && rgb(810,360)[0]>30;
    });
    await page.keyboard.press('Enter');
    await waitFrame('battle', rgb => {
      const [r,g,b] = rgb(200,68);
      return r>140 && r>g*2 && r>b*2;
    });
    await page.keyboard.press('Escape');
    await waitFrame('pause', rgb => {
      const [r,g,b] = rgb(500,251);
      return g>45 && g>r*2 && b>g && rgb(396,378)[0]<30;
    });
    assert.deepEqual(errors, []);
  } finally {
    await browser.close();
  }
}
(async () => { await check(false); await check(true); })().catch(err => { console.error(err); process.exitCode = 1; });
