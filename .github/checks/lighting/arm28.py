"""Pair the two live casts on viewpoint, lighting, simulation time and aim."""
import argparse
import csv
import itertools
import json
import math
from pathlib import Path

KEYS = {
    f"{race}-{tick}-{view}"
    for race, tick, view in itertools.product(
        ("human", "elf", "dwarf"), (101, 107, 111, 126), ("side", "front", "game")
    )
}


def read(folder, headless):
    rows = {}
    log = (folder / "metrics.txt").read_text(encoding="utf-8").splitlines()
    assert "MOVES28 mage 36 frames, 0 errors" in log
    for line in log:
        assert not line.startswith(("SCRIPT ERROR:", "SHADER ERROR:", "ERROR:")), line
        if not line.startswith("ARMVIEW "):
            continue
        _, key, raw = line.split(" ", 2)
        assert key not in rows and key in KEYS, key
        settings, pose = json.loads(raw)
        assert settings[-2:] == [3, 2] and len(settings) == 8, key
        assert len(pose) == 7 and all(map(math.isfinite, pose[:6])), key
        assert pose[6] is (int(key.split("-")[1]) >= 111), key
        rows[key] = settings, pose
        if not headless:
            image = (folder / f"{key}.webp").read_bytes()
            assert image[:4] == b"RIFF" and image[8:12] == b"WEBP", key
            assert len(image) == int.from_bytes(image[4:8], "little") + 8, key
    assert set(rows) == KEYS, KEYS - set(rows)
    return rows


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("--headless", action="store_true")
    args = parser.parse_args()
    before, after = [read(args.root / name, args.headless) for name in ("before", "after")]
    with (args.root / "comparison.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(("frame", "revision", "elbow_drop_m", "wrist_drop_m",
                         "arm_deg", "elbow_deg", "staff_z", "phase", "released"))
        for key in sorted(KEYS):
            setup, old = before[key]
            other, new = after[key]
            assert setup == other, (key, "lighting or camera mismatch", setup, other)
            assert old[5:] == new[5:] and abs(old[4] - new[4]) < .0001, (key, "timing or aim")
            if key.split("-")[1] in ("107", "111"):
                assert new[0] > old[0] + .10 and abs(new[1]) < .08, (key, old, new)
            if "-111-" in key:
                assert new[4] < -.95, (key, "release direction")
            writer.writerow((key, "before", *old))
            writer.writerow((key, "after", *new))
    print(f"ARM28 {len(KEYS)} matching pairs")


if __name__ == "__main__":
    main()
