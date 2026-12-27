#!/usr/bin/env bash
# Use a copy so Godot never rewrites another checkout's import metadata.
set -euo pipefail
new=$(cd "$(dirname "$0")/../../.." && pwd)
old=$(cd "${1:?expected source directory of dev3 or dev4}" && pwd)
version=$(sed -n 's/^config\/version="0\.28\.0-dev\([34]\)"$/\1/p' "$old/drumir-src/project.godot")
[[ $version == 3 || $version == 4 ]]
grep -Eq '^config/version="0\.28\.' "$new/drumir-src/project.godot"
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export DRUMIR_TEST_DIR="$temp"
export XDG_DATA_HOME="$temp/data" XDG_CONFIG_HOME="$temp/config" XDG_CACHE_HOME="$temp/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
touch "$temp/.early-saves"
run() {
  local project=$1 log="$temp/$2.log"
  shift 2
  timeout 240 godot --headless --path "$project" --fixed-fps 60 "$@" > "$log" 2>&1 || { tail -n 40 "$log"; return 1; }
  if grep -Eq 'SCRIPT ERROR|SHADER ERROR|^ERROR:|^FAIL |ObjectDB instances leaked' "$log"; then
    tail -n 40 "$log"
    return 1
  fi
}
cp -R "$old/drumir-src" "$temp/old"
cp -R "$new/drumir-src" "$temp/new"
for which in old new; do run "$temp/$which" "import-$which" --import; done
for phase in create reload restart; do
  which=new
  if [[ $phase == create ]]; then which=old; fi
  run "$temp/$which" "$phase" --script "$new/.github/checks/upgrade28/early.gd" -- "$phase" "$version"
  grep -E "^EARLY $version $phase .* failures 0$" "$temp/$phase.log"
done
