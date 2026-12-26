"""Private Studio V2 review reel. No game import, external assets or network."""

import argparse
import base64
import hashlib
import json
import subprocess
from pathlib import Path

from playwright.sync_api import sync_playwright

from export import ATLAS, BLOB, HERE, MASTER, build

# Real-time cuts, seconds since reset. Delayed reactions retain their setup via
# pre-roll in the fixture, never by setting an actor's combat state.
CUTS = {
    "E": (0, 2.15, 1.16),
    "F01": (0, 2.15, 0.55),
    "P02": (0, 2.95, 0.35),
    "F03": (0, 1.45, 0.18),
    "P04": (0, 1.95, 0.92),
    "F05": (0, 2.55, 0.55),
    "F06": (0, 1.65, 0.35),
    "F07": (0, 2.45, 1.45),
    "P07": (0, 2.55, 0.86),
    "F08": (0, 2.65, 0.51),
    "P09": (0.85, 2.85, 1.82),
    "F10": (0, 2.4, 0.92),
    "F11": (0, 2.0, 0.68),
    "P12": (0, 2.35, 0.95),
    "F13": (0, 2.65, 0.55),
    "P14": (1.8, 3.85, 3.04),
    "F15": (0, 3.6, 0.41),
    "P16": (0, 2.15, 1.41),
    "P18": (0.6, 2.85, 1.84),
    "F20": (0, 2.05, 0.94),
    "F21": (0, 4.3, 0.61),
    "P22": (0.8, 2.95, 1.76),
    "P24": (0, 2.85, 1.19),
    "P26": (0.95, 3.4, 1.78),
    "F27": (0, 2.4, 1.4),
    "P28": (0.65, 4.65, 2.0),
    "F29": (0, 6.35, 1.88),
    "P30": (0, 2.35, 0.65),
}
ADMITTED = {"P02", "P04", "P09", "P14", "P22", "P24", "P26", "P28", "F06"}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


LATE = {
    "F03": (3.55, 7.25, 6.32),
    "F05": (17.2, 18.85, 17.9),
    "P02": (9.6, 11.1, 10.1),
    "P16": (13.85, 15.9, 14.65),
    "P26": (9.5, 11, 10.1),
}


def capture(page, out, family, minimum, mode="normal", span=None):
    out.mkdir(exist_ok=True, parents=True)
    path = out / f"{family}.mp4"
    begin, end, peak = span or CUTS[family]
    log = []
    cmd = [
        "ffmpeg",
        "-loglevel",
        "error",
        "-y",
        "-f",
        "image2pipe",
        "-framerate",
        "60",
        "-c:v",
        "mjpeg",
        "-i",
        "-",
        "-an",
        "-c:v",
        "libx264",
        "-threads",
        "2",
        "-preset",
        "veryfast",
        "-crf",
        "16",
        "-pix_fmt",
        "yuv420p",
        "-movflags",
        "+faststart",
        str(path),
    ]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as enc:
        for realm in range(minimum, 3):
            src = "admitted" if family in ADMITTED else "natural"
            args = [family, realm, 100, mode, src]
            page.evaluate("(args)=>swordPreview.setup(...args)", args)
            row = {
                "setup": args,
                "frames": [round(begin * 60), round(end * 60)],
                "cues": [],
            }
            seen = set()
            for n in range(*row["frames"]):
                data = page.evaluate(
                    """n=>{
                    const photo=swordPreview.frame(n)
                    return [photo,n%3===0?swordPreview.snapshot().fx:[]]
                }""",
                    n,
                )
                enc.stdin.write(base64.b64decode(data[0]))
                for cue in data[1]:
                    key = json.dumps(cue, sort_keys=True)
                    if key not in seen:
                        seen.add(key)
                        row["cues"].append(cue)
                if n == round((0.83 if family == "E" and realm == 1 else peak) * 60):
                    row["sample"] = page.evaluate("swordPreview.snapshot()")
                    for kind in ["body", "light"]:
                        png = page.evaluate(
                            "([n,k])=>swordPreview.frame(n,k)", [n, kind]
                        )
                        (out / f"{family}-{realm}-{kind}.png").write_bytes(
                            base64.b64decode(png)
                        )
            row["end"] = page.evaluate("swordPreview.snapshot()")
            log.append(row)
            print(family, realm, len(seen), flush=True)
    if enc.returncode or not all(item["cues"] for item in log):
        raise RuntimeError(f"Missing encode or focused event in {family}")
    (out / f"{family}.json").write_text(
        json.dumps(
            dict(master=BLOB, video=sha(path), takes=log), ensure_ascii=False, indent=2
        )
    )


def export(out, names, variants=False, late=False):
    page_path = build(out)
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            executable_path="/usr/bin/chromium", args=["--disable-gpu"]
        )
        page = browser.new_page()
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.evaluate("window.requestAnimationFrame = () => 0")
        page.set_content(page_path.read_text())
        page.evaluate("swordPreview.ready")
        cards = page.evaluate("META")
        for item in cards:
            if item["id"] in names:
                family = item["id"]
                if variants:
                    page.evaluate("id=>swordPreview.setup(id)", family)
                    for form in page.evaluate("swordPreview.forms()"):
                        span = (3.7, 5.65, 4.55) if family == "P14" else CUTS[family]
                        capture(page, out / form, family, 2, form, span)
                elif late:
                    if family in LATE:
                        capture(page, out / "late", family, 2, span=LATE[family])
                else:
                    capture(page, out, family, item["age"])
                if errors:
                    raise RuntimeError(errors)
        sources = [
            MASTER,
            ATLAS / "trees.png",
            ATLAS / "atlas.json",
            ATLAS / "R04_premium_ground_v3.webp",
            HERE / "ink.js",
            HERE / "export.py",
            HERE / "capture.py",
        ]
        manifest = {
            "master": BLOB,
            "chromium": browser.version,
            "cards": cards,
            "sources": {x.name: sha(x) for x in sources},
            "review": "OFFLINE CANDIDATE / owner open / native HOLD",
            "F19": "LOCK — reference only, master MP4 not included",
        }
        (out / "manifest.json").write_text(
            json.dumps(manifest, indent=2, ensure_ascii=False)
        )
        browser.close()


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", type=Path)
    ap.add_argument("skills", nargs="*")
    group = ap.add_mutually_exclusive_group()
    group.add_argument("--forms", action="store_true")
    group.add_argument("--late", action="store_true")
    args = ap.parse_args()
    export(args.out, args.skills or CUTS, args.forms, args.late)
