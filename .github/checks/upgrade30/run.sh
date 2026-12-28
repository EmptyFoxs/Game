#!/usr/bin/env bash
set -euo pipefail
current=$(cd "$(dirname "$0")/../../.." && pwd)
previous=$(cd "${1:?expected checkout of the previous release}" && pwd)
fixture=${2:-"$current/.github/checks/upgrade30/berth.gd"}
qa=$(mktemp -d)
trap 'rm -rf -- "$qa"' EXIT
export XDG_DATA_HOME="$qa/data" XDG_CONFIG_HOME="$qa/config" XDG_CACHE_HOME="$qa/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"

run_godot() {
  local project=$1
  shift
  timeout 150 godot --headless --fixed-fps 60 --path "$project" "$@" > "$qa/godot.log" 2>&1 || {
    tail -n 60 "$qa/godot.log"
    return 1
  }
  if grep -Eq '^ERROR:|SCRIPT ERROR:|SHADER ERROR:' "$qa/godot.log"; then
    tail -n 60 "$qa/godot.log"
    return 1
  fi
}

run_godot "$previous/drumir-src" --import
run_godot "$current/drumir-src" --import
for phase in seed direct transfer; do
  project=$current
  if [[ "$phase" == seed ]]; then project=$previous; fi
  run_godot "$project/drumir-src" --script "$fixture" -- "$phase"
  grep -F "PROFILE $phase" "$qa/godot.log"
done
