"""Install the public release on an empty Android emulator and exercise its UI."""
from pathlib import Path
import subprocess
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tests" / "drumir"))
from web import Frame

package = "io.github.emptyfoxs.echo.gnolltest"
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


def run():
    assert adb("shell", "getprop", "ro.kernel.qemu") == "1"
    adb("shell", "wm", "size", "540x960")
    adb("shell", "wm", "density", "200")
    adb("shell", "wm", "dismiss-keyguard")
    # Confirm the system's first-use hint on this disposable AVD. It covers the hero selector.
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    # Finish rotation, size, and density changes before Godot creates its render surface.
    adb("shell", "wm", "user-rotation", "lock", "1")
    deadline = time.monotonic() + 40
    while time.monotonic() < deadline:
        shot = adb("exec-out", "screencap", "-p", binary=True)
        if shot.startswith(b"\x89PNG") and Frame(shot).image.size == (960, 540):
            break
        time.sleep(1)
    else:
        raise RuntimeError("The AVD did not switch to landscape")
    installed = adb("install", "-r", "game.apk", timeout=180)
    assert "Success" in installed, installed
    version = adb("shell", "pm", "list", "packages", "--show-versioncode", package)
    assert package in version and "versionCode:10" in version, version
    print(version)
    time.sleep(6)
    adb("logcat", "-c")
    print(adb("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN", "-c",
              "android.intent.category.LAUNCHER", "-n", package + "/com.godot.game.GodotAppLauncher"))
    for number in [1, 2, 3]:
        frame = screen("creator-" + str(number), lambda f: f.creation(number))
        tap(frame, frame.next)
    city = screen("city", Frame.city)
    tap(city, city.campaign)
    journal = screen("campaign", Frame.journal)
    tap(journal, journal.route_point(2))
    forge = screen("forge", lambda f: f.selected(2))
    tap(forge, forge.begin)
    fight = screen("battle", Frame.battle)
    tap(fight, (fight.width - 57, 51))
    screen("pause", Frame.pause)
    assert adb("shell", "pidof", package)
    print("PASS Android 14: install, character, city, forge, battle, pause")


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
