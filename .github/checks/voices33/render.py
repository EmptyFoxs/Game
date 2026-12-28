"""Rehearse listen33 lines offline. Without flags, check only the game files."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
BANK = HERE.parents[2] / "drumir-src" / "listen33"
MODEL_SHA = "ba41b18f6a707ad93605a162998865e7c087153d2e010a26dd02229dab0e672a"


def read_takes():
    takes, index = {}, {}
    for line in (HERE / "takes.txt").read_text(encoding="utf-8").splitlines():
        key, voice, who, words = line.split("|")
        if not re.fullmatch(r"[a-z0-9_]+", key) or key in takes:
            raise ValueError(f"Bad or repeated key {key}")
        caption = (words.replace("+", "").replace("восемнадцать серебра", "18 серебра")
                   .replace("на четыре процента", "на 4%"))
        if not who or not caption or caption in index.setdefault(who, {}):
            raise ValueError(f"Bad or repeated cue {key}")
        index[who][caption] = key
        takes[key] = ("ru_" + voice, who, words)
    code = ("extends RefCounted\n"
            "## Exact matches only. An alternate outcome must never borrow another reading.\n"
            "const TAKES=" + json.dumps(index, ensure_ascii=False, indent="\t") + "\n")
    return takes, code


def render(weights, keys, takes):
    # torch packages contain code. Only load the vetted offline copy.
    if hashlib.sha256(weights.read_bytes()).hexdigest() != MODEL_SHA:
        raise SystemExit("Unexpected v5_cis_base weights")
    import torch
    torch.set_num_threads(4)
    torch.manual_seed(65)
    model = torch.package.PackageImporter(str(weights)).load_pickle("tts_models", "model")
    with tempfile.TemporaryDirectory(dir=BANK) as tmp:
        for key in keys:
            voice, who, words = takes[key]
            torch.manual_seed(65)
            wave = model.apply_tts(text=words, speaker=voice, sample_rate=24000)
            if not torch.isfinite(wave).all() or not 24000 < len(wave) < 24000 * 22:
                raise ValueError(f"Invalid audio for {key}")
            filters = "highpass=f=65,lowpass=f=11000,loudnorm=I=-18:LRA=8:TP=-2.5"
            if who == "Голем":
                filters = "asetrate=21800,aresample=24000,aecho=0.85:0.65:55:0.23," + filters
            if who == "Тень":
                filters = "aecho=0.87:0.72:97:0.12," + filters
            subprocess.run(["ffmpeg", "-loglevel", "error", "-f", "f32le", "-ar", "24000",
                            "-ac", "1", "-i", "-", "-map_metadata", "-1", "-filter:a", filters,
                            "-ar", "24000", "-ac", "1", "-c:a", "libvorbis", "-q:a", "3",
                            str(Path(tmp) / (key + ".ogg"))],
                           input=wave.numpy().astype("<f4").tobytes(), check=True)
        for key in keys:
            name = key + ".ogg"
            (Path(tmp) / name).replace(BANK / name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--weights", type=Path)
    parser.add_argument("keys", nargs="*")
    args = parser.parse_args()
    takes, code = read_takes()
    catalog = BANK / "bank.gd"
    if bool(args.weights) != bool(args.keys) or set(args.keys) - takes.keys():
        parser.error("Provide --weights and explicit take IDs from takes.txt, or no arguments to check.")
    if args.keys:
        render(args.weights, list(dict.fromkeys(args.keys)), takes)
        catalog.write_text(code, encoding="utf-8")
    if catalog.read_text(encoding="utf-8") != code:
        raise SystemExit("bank.gd differs from takes.txt")
    missing = takes.keys() ^ {p.stem for p in BANK.glob("*.ogg")}
    if missing:
        raise SystemExit(f"Unmatched recordings: {sorted(missing)}")
    print(f"Checked {len(takes)} takes against bank.gd and the recording list")


if __name__ == "__main__":
    main()
