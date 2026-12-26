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


# Chromium WebCodecs on an intercepted loopback document. The fixture
# never leaves the browser. Encode exact presentation timestamps offline.
ENCODE = """async ([first,last,peak,layer])=>{
 let chunks=[],error, cues=new Map(), plates=[], sample;
 const enc=new VideoEncoder({output:c=>{let x=new Uint8Array(c.byteLength);c.copyTo(x);chunks.push(x)},error:e=>error=e})
 enc.configure({codec:"avc1.42002A",width:1280,height:720,framerate:60,bitrate:12500000,
 avc:{format:"annexb"},latencyMode:"realtime"})
 const s=swordPreview
 for(let n=first;n<last;n++){
   const canvas=s.frame(n,layer,true)
   const frame=new VideoFrame(canvas,{timestamp:Math.round((n-first)*1e6/60)})
   enc.encode(frame,{keyFrame:(n-first)%120===0})
   frame.close()
   if(n%3===0)for(const f of s.snapshot().fx)cues.set(JSON.stringify(f),f)
   if(n===peak && layer==='both'){
     sample=s.snapshot()
     plates=['body','light'].map(k=>s.frame(n,k))
   }
   if(enc.encodeQueueSize>6)await new Promise(r=>enc.addEventListener('dequeue',r,{once:true}))
   if(error)throw error
 }
 await enc.flush();enc.close()
 if(chunks.length!==last-first)throw Error('Missing frames '+chunks.length)
 const data=await new Promise(r=>{const reader=new FileReader();reader.onload=()=>r(reader.result.split(',')[1]);reader.readAsDataURL(new Blob(chunks))})
 return [data,{cues:Array.from(cues.values()),sample,end:s.snapshot()},plates]
}"""


# Alternate master-approved fixtures, including a flying feather instead of
# folded wings, a broken ward, and the moving P14 control.
SCENES = {
    "E": (1, "pack", "natural", (0, 2.1, 1.2)),
    "F03": (50, "mixed", "natural", (3.55, 6.95, 4.11)),
    "F07": (75, "pack", "natural", (0.55, 2.1, 1.46)),
    "F13": (25, "mixed", "natural", (0, 2.55, 0.46)),
    "F21": (50, "boss", "break", (0, 2.15, 0.42)),
    "P14": (1, "boss", "moving", (0, 2.25, 1.1)),
    "P28": (75, "boss", "admitted", (1.25, 4.6, 2.2)),
    "P30": (100, "boss", "ringfusion", (0, 2.15, 0.62)),
}


def capture(
    page, out, family, minimum, mode="normal", span=None, layer="both", alternate=False
):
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
        "h264",
        "-r",
        "60",
        "-i",
        "-",
        "-an",
        "-c:v",
        "copy",
        "-movflags",
        "+faststart",
        str(path),
    ]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as enc:
        for realm in range(minimum, 3):
            src = "admitted" if family in ADMITTED else "natural"
            args = [family, realm, 100, mode, src]
            if alternate:
                lv, scene, source, _ = SCENES[family]
                args = [family, realm, lv, mode, source, scene]
            page.evaluate("(args)=>swordPreview.setup(...args)", args)
            frames = [round(begin * 60), round(end * 60)]
            point = round(
                (
                    0.84
                    if family == "E" and realm == 0
                    else 0.81
                    if family == "E" and realm == 1
                    else peak
                )
                * 60
            )
            data, row, plates = page.evaluate(ENCODE, [*frames, point, layer])
            enc.stdin.write(base64.b64decode(data))
            for kind, png in zip(["body", "light"], plates):
                (out / f"{family}-{realm}-{kind}.png").write_bytes(
                    base64.b64decode(png)
                )
            row.update(setup=args, frames=frames, layer=layer)
            log.append(row)
            print(family, realm, len(row["cues"]), layer, flush=True)
    if enc.returncode or not all(item["cues"] for item in log):
        raise RuntimeError(f"Missing encode or focused event in {family}")
    (out / f"{family}.json").write_text(
        json.dumps(
            dict(master=BLOB, video=sha(path), takes=log), ensure_ascii=False, indent=2
        )
    )


def export(
    out, names, variants=False, late=False, solo=False, scenes=False, baseline=None
):
    if baseline:
        if (
            sha(baseline)
            != "7e3531b62cffd2f67181e39fdbea2b6d280c2aed7aa5492d3c9ffc6b807b2de3"
        ):
            raise ValueError("Expected bbca1b250 offline export")
        html = (
            baseline.read_text()
            .replace(".value='1.65'", ".value='1.15'")
            .replace("frame(n, pass = 'both')", "frame(n, pass = 'both', raw=false)")
            .replace("if (pass !== 'both')", "if(raw)return cv; if (pass !== 'both')")
        )
    else:
        html = build(out).read_text()
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            executable_path="/usr/bin/chromium", args=["--disable-gpu"]
        )
        page = browser.new_page()
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.route(
            "http://localhost/**",
            lambda route: route.fulfill(body="<html></html>", content_type="text/html"),
        )
        page.goto("http://localhost/preview")
        page.evaluate("window.requestAnimationFrame = () => 0")
        page.set_content(html)
        page.evaluate("swordPreview.ready")
        cards = page.evaluate("META")
        for item in cards:
            if item["id"] in names:
                family = item["id"]
                if baseline:
                    capture(page, out / "before", family, 2)
                elif scenes:
                    if family in SCENES:
                        capture(
                            page,
                            out / "scenes",
                            family,
                            2,
                            span=SCENES[family][3],
                            alternate=True,
                        )
                elif solo:
                    capture(page, out / "solo", family, 2, layer="solo")
                elif variants:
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
        if baseline:
            return
        sources = [
            MASTER,
            ATLAS / "trees.png",
            ATLAS / "atlas.json",
            ATLAS / "R04_premium_ground_v3.webp",
            HERE / "ink.js",
            HERE / "art.js",
            HERE / "galaxy.js",
            HERE / "galaxy.py",
            HERE / "river.py",
            HERE.parents[4] / "source_art/vfx/sword_postreset_batch10/f10_single_sword_method/bake_mesh.py",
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
    group.add_argument("--f15", action="store_true")
    group.add_argument("--forms", action="store_true")
    group.add_argument("--late", action="store_true")
    group.add_argument("--solo", action="store_true")
    group.add_argument("--scenes", action="store_true")
    group.add_argument("--baseline", type=Path)
    args = ap.parse_args()
    if args.f15:
        CUTS["F15"] = (0, 6.6, 0.41)
        SCENES["F15"] = (100, "pack", "natural", CUTS["F15"])
        for setting in ("normal", "solo", "variants", "scenes"):
            export(
                args.out, ["F15"], **({} if setting == "normal" else {setting: True})
            )
        raise SystemExit
    export(
        args.out,
        args.skills or CUTS,
        args.forms,
        args.late,
        args.solo,
        args.scenes,
        args.baseline,
    )
