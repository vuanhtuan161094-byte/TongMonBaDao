#!/usr/bin/env python3
"""Post-reset BATCH10: reproducible source-derived art refinement and native review staging.
No production catalog, combat, Save or project files are written.
"""
import argparse
import hashlib
import json
import re
import shutil
from pathlib import Path
from PIL import Image, ImageChops, ImageFilter, ImageOps

IDS = ("F01","P02","F03","P04","F05","F06","F07","P07","F08","F10")
# shadow, middle, highlight, tint strength; shared dark ink undercoat protects light terrain.
PALETTE = {
    "F01": ("26334c","64c7ed","f5ffff",.60),
    "P02": ("573518","e7ae48","fff2b7",.82),
    "F03": ("163f50","4fc5bf","e9fffa",.72),
    "P04": ("49365c","e2bb70","fff5df",.70),
    "F05": ("253b51","71aebd","d7f4ef",.64),
    "F06": ("312048","9779db","f5eaff",.73),
    "F07": ("6b241f","ff672d","fff0b3",.93),
    "P07": ("591e2d","d83126","ffb167",.96),
    "F08": ("193b63","59a3f3","e3faff",.74),
    "F10": ("29324c","a8cce9","fff4ce",.64),
}
ACTOR = "labs/character_family/aschar_v9_batch1/"
MONSTER = "assets/actors/v5_sa_monster_1113031_1/animations.tres"
LAB = "labs/combat_lab/sword_batch6_20261124/"
C = 192

def digest(b):
    return hashlib.sha256(b).hexdigest()

def git_blob(b):
    return hashlib.sha1(("blob %d\0" % len(b)).encode()+b).hexdigest()

