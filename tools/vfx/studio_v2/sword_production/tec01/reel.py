"""Mux a review reel with original non-musical foley from the selected TEC01 cues."""

import argparse
import hashlib
import json
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, sosfilt

from capture import CUTS, LATE, SCENES, sha

SR = 48000
SPF = SR // 60


def foley(cue, rng):
    kind = cue["kind"]
    water = cue["id"] in ("E", "F08", "F15", "P14")
    fire = cue["id"] in ("F07", "P07", "F27")
    length = min(0.85, max(0.1, cue["life"]))
    x = np.arange(int(length * SR)) / SR
    u = x / length
    noise = rng.normal(size=len(x))

    def air(lo, hi):
        y = sosfilt(butter(2, [lo, hi], fs=SR, btype="bandpass", output="sos"), noise)
        return y / (y.std() + 1e-6)

    if kind == "impact":
        # A short downward pressure transient and rapidly damped metal scatter.
        pressure = np.sin(2 * np.pi * (58 * x + 5 * (1 - np.exp(-32 * x)))) * np.exp(
            -24 * x
        )
        edge = air(1800, 8500) * np.exp(-75 * x)
        steel = sum(
            np.sin(2 * np.pi * f * x) * np.exp(-k * x)
            for f, k in [(1728, 19), (2921, 24), (4530, 30)]
        )
        y = 0.39 * pressure + 0.16 * edge + 0.041 * steel
    elif kind in ("line", "flight", "dash", "group", "echo", "feather"):
        sweep = air(125, 940) * (1 - u) + air(940, 4500) * u
        center = 0.18 if kind == "line" else 0.55
        y = (
            sweep
            * np.exp(-(((u - center) / 0.245) ** 2))
            * (0.053 if kind == "group" else 0.09)
        )
        if water:
            y += air(2800, 7900) * rng.random(len(x)) ** 8 * 0.14 * (1 - u)
    elif kind in ("charge", "proc", "evasion", "natal", "lotus", "script", "sigil"):
        y = (air(350, 830) * 0.036 + air(1900, 3500) * 0.019) * np.sin(np.pi * u) ** 2
        if fire:
            y += 0.112 * air(200, 6300) * rng.random(len(x)) ** 12 * (1 - u)
    elif kind in ("giant", "area", "fracture"):
        y = (0.086 * air(70, 270) + 0.031 * air(1950, 7700)) * np.exp(-5 * u)
    else:
        return None
    return y * np.minimum(1, x * 1250) * np.minimum(1, (length - x) * 70)


def mix(take):
    begin, end = take["frames"]
    result = np.zeros(((end - begin) * SPF, 2))
    seed = hashlib.sha256(str(take["setup"]).encode()).digest()
    rng = np.random.default_rng(int.from_bytes(seed[:8], "little"))
    # One sound per grouped visual onset, even if multiple targets were present.
    seen = set()
    for cue in take["cues"]:
        at = round(60 * cue["start"]) - begin
        key = (at, cue["kind"])
        if at < 0 or at >= end - begin or key in seen or cue.get("maskOnly"):
            continue
        seen.add(key)
        sound = foley(cue, rng)
        if sound is None:
            continue
        length = min(len(sound), len(result) - at * SPF)
        pan = np.linspace(cue["a"]["x"], cue["b"]["x"], length)
        pan = np.clip((pan - 14.5) * 0.115, -0.6, 0.6)
        result[at * SPF : at * SPF + length] += sound[:length, None] * np.sqrt(
            np.stack((1 - pan, 1 + pan), axis=1) / 2
        )
    # Room reflections only. No synthesized contact at expiry.
    for delay, gain in [(1091, 0.12), (2183, 0.068), (3673, 0.042)]:
        result[delay:] += gain * result[:-delay, ::-1]
    result[-960:] *= np.linspace(1, 0, 960)[:, None]
    return (np.tanh(result * 1.8) * 29000).astype("<i2").tobytes()


BATCHES = [
    ["E", "F03", "F07", "F10", "F11"],
    ["F01", "F05", "F06", "F08", "F13", "F15", "F20", "F21", "F27", "F29"],
    [key for key in CUTS if key.startswith("P")],
]


