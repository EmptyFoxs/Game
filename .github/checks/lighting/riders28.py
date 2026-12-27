"""Check both the route and the live camera for every still and film frame."""
import json
import sys
from pathlib import Path

root = Path(sys.argv[1])
views = [f"{mount}-{pose}" for mount in ("horse", "stag")
         for pose in ("road", "turn", "hands", "rest", "climb", "slope")]
frames = [f"{n:04d}" for n in range(210)]


def read(shot, sample):
    folder = root / f"riders28-{shot}{sample}"
    path = folder / ("crossing.txt" if shot else "metrics.txt")
    rows = path.read_text().splitlines()
    pairs = {}
    for row in rows:
        if row.startswith("PAIR28 "):
            _, label, payload = row.split(" ", 2)
            assert label not in pairs, label
            pairs[label] = json.loads(payload)
    assert list(pairs) == (frames if shot else views), path
    gap = float(next(row for row in rows if row.startswith("FOOTHOLD28 ")).split()[1])
    if sample == "after":
        assert gap < 0.001, (path, gap)
    print(path.name, shot, sample, "planted hoof error (m)", gap)
    if not shot:
        assert sorted(p.stem for p in folder.glob("*.png")) == sorted(views)
    else:
        assert (folder / (shot[:-1] + ".mp4")).stat().st_size > 0
        line = next(row for row in rows if row.startswith("CROSS28 "))
        print(line)
        step = float(line.split()[-1])
        if sample == "before":
            assert step > 0.8, "did not reproduce the original jump"
        else:
            assert step < 0.2, "abrupt change of seat"
    return pairs


for take in ("", "horse-", "stag-"):
    old = read(take, "before")
    new = read(take, "after")
    for name in old:
        assert old[name] == new[name], (take, name, old[name], new[name])
print("Compared 12 matched views and 420 frames under identical conditions")
