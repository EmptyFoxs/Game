"""Generate one isolated take for listening. Never overwrite game assets."""
import hashlib
import json
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[3]
MODEL = "Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice"
REV = "0c0e3051f131929182e2c023b9537f8b1c68adfe"
DIGESTS = {
    "model.safetensors": "38b1d5971bdbd982b561cccec982669a53b0537c3cf5e9bd4778ed07bb2f5137",
    "speech_tokenizer/model.safetensors": "836b7b357f5ea43e889936a3709af68dfe3751881acefe4ecf0dbd30ba571258",
}


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def caption():
    takes = ROOT / ".github/checks/voices33/takes.txt"
    line, = [v for v in takes.read_text(encoding="utf-8").splitlines() if v.startswith("guard|eduard|guard|")]
    text = line.split("|")[-1].replace("+", "")
    bank = ROOT / "drumir-src/listen33/bank.gd"
    if ('"' + text + '": "guard"') not in bank.read_text(encoding="utf-8"):
        raise ValueError("Guard subtitle differs from the recording list")
    return text


def main(dest):
    text = caption()
    if dest.is_relative_to(ROOT):
        raise ValueError("Use a temporary output directory outside the repository")
    dest.mkdir(parents=True, exist_ok=False)
    from huggingface_hub import snapshot_download
    files = Path(snapshot_download(MODEL, revision=REV, max_workers=2,
                                   allow_patterns=["*.json", "*.txt", "*.safetensors"]))
    for resource, sha in DIGESTS.items():
        actual = digest(files / resource)
        if sha != actual:
            raise ValueError(f"Unexpected digest of {resource} at {REV}: {actual}")
    print("Both weights verified. Synthesizing one line on CPU.")
    os.environ["HF_HUB_OFFLINE"] = "1"
    import torch
    import numpy as np
    import soundfile as sf
    from qwen_tts import Qwen3TTSModel
    torch.set_num_threads(min(4, len(os.sched_getaffinity(0))))
    torch.set_num_interop_threads(1)
    torch.manual_seed(33)
    np.random.seed(33)
    model = Qwen3TTSModel.from_pretrained(str(files), device_map="cpu", dtype=torch.float32,
                                         attn_implementation="sdpa", local_files_only=True)
    opts = dict(text=text, language="Russian", speaker="Uncle_Fu", max_new_tokens=192,
                instruct="Speak clear Russian. A weary father keeping his voice low. Count carefully, "
                         "pause before the last question and let fear for your son slip through.")
    with torch.inference_mode():
        wavs, sr = model.generate_custom_voice(**opts)
    x = np.asarray(wavs[0]).squeeze()
    if (sr != 24000 or x.ndim != 1 or not 3 < x.size/sr < 15 or
            not np.isfinite(x).all() or abs(x).max() < 0.01):
        raise ValueError("Invalid voice take")
    file = dest/"voice.wav"
    sf.write(file, x/max(1.0, abs(x).max()/0.97), sr, subtype="PCM_16")
    meta = dict(opts, model=MODEL, revision=REV, sha256=digest(file), seconds=len(x)/sr,
                original=digest(ROOT/"drumir-src/listen33/guard.ogg"), seed=33)
    (dest/"take.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    print("Take ready", meta["seconds"], meta["sha256"])


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
