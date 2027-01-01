#!/usr/bin/env bash
# Build the standalone test in an empty staging directory, outside the live site.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
out=$(mktemp -d)
echo "DEV66 web output $out"
mkdir "$out/output"
cd "$out"
cp "$here"/{README.txt,serve.py} output/
cp "$here"/launch.in .
cp "$repo"/docs/drumir-0.34/DEV3-cover.webp output/ford.webp
cp "$repo"/drumir/index.{wasm,js,icon.png,audio.worklet.js,audio.position.worklet.js} output/
godot --headless --path "$repo/drumir-src" --import > import.log 2>&1
godot --headless --path "$repo/drumir-src" --export-pack Web "$out/output/index.pck" > export.log 2>&1
if grep -E '^ERROR:|SCRIPT ERROR:|SHADER ERROR:' import.log export.log; then exit 1; fi
python3 "$here/make.py" single zip
unzip -tq Drumir-0.34-DEV66-Web.zip
sha256sum Drumir-0.34-DEV66*

# Preserve the fixed output paths consumed by the existing Web34 runner.
# Keep a single set of bytes. The page, project and hashes identify DEV66.
echo "DEV55 web output $out"
ln Drumir-0.34-DEV66.html Drumir-0.34-DEV55.html
ln Drumir-0.34-DEV66-Web.zip Drumir-0.34-DEV55-Web.zip
