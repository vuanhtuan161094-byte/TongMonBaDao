"""Build a private offline VFX Studio V2 preview from the pinned TEC01 fixture."""

import argparse
import base64
import io
import json
import subprocess
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
MASTER = (
    ROOT
    / "docs/design/skill_studio/research/Kiem_Tu_Total_Combat_Experience_TEC01.html"
)
ATLAS = ROOT / "godot/art/pve_direct_map/atlas"
BLOB = "f4a37a57a8fa30b35c1b74fdf72c0817ecd27842"


def stage():
    ground = Image.open(ATLAS / "R04_premium_ground_v3.webp")
    tiles = Image.open(ATLAS / "trees.png")
    entries = json.loads((ATLAS / "atlas.json").read_text())["entries"]
    base = ground.crop((740, 850, 2340, 1750)).convert("RGBA")
    # Cosmetic framing outside the combat area. No collision or navigation claims.
    for name, x, y, h in [
        ("T05", 90, 0, 280),
        ("T04", 255, -64, 284),
        ("T01", -42, 100, 346),
        ("T05", 1230, -50, 305),
        ("T04", 1315, 14, 302),
        ("V02", 1450, 149, 340),
        ("T06", 55, 614, 380),
        ("T05", -50, 525, 370),
        ("T04", 1230, 678, 341),
        ("T03", 1380, 524, 424),
    ]:
        u, v, w, height = entries[name]["rect"]
        tile = (
            tiles.crop((u, v, u + w, v + height))
            .convert("RGBA")
            .resize((round(w * h / height), h), Image.Resampling.LANCZOS)
        )
        base.alpha_composite(tile, (x, y))
    buf = io.BytesIO()
    base.convert("RGB").save(buf, "WEBP", quality=94)
    return "data:image/webp;base64," + base64.b64encode(buf.getvalue()).decode()


def build(out):
    if (
        subprocess.check_output(
            ["git", "hash-object", MASTER], cwd=ROOT, text=True
        ).strip()
        != BLOB
    ):
        raise ValueError("Review TEC01 version before rebuilding")
    # Art notes are private to this export. Preserve the design review ledger.
    html = MASTER.read_text().replace("tmb-tec01-review-v1", "tmb-vfx-sword-art-v1")

    def inject(old, new):
        nonlocal html
        if html.count(old) != 1:
            raise ValueError(old)
        html = html.replace(old, new)

    # Presentation-only edits to the disposable export. All combat code comes from TEC01.
    js = (HERE / "ink.js").read_text().replace("@STAGE@", stage())
    from galaxy import encoded

    js = js.replace("/* sky */", encoded()).replace(
        "/* galaxy */", (HERE / "galaxy.js").read_text()
    )
    js = js.replace("/* artwork */", (HERE / "art.js").read_text())
    inject(
        "function paint(){camUpdate();",
        js + "\nfunction paint(){camUpdate();if(ink.draw())return;",
    )
    inject("if(forms[id])show(id);else close()", "close()")
    inject(
        "reset();requestAnimationFrame(loop);for(const id of",
        """$('closureMode').checked=true;
    $('camZoom').value='1.15';
    for(const k of ['camMask','camCoord','tecDebug','tecRanges'])$(k).checked=false;
    $('tecFocus').checked=true;
    reset();playing=true;requestAnimationFrame(loop);for(const id of""",
    )
    inject(
        '<div class="view-controls">',
        """<div class="view-controls">
    <div><label><input type="checkbox" checked id="inkEnable"> VFX Studio V2</label>
    <button id="inkTake">Xem ca mẫu</button>
    <label>Nền duyệt <select id="inkGround">
    <option value="both">Địa hình và nhân vật</option>
    <option value="solo">VFX riêng · mực</option>
    <option value="paper">VFX riêng · lụa</option>
    </select></label><small id="inkNote"></small></div>""",
    )
    inject(
        '<div class="stage-frame" id="studioStage">',
        """<details id="lockedHap" hidden>
    <summary>F19 · Master đã khóa riêng tư · Bên dưới là mô phỏng TEC01</summary>
    <label>Chọn MP4 gốc 636 khung hình <input type="file" accept="video/mp4" id="hapFile"></label>
    <span id="hapStatus"></span><video id="hapClip" controls hidden style="width:100%"></video>
    </details><div class="stage-frame" id="studioStage">""",
    )
    out.mkdir(parents=True, exist_ok=True)
    page = out / "KiemTu.html"
    page.write_text(html)
    return page


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    build(parser.parse_args().out)
