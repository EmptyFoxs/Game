"""Simulate the 0.27 to 0.28 plan without reading or writing APK data."""
import copy
import json
import re
import runpy
from pathlib import Path

import yaml
from playwright.sync_api import sync_playwright


pkg = runpy.run_path(str(Path(__file__).resolve().parents[1] / 'drumir-pack.py'))
site = pkg['SITE']
old = json.loads(pkg['MANIFEST'].read_text().split('const drumirBuild = ', 1)[1].split(';\n', 1)[0])


def plan(delta):
    new = copy.deepcopy(old)
    for n, group in enumerate(('packs', 'android')):
        spec = new[group]
        spec['bytes'] += pkg['UNIT'] * delta + 3
        spec['sha256'] = str(n+1) * 64
        if delta == 1:
            spec['parts'].append('4' * 64)
            spec['reuse']['5'] = '0.27.0'
        elif delta == -1:
            spec['parts'].pop()
        else:
            spec['reuse'] = {}
    changes = pkg['plan']('0.27.0', '0.28.0', 36, old, new, 'Земли неизведанного')
    for key in ('AVD', 'CI', 'WEB'):
        yaml.safe_load(changes[pkg[key]])
    smoke = changes[pkg['ANDROID']]
    compile(smoke, 'android', 'exec')
    assert 'install_and_launch("previous.apk", 35)' in smoke
    assert 'install_and_launch("game.apk", 36)' in smoke
    assert '--route 28 ' in changes[pkg['WEB']]
    assert pkg['START28'] in changes[pkg['CI']]
    suites = pkg['single'](r'^ +for suite in ([\w ]+); do$', changes[pkg['CI']]).split()
    assert len(set(suites)) == len(suites)
    assert {'grip28', 'fitting28', 'gunwale28', 'trials17', 'reins', 'crossing', 'wardrobe'} <= set(suites)
    assert 'ANR in ' in smoke and 'am_anr' in smoke
    previous = pkg['paths']('android', '0.27.0', old['android'])
    current = pkg['paths']('android', '0.28.0', new['android'])
    for key, groups in [('AVD', [previous, current]), ('CI', [current])]:
        data = changes[pkg[key]]
        checkout = re.findall(r"^            /drumir/(android/[^\n]+)", data, re.M)
        assert set(checkout) == set().union(*groups)
        chunks = re.findall(r'cat drumir/android/\{([^}]+)\}', data)
        assert [s.split(',') for s in chunks] == [[Path(z).name for z in names] for names in groups]
    print('PASS package', len(current), 'sparse union', len(set(previous+current)))
    return changes


for size in (-1, 0, 1):
    pages = plan(size)

for path in [pkg['ROOT']/'index.html', site/'index.html', site/'android.html', site/'legends.html']:
    assert pkg['START28'] in pages[path]
    for stale in ('Герои сохранятся', 'остаются в своих ячейках', 'Продолжи игру своим героем', 'drumir-0.27.0/'):
        assert stale not in pages[path], (path, stale)

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    page = browser.new_page(offline=True, has_touch=True, java_script_enabled=False)
    for w, h in [(640, 360), (640, 300), (800, 360), (390, 844), (1280, 720)]:
        page.set_viewport_size(dict(width=w, height=h))
        for filename in ('index.html', 'legends.html', 'android.html'):
            page.set_content(pages[site/filename], wait_until='domcontentloaded')
            notice = page.get_by_text(pkg['START28'], exact=False).first
            assert notice.is_visible(), (filename, w, h)
            if filename == 'index.html':
                n = notice.bounding_box()
                t = page.locator('#start').bounding_box()
                print('layout', w, h, 'notice', n, 'button', t)
                assert n['y'] >= 0 and n['y']+n['height'] <= t['y'] and t['y']+t['height'] <= h
                assert page.locator('#compare-link').get_attribute('href') == 'legends.html#falls28'
            if filename == 'legends.html':
                assert page.locator('#falls28').count() == 1
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth'), (w, h, filename)
        print('PASS reset notice', w, h)
    browser.close()
