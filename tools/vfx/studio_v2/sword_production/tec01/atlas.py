"""Export original isolated brush cels and their aligned additive light."""

import argparse
import base64
import io
import json
import shutil
from pathlib import Path

from PIL import Image
from playwright.sync_api import sync_playwright

from capture import sha
from export import HERE, build

CLIPS = {"surge": 12, "silk": 12, "jian": 1, "plume": 1, "petal": 1, "swallow": 1}
PALETTES = ["sun", "tide", "plum", "jade", "cinnabar", "ice", "peony", "moon"]


def bake(root):
    out = root / "atlas"
    out.mkdir(parents=True, exist_ok=True)
    page_path = build(root)
    frames = [(kind, i) for kind, n in CLIPS.items() for i in range(n)]
    manifest = dict(
        grid=[4, 7],
        size=[320, 192],
        pivot=[76, 96],
        point=[276, 96],
        color="sRGB straight RGBA",
        moving_fps=23,
        frames=frames,
        layers=["body MIX", "light ADD"],
        source=sha(HERE / "ink.js"),
        sheets={},
    )
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            executable_path="/usr/bin/chromium", args=["--disable-gpu"]
        )
        page = browser.new_page()
        page.evaluate("window.requestAnimationFrame=()=>0")
        page.set_content(page_path.read_text())
        page.evaluate("swordPreview.ready")
        for key in PALETTES:
            sheets = [Image.new("RGBA", (1280, 1344)) for _ in range(2)]
            for idx, (kind, n) in enumerate(frames):
                cells = page.evaluate(
                    "(args)=>swordPreview.source(...args)", [kind, key, n]
                )
                for sheet, png in zip(sheets, cells):
                    cel = Image.open(io.BytesIO(base64.b64decode(png)))
                    if not cel.getbbox():
                        raise ValueError((kind, key, n))
                    sheet.paste(cel, (idx % 4 * 320, idx // 4 * 192))
            for layer, sheet in zip(["body", "light"], sheets):
                name = f"{key}-{layer}.png"
                sheet.save(out / name)
                manifest["sheets"][name] = sha(out / name)
        browser.close()
    shutil.copyfile(HERE / "ink.gdshader", out / "ink.gdshader")
    (out / "atlas.json").write_text(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", type=Path)
    bake(ap.parse_args().out)
