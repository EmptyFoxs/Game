"""Cross-check every camera and the gate regression on both actual revisions."""
import json
import sys
from pathlib import Path

root = Path(sys.argv[1])


def read(shot, sample, length):
    folder = root / f"party28-{shot}{sample}"
    rows = (folder / ("crossing.txt" if shot else "metrics.txt")).read_text().splitlines()
    pairs = {}
    for row in rows:
        if row.startswith("PAIR28 "):
            _, label, payload = row.split(" ", 2)
            assert label not in pairs, label
            pairs[label] = json.loads(payload)
            assert pairs[label][-3:] == [3, 2, False], label
    assert len(pairs) == length
    if shot:
        assert list(pairs) == [f"{i:04d}" for i in range(length)]
        assert (folder / (shot[:-1] + ".mp4")).stat().st_size > 0
    else:
        assert sorted(p.stem for p in folder.glob("*.png")) == sorted(pairs)
    if shot in ("", "gate-"):
        line = next(row for row in rows if row.startswith("GATE28 "))
        print(sample, line)
        lag = float(line.split()[1])
        if sample == "before":
            assert lag > 12
        else:
            assert lag < 3.65 and float(line.split()[-1]) > 1
    return pairs


for take, size in (("", 10), ("master-", 210), ("mel-", 210), ("gate-", 150)):
    old = read(take, "before", size)
    new = read(take, "after", size)
    for name in old:
        assert old[name] == new[name], (take, name, old[name], new[name])
print("Compared 10 matched views and 570 frames under identical conditions")
