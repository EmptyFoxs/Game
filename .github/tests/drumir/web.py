#!/usr/bin/env python3
"""Exercise the actual WebGL export with a fresh Chromium profile.

python3 -m pip install playwright pillow
python3 -m playwright install chromium --only-shell
python3 .github/tests/drumir/web.py ./drumir ./screens --route 0
python3 .github/tests/drumir/web.py http://127.0.0.1:8134/ ./screens --size 960x540 --route 4

CHROME_BIN overrides Playwright's browser path. A directory is served on an
ephemeral loopback port. A browser cannot send traffic to any other origin.
"""
from __future__ import annotations

import argparse
import contextlib
import io
import os
import re
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

from PIL import Image
from playwright.sync_api import sync_playwright


class LocalFiles(SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        if len(args) < 2 or str(args[1]) != '200':
            super().log_message(fmt, *args)


@contextlib.contextmanager
def serve(path_or_url):
    target = urlsplit(path_or_url)
    if target.scheme in ('http', 'https'):
        if target.hostname not in ('127.0.0.1', 'localhost', '::1'):
            raise ValueError('This smoke test accepts only a local game directory or localhost URL')
        yield path_or_url
        return
    root = Path(path_or_url).resolve()
    if root.is_file():
        root = root.parent
    if not (root / 'index.html').is_file():
        raise FileNotFoundError(root / 'index.html')
    with ThreadingHTTPServer(('127.0.0.1', 0), partial(LocalFiles, directory=str(root))) as server:
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            yield f'http://127.0.0.1:{server.server_port}/'
        finally:
            server.shutdown()
            thread.join(3)


class Frame:
    """Read-only probes in Godot canvas coordinates. Never alter the screenshots."""
    def __init__(self, bitmap: bytes):
        self.image = Image.open(io.BytesIO(bitmap))
        self.image.load()
        self.scale = min(self.image.width / 1280, self.image.height / 720)
        self.width = self.image.width / self.scale
        self.height = self.image.height / self.scale
        self.cx, self.cy = self.width / 2, self.height / 2
        panel = min(max(self.width * 0.5 - 62, 578), 710)
        self.creator_x = round(min(self.width * .741, self.width - panel * .5 - 82))
        self.next = (self.creator_x + (int(panel * .35) + 18) / 2, self.cy + 268)
        area = min(self.width - 84, 1340)
        self.map_left = self.cx - area / 2
        self.begin = (self.cx + (round(area * .32) + 22) / 2, self.cy + 267)
        self.campaign = (107, 249)
        self.gate_exit = (self.cx - 920 / 3, self.height - 99)
        self.field_tracker = (126, 226)
        # Read, map and walk share the lower action row of the pinned quest.
        self.walk_to_passage = (self.cx - 135 + 695 * 5 / 6, self.cy + 176)
        self.tracker = (126, 161)
        self.saga = (self.cx-504, self.cy-209)
        self.close_tracker = (self.cx-460, self.cy+289)
        self.wild = (self.width-153, 136)
        self.skill_book = (271, 249)
        self.first_path = (self.cx - 345, self.cy - 190)
        self.passives = (self.cx + 231, self.cy - 303)
        self.kits = (self.cx + 478, self.cy - 303)
        self.enable_first = (self.cx - 172, self.cy + 188)
        self.enable_second = (self.cx + 440, self.cy + 188)
        self.first_trait = (self.cx + 202, self.cy - 108)
        self.close_skills = (self.cx + 523, self.cy + 302)
        self.backpack = (self.width - 625, 52)
        self.open_crafting = (self.cx - 126, self.cy - 294)
        self.make = (self.cx + 413, self.cy + 298)
        self.back_to_bag = (self.cx - 481, self.cy - 303)
        self.close_bag = (self.cx + 499, self.cy - 294)
        self.radar = (self.width-273, 100)
        side = min(440., max(360., self.width*.285))
        w = min(self.width-side-78., (self.height-140.)*1.5)
        x = int(self.cx-(w+side+20.)*.5)+w+20.+side*.5
        # The starting settlement has two adjacent actions in the atlas.
        row = side - 40
        self.walk = (x - row*.286, self.cy+112)
        self.walk_width = row*.428 - 6
        self.dungeons = (x + row*.214, self.cy+112)
        self.close_dungeons = (self.cx+465, self.cy+298)
        self.close_chart = (x, self.cy+283)
        self.close_chart28 = (x+row*.25+5, self.cy+283)
        self.wander = (x-row*.25-5, self.cy+283)
        self.camp = (self.cx, self.cy+78)
        self.back_to_chart = (self.cx, self.cy+255)

    def rgb(self, x, y):
        return self.image.getpixel((round(self.scale*x), round(self.scale*y)))[:3]

    @staticmethod
    def gold(rgb):
        r, g, b = rgb
        return 157 < r and 17 < r-g < 76 and 25 < g-b < 105 and b > 55

    def button(self, at, width, inset=18):
        x, y = at
        # The two horizontal strips are above and below the caption.
        samples = [self.gold(self.rgb(x + i * width / 24, y + dy))
                   for i in range(-9, 10) for dy in (-inset, inset)]
        return sum(samples) >= 0.75 * len(samples)

    def bag_open(self):
        return not self.city() and self.button(self.open_crafting, 194, 14)

    def can_make(self):
        return self.button(self.make, 358)

    def creation(self, step):
        # The three step markers progress from brass to light teal.
        if not self.button(self.next, 300):
            return False
        for i in range(3):
            r, g, b = self.rgb(self.creator_x + 56 * (i-1), self.cy-241)
            if (g > r + 14 and b > r + 14) != (i < step):
                return False
        return True

    def city(self):
        return self.button(self.wild, 235, 16) and self.button((self.width-171, self.height-88), 240, 20)

    def tracker_tab(self, index):
        # The selected tab has a jade underline. The pin stays at lower right.
        x = self.cx - 524 + 131 * index
        for y in range(-183, -178):
            colors = [self.rgb(x + dx, self.cy + y) for dx in range(-50, 51, 5)]
            if sum(g > 155 and b > 140 and g > r + 35 for r, g, b in colors) >= 17:
                return self.button((self.cx+427, self.cy+289), 316)
        return False

    def kit_page(self, active):
        # Only the reserve kit has a gold activation control.
        return (self.button(self.kits, 242) and self.button(self.enable_first, 251) == (active == 1)
                and self.button(self.enable_second, 251) == (active == 0))

    def paths(self):
        return self.button((self.cx-190, self.cy-303), 153) and self.button(self.close_skills, 154)

    def trait_tab(self):
        # Only a selected specialisation exposes the two new tabs.
        return self.paths() and self.bronze_tab(self.passives)

    def bronze_tab(self, point):
        x, y = point
        colors = [self.rgb(x+i, y+d) for i in range(-72, 73, 8) for d in (-18, 18)]
        return sum(r>b and r>g and r>18 for r,g,b in colors)>20

    def passive_book(self):
        return self.button(self.passives, 222) and self.button((self.cx+4,self.cy-218),389)

    def trait_set(self):
        if not self.passive_book():return False
        # The unequip button appears only once the first passive is bound.
        return self.bronze_tab((self.cx+315,self.cy+302))

    def roam(self):
        health = [self.rgb(x, 65) for x in range(117, 287, 6)]
        mana = [self.rgb(x, 85) for x in range(117, 287, 6)]
        return (sum(r > 95 and r > 1.65*g and r > 1.65*b for r,g,b in health) > 16
                and sum(b > 145 and b > r + 49 and g > r + 15 for r,g,b in mana) > 16
                and not self.city())

    def chart(self):
        return self.button(self.walk, self.walk_width) and not self.roam()

    def entrances(self):
        return (self.button((self.cx-297, self.cy+9), 398)
                and not self.button((self.cx+297, self.cy+9), 398)
                and not self.chart())

    def journal(self):
        return self.button(self.begin, 335) and not self.button(self.next, 300)

    def campaign_stage(self, accepted):
        # A fresh hero has one available story. Its meeting marker is
        # hollow until the hero accepts the guard's offer in person.
        if not self.journal():
            return False
        r, g, b = self.rgb(self.map_left + 48, self.cy - 155)
        return (g > 155 and b > 140 and g > r + 25) == accepted

    @property
    def guard_offer(self):
        # The 0.33 close-up uses a shorter button above the actors. Ordinary
        # town dialogue and the previous release keep the centred button.
        corner = self.width - 173, 58
        return corner if self.button(corner, 274) else (self.cx, self.height - 466)

    def city_dialogue(self, guard):
        at = self.guard_offer
        return self.button(self.gate_exit, 290) and self.button(at, 274 if at[1] == 58 else 442) == guard

    def eight_beats(self):
        # Seven brass markers, then the blue-green beat below the rails.
        y = self.height - 321
        hits = sum(self.gold(self.rgb(self.cx + 149 + j * 18, y)) for j in range(7))
        r, g, b = self.rgb(self.cx + 289, y)
        return self.city_dialogue(True) and hits >= 6 and g > 170 and b > 155 and g > r + 35

    def pinned_campaign(self):
        return (self.button((self.cx-27, self.cy-288), 224)
                and self.button(self.walk_to_passage, 218)
                and self.bronze_tab((self.cx+427, self.cy+289)))

    def mana(self):
        # Health and mana use different offsets. Only the warlock has a mana bar.
        count = 0
        for x in range(92, 310, 2):
            r, g, b = self.rgb(x, 88)
            if b > 135 and b > r + 55 and g > r + 18:
                count += 1
        return count * 2

    def battle(self):
        filled = [self.rgb(x, 68) for x in range(106, 239, 5)]
        return self.mana() > 130 and sum(r > 100 and r > 2*g and r > 2*b for r, g, b in filled) >= 10

    def pause(self):
        # Campaign pause replaces the wide Resume control with a row:
        # Companions / Next / Clues. Require both neighbours and Speech.
        x, y = self.cx, self.cy - 61
        campaign = (self.button((x, y), 164)
                    and all(self.bronze_tab((x + dx, y)) for dx in (-170, 170))
                    and self.bronze_tab((x + 181, self.cy - 123)))
        return (self.button((x, y), 466) or campaign) and self.mana() < 60


def run(url, folder, size, timeout, route):
    local_chrome = Path(__file__).resolve().parents[1] / 'webqa/browser/chrome-headless-shell-linux64/chrome-headless-shell'
    chrome_bin = os.getenv('CHROME_BIN') or (str(local_chrome) if local_chrome.is_file() else None)
    width, height = (int(value) for value in size.lower().split('x'))
    if width < height:
        raise ValueError('Start this test in landscape')
    folder.mkdir(exist_ok=True, parents=True)
    start = time.monotonic()
    with sync_playwright() as pw, (folder / 'browser.log').open('w', encoding='utf8') as log:
        def note(text):
            line = f'{time.monotonic()-start:6.1f}s  {text}'
            print(line, flush=True)
            print(line, file=log, flush=True)
        browser = pw.chromium.launch(
            executable_path=chrome_bin, headless=True,
            args=['--use-gl=angle', '--use-angle=' + os.getenv('WEBGL_DRIVER', 'swiftshader'),
                  '--enable-unsafe-swiftshader',
                  '--ignore-gpu-blocklist', '--disable-dev-shm-usage'])
        note(f'Chrome {browser.version}  {width}x{height}')
        try:
            page = browser.new_page(viewport={'width': width, 'height': height}, device_scale_factor=1,
                                    has_touch=True, service_workers='block')
            page.set_default_timeout(timeout * 1000)
            errors = []
            allowed = urlsplit(url).netloc

            def check_origin(route):
                dest = urlsplit(route.request.url)
                if dest.netloc == allowed and dest.scheme in ('http', 'https'):
                    route.continue_()
                else:
                    route.abort()

            def on_console(msg):
                text = msg.text
                if msg.type in ('warning', 'error') or 'Godot Engine' in text or 'OpenGL API' in text:
                    note(text[:600])
                if re.search(r'SCRIPT ERROR|Parse Error|SHADER ERROR|Aborted\(|RuntimeError|^ERROR:', text, re.I):
                    errors.append(text[:600])

            def on_response(response):
                if response.status >= 400 and not response.url.endswith('/favicon.ico'):
                    errors.append(f'HTTP {response.status} {response.url}')

            page.route('**/*', check_origin)
            page.on('console', on_console)
            page.on('response', on_response)
            page.on('pageerror', lambda error: errors.append(str(error)))
            page.on('crash', lambda _: errors.append('browser tab crashed'))

            def check():
                if errors:
                    raise RuntimeError('\n'.join(errors[:6]))

            def wait_frame(label, predicate):
                deadline = time.monotonic() + timeout
                while time.monotonic() < deadline:
                    check()
                    picture = page.screenshot(timeout=timeout * 1000, path=folder / f'{label}.png')
                    frame = Frame(picture)
                    check()
                    if predicate(frame):
                        note(f'{label} rendered, mana bar {frame.mana()}')
                        return frame
                    page.wait_for_timeout(300)
                raise TimeoutError(f'No rendered {label} frame. Last image saved to {folder}.')

            def touch(frame, position):
                x, y = (v * frame.scale for v in position)
                note(f'Touch at ({round(x)}, {round(y)})')
                page.touchscreen.tap(x, y)

            page.goto(url, wait_until='domcontentloaded')
            renderer = page.evaluate('''() => {
                const gl = document.createElement('canvas').getContext('webgl2');
                if (!gl) return null;
                const ext = gl.getExtension('WEBGL_debug_renderer_info');
                return ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
            }''')
            note(f'WebGL 2 renderer {renderer}')
            if not renderer:
                raise RuntimeError('Chromium did not provide WebGL 2')
            if page.locator('#start').count():
                page.locator('#start').wait_for(state='visible')
                page.screenshot(path=folder / '00-launch.png')
                page.locator('#start').tap()
                note('Started from the launch page')
            page.locator('#canvas').wait_for(state='visible')
            for step, label in enumerate(('01-race', '02-points', '03-name'), 1):
                frame = wait_frame(label, lambda f: f.creation(step))
                touch(frame, frame.next)
            frame = wait_frame('04-city', Frame.city)
            if route in (4, 28):
                touch(frame, frame.tracker)
                frame = wait_frame('city-journal', lambda f: f.tracker_tab(1))
                touch(frame, frame.saga)
                frame = wait_frame('saga-journal', lambda f: f.tracker_tab(0))
                touch(frame, frame.close_tracker)
                frame = wait_frame('after-journal', Frame.city)
                touch(frame, frame.skill_book)
                frame = wait_frame('04-paths', Frame.paths)
                touch(frame, frame.first_path)
                frame = wait_frame('04-selected', Frame.trait_tab)
                touch(frame, frame.passives)
                frame = wait_frame('04-passive', Frame.passive_book)
                touch(frame, frame.first_trait)
                frame = wait_frame('04-passive-set', Frame.trait_set)
                touch(frame, frame.kits)
                frame = wait_frame('04-kits', lambda f: f.kit_page(0))
                touch(frame, frame.enable_second)
                frame = wait_frame('04-swapped', lambda f: f.kit_page(1))
                touch(frame, frame.close_skills)
                frame = wait_frame('04-skills-return', Frame.city)
                touch(frame, frame.backpack)
                frame = wait_frame('bag', Frame.bag_open)
                touch(frame, frame.open_crafting)
                frame = wait_frame('craft', Frame.can_make)
                touch(frame, frame.make)
                frame = wait_frame('made', lambda f: not f.can_make() and not f.city())
                touch(frame, frame.back_to_bag)
                frame = wait_frame('bag-return', Frame.bag_open)
                touch(frame, frame.close_bag)
                frame = wait_frame('city-return', Frame.city)
                touch(frame, frame.wild)
                frame = wait_frame('05-open-world', Frame.roam)
                touch(frame, frame.radar)
                frame = wait_frame('06-chart', Frame.chart)
                touch(frame, frame.dungeons)
                frame = wait_frame('06-entrances', Frame.entrances)
                touch(frame, frame.close_dungeons)
                frame = wait_frame('06-chart-return', Frame.chart)
                if route == 28:
                    touch(frame, frame.wander)
                    frame = wait_frame('06-on-foot', lambda f: f.button(f.camp, 450, 18) and not f.chart())
                    touch(frame, frame.back_to_chart)
                    frame = wait_frame('06-from-wander', Frame.chart)
                    touch(frame, frame.close_chart28)
                else:
                    touch(frame, frame.close_chart)
                frame = wait_frame('07-field', Frame.roam)
                touch(frame, (frame.width-57, 51))
                paused = wait_frame('08-pause', Frame.pause)
                touch(paused, (paused.cx, paused.cy-61))
                wait_frame('09-resumed', Frame.roam)
                check()
                note('PASS WebGL 2 • hero creation, journal, kit switch, crafting, open world, world map, dungeon routes, pause and resume')
                return
            touch(frame, frame.campaign)
            frame = wait_frame('05-meeting', lambda f: f.campaign_stage(False))
            touch(frame, frame.begin)
            frame = wait_frame('05-guard', lambda f: f.city_dialogue(True))
            if os.getenv('DRUMIR_GATE_33') == '1':
                if frame.guard_offer[1] != 58:
                    raise RuntimeError('Expected the new gate conversation')
                touch(frame, (frame.cx - 309, frame.height - 166))
                frame = wait_frame('05-lamp', lambda f: f.city_dialogue(True))
                touch(frame, (frame.cx, frame.height - 166))
                frame = wait_frame('05-knocks', Frame.eight_beats)
                note('PASS WebGL 2 • guard, lamp, pipe and eight visible beats')
            touch(frame, frame.guard_offer)
            frame = wait_frame('05-offer', lambda f: f.campaign_stage(False))
            touch(frame, frame.begin)
            frame = wait_frame('05-accepted-in-city', Frame.city)
            touch(frame, frame.campaign)
            frame = wait_frame('05-road', lambda f: f.campaign_stage(True))
            touch(frame, frame.begin)
            frame = wait_frame('05-gate', lambda f: f.city_dialogue(False))
            touch(frame, frame.gate_exit)
            frame = wait_frame('05-field', Frame.roam)
            touch(frame, frame.field_tracker)
            frame = wait_frame('05-pinned-campaign', Frame.pinned_campaign)
            touch(frame, frame.walk_to_passage)
            # Arrival opens the entrance panel. Only an explicit second
            # confirmation at the actual landmark starts the encounter.
            frame = wait_frame('05-passage', lambda f: f.campaign_stage(True))
            touch(frame, frame.begin)
            battle = wait_frame('06-battle', Frame.battle)
            if battle.mana() < 210:
                raise RuntimeError('Warlock did not start at full mana')
            # Repeated shots make a short mana drop visible even on slow software GPUs.
            touch(battle, (battle.width-130, battle.height-125))
            page.keyboard.down('f')
            try:
                shot = wait_frame('07-spell', lambda f: f.battle() and f.mana() <= battle.mana() - 6)
            finally:
                page.keyboard.up('f')
            touch(shot, (shot.width-57, 51))
            paused = wait_frame('08-pause', Frame.pause)
            touch(paused, (paused.cx, paused.cy-61))
            wait_frame('09-resumed', Frame.battle)
            check()
            note('PASS WebGL 2 • hero creation, guard, offer, gate, pinned walk, passage, battle, staff, pause and resume')
        finally:
            browser.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('game')
    parser.add_argument('screens', type=Path)
    parser.add_argument('--size', default='640x360')
    parser.add_argument('--route', type=int, choices=(0, 4, 28), default=0,
                        help='0 walk the first campaign route, 4 open world and equipment, 28 also check the travel panel')
    parser.add_argument('--timeout', type=int, default=180, help='maximum seconds per stage')
    args = parser.parse_args()
    with serve(args.game) as url:
        run(url, args.screens, args.size, args.timeout, args.route)


if __name__ == '__main__':
    main()
