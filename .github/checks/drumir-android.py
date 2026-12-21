"""Create a 0.15.0 hero and verify an in-place Android update and world entry."""
from pathlib import Path
import subprocess
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tests" / "drumir"))
from web import Frame

package = "io.github.emptyfoxs.drumir"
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
    installed = adb("install", "-r", apk, timeout=180)
    assert "Success" in installed, installed
    version = adb("shell", "pm", "list", "packages", "--show-versioncode", package)
    assert package in version and f"versionCode:{code}" in version, version
    print(version)
    time.sleep(6)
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


def run():
    assert adb("shell", "getprop", "ro.kernel.qemu") == "1"
    adb("shell", "wm", "size", "540x960")
    adb("shell", "wm", "density", "200")
    adb("shell", "wm", "dismiss-keyguard")
    # Confirm the system's first-use hint on this disposable AVD. It covers the hero selector.
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    # Launcher3 can stay portrait even on a rotated phone. Let the landscape
    # activity choose its own orientation. Wait only for boot and window setup.
    adb("shell", "settings", "put", "system", "accelerometer_rotation", "0")
    adb("shell", "settings", "put", "system", "user_rotation", "1")
    adb("shell", "am", "start", "-W", "-a", "android.settings.SETTINGS")
    time.sleep(12)
    adb("logcat", "-c")
    install_and_launch("previous.apk", 23)
    for number in [1, 2, 3]:
        frame = screen("creator-" + str(number), lambda f: f.creation(number))
        tap(frame, frame.next)
    screen("previous-city", Frame.city)
    time.sleep(2)
    adb("shell", "am", "force-stop", package)
    install_and_launch("game.apk", 24)

    def resume(f):
        return min(round(f.width * .27), 470), f.cy + 154

    # A fresh profile would show the first step of character creation.
    title = screen("update-continue", lambda f: f.button(resume(f), 352) and
                   f.button((f.width - 229, f.height - 226), 346), 140)
    tap(title, resume(title))
    city = screen("same-hero", Frame.city)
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
    tracker = screen("city-journal", lambda f: f.tracker_tab(1))
    tap(tracker, tracker.saga)
    track_story = screen("saga-journal", lambda f: f.tracker_tab(0))
    tap(track_story, track_story.close_tracker)
    city = screen("after-journal", Frame.city)
    tap(city, city.skill_book)
    path = screen("paths", Frame.paths)
    tap(path, path.first_path)
    selected = screen("selected-path", Frame.trait_tab)
    tap(selected, selected.passives)
    book = screen("passives", Frame.passive_book)
    tap(book, book.first_trait)
    saved = screen("first-passive", Frame.trait_set)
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
    tap(city, city.wild)
    world = screen("open-world", Frame.roam, 150)
    tap(world, world.radar)
    chart = screen("world-map", Frame.chart)
    tap(chart, chart.dungeons)
    entrances = screen("dungeon-routes", Frame.entrances)
    tap(entrances, entrances.close_dungeons)
    chart = screen("back-to-map", Frame.chart)
    tap(chart, chart.close_chart)
    world = screen("back-in-world", Frame.roam)
    tap(world, (world.width - 57, 51))
    screen("pause", Frame.pause)
    assert adb("shell", "pidof", package)
    print("PASS Android 14: signed update 0.15.0 -> 0.16.0, resume existing hero, chronicles, expeditions, journal, passive slots, kit switch, city, bag, crafting, open world, world map, return, pause")


if __name__ == "__main__":
    try:
        run()
    finally:
        log = adb("logcat", "-d", "-v", "brief", "Godot:V", "godot:V", "AndroidRuntime:E", "libc:F", "*:S")
        (output / "runtime.txt").write_text(log)
        print(log[-2000:])
        (output / "activity.txt").write_text(adb("logcat", "-d", "-v", "brief",
                                                "ActivityTaskManager:I", "ActivityManager:I", "*:S"))
    if any(s in log for s in ("SCRIPT ERROR", "SHADER ERROR", "Program linking failed", "FATAL EXCEPTION", "Fatal signal")):
        raise RuntimeError("Runtime error in Android log")
