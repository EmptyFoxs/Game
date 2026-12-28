#!/usr/bin/env python3
"""Stage only the current Web PCK with the installed 4.8 loader in a new scratch directory."""
from hashlib import sha256
import json
import re
from pathlib import Path
from shutil import copyfile
import sys

pck, site = map(Path, sys.argv[1:3])
src = Path("drumir")
version = sys.argv[3] if len(sys.argv) == 4 else "0.29.0"
site.mkdir()
(site / "packs").mkdir()
for f in [*src.glob("index.*"), src / "cover.webp", src / "map.png"]:
    if f.name != "index.pck":
        copyfile(f, site / f.name)
if (site / "index.wasm").stat().st_size != 32012415:
    raise SystemExit("Expected the 0.28 Web engine")

files = (src / "files.js").read_text(encoding="utf-8")
launch = (src / "launch.js").read_text(encoding="utf-8")
prefix, payload = files.split("const drumirBuild = ", 1)
raw, tail = payload.split(";\n", 1)
old = json.loads(raw)["packs"]
installed = prefix.split("const drumirVersion = '", 1)[-1].split("';", 1)[0]
if re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", installed) is None:
    raise SystemExit("Unexpected loader version")

data = pck.read_bytes()
if not data.startswith(b"GDPC") or version.encode() not in data:
    raise SystemExit(f"Expected the fresh {version} PCK")
parts = []
unit = 4_500_000
for offset in range(0, len(data), unit):
    part = data[offset:offset+unit]
    (site / "packs" / f"{version}-{len(parts):02}").write_bytes(part)
    parts.append(sha256(part).hexdigest())
pack = dict(bytes=len(data), sha256=sha256(data).hexdigest(), parts=parts, reuse={})
for key in ("bytes", "sha256"):
    if launch.count(str(old[key])) != 1:
        raise SystemExit("Unexpected loader metadata")
    launch = launch.replace(str(old[key]), str(pack[key]))
manifest = prefix.replace(repr(installed), repr(version)) + "const drumirBuild = "
(site / "files.js").write_text(manifest + json.dumps({"packs": pack}) + ";\n" + tail, encoding="utf-8")
(site / "launch.js").write_text(launch, encoding="utf-8")
print("Web QA", version, len(parts), "fresh parts", pack["sha256"])
