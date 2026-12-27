#!/usr/bin/env bash
# Run with Godot 4.8 and the directory containing drumir-src from drumir-0.27.0.
set -euo pipefail
new=$(cd "$(dirname "$0")/../../.." && pwd)
old=$(cd "${1:?expected source directory of 0.27.0}" && pwd)
grep -Fxq 'config/version="0.27.0"' "$old/drumir-src/project.godot"
grep -Eq '^config/version="0\.28\.' "$new/drumir-src/project.godot"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
export DRUMIR_QA_27="$stage"
export XDG_DATA_HOME="$stage/data" XDG_CONFIG_HOME="$stage/config" XDG_CACHE_HOME="$stage/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
run_godot() {
  local project=$1 log=$2
  shift 2
  timeout 240 godot --headless --path "$project/drumir-src" "$@" > "$stage/$log" 2>&1 || { cat "$stage/$log"; return 1; }
  if grep -Eq 'SCRIPT ERROR:|SHADER ERROR:|^ERROR:|ObjectDB instances leaked' "$stage/$log"; then
    tail -n 60 "$stage/$log"
    return 1
  fi
}
run_godot "$old" import27 --import
run_godot "$new" import28 --import
run_godot "$old" council --script "$new/.github/tests/drumir/name27.gd"
grep '^NAME27 .* 0 failures' "$stage/council"
for scenario in first second preview; do
  export DRUMIR_QA_CASE="$scenario" XDG_DATA_HOME="$stage/$scenario"
  mkdir -p "$XDG_DATA_HOME"
  run_godot "$new" "upgrade-$scenario" --verbose --script "$new/.github/checks/upgrade28/migrate28.gd"
  grep -E '^UPGRADE27_28 .* failures \[\]' "$stage/upgrade-$scenario"
done
