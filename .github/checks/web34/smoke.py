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
    p.on("pageerror",lambda e: errors.append(str(e)))
    p.on("worker",lambda w:workers.append(w.url))
    p.on("request",lambda r: outside.append(r.url[:80]) if r.url.startswith("http") and
         (offline or not r.url.startswith("http://127.0.0.1:")) else None)

    def shot(name):
        p.screenshot(path=out/(prefix+"-"+name+".png"), timeout=45000)
    def wait_for(marker, limit=90):
        end=time.monotonic()+limit
        while time.monotonic()<end and not errors:
            if any(marker in e for e in events):
                return
            p.wait_for_timeout(500)
        raise AssertionError((marker, errors[:3], events))
    try:
        p.goto(url,wait_until="domcontentloaded")
        p.locator("#start").tap()
        wait_for("DEV34_FRAME",160)
        p.locator("#intro").wait_for(state="hidden")
        shot("start")
        p.touchscreen.tap(100,324)
        p.wait_for_timeout(3200)
        shot("guard")
        p.touchscreen.tap(536,323)
        wait_for("DEV34_FIGHT")
        wait_for("DEV34_ACTIVE",130)
        shot("fight")
        report(f"workers {len(workers)}, external HTTP {len(outside)}, errors {len(errors)}")
        assert not outside and not errors, (outside[:2],errors[:3])
    finally:
        context.close()

with sync_playwright() as pw:
    with ThreadingHTTPServer(("127.0.0.1",0),partial(SimpleHTTPRequestHandler,directory="output")) as server:
        threading.Thread(target=server.serve_forever,daemon=True).start()
        b = pw.chromium.launch(executable_path=shutil.which("google-chrome"), headless=True,
               args=["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-dev-shm-usage","--disable-background-timer-throttling"])
        test(b, (base/"Drumir-0.34-DEV2.html").as_uri(), True)
        test(b, f"http://127.0.0.1:{server.server_port}/", False)
        b.close()
        server.shutdown()
