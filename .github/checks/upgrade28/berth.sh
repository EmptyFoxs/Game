#!/usr/bin/env bash
# Godot 4.8 and a checkout of dev5 (3ab5265), dev6 (9d3e5be), dev7 (59bc81e), dev8 (f7692a8) or dev9 (2544f2c).
set -euo pipefail
new=$(cd "$(dirname "$0")/../../.." && pwd)
old=$(cd "${1:?expected source directory of 0.28 dev5, dev6, dev7, dev8 or dev9}" && pwd)
grep -Eq '^config/version="0\.28\.0-dev[56789]"$' "$old/drumir-src/project.godot"
previous=$(sed -n 's/^config\/version="0\.28\.0-\(dev[56789]\)"$/\1/p' "$old/drumir-src/project.godot")
grep -Fxq 'config/version="0.28.0-dev10"' "$new/drumir-src/project.godot"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
export DRUMIR_QA_BERTH="$stage"
export XDG_DATA_HOME="$stage/data" XDG_CONFIG_HOME="$stage/config" XDG_CACHE_HOME="$stage/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
run_godot() {
  local project=$1 log="$stage/$2.log"
  shift 2
  timeout 240 godot --headless --fixed-fps 60 --path "$project" "$@" > "$log" 2>&1 || { tail -n 60 "$log"; return 1; }
  if grep -Eq 'SCRIPT ERROR:|SHADER ERROR:|^ERROR:|ObjectDB instances leaked' "$log"; then
    tail -n 60 "$log"
    return 1
  fi
}
# Separate projects, one real user directory, three independent processes.
for version in "$previous" dev10; do
  source_dir=$new
  if [[ "$version" == "$previous" ]]; then source_dir=$old; fi
  cp -R "$source_dir/drumir-src" "$stage/$version"
  run_godot "$stage/$version" "import-$version" --import
done
for phase in "$previous" dev10 restart; do
  project=dev10
  if [[ "$phase" == "$previous" ]]; then project="$previous"; fi
  run_godot "$stage/$project" "$phase" --script "$new/.github/checks/upgrade28/berth.gd" -- "$phase"
  grep -E "^BERTH_UPGRADE $phase .* failures \\[\\]" "$stage/$phase.log"
done
