"""Exercise the public gallery, including the deep links on short screens."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright
import runpy

repo=Path(__file__).resolve().parents[3]
web=runpy.run_path(str(repo/'.github/tests/drumir/web.py'))
out=Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
with web['serve'](str(repo/'drumir')) as url, sync_playwright() as pw:
    browser=pw.chromium.launch()
    for w,h in ((320,655),(390,844),(640,300),(854,393),(1280,720)):
        page=browser.new_page(viewport=dict(width=w,height=h),has_touch=True,is_mobile=True)
        errors=[]
        page.on('pageerror',lambda e:errors.append(str(e)))
        page.on('response',lambda r:errors.append(r.status) if r.status>=400 else None)
        page.goto(url+'trail28.html#mage')
        page.locator("#subject").filter(has_text="Чернокнижник").wait_for(timeout=4000)
        assert "dev12" in page.locator('.b').text_content()
        page.locator('#compare img').evaluate_all('els=>Promise.all(els.map(i=>i.decode()))')
        page.screenshot(path=out/f'grip-{w}.png')
        assert page.locator('#places button').count()==20
        assert page.locator('#trail img').count()==46
        if w in (390,1280):
            for i in range(20):
                page.locator('#places button').nth(i).tap()
                page.locator('#compare img').evaluate_all('els=>Promise.all(els.map(i=>i.decode()))')
                assert page.evaluate("document.documentElement.scrollWidth<=innerWidth"),(w,i)
                assert ('dev12' in page.locator('.b').text_content())==(i>=17)
            page.locator('#trail img').evaluate_all('els=>Promise.all(els.map(i=>{i.loading="eager";return i.decode()}))')
            assert page.evaluate('Array.from(document.images).every(i=>i.naturalWidth===1152 && i.naturalHeight===648)')
        page.locator('a[href="#bank"]').tap()
        page.locator("#subject").filter(has_text="Правый берег").wait_for(timeout=4000)
        slider=page.locator('#split')
        slider.scroll_into_view_if_needed()
        size=slider.bounding_box()
        slider.tap(position={"x":size["width"]*.75,"y":size["height"]/2})
        assert 68<int(slider.input_value())<85
        for key,expected in [('new','0'),('old','100'),('half','50')]:
            page.locator('#'+key).tap()
            assert slider.input_value()==expected
        assert not errors,errors
        assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
        print('PASS',w,h,'navigation, labels, comparison, touch')
        page.close()
    browser.close()
