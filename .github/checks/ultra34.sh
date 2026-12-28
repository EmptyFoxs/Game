# Use the verified APK without modifying local preferences or forcing a
# profile via a test flag. The x86 emulator always starts on Medium.
set -eu
pkg=io.github.emptyfoxs.drumir.dev2
source .github/checks/android34.sh
tap_view() {
  adb shell input tap "$1" "$2"
  sleep "$3"
  adb shell pidof "$pkg"
  adb exec-out screencap -p > "smoke/$4.png"
}
tap_view 611 25 7 replay
tap_view 576 29 8 retro
tap_view 576 29 20 ultra
tap_view 368 29 4 settings
tap_view 563 76 8 moderate
tap_view 563 76 9 shadows
tap_view 368 29 4 close
tap_view 99 324 6 guardian
tap_view 99 324 6 gnoll
tap_view 99 324 6 wheel
tap_view 99 324 6 trail
tap_view 475 29 8 rain
tap_view 475 29 8 dusk
tap_view 475 29 8 clear
tap_view 539 323 6 attack
await_scene "DEV34_FIGHT 2 0 3"
adb shell input tap 510 301
adb shell input tap 581 300
await_scene DEV34_20S
adb exec-out screencap -p > smoke/after20.png
adb shell dumpsys meminfo "$pkg" > smoke/after20.txt
adb logcat -d -s godot > smoke/game.log
adb shell pidof "$pkg"
