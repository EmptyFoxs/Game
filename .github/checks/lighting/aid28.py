"""Verify the staged encounters, every camera pair and the stills' movie ticks."""
import argparse
import json
from pathlib import Path

ROLES = {"smith": (2, 26, 59), "priest": (3, 47, 49), "drum": (4, 70, 64)}
CUTS = {"work": 0, "tools": 82, "talk": 124}


def read(root, sample, role, headless):
    take = f"{role}-" if role else ""
    folder = root / f"aid28-{take}{sample}"
    path = folder / ("crossing.txt" if role else "metrics.txt")
    lines = path.read_text(encoding="utf-8").splitlines()
    pairs = {}
    for row in lines:
        assert not row.startswith(("ERROR:", "SCRIPT ERROR:", "SHADER ERROR:")), (path, row)
        if not row.startswith("PAIR28 "):
            continue
        _, key, raw = row.split(" ", 2)
        assert key not in pairs, (path, key)
        fields = json.loads(raw)
        assert len(fields) == 11 and fields[-3:] == [3, 2, False], (path, key)
        assert fields[2] == 32 and fields[3] > 0, (path, key)
        pairs[key] = fields
    length = 210 if role else 12
    assert len(pairs) == length and f"AID28 {length} errors 0" in lines, path
    replies = sum(row.startswith("ANSWER28 ") for row in lines)
    assert replies == ((1 if role else 3) if sample == "after" else 0), path
    if role:
        assert list(pairs) == [f"{k:04d}" for k in range(length)], path
        if not headless:
            assert (folder / f"{role}.mp4").stat().st_size > 0, path
    else:
        assert set(pairs) == {f"{name}-{angle}" for name in ROLES for angle in (*CUTS, "battle")}
        if not headless:
            assert {p.stem for p in folder.glob("*.png") if p.stat().st_size} == set(pairs), path
    return pairs


def conditions(fields, person, angle, tick):
    view, k, party, seats, requests, delays, foes, hp, mana, quiet, hud = fields[7]
    assert (view, k) == (angle, tick), (view, k, angle, tick)
    assert quiet is True and hud == (angle == "battle"), fields
    assert party == [2 + (person - 1) % 3, person] and len(set(seats)) == 2, fields
    assert requests == [int(angle == "talk" and i == person) for i in range(5)], fields
    fighting = angle in ("work", "battle")
    assert len(foes) == (2 if fighting else 0), fields
    assert {i for i, delay in enumerate(delays) if delay > 0} == (set(party) if fighting else set()), fields
    if angle == "work" and tick == 0:
        assert (foes[0][1] == 1.2 and foes[0][2] == 0) == (2 in party), fields
        assert (hp >= 84) == (3 in party) and (mana >= 21) == (4 in party), fields


def verify(root, headless):
    def matched(role):
        old = read(root, "before", role, headless)
        new = read(root, "after", role, headless)
        for key in old:
            assert old[key] == new[key], (role, key, old[key], new[key])
        return new

    stills = matched("")
    for role, (person, work, reply) in ROLES.items():
        movie = matched(role)
        for tick, fields in enumerate(movie.values()):
            angle = "work" if tick < 82 else "tools" if tick < 124 else "talk"
            conditions(fields, person, angle, tick - CUTS[angle])
        for angle, tick in (("work", work), ("tools", 22), ("talk", reply), ("battle", 32)):
            key = f"{role}-{angle}"
            conditions(stills[key], person, angle, tick)
            if angle in CUTS:
                assert stills[key] == movie[f"{CUTS[angle] + tick:04d}"], key
    print("Compared 12 views and 630 movie frames, including all nine matching close-ups")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("--headless", action="store_true", help="Check simulation logs without media")
    args = parser.parse_args()
    verify(args.root, args.headless)
