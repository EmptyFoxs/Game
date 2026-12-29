set -eu
edition=DEV3
if [[ -f "$RUNNER_TEMP/Drumir-0.34-DEV4.apk" ]]; then edition=DEV4; fi
if [[ -f "$RUNNER_TEMP/Drumir-0.34-DEV2.apk" ]]; then edition=DEV2; fi
pkg=io.github.emptyfoxs.drumir.${edition,,}
mkdir -p smoke
trap 'adb logcat -d > smoke/logcat.txt' EXIT
adb shell wm dismiss-keyguard
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
adb shell am start -W -a android.settings.SETTINGS
sleep 12
adb shell svc wifi disable
adb shell svc data disable
adb shell cmd connectivity airplane-mode enable
adb shell settings get global airplane_mode_on | grep -q 1
adb install "$RUNNER_TEMP/Drumir-0.34-$edition.apk"
adb logcat -c
launch() {
  adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -n "$pkg/com.godot.game.GodotAppLauncher"
  sleep 6
}
launch
if ! adb shell pidof "$pkg"; then
  adb logcat -d > smoke/setup.log
  grep -F 'OnGodotTerminating' smoke/setup.log
  if grep -E 'FATAL EXCEPTION|Fatal signal|SCRIPT ERROR|SHADER ERROR' smoke/setup.log; then exit 1; fi
  sleep 4
  launch
fi
adb shell pidof "$pkg"
await_scene() {
  for i in $(seq 1 90); do
    adb logcat -d > smoke/current.log
    if grep -E "ANR in $pkg|FATAL EXCEPTION|Fatal signal|SCRIPT ERROR|SHADER ERROR" smoke/current.log; then exit 1; fi
  if grep -F "$1" smoke/current.log; then return; fi
    sleep 2
  done
  tail -100 smoke/current.log
  exit 1
}
await_scene DEV34_READY
sleep 10
adb exec-out screencap -p > smoke/arrival.png
for attempt in $(seq 1 4); do
  adb shell input tap 538 324
  sleep 8
  if adb logcat -d | grep -F 'DEV34_FIGHT'; then break; fi
done
await_scene DEV34_FIGHT
sleep 4
adb exec-out screencap -p > smoke/battle.png
adb shell dumpsys meminfo "$pkg" > smoke/memory.txt
adb shell input swipe 97 268 96 184 1500
await_scene DEV34_ACTIVE
adb exec-out screencap -p > smoke/guard.png
adb shell pidof "$pkg"
adb logcat -d -s godot > smoke/game.log
if grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR:|FATAL EXCEPTION' smoke/game.log; then exit 1; fi
