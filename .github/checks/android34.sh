set -eu
pkg=io.github.emptyfoxs.drumir.dev1
mkdir -p smoke
trap 'adb logcat -d > smoke/logcat.txt' EXIT
adb install "$RUNNER_TEMP/Drumir-0.34-DEV1.apk"
adb logcat -c
adb shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1
await_scene() {
  for i in $(seq 1 90); do
    adb logcat -d > smoke/current.log
    if grep -F "$1" smoke/current.log; then return; fi
    sleep 2
  done
  tail -100 smoke/current.log
  exit 1
}
await_scene DEV34_READY
sleep 5
adb exec-out screencap -p > smoke/arrival.png
adb shell input tap 538 324
await_scene DEV34_FIGHT
sleep 4
adb exec-out screencap -p > smoke/battle.png
adb shell dumpsys meminfo "$pkg" > smoke/memory.txt
adb shell input swipe 97 268 96 184 1500
sleep 3
adb exec-out screencap -p > smoke/guard.png
adb shell pidof "$pkg"
adb logcat -d -s godot > smoke/game.log
if grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR:|FATAL EXCEPTION' smoke/game.log; then exit 1; fi