def compare(root, before, batch):
    # Same scale, setup and simulation frames. Crop only the margins.
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        listing = work / "clips.txt"
        with listing.open("w") as fp:
            for key in BATCHES[batch - 1]:
                records = []
                for base in (before, root):
                    meta = json.loads((base / f"{key}.json").read_text())
                    video = base / f"{key}.mp4"
                    if sha(video) != meta["video"]:
                        raise ValueError(video)
                    records.append(meta["takes"][-1])
                old, new = records
                for field in ["frames", "setup", "cues"]:
                    if old[field] != new[field]:
                        raise ValueError((key, field))
                if any(take["end"]["zoom"] != 1.15 for take in records):
                    raise ValueError("zoom")
                n = old["frames"][1] - old["frames"][0]
                label = f"drawtext=text='{key}    /    Thần   ·   1.15x':x=34:y=56:fontsize=23:fontcolor=white"
                filt = f"[0:v]crop=640:720:320:0,setpts=PTS-STARTPTS,{label},drawtext=text='bbca1b250':x=34:y=105:fontsize=18:fontcolor=wheat[l];[1:v]trim=start_frame={n * (len(meta['takes']) - 1)},setpts=PTS-STARTPTS,crop=640:720:320:0,{label},drawtext=text='R2':x=34:y=105:fontsize=18:fontcolor=wheat[r];[l][r]hstack=shortest=1"
                clip = work / f"{key}.mp4"
                subprocess.run(
                    [
                        "ffmpeg",
                        "-v",
                        "error",
                        "-i",
                        before / f"{key}.mp4",
                        "-i",
                        root / f"{key}.mp4",
                        "-filter_complex",
                        filt,
                        "-c:v",
                        "libx264",
                        "-threads",
                        "2",
                        "-crf",
                        "16",
                        "-preset",
                        "veryfast",
                        "-pix_fmt",
                        "yuv420p",
                        clip,
                    ],
                    check=True,
                )
                # B-frame container duration can be one frame short. Carry
                # the exact number of source frames into the concat timeline.
                fp.write(f"file '{clip}'\nduration {n / 60:.9f}\n")
        subprocess.run(
            [
                "ffmpeg",
                "-v",
                "error",
                "-y",
                "-f",
                "concat",
                "-safe",
                "0",
                "-i",
                listing,
                "-c",
                "copy",
                "-movflags",
                "+faststart",
                root / f"Compare{batch}.mp4",
            ],
            check=True,
        )


def reel(root, bonus, batch=None, scenes=False, f15=False):
    root = root.resolve()
    output = root / ("BienThe.mp4" if bonus else "KiemTu.mp4")
    if batch:
        output = output.with_stem(output.stem + str(batch))
    paths = []
    if scenes:
        output = root / "TinhHuong.mp4"
    for key in BATCHES[batch - 1] if batch else CUTS:
        if scenes:
            if key in SCENES:
                paths.append(root / "scenes" / key)
        elif bonus:
            paths.extend(
                root / mode / key
                for mode in ("rare", "extreme")
                if (root / mode / f"{key}.json").exists()
            )
        else:
            paths.append(root / key)
            if key in LATE:
                paths.append(root / "late" / key)
    if f15:
        paths = [root / k / "F15" for k in ("", "rare", "scenes")]
        output = root / "ThienHaKiemMo.mp4"
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        frames = 0
        chapter = [";FFMETADATA1"]
        with (
            wave.open(str(work / "foley.wav"), "wb") as wav,
            (work / "clips.txt").open("w") as listing,
        ):
            wav.setparams((2, 2, SR, 0, "NONE", "NONE"))
            for path in paths:
                record = json.loads(path.with_suffix(".json").read_text())
                clip = path.with_suffix(".mp4")
                if sha(clip) != record["video"]:
                    raise ValueError(clip)
                listing.write("file '" + clip.as_posix().replace("'", "'\\''") + "'\n")
                first = frames
                for take in record["takes"]:
                    wav.writeframes(mix(take))
                    frames += take["frames"][1] - take["frames"][0]
                label = {
                    "late": " · pha sau",
                    "rare": " · hiếm",
                    "extreme": " · cực hiếm",
                }.get(path.parent.name, "")
                chapter.append(
                    f"[CHAPTER]\nTIMEBASE=1/60\nSTART={first}\nEND={frames}\ntitle={path.name}{label}"
                )
        (work / "chapters.txt").write_text("\n".join(chapter))
        subprocess.run(
            [
                "ffmpeg",
                "-v",
                "error",
                "-y",
                "-f",
                "concat",
                "-safe",
                "0",
                "-i",
                work / "clips.txt",
                "-i",
                work / "foley.wav",
                "-i",
                work / "chapters.txt",
                "-map",
                "0:v",
                "-map",
                "1:a",
                "-map_chapters",
                "2",
                "-c:v",
                "copy",
                "-c:a",
                "aac",
                "-b:a",
                "192k",
                "-movflags",
                "+faststart",
                output,
            ],
            check=True,
        )
        print(output.name, len(paths), frames, sha(output))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", type=Path)
    ap.add_argument("--forms", action="store_true")
    ap.add_argument("--batch", type=int, choices=[1, 2, 3])
    ap.add_argument("--before", type=Path)
    ap.add_argument("--scenes", action="store_true")
    ap.add_argument("--f15", action="store_true")
    args = ap.parse_args()
    reel(args.out, args.forms, args.batch, args.scenes, args.f15)
    if args.before and args.batch:
        compare(args.out, args.before, args.batch)
