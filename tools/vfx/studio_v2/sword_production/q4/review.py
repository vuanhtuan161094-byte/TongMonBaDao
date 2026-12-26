"""Stage native playback in the existing F10 Studio V2 Movie Maker project.

From q4 with HF01/TEC01 dependencies, Chromium, ffmpeg, EGL, DejaVu and
GODOT set to Godot 4.8 stable. Use an empty scratch directory for OUT.
    export PYTHONPATH=../hf01:$PYTHONPATH
    python cues.py "$OUT"
    python review.py "$OUT"
    "$GODOT" --headless --path "$OUT/capture" --import
    python review.py "$OUT" F07 F08 F13 F20 F21
"""

import json
import os
import shutil
import subprocess
import sys
import wave
from pathlib import Path

import masters as h
from PIL import Image, ImageDraw, ImageFont

ROOT = h.ROOT
HERE = Path(__file__).resolve().parent
dest = Path(sys.argv[1]).resolve()
stage = dest / "capture"
stage.mkdir(exist_ok=True)
names = dict(
    F07="Hỏa Dực Phượng Kiếm",
    F08="Thiên Hà Hồi Kiếm",
    F13="Thiên Cương Song Luân",
    F20="Giao Thiên Trảm",
    F21="Cửu Cung Thiên La Trận",
)


def copy(p, q=None):
    shutil.copyfile(p, stage / (q or p.name))


def setup():
    h.prepare()
    for k, n in [("bg", "bg")] + [
        ((k, i), k + str(i))
        for k, count in [("idle", 4), ("hit", 2)]
        for i in range(count)
    ]:
        t = h.tex[k]
        Image.frombytes("RGBA", t.size, t.read()).save(stage / (n + ".png"))
    copy(HERE / "capture.gd", "f10_composite.gd")
    copy(ROOT / "godot/src/presentation/p3/r16_motion.gd")
    for f in ["f10.tscn", "project.godot"]:
        copy(HERE.parent / "f10_premium_rebuild" / f)
    shutil.copytree(
        ROOT / "godot/labs/combat_lab/sword_q4", stage / "sword", dirs_exist_ok=True
    )
    sheets = stage / "sheets"
    sheets.mkdir(exist_ok=True)
    for i in [1, 2, 4, 5, 7, 15]:
        shutil.copyfile(
            ROOT / f"tools/game-production/character-studio/r16/sheets/{i}.webp",
            sheets / f"{i}.webp",
        )
    for key, name in names.items():
        copy(dest / (key + ".json"))
        im = Image.new("RGBA", (1280, 720))
        d = ImageDraw.Draw(im)
        font = "/usr/share/fonts/truetype/dejavu/DejaVu"
        left = 900 if key in ("F07", "F08") else 40
        d.text(
            (left + 2, 28),
            "K I Ế M   T U     /     " + key + "     ·     T H Ầ N",
            font=ImageFont.truetype(font + "Sans-Bold.ttf", 13),
            fill="#efd199",
            stroke_width=1,
            stroke_fill="#162233",
        )
        d.text(
            (left, 51),
            name,
            font=ImageFont.truetype(font + "Serif.ttf", 32),
            fill="#fff2dc",
            stroke_width=1,
            stroke_fill="#182436",
        )
        im.save(stage / (key + ".png"))


def record(key):
    trace = json.load(open(dest / (key + ".json")))
    frames = len(trace["rows"]) * 3 + 54
    avi = dest / (key + ".avi")
    godot = os.environ["GODOT"]
    subprocess.run(
        [
            godot,
            "--path",
            stage,
            "--rendering-method",
            "gl_compatibility",
            "--audio-driver",
            "Dummy",
            "--resolution",
            "1280x720",
            "--fixed-fps",
            "60",
            "--write-movie",
            avi,
            "--quit-after",
            str(frames),
            "--",
            key,
        ],
        check=True,
    )
    cues = []
    for e in trace["events"]:
        cues.append(
            dict(e, start=e["start"] + 0.45, a={"x": e["a"][0]}, b={"x": e["b"][0]})
        )
    audio = h.mix(dict(setup=key, frames=[0, frames], cues=cues))
    with wave.open(str(dest / (key + ".wav")), "wb") as w:
        w.setparams((2, 2, 48000, 0, "NONE", "NONE"))
        w.writeframes(audio)
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-loglevel",
            "error",
            "-i",
            avi,
            "-i",
            dest / (key + ".wav"),
            "-map",
            "0:v",
            "-map",
            "1:a",
            "-c:v",
            "libx264",
            "-threads",
            "3",
            "-preset",
            "veryfast",
            "-crf",
            "14",
            "-pix_fmt",
            "yuv420p",
            "-c:a",
            "aac",
            "-b:a",
            "192k",
            "-movflags",
            "+faststart",
            dest / (key + ".mp4"),
        ],
        check=True,
    )


if __name__ == "__main__":
    if len(sys.argv) == 2:
        setup()
    else:
        for k in sys.argv[2:]:
            record(k)
