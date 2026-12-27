"""Check every paired shot from the spring and the landing, including both films."""
import argparse
import json
from pathlib import Path

ROLES = ("domna", "stesha", "lenka", "nina")
VIEWS = ("portrait", "work", "pair")
MOVIES = ("thread", "shore")
FRAMES = 180


def read(root, sample, take, headless):
    movie = take in MOVIES
    folder = root / (f"kin12-{take}-{sample}" if movie else f"kin12-{sample}")
    log = folder / ("crossing.txt" if movie else "metrics.txt")
    if headless and not movie and not log.exists():
        log = root / f"kin12-views-{sample}" / "crossing.txt"
    keys = ([f"{k:04}" for k in range(FRAMES)] if movie else
            [f"{role}-{view}" for role in ROLES for view in VIEWS])
    frames = {}
    reports = []
    ticks = []
    for line in log.read_text(encoding="utf-8").splitlines():
        assert not line.startswith(("ERROR:", "SCRIPT ERROR:", "SHADER ERROR:")), (log, line)
        if line.startswith("KIN12 "):
            reports.append(line)
        if not line.startswith("PAIR28 "):
            continue
        _, key, raw = line.split(" ", 2)
        assert key not in frames, (log, key, "duplicate")
        row = json.loads(raw)
        assert isinstance(row, list) and len(row) == 11, (log, key, "shape")
        assert row[-3:-1] == [3, 2] and row[-1] is False, (log, key, "render settings")
        assert 0 < row[2] < 180 and row[3] > 0 and row[5] > 0 and row[6] > 0, (log, key, "camera or light")
        assert isinstance(row[7], list) and len(row[7]) == 9, (log, key, "scene")
        film, tick, _, _, promise, answer, _, _, _ = row[7]
        assert film == (take if movie else ""), (log, key, "wrong take")
        if movie:
            ticks.append(tick)
        elif key.startswith("lenka-"):
            assert answer == 1, (log, key, "shirt")
        elif key.startswith("nina-"):
            assert answer == 2, (log, key, "swallows")
        elif key == "stesha-pair":
            assert promise == 2, (log, key, "invitation")
        elif key == "domna-pair":
            assert promise == 1, (log, key, "thread")
        # Keep true, false and numeric values distinct in the comparison.
        frames[key] = json.dumps(row, sort_keys=True, allow_nan=False)
    assert reports == [f"KIN12 {len(keys)} errors 0"], (log, reports)
    assert set(frames) == set(keys), (log, "missing or unexpected frames", set(frames) ^ set(keys))
    if movie:
        assert list(frames) == keys, (log, "frame order")
        assert all(a < b for a, b in zip(ticks, ticks[1:])), (log, "animation clock")
    if not headless:
        if movie:
            assert (folder / f"{take}.mp4").stat().st_size > 0
        else:
            assert {p.stem for p in folder.glob("*.png") if p.stat().st_size > 0} == set(keys)
    return frames


def verify(root, headless=False):
    count = 0
    for take in ("views", *MOVIES):
        before = read(root, "before", take, headless)
        after = read(root, "after", take, headless)
        for key, frame in before.items():
            assert frame == after[key], (take, key, "camera, light, timing or world state changed")
        count += len(before)
        print(f"{take} {len(before)} matching pairs")
    print(f"Compared all {count} pairs across dev11 and dev12")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("--headless", action="store_true")
    args = parser.parse_args()
    verify(args.root, args.headless)
