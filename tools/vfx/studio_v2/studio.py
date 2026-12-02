#!/usr/bin/env python3
"""Authoring compiler for existing TMB Factory. No game authority changes."""
import argparse, copy, hashlib, json, math
from pathlib import Path
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
PHASES = ("charge", "release", "flight", "contact", "fade")
ANCHORS = {"weapon_grip","weapon_tip","body_center","target_chest","target_foot","foot","main_hand"}
REG = Path("labs/combat_lab/vfx_factory/registry.json")
OUT = Path("labs/combat_lab/vfx_studio_v2_candidate")

def read(p): return json.loads(p.read_text(encoding="utf-8"))
def write(p, data):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(data, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def safe(root, rel):
    p = (root / rel).resolve()
    if root not in p.parents: raise ValueError("source outside Godot root")
    return p

def compile_project(root, project, dest):
    root, dest = root.resolve(), dest.resolve()
    if root == dest or root in dest.parents: raise ValueError("export outside canonical Godot source")
    if project["schema"] != "tmb.studio.project.v2": raise ValueError("project schema")
    registry = read(root / REG)
    original = next(x for x in registry["entries"] if x["skill_id"] == project["skill_id"])
    library = read(HERE / "materials.json")
    material = next(x for x in library["materials"] if x["id"] == project["material"])
    if material["allowed_skill"] != original["skill_id"]: raise ValueError("material not approved for skill")
    catalog = read(safe(root, original["catalog_path"].removeprefix("res://")))
    canonical = next(x for x in catalog["skills"] if x["id"] == original["skill_id"])
    for field in ("effect","shape","target_limit"):
        if original[field] != canonical[field]: raise ValueError("contract mismatch "+field)
    path = safe(root, material["source"])
    provenance = read(safe(root, material["manifest"]))
    if sha(path) != provenance["atlas_sha256"]: raise ValueError("source atlas hash mismatch")
    cols, rows = material["grid"]; w,h = material["cell"]
    with Image.open(path) as im:
        if im.mode != "RGBA" or im.size != (cols*w,rows*h): raise ValueError("RGBA/grid mismatch")
        source = im.copy()
    phases = project["phases"]
    if tuple(x["id"] for x in phases) != PHASES: raise ValueError("phase order")
    indices = [i for phase in phases for i in phase["frames"]]
    if len(indices) != len(set(indices)) or sorted(indices) != list(range(cols*rows)):
        raise ValueError("pilot requires all source frames exactly once")
    dest.mkdir(parents=True, exist_ok=True)
    # Preserve full canvas and pivot. No resampling of original/derived cel pixels.
    atlas = Image.new("RGBA", source.size)
    out = copy.deepcopy(original); out["phase_sources"] = {}
    out["phase_anchors"] = dict(original.get("phase_anchors",{}))
    out["phase_layers"] = dict(original.get("phase_layers",{}))
    meta = []; cursor = 0
    for phase in phases:
        key = phase["id"]; fps = float(phase["fps"]); width = float(phase["width"])
        if not math.isfinite(fps) or not 1 <= fps <= 60 or not math.isfinite(width) or not 24 <= width <= 300:
            raise ValueError("invalid fps or width")
        if phase["anchor"] not in ANCHORS or phase["layer"] not in ("FRONT","BEHIND"): raise ValueError("invalid layer/anchor")
        frames = []
        for i in phase["frames"]:
            if type(i) is not int: raise ValueError("frame index")
            cell = source.crop((i%cols*w,i//cols*h,i%cols*w+w,i//cols*h+h))
            lo,hi = cell.getchannel("A").getextrema()
            if lo != 0 or hi == 0: raise ValueError("invalid alpha frame "+str(i))
            x,y = cursor%cols*w,cursor//cols*h
            atlas.paste(cell,(x,y))
            frames.append({"path":"res://"+(OUT/"atlas.png").as_posix(),"region":[x,y,w,h]})
            meta.append({"source_index":i,"atlas_index":cursor,"phase":key,"pixel_sha256":hashlib.sha256(cell.tobytes()).hexdigest(),"origin":provenance["frames"][i]["origin"]})
            cursor += 1
        if not frames: raise ValueError("empty phase")
        out["phase_sources"][key] = {"path":"res://"+(OUT/"atlas.png").as_posix(),"frames":frames,"display_width_px":width,"fps":fps,"loop":False,"fade_seconds":0.16 if key!="fade" else 0.24}
        out["phase_anchors"][key] = phase["anchor"]; out["phase_layers"][key] = phase["layer"]
    # Never carry over old capture claims to a new timing revision.
    for k in list(out):
        if k.startswith("native_") and k not in ("native_batch","native_capture_mode"): out.pop(k)
    out.update(source_revision=project["revision"],source_g3=project["source_gate"],native_status="NOT_EXECUTED",native_ready=False,owner_status="OWNER_VISUAL_PENDING",source_owner_gate="OWNER_VISUAL_PENDING",motion_status="STUDIO_TIMELINE_CANDIDATE",review_note="Source reuse; new phase timing requires review; PVE HOLD")
    # Receipt bindings and canonical fields stay identical.
    assert out["receipt_manifest"] == original["receipt_manifest"]
    atlas.save(dest/"atlas.png")
    write(dest/"candidate.json",out)
    write(dest/"manifest.json",{"schema":"tmb.studio.export.v2","skill_id":out["skill_id"],"source":material["source"],"source_sha256":sha(path),"atlas_sha256":sha(dest/"atlas.png"),"frames":meta,"contract":{k:canonical[k] for k in ("effect","shape","target_limit","cast_time","projectile_speed","range")},"original_art_frames":provenance["original_art_frames"],"derived_transition_frames":provenance["derived_transition_frames"],"owner":"PENDING","native":"NOT_EXECUTED","pve":"HOLD"})
    # Actual source contact sheet at configured display size, dark and light.
    sheet = Image.new("RGB",(1000, len(phases)*210*2),(22,26,34))
    draw=ImageDraw.Draw(sheet)
    for n,phase in enumerate(phases):
        for bg_i,bg in enumerate(((23,29,38),(210,201,187))):
            y=(n*2+bg_i)*210
            draw.rectangle((0,y,999,y+209),fill=bg)
            draw.text((8,y+5),phase["id"]+" / "+("dark" if bg_i==0 else "light"),fill="white" if bg_i==0 else "black")
            ids=phase["frames"]
            for j,i in enumerate(ids):
                cell=source.crop((i%cols*w,i//cols*h,i%cols*w+w,i//cols*h+h))
                # Tile preview may shrink to fit all poses; manifest stores true intended width.
                size=min(int(phase["width"]), 990//len(ids)-4, 180)
                cel=cell.resize((size,size),Image.Resampling.LANCZOS)
                sheet.paste(cel,(j*(990//len(ids))+5,y+23),cel)
    sheet.save(dest/"source_review.png")
    print("STUDIO_COMPILE_OK frames="+str(cursor)+" OWNER=PENDING PVE=HOLD")

def stage(root, dest):
    # For CI disposable checkout only. Never write to a user's working source by default.
    root, dest = root.resolve(), dest.resolve()
    candidate=read(dest/"candidate.json"); registry=read(root/REG)
    if not registry.get("review_only") or candidate.get("native_ready"): raise ValueError("not review only")
    target=root/OUT
    if target.exists(): raise ValueError("candidate directory exists")
    target.mkdir(parents=True)
    import shutil
    shutil.copyfile(dest/"atlas.png",target/"atlas.png")
    registry["entries"]=[candidate]
    registry["native_batches"]={candidate["school"]:{"expected_count":1}}
    write(root/REG,registry)
    print("STAGED_DISPOSABLE_FACTORY_ONLY")

if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--root",type=Path,default=Path("godot"))
    p.add_argument("--project",type=Path,default=HERE/"pilot.json")
    p.add_argument("--out",type=Path,required=True)
    p.add_argument("--stage-disposable-ci",action="store_true")
    a=p.parse_args()
    compile_project(a.root,read(a.project),a.out)
    if a.stage_disposable_ci: stage(a.root,a.out)
