"""Create a previous-version hero and test the save policy across an update and a cold start."""
from pathlib import Path
import subprocess
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tests" / "drumir"))
from web import Frame

package = "io.github.emptyfoxs.drumir"
isolated = "--start28" in sys.argv or "--start29" in sys.argv
if isolated:
    package += ".ci"
output = Path("smoke")
output.mkdir(exist_ok=True)


def adb(*args, binary=False, timeout=100):
    data = subprocess.check_output(["adb", *map(str, args)], timeout=timeout)
    return data if binary else data.decode(errors="replace").strip()


def screen(name, predicate, timeout=90):
    end = time.monotonic() + timeout
    while time.monotonic() < end:
        shot = adb("exec-out", "screencap", "-p", binary=True)
        if shot.startswith(b"\x89PNG"):
            frame = Frame(shot)
            (output / (name + ".png")).write_bytes(shot)
            if frame.width > frame.height and predicate(frame):
                print(name, frame.image.size)
                return frame
        time.sleep(0.7)
    raise RuntimeError("Missing game screen: " + name)


def tap(frame, point):
    adb("shell", "input", "tap", *(round(n * frame.scale) for n in point))


def install_and_launch(apk, code):
    if isolated:
        code = {"previous.apk": 35, "game.apk": 36}[apk] + int("--start29" in sys.argv)
    installed = adb("install", "-r", apk, timeout=180)
    assert "Success" in installed, installed
    version = adb("shell", "pm", "list", "packages", "--show-versioncode", package)
    assert any(line.split() == [f"package:{package}", f"versionCode:{code}"]
               for line in version.splitlines()), version
    print(version)
    time.sleep(6)
    launch()
    return code


def launch():
    for attempt in range(2):
        print(adb("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN", "-c",
                  "android.intent.category.LAUNCHER", "-n", package + "/com.godot.game.GodotAppLauncher"))
        time.sleep(6)
        processes = adb("shell", "ps", "-A")
        if package in processes:
            break
        # A cold AVD can recreate the activity as display metrics stabilize.
        # Retry only a clean shutdown during setup. Keep the log for crash checks.
        log = adb("logcat", "-d", "-v", "brief", "Godot:V", "godot:V", "*:S")
        if "OnGodotTerminating" not in log or attempt:
            raise RuntimeError("The Android game process exited")
        print("AVD recreated the activity at start. Launching again after setup.")
        time.sleep(4)


def create_hero(prefix, *, mark_settings=False):
    for number in [1, 2, 3]:
        frame = screen(f"{prefix}-creator-{number}", lambda f: f.creation(number), 140)
        tap(frame, frame.next)
        if number == 3:
            # Let the first city draw finish on the cold software GPU before
            # making repeated synchronous copies of the framebuffer.
            time.sleep(16)
    city = screen(prefix+"-city", Frame.city)
    # Bind a passive and force a cold start on both builds.
    tap(city, city.skill_book)
    paths = screen(prefix+"-paths", Frame.paths)
    tap(paths, paths.first_path)
    selected = screen(prefix+"-selected-path", Frame.trait_tab)
    tap(selected, selected.passives)
    book = screen(prefix+"-passives", Frame.passive_book)
    tap(book, book.first_trait)
    saved = screen(prefix+"-bound-trait", Frame.trait_set)
    tap(saved, saved.close_skills)
    city = screen(prefix+"-after-trait", Frame.city)
    if mark_settings:
        # Leave a non-default, hero-specific preference in the old APK.
        tap(city, (city.width - 57, 51))
        pause = screen(prefix+"-pause", Frame.pause)
        tap(pause, (pause.cx - 128, pause.cy + 84))
        moderate = screen(prefix+"-moderate", lambda f: display_settings(f, True))
        switch_shadows_off(moderate, prefix+"-")
    time.sleep(2)
    adb("shell", "am", "force-stop", package)


def inheritance(f):
    # Eight inset card backgrounds, bottom-left Back, no gold header action.
    corners = [f.rgb(f.cx+dx+201, f.cy+dy+26)
               for dx in (-299, 299) for dy in (-182, -62, 58, 178)]
    return (f.bronze_tab((f.cx-463, f.cy+291)) and
            not f.button((f.cx-27, f.cy-288), 224) and
            all(10 < r < 55 and 22 < g < 58 and 24 < b < 64 for r, g, b in corners))


def class_trials(f):
    # Skills, Evolution and Back above the five trial tiers. A fresh hero
    # should not have the gold Start button for the first level-20 match.
    return (all(f.bronze_tab((f.cx+dx, f.cy-289)) for dx in (-11, 243, 496)) and
            f.bronze_tab((f.cx-463, f.cy+293)) and
            not f.button((f.cx+451, f.cy+293), 311))


