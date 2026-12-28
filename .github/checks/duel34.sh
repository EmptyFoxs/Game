set -eu
pkg=io.github.emptyfoxs.drumir.dev1
# Install and start this exact binary under the original trial conditions.
# This script runs on the same fresh, network-disabled AVD as the smoke test.
source .github/checks/android34.sh
adb shell input tap 611 25
sleep 5
adb exec-out screencap -p > smoke/replay.png
adb shell input tap 538 324
await_scene "DEV34_FIGHT 2"
adb shell screenrecord --bit-rate 4000000 --time-limit 24 /sdcard/duel.mp4 &
movie=$!
for i in 1 2 3 4; do
  adb shell input tap 509 302
  sleep 2
  adb shell input tap 580 300
  sleep 2
done
wait "$movie" || echo 'Emulator screen recorder unavailable'
adb pull /sdcard/duel.mp4 smoke/duel.mp4 || echo 'No video returned'
await_scene DEV34_20S
adb exec-out screencap -p > smoke/after20.png
adb shell dumpsys meminfo "$pkg" > smoke/after20.txt
adb shell pidof "$pkg"
adb logcat -d -s godot > smoke/game.log
