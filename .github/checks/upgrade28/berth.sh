#!/usr/bin/env bash
# Run with Godot 4.8 and a checkout of feature/drumir-0.28 at 3ab5265.
set -euo pipefail
new=$(cd "$(dirname "$0")/../../.." && pwd)
old=$(cd "${1:?expected source directory of 0.28.0-dev5}" && pwd)
grep -Fxq 'config/version="0.28.0-dev5"' "$old/drumir-src/project.godot"
grep -Eq '^config/version="0\.28\.' "$new/drumir-src/project.godot"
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
for version in dev5 dev6; do
  source_dir=$new
  if [[ "$version" == dev5 ]]; then source_dir=$old; fi
  cp -R "$source_dir/drumir-src" "$stage/$version"
  run_godot "$stage/$version" "import-$version" --import
done
for phase in dev5 dev6 restart; do
  project=dev6
  if [[ "$phase" == dev5 ]]; then project=dev5; fi
  run_godot "$stage/$project" "$phase" --script "$new/.github/checks/upgrade28/berth.gd" -- "$phase"
  grep -E "^BERTH_UPGRADE $phase .* failures \\[\\]" "$stage/$phase.log"
done
