"""Run the unpacked site on loopback and the self-contained file offline."""
import time, threading, shutil
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path
from functools import partial
from playwright.sync_api import sync_playwright

base = Path.cwd()
out = base / "proof"
out.mkdir(exist_ok=True)

def test(browser, url, offline):
    context = browser.new_context(viewport={"width":640,"height":360}, device_scale_factor=1,
                                  offline=offline, has_touch=True, is_mobile=True)
    p = context.new_page()
    p.set_default_timeout(150000)
    start = time.monotonic()
    errors, workers, events, outside = [], [], [], []
    prefix = "offline" if offline else "site"
    def report(s):
        print(prefix, round(time.monotonic()-start, 2), s[:250], flush=True)
    def console(msg):
        text = msg.text
        if "DEV34_" in text:
            events.append(text)
            report(text)
        if msg.type == "error" or "SCRIPT ERROR" in text or "SHADER ERROR" in text:
            errors.append(text)
            report(text)
    p.on("console",console)
    p.on("dialog", lambda item: (report("dialog "+item.message),item.dismiss()))
    p.on("pageerror",lambda e: errors.append(str(e)))
    p.on("worker",lambda w:workers.append(w.url))
    p.on("request",lambda r: outside.append(r.url[:80]) if r.url.startswith("http") and
         (offline or not r.url.startswith("http://127.0.0.1:")) else None)

    def shot(name):
        # The SwiftShader compositor can still be drawing the previous view
        # when the new angle is reported. Keep every required image and make
        # the failing shot identifiable even if Chrome stops responding.
        report("capture "+name)
        p.screenshot(path=out/(prefix+"-"+name+".png"), timeout=105000)
    def wait_for(marker, limit=90):
        end=time.monotonic()+limit
        while time.monotonic()<end and not errors:
            if any(marker in e for e in events):
                return
            p.wait_for_timeout(500)
        raise AssertionError((marker, errors[:3], events))
    try:
        p.goto(url,wait_until="domcontentloaded")
        assert "0.34 DEV79" in p.title()
        shot("entry")
        p.locator("#start").tap()
        wait_for("DEV34_FRAME",160)
        p.locator("#intro").wait_for(state="hidden")
        shot("start")
        p.touchscreen.tap(100,324)
        wait_for("DEV34_VIEW 1")
        p.wait_for_timeout(1900)
        shot("guard")
        if not offline:
            for msg in ("DEV34_BARE false", "DEV34_BARE true"):
                p.touchscreen.tap(73,85)
                wait_for(msg)
                p.wait_for_timeout(1200)
        # Both exports must show the same fixed noon view before switching
        # the group. A frame taken mid-walk depends on browser speed.
        wait_for("quality=3 shadows=2")
        for angle in (2, 3):
            p.touchscreen.tap(93,324)
            wait_for(f"DEV34_VIEW {angle}")
            p.wait_for_timeout(1100)
        # The engine logs the view before it submits the new camera frame.
        p.evaluate("() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))")
        shot("right-mill")
        if not offline:
            p.touchscreen.tap(365,324)
            wait_for("DEV34_LINEUP 1")
            p.wait_for_timeout(1200)
            for i in range(1,7):
                events.clear()
                p.touchscreen.tap(93,324)
                wait_for("DEV34_VIEW "+str(i))
                p.wait_for_timeout(1100)
                if i in [2,5,6]:shot("angle"+str(i))
            p.touchscreen.tap(236,324)
            wait_for("DEV34_WALK")
            p.wait_for_timeout(1500)
            p.touchscreen.tap(478,31)
            wait_for("DEV34_LENS 1")
            shot("river")
            wait_for("DEV34_ARRIVED true",265)
            shot("camp")
            p.touchscreen.tap(585,30)
            p.wait_for_timeout(3300)
            p.touchscreen.tap(369,324)
            wait_for("DEV34_LINEUP 2")
            p.wait_for_timeout(2000)
            shot("three")
        p.touchscreen.tap(536,323)
        wait_for("DEV34_FIGHT")
        wait_for("DEV34_ACTIVE",130)
        shot("fight")
        # Pause from the actual fight and open the campaign from the same
        # bridge menu a player sees. Both contexts start with empty storage.
        events.clear()
        p.touchscreen.tap(612,25)
        wait_for("DEV34_MENU")
        # A fresh fight in the same document must start at a fresh spawn and
        # keep advancing after pause. Ignore all events of the first fight.
        events.clear()
        p.touchscreen.tap(536,323)
        wait_for("DEV34_FIGHT 2 ")
        wait_for("DEV34_ACTIVE",130)
        shot("rematch")
        events.clear()
        p.touchscreen.tap(612,25)
        wait_for("DEV34_MENU")
        p.touchscreen.tap(559,76)
        wait_for("DEV34_CAMPAIGN create",180)
        shot("campaign")
        # Finish character creation via the visible touch buttons, start the
        # city and request a new document without changing the browser profile.
        for target in ["DEV34_CREATOR 1","DEV34_CREATOR 2","DEV34_ENTERED true"]:
            p.touchscreen.tap(508,313)
            wait_for(target,110)
            p.wait_for_timeout(1700)
        shot("city")
        if offline:
            assert p.evaluate("() => window.drumirFile34.readSlot(0).startsWith('DR34.')")
        else:
            assert p.evaluate("() => !window.drumirFile34 && window.drumirJournal34.readSlot(0).startsWith('DR34.')")
            city_code = p.evaluate("() => window.drumirJournal34.readSlot(0)")
        events.clear()
        p.reload(wait_until="domcontentloaded")
        p.locator("#start").tap()
        wait_for("DEV34_FRAME",160)
        p.locator("#intro").wait_for(state="hidden")
        p.touchscreen.tap(559,76)
        wait_for("DEV34_CAMPAIGN title",180)
        shot("resume")
        p.touchscreen.tap(173,257)
        wait_for("DEV34_RESUMED true",130)
        shot("returned")
        # Enter the actual walking district. A fresh document must load
        # this district from the same slot, not return to the town hub.
        events.clear()
        p.touchscreen.tap(557,134)
        wait_for("DEV34_DISTRICT 0 city false",150)
        p.wait_for_timeout(1700)
        shot("quarter")
        if offline:
            before = p.evaluate("() => window.drumirFile34.readSlot(0)")
            assert before.startswith("DR34.")
        else:
            assert p.evaluate("old => window.drumirJournal34.readSlot(0) !== old && window.drumirJournal34.readSlot(0).startsWith('DR34.')", city_code)
            report("HTTP mirror advanced on district entry")
        p.wait_for_timeout(2500)
        events.clear()
        if offline:
            # Exercise the actual WebGL extension with a committed district,
            # then use the same touch recovery button a player would see.
            lost=p.evaluate("""() => {
              const gl=document.getElementById('canvas').getContext('webgl2');
              const ext=gl&&gl.getExtension('WEBGL_lose_context');
              if(!ext) return false;
              ext.loseContext();
              return true;
            }""")
            if lost:
                wait_for("DEV34_CONTEXT_LOST",45)
                assert p.locator("#start").inner_text()=="Вернуться в игру"
                assert p.evaluate("() => window.drumirFile34.readSlot(0).startsWith('DR34.')")
                shot("recovery")
                with p.expect_navigation(wait_until="domcontentloaded"):
                    p.locator("#start").tap()
            else:
                report("GPU loss extension unavailable")
                p.reload(wait_until="domcontentloaded")
        else:
            p.reload(wait_until="domcontentloaded")
        p.locator("#start").tap()
        wait_for("DEV34_FRAME",160)
        p.locator("#intro").wait_for(state="hidden")
        p.touchscreen.tap(559,76)
        wait_for("DEV34_CAMPAIGN title",180)
        p.touchscreen.tap(173,257)
        wait_for("DEV34_DISTRICT 0 city true",160)
        p.wait_for_timeout(1700)
        shot("quarter-resumed")
        if offline:
            assert p.evaluate("() => window.drumirFile34.readSlot(0).startsWith('DR34.') && !document.getElementById('canvas').getContext('webgl2').isContextLost()")
        report(f"workers {len(workers)}, external HTTP {len(outside)}, errors {len(errors)}")
        assert not outside and not errors, (outside[:2],errors[:3])
    except Exception as failure:
        report(f"failure {failure!r}")
        try:
            shot("failed")
        except Exception as capture_error:
            report(f"diagnostic unavailable {capture_error!r}")
        raise
    finally:
        context.close()

with sync_playwright() as pw:
    with ThreadingHTTPServer(("127.0.0.1",0),partial(SimpleHTTPRequestHandler,directory="output")) as server:
        threading.Thread(target=server.serve_forever,daemon=True).start()
        b = pw.chromium.launch(executable_path=shutil.which("google-chrome") or shutil.which("chromium"), headless=True,
               args=["--disable-gpu-watchdog","--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-dev-shm-usage","--disable-background-timer-throttling"])
        test(b, (base/"Drumir-0.34-DEV79.html").as_uri(), True)
        test(b, f"http://127.0.0.1:{server.server_port}/", False)
        b.close()
        server.shutdown()
