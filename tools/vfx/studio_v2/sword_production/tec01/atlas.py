"""Export original isolated brush cels and their aligned additive light."""

import argparse
import base64
import io
import json
import shutil
from pathlib import Path

from PIL import Image
from playwright.sync_api import sync_playwright

from capture import sha, CUTS, ADMITTED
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


def motion(root, names):
    """Bake short 30 Hz shot-space clips. Full event playback stays in Studio."""
    out = root / "motion"
    out.mkdir(parents=True, exist_ok=True)
    page_path = build(root)
    script = """([first,frames])=>{
      const sheets=['body','light'].map(()=>Object.assign(document.createElement('canvas'),{width:3840,height:3600}))
      const anchors=[]
      for(let i=0;i<frames;i++){
        const n=first+2*i
        for(const [j,layer] of ['body','light'].entries()){
          sheets[j].getContext('2d').drawImage(swordPreview.frame(n,layer,true),1280*(i%3),720*Math.floor(i/3))
        }
        anchors.push(swordPreview.anchors())
      }
      return [sheets.map(c=>c.toDataURL().split(',')[1]),anchors]
    }"""
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            executable_path="/usr/bin/chromium", args=["--disable-gpu"]
        )
        page = browser.new_page()
        page.evaluate("window.requestAnimationFrame=()=>0")
        page.set_content(page_path.read_text())
        page.evaluate("swordPreview.ready")
        for key in names:
            setup = [
                key,
                2,
                100,
                "normal",
                "admitted" if key in ADMITTED else "natural",
            ]
            page.evaluate("args=>swordPreview.setup(...args)", setup)
            peak = {
                "P14": 2.77,
                "P30": 0.61,
                "F11": 0.85,
                "F03": 0.17,
                "P22": 1.76,
            }.get(key, CUTS[key][2])
            first = max(0, round(peak * 60) - 10)
            images, anchors = page.evaluate(script, [first, 15])
            files = {}
            for layer, data in zip(["body", "light"], images):
                path = out / f"{key}-{layer}.png"
                path.write_bytes(base64.b64decode(data))
                files[path.name] = sha(path)
            info = dict(
                setup=setup,
                first_tick_60=first,
                fps=30,
                grid=[3, 5],
                size=[1280, 720],
                pivot=[0, 0],
                space="TEC01 screen pixels",
                anchors=anchors,
                sheets=files,
            )
            (out / f"{key}.json").write_text(
                json.dumps(info, ensure_ascii=False, indent=2)
            )
            print("Motion", key, flush=True)
        browser.close()


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", type=Path)
    ap.add_argument("--motion", nargs="*")
    args = ap.parse_args()
    if args.motion is None:
        bake(args.out)
    else:
        motion(args.out, args.motion or CUTS)