def campaign(f, accepted=False):
    # The first of the four route diamonds is hollow at the meeting and
    # jade after accepting. Sample its centre, clear of the antialiased rim.
    if not f.journal():
        return False
    r, g, b = f.rgb(f.map_left + 48, f.cy - 155)
    completed = g > 155 and b > 140 and g > r + 25
    return completed == accepted and f.bronze_tab(campaign_back(f))


def campaign_back(f):
    width = min(f.width - 84, 1340)
    return f.map_left + round(width * .32) / 2, f.cy + 274


def guard_dialogue(f):
    # Campaign offer above the conversation and a separate Open World choice.
    return f.city_dialogue(True)


def shadow_control(f):
    return f.cx - 120, f.cy + 56


def display_settings(f, enabled):
    # Back and Touch controls stay gold independent of the graphics preset.
    # Inspect the selected value, not the device-dependent adaptive tier.
    return (f.button((f.cx + 440, f.cy + 292), 230)
            and f.button((f.cx + 451, f.cy + 169), 182)
            and f.bronze_tab((f.cx - 120, f.cy - 170))
            and f.button(shadow_control(f), 182) == enabled)


def shadow_difference(a, b):
    # Moderate and full are both gold. Wait for the label to change.
    x, y = shadow_control(a)
    return sum(abs(a.rgb(x+i,y+j)[0] - b.rgb(x+i,y+j)[0]) > 44
               for i in range(-66,67,2) for j in range(-11,12,2))


def shadows_disabled(f):
    return display_settings(f, False) and f.bronze_tab(shadow_control(f))


def switch_shadows_off(moderate, prefix=""):
    tap(moderate, shadow_control(moderate))
    full = screen(prefix+"shadows-full", lambda f: display_settings(f, True)
                  and shadow_difference(f, moderate) > 40)
    tap(full, shadow_control(full))
    return screen(prefix+"shadows-off", shadows_disabled)


def check_settings(world, *, retained):
    tap(world, (world.width - 57, 51))
    pause = screen("pause", Frame.pause)
    tap(pause, (pause.cx+181, pause.cy-123))
    def sound_menu(f):
        return f.button((f.cx+173, f.cy+218), 298) and f.bronze_tab((f.cx-173, f.cy+218))
    voices = screen("speech-settings", sound_menu)
    tap(voices, (voices.cx+173, voices.cy+218))
    def has_subtitle(f):
        # The recorded line appears under the TTS availability hint. Wait for
        # actual rendering, even on a slow virtual GPU with no system voice.
        return sound_menu(f) and sum(
            min(f.rgb(f.cx+x, f.cy+y)[:3]) > 108
            for x in range(-320, 321, 4) for y in range(118, 136, 3)
        ) > 15
    player = screen("preview-playing", has_subtitle)
    tap(player, (player.cx-173, player.cy+218))
    pause = screen("pause-after-speech", Frame.pause)
    tap(pause, (pause.cx - 128, pause.cy + 84))
    if retained:
        off = screen("updated-shadows-retained", shadows_disabled)
        print("PASS Android retained previous hero's disabled shadows after update")
        tap(off, shadow_control(off))
    settings = screen("shadows-migrated", lambda f: display_settings(f, True))
    disabled = switch_shadows_off(settings)
    tap(disabled, shadow_control(disabled))
    moderate = screen("shadows-moderate", lambda f: display_settings(f, True) and shadow_difference(f, settings) <= 12)
    # Compare the label for each choice, independent of dynamic resolution.
    def preset_diff(a, b):
        x, y = a.cx - 120, a.cy - 170
        return sum(abs(a.rgb(x+i,y+j)[0] - b.rgb(x+i,y+j)[0]) > 44
                   for i in range(-68,69,2) for j in range(-11,12,2))
    current = moderate
    seen = [current]
    for quality in ["high", "ultra", "retro", "medium"]:
        tap(current, (current.cx - 120, current.cy - 170))
        current = screen("quality-"+quality, lambda f: display_settings(f, True)
                         and preset_diff(f, current) > 30 and shadow_difference(f, moderate) <= 12, 100)
        if quality == "medium":
            assert preset_diff(current, moderate) < 15
        else:
            assert all(preset_diff(current, past) > 30 for past in seen)
            seen.append(current)
    print("PASS four distinct graphics presets, independent moderate shadows")
    tap(current, (current.cx + 440, current.cy + 292))
    screen("pause-after-shadows", Frame.pause)
    print("PASS Android display settings: speech subtitle, shadows moderate -> full -> disabled -> moderate")


