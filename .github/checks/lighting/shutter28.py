"""Compare fixed views and the same walk under each version's actual camera."""
import argparse
import json
from pathlib import Path

ROLES = ("quiet", "sail", "copper")
VIEWS = ("yard", "room", "bench", "forge")
FRAMES = 240


def read(root, sample, movie, headless):
    prefix = "shutter28-entry-" if movie else "shutter28-"
    folder = root / (prefix + sample)
    log = folder / ("crossing.txt" if movie else "metrics.txt")
    lines = log.read_text(encoding="utf-8").splitlines()
    data = {"PAIR28": {}, "ROOF28": {}}
    for line in lines:
        assert not line.startswith(("ERROR:", "SCRIPT ERROR:", "SHADER ERROR:")), (log, line)
        if line.startswith(("PAIR28 ", "ROOF28 ")):
            tag, key, raw = line.split(" ", 2)
            assert key not in data[tag], (log, tag, key)
            data[tag][key] = json.loads(raw)
    frames, roof = data.values()
    keys = [f"{k:04}" for k in range(FRAMES)] if movie else [f"{r}-{v}" for r in ROLES for v in VIEWS]
    assert list(frames) == list(roof) == keys and f"SHUTTER28 {len(keys)} errors 0" in lines, log
    if not headless:
        if movie:
            assert (folder / "entry.mp4").stat().st_size > 0
        else:
            assert {p.stem for p in folder.glob("*.png") if p.stat().st_size > 0} == set(keys)
    for k in keys:
        row = frames[k]
        role, view, mark, shown, pos, _, day, _, _ = row[7]
        cut, visible, sign, inside, _ = roof[k]
        assert len(row) == 11 and row[-3:] == [3, 2, False] and row[3] > 0, (log, k)
        assert role == ROLES[mark] and day == 2 and shown == (view in ("yard", "room", "entry"))
        assert 0 <= cut <= 1 and visible == (cut < 1) and sign == (visible and mark != 0)
        assert inside == (abs(pos[0]) < 3.65 and abs(pos[1]) < 3.1)
        if not movie:
            assert k == f"{role}-{view}" and inside == (view != "yard") and cut == int(inside)
        else:
            assert role == "sail" and view == "entry" and row[2] == 32
    return frames, roof


def verify(root, headless=False):
    old, _ = read(root, "before", False, headless)
    new, _ = read(root, "after", False, headless)
    for key in old:
        assert old[key] == new[key], (key, "still camera, light or world changed")
    old, a = read(root, "before", True, headless)
    new, b = read(root, "after", True, headless)
    for key in old:
        # Fields 1 and 2 hold camera transform and lens. Keep the play
        # camera live, including any change in smoothing under the roof.
        assert old[key][0] == new[key][0] and old[key][3:] == new[key][3:], (key, "route or light")
    assert any(old[k][1] != new[k][1] for k in old), "unchanged play camera"
    for sample, roof in (("before", a), ("after", b)):
        cuts = [v[0] for v in roof.values()]
        assert cuts[0] == cuts[-1] == 0 and cuts[109] == 1
        assert cuts[:110] == sorted(cuts[:110]) and cuts[109:] == sorted(cuts[109:], reverse=True)
        delta = max(abs(x - y) for x, y in zip(cuts, cuts[1:]))
        if sample == "before":
            assert delta == 1 and set(cuts) == {0, 1}
        else:
            assert delta < 0.12 and len(set(cuts)) >= 12
        print(f"{sample} peak cut change {delta:.4f}, {sum(0 < x < 1 for x in cuts)} transition frames")
    print(f"Compared {len(VIEWS) * len(ROLES)} fixed views and {FRAMES} pairs of walking frames")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("--headless", action="store_true")
    args = parser.parse_args()
    verify(args.root, args.headless)