def refine(cell, sid, clip):
    # Do not paint hit geometry or change alpha topology by resampling the core.
    a = cell.getchannel("A")
    low,mid,hi,mix = PALETTE[sid]
    if sid == "F06" and clip < 2:
        low,mid,hi,mix = ("30374b","b1c9ed","f3ffff",.60)
    if sid == "P07" and clip == 1:
        low,mid,hi,mix = ("721f28","f05b31","ffdb86",.94)
    lum = ImageOps.autocontrast(ImageOps.grayscale(cell.convert("RGB")), mask=a.point(lambda x:255 if x>32 else 0))
    tinted = ImageOps.colorize(lum,"#"+low,"#"+hi,mid="#"+mid,blackpoint=0,whitepoint=255,midpoint=135)
    core = Image.blend(cell.convert("RGB"),tinted,mix).convert("RGBA")
    core.putalpha(a)
    # Narrow ink silhouette, not a broad glowing fog; low-alpha fringe remains soft.
    silhouette = a.point(lambda x: int(min(255,max(0,(x-18)*1.20))))
    ink_alpha = ImageChops.subtract(silhouette.filter(ImageFilter.MaxFilter(5)),a).point(lambda x:int(x*.80))
    ink = Image.new("RGBA",cell.size,tuple(bytes.fromhex(low))+(0,))
    ink.putalpha(ink_alpha)
    ink.alpha_composite(core)
    # Close fine interior gaps only on thin readable material; source silhouettes stay bounded.
    # Original pixels are composited on top, not repainted or removed.
    if sid in ("F10","P02","P04","F08","P07"):
        kernel = 7 if sid == "F10" and clip in (0,2) else 3
        closed = a.filter(ImageFilter.MaxFilter(kernel)).filter(ImageFilter.MinFilter(kernel))
        gap = ImageChops.subtract(closed,a).point(lambda x:min(230,int(x*1.35)))
        fill = Image.new("RGBA",cell.size,tuple(bytes.fromhex(mid))+(0,))
        fill.putalpha(gap)
        fill.alpha_composite(ink)
        return fill
    return ink

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--repo",type=Path,default=Path("."))
    ap.add_argument("--stage",type=Path,required=True)
    ap.add_argument("--output",type=Path,required=True)
    args=ap.parse_args()
    repo=args.repo.resolve(); stage=args.stage.resolve(); out=args.output.resolve()
    if stage == repo or repo in stage.parents or out == repo or repo in out.parents:
        raise SystemExit("Review output must be disposable, outside repository")
    src=repo/"source_art/vfx/sword_postreset_batch10"
    godot=repo/"godot"
    stage.mkdir(parents=True,exist_ok=True)
    out.mkdir(parents=True,exist_ok=True)
    m=json.loads((src/"manifest.json").read_text())
    records={r["id"]:r for r in m["records"]}
    assert set(records)==set(IDS)
    atlas_out=out/"atlases"; atlas_out.mkdir(exist_ok=True)
    review=Image.new("RGB",(C*6,100+len(IDS)*C),"#15222b")
    from PIL import ImageDraw
    d=ImageDraw.Draw(review)
    d.text((12,12),"BATCH10 | source-derived contrast review | left dark / right light",fill="white")
    receipt=[]
    for i,sid in enumerate(IDS):
        record=records[sid]
        b=(repo/record["path"]).read_bytes()
        assert git_blob(b)==record["blob"],sid
        with Image.open(repo/record["path"]) as source:
            source.load()
            assert source.size==(1536,576)
            source=source.convert("RGBA")
        result=Image.new("RGBA",source.size)
        stats=[]
        for k in range(24):
            x,y=k%8*C,k//8*C
            original=source.crop((x,y,x+C,y+C))
            frame=refine(original,sid,k//8)
            alpha=frame.getchannel("A")
            assert alpha.getbbox(),(sid,k)
            # Keep every original opaque pixel; no clipped outline.
            assert not ImageChops.subtract(original.getchannel("A"),alpha).getbbox(),(sid,k,"core lost")
            edge=max(alpha.crop((0,0,C,1)).getextrema()[1],alpha.crop((0,C-1,C,C)).getextrema()[1],
                     alpha.crop((0,0,1,C)).getextrema()[1],alpha.crop((C-1,0,C,C)).getextrema()[1])
            assert edge<=3,(sid,k,"edge",edge)
            result.paste(frame,(x,y))
            stats.append({"frame":k,"bbox":alpha.getbbox(),"max_alpha":alpha.getextrema()[1],"edge":edge})
        dest=atlas_out/(sid+".png")
        result.save(dest)
        with Image.open(dest) as saved:
            assert saved.convert("RGBA").tobytes()==result.tobytes()
        for mode in range(2):
            for c in range(3):
                sample=result.crop((3*C,c*C,4*C,(c+1)*C))
                bg=Image.new("RGBA",(C,C),"#26343c" if mode==0 else "#c8d4bd")
                bg.alpha_composite(sample)
                review.paste(bg.convert("RGB"),((mode*3+c)*C,100+i*C))
        d.text((4,101+i*C),sid,fill="white")
        receipt.append({"id":sid,"source_blob":record["blob"],"sha256":digest(dest.read_bytes()),
                        "clips":record["clips"],"frames":stats})
    review.save(out/"source_dark_light.png")
    (out/"source_receipt.json").write_text(json.dumps({"status":"SOURCE_DERIVED_REVIEW_NOT_OWNER_APPROVAL","records":receipt},ensure_ascii=False,indent=2))
    # Same real AS48 body, separate sword, sockets and moving Source A monster as existing Sword Lab.
    paths=[ACTOR+"assets/atlases/AS48_attack_front_consistency_v2_atlas.png",
           ACTOR+"assets/weapons/AS48_KIEMTU_JIAN_CANDIDATE.png",
           ACTOR+"meta/AS48_ATTACK_FRONT_SOCKET_V9_3.json",MONSTER]
    paths+=re.findall(r'path="res://([^"\s]+)"',(godot/MONSTER).read_text())
    for p in set(paths):
        target=stage/p; target.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(godot/p,target)
        assert digest(target.read_bytes())==digest((godot/p).read_bytes()),p
    dest=stage/LAB
    dest.mkdir(parents=True,exist_ok=True)
    shutil.copy2(godot/LAB/"premium_batch10_review.gd",dest)
    shutil.copy2(godot/LAB/"premium_batch10_review.tscn",dest)
    shutil.copytree(atlas_out,dest/"premium_batch10_generated",dirs_exist_ok=True)
    project=(godot/"project.godot").read_text()
    project=re.sub(r'(?m)^run/main_scene=.*$', 'run/main_scene="res://'+LAB+'premium_batch10_review.tscn"',project)
    (stage/"project.godot").write_text(project)
    print("PREMIUM_BATCH10_SOURCE_PASS=10/10 FRAME_PASS=240/240 SOURCE_DERIVED=true")
    print("PREMIUM_BATCH10_STAGE_PASS actor=AS48_FRONT monster=SOURCE_A gameplay=HOLD")
if __name__=="__main__":
    main()