def run():
    assert adb("shell", "getprop", "ro.kernel.qemu") == "1"
    # Match the boot framebuffer. A cold software GPU can time out
    # compiling the previous release's city shaders at a larger size.
    compact = isolated or "--compact" in sys.argv
    adb("shell", "wm", "size", "360x640" if compact else "540x960")
    adb("shell", "wm", "density", "140" if compact else "200")
    print("Test display", adb("shell", "wm", "size"), adb("shell", "wm", "density"))
    adb("shell", "wm", "dismiss-keyguard")
    # Confirm the system's first-use hint on this disposable AVD. It covers the hero selector.
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    # Launcher3 can stay portrait even on a rotated phone. Let the landscape
    # activity choose its own orientation. Wait only for boot and window setup.
    adb("shell", "settings", "put", "system", "accelerometer_rotation", "0")
    adb("shell", "settings", "put", "system", "user_rotation", "1")
    adb("shell", "am", "start", "-W", "-a", "android.settings.SETTINGS")
    time.sleep(12)
    adb("shell", "svc", "wifi", "disable")
    adb("shell", "svc", "data", "disable")
    adb("shell", "cmd", "connectivity", "airplane-mode", "enable")
    assert adb("shell", "settings", "get", "global", "airplane_mode_on") == "1"
    print("Offline AVD, Wi-Fi and cellular disabled")
    adb("logcat", "-c")
    trial33 = "--trial33" in sys.argv
    previous = install_and_launch("previous.apk", 40 if trial33 else 39)
    retained = previous >= 36  # DR28 is the first profile format kept going forward.
    create_hero("previous", mark_settings=retained)
    # Install in place. Only the 0.27 -> 0.28 transition retires the old roster.
    current = install_and_launch("game.apk", 41 if trial33 else 40)
    fresh_start = previous < 36 <= current
    if fresh_start:
        create_hero("fresh")
        launch()
        print("PASS Android fresh start after in-place upgrade", previous, "->", current)

    def resume(f):
        return min(round(f.width * .27), 470), f.cy + 154

    def continue_hero(prefix):
        title = screen(prefix+"-continue", lambda f: f.button(resume(f), 352) and
                       f.button((f.width - 229, f.height - 226), 346), 140)
        tap(title, resume(title))
        return screen(prefix+"-city", Frame.city)

    city = continue_hero("updated")
    if "--settings" in sys.argv:
        tap(city, city.wild)
        check_settings(screen("open-world", Frame.roam, 150), retained=retained)
        assert adb("shell", "pidof", package)
        print("PASS Android 14: post-update profile, speech preview & graphics controls")
        return
    # Open the watch through the clock in town and verify the two column layout.
    def watch_panel(f):
        return (f.bronze_tab((f.cx+408, f.cy-262))
                and f.bronze_tab((f.cx-263, f.cy+146))
                and f.bronze_tab((f.cx+259, f.cy+146)))
    tap(city, (city.width - 825, 53))
    watch = screen("watch", watch_panel)
    tap(watch, (watch.cx+408, watch.cy-262))
    city = screen("after-watch", Frame.city)
    # Check touch targets on mobile independently of Godot test scripts.
    # The centered cards use virtual canvas coordinates for wide screens.
    def chronicles(f):
        return f.button((f.cx+242, f.cy+292), 271)

    def hub(f):
        # Two jade and amber plate interiors, no gold call to action.
        colors = [f.rgb(f.cx-270, f.cy+dy) for dy in (-97, 69, 235)]
        return (not chronicles(f) and not f.city() and
                all(10 < r < 55 and 18 < g < 58 and 21 < b < 64 for r,g,b in colors)
                and f.bronze_tab((f.cx+486, f.cy+290)))

    tap(city, (city.width-153, 401))
    log = screen("adventures", chronicles)
    tap(log, (log.cx+242, log.cy+292))
    menu = screen("chronicles", hub)
    tap(menu, (menu.cx+307, menu.cy-164))
    expeditions = screen("expeditions", lambda f: f.button((f.cx+413, f.cy+292), 376))
    tap(expeditions, (expeditions.cx-479, expeditions.cy+292))
    menu = screen("chronicles-return", hub)
    tap(menu, (menu.cx+486, menu.cy+290))
    log = screen("adventures-return", chronicles)
    tap(log, (log.cx+498, log.cy+292))
    city = screen("after-chronicles", Frame.city)
    tap(city, city.tracker)
    tracker = screen("city-journal", lambda f: f.tracker_tab(1) and
                     f.button((f.cx-27, f.cy-288), 224))
    tap(tracker, (tracker.cx-27, tracker.cy-288))
    heirs = screen("inheritance", inheritance)
    tap(heirs, (heirs.cx+299, heirs.cy+58))
    trials = screen("class-trials", class_trials)
    tap(trials, (trials.cx+496, trials.cy-289))
    heirs = screen("inheritance-return", inheritance)
    tap(heirs, (heirs.cx-463, heirs.cy+291))
    tracker = screen("return-to-journal", lambda f: f.tracker_tab(1))
    tap(tracker, tracker.saga)
    track_story = screen("saga-journal", lambda f: f.tracker_tab(0))
    tap(track_story, track_story.close_tracker)
    city = screen("after-journal", Frame.city)
    tap(city, city.skill_book)
    selected = screen("updated-path", Frame.trait_tab)
    tap(selected, selected.passives)
    saved = screen("updated-passive", Frame.trait_set)
    if retained:
        print("PASS Android retained DR28 hero, path and bound passive", previous, "->", current)
    tap(saved, saved.kits)
    kits = screen("kit-selector", lambda f: f.kit_page(0))
    tap(kits, kits.enable_second)
    second = screen("second-active", lambda f: f.kit_page(1))
    tap(second, second.close_skills)
    city = screen("city-after-skills", Frame.city)
    # The starter profile has a single piece of wood. Craft one pine infusion
    # and verify that the recipe becomes unavailable after the wood is spent.
    tap(city, city.backpack)
    bag = screen("bag", Frame.bag_open)
    tap(bag, bag.open_crafting)
    craft = screen("craft", Frame.can_make)
    tap(craft, craft.make)
    made = screen("made", lambda f: not f.can_make() and not f.city())
    tap(made, made.back_to_bag)
    bag = screen("bag-return", Frame.bag_open)
    tap(bag, bag.close_bag)
    city = screen("city-return", Frame.city)
    # Walk to the guard in the city. The journal must not start a fight.
    tap(city, city.campaign)
    route = screen("campaign-meeting", campaign)
    tap(route, route.begin)
    screen("campaign-walk", lambda f: f.city() or guard_dialogue(f))
    guard = screen("campaign-guard", guard_dialogue)
    if trial33:
        assert guard.guard_offer[1] == 58
        tap(guard, (guard.cx - 309, guard.height - 166))
        lamp = screen("lamp", guard_dialogue)
        tap(lamp, (lamp.cx, lamp.height - 166))
        guard = screen("pipe", Frame.eight_beats)
        print("PASS Android 14 gate and eighth beat")
    tap(guard, guard.guard_offer)
    offer = screen("campaign-offer", campaign)
    tap(offer, offer.begin)
    screen("campaign-accepted", Frame.city)
    # The meeting should stay complete after a cold launch without a
    # forced arena entry or a second conversation.
    adb("shell", "am", "force-stop", package)
    launch()
    city = continue_hero("restart")
    tap(city, city.campaign)
    road = screen("campaign-road", lambda f: campaign(f, accepted=True))
    tap(road, campaign_back(road))
    city = screen("campaign-return", Frame.city)
    tap(city, city.wild)
    world = screen("open-world", Frame.roam, 150)
    tap(world, world.radar)
    chart = screen("world-map", Frame.chart)
    tap(chart, chart.dungeons)
    entrances = screen("dungeon-routes", Frame.entrances)
    tap(entrances, entrances.close_dungeons)
    chart = screen("back-to-map", Frame.chart)
    if current >= 36:
        tap(chart, chart.wander)
        trail = screen("on-foot", lambda f: f.button(f.camp, 450, 18) and not f.chart())
        tap(trail, trail.back_to_chart)
        chart = screen("from-wander", Frame.chart)
        tap(chart, chart.close_chart28)
    else:
        tap(chart, chart.close_chart)
    world = screen("back-in-world", Frame.roam)
    (output / "memory-at-map.txt").write_text(adb("shell", "dumpsys", "meminfo", package))
    check_settings(world, retained=retained)
    assert adb("shell", "pidof", package)
    policy = "new hero and passive after restart" if fresh_start else "retained hero and passive after update and restart"
    print(f"PASS Android 14: update {previous} -> {current}, {policy}, watch, chronicles, expeditions, journal, inheritance, class trials, kit switch, city, bag, crafting, campaign walk, guard, accepted quest after restart, open world, world map, return, pause")


if __name__ == "__main__":
    try:
        run()
    finally:
        log = adb("logcat", "-d", "-v", "brief", "Godot:V", "godot:V", "AndroidRuntime:E", "libc:F", "*:S")
        (output / "runtime.txt").write_text(log)
        print(log[-2000:])
        activity = adb("logcat", "-d", "-v", "brief", "ActivityTaskManager:I", "ActivityManager:I", "*:S")
        events = adb("logcat", "-b", "events", "-d", "-v", "brief", "am_anr:I", "*:S")
        (output / "activity.txt").write_text(activity + "\n" + events)
        if "ANR in " + package in activity or any(package in line and "am_anr" in line for line in events.splitlines()):
            raise RuntimeError("Android reported an ANR for " + package)
    if any(s in log for s in ("SCRIPT ERROR", "SHADER ERROR", "Program linking failed", "FATAL EXCEPTION", "Fatal signal")):
        raise RuntimeError("Runtime error in Android log")
