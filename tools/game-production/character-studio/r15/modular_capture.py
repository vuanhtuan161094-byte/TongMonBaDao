"""R15 isolated modular visibility audition on the existing source motion.
Requires the exact private archive and completed R15/R14 recovery workspace,
including the original capture geometry and renderer. No retarget or rig edit.
This is equip/unequip proof, not a new compatible wardrobe or runtime skin.
"""
import argparse, hashlib, json, math, os, subprocess, sys, zipfile
from pathlib import Path
import numpy as np

PIN="c2645417cb434aaa9edf56fb7143a66257cc81e8a41e8528b2e80dce25720dc7"
SIZES=(3859,619,153,5633,292,281,240,240,1380)
CLIPS={0:78,3:66,4:38}
SLOTS=("Body","Hair","HeadModule","Face","BackWeapon","HeldSword","SleeveR","SleeveL","Lining")
PROFILES={"original":(),"back_off":(4,),"head_off":(2,),"held_off":(5,)}
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def profile_for(frame,n):
    # Select appearance only, keep pose index and original camera untouched.
    return ("original","back_off","head_off")[min(2,3*frame//n)]
def main():
    p=argparse.ArgumentParser()
    p.add_argument("--archive",required=True,type=Path)
    p.add_argument("--workspace",required=True,type=Path)
    p.add_argument("--out",required=True,type=Path)
    args=p.parse_args()
    assert sha(args.archive)==PIN,"Exact R15 archive required"
    workspace=args.workspace.resolve();out=args.out.resolve()
    assert out!=workspace and workspace not in out.parents,"Separate review output required"
    out.mkdir(parents=True,exist_ok=False)
    with zipfile.ZipFile(args.archive) as z:
        names=z.namelist()
        # Verify actual capture bytes against archive if present. Otherwise do
        # not silently trust regenerated data: use original replay first.
        for n in CLIPS:
            path=workspace/"out"/f"{n}.bin"
            matches=[s for s in names if s==f"out/{n}.bin" or s.endswith(f"/out/{n}.bin")]
            if len(matches)!=1:raise SystemExit(f"R15 archive has no unique captured geometry out/{n}.bin; recover/replay original first")
            digest=hashlib.sha256()
            with z.open(matches[0]) as f:
                for block in iter(lambda:f.read(1024*1024),b""):digest.update(block)
            assert digest.hexdigest()==sha(path),"Captured geometry mismatch"
    os.chdir(workspace)
    sys.path.insert(0,str(workspace));sys.path.insert(1,str(workspace.parent/"r14"))
    # Use identical source initialization as R15/capture.py, including sleeve/lining materials.
    from build import sizes,src
    from render import render,ct,lib
    assert tuple(sizes[:9])==SIZES and len(src)>=9
    from PIL import Image,ImageDraw,ImageFont
    font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",23)
    movie=out/"TMB_R15_module_visibility_motion.mp4"
    pipe=subprocess.Popen(["ffmpeg","-v","error","-y","-f","rawvideo","-s","1280x720","-pix_fmt","rgb24","-r","30","-i","-","-c:v","libx264","-preset","fast","-crf","16","-pix_fmt","yuv420p","-movflags","+faststart",str(movie)],stdin=subprocess.PIPE)
    receipts=[];total=0
    try:
        for n,count in CLIPS.items():
            a=np.memmap(workspace/"out"/f"{n}.bin",dtype="<f4",mode="r").reshape(-1,5+sum(SIZES)*3)
            assert len(a)==count,(n,len(a),count)
            last=None
            for f,row in enumerate(a):
                original=np.split(row[5:].reshape(-1,3),np.cumsum(SIZES)[:-1])
                profile=profile_for(f,len(a));hidden=PROFILES[profile]
                pos=[np.empty((0,3),dtype=np.float32) if i in hidden else v for i,v in enumerate(original)]
                if profile!=last:
                    receipts.append({"global_frame":total,"clip":n,"source_frame":f,"profile":profile,"hidden":[SLOTS[i] for i in hidden],"pose_sha256":hashlib.sha256(row.tobytes()).hexdigest(),"reset":False});last=profile
                lib.stage(ct.c_float(f/30),ct.c_float(n))
                pixels=render(pos,*row[:5],1280,720,2)
                im=Image.fromarray(pixels);d=ImageDraw.Draw(im)
                d.text((30,24),f"R15 | CLIP {n:02d} | {profile} | frame {f:03d}",font=font,fill="white")
                pipe.stdin.write(np.asarray(im).tobytes());total+=1
    finally:pipe.stdin.close()
    assert pipe.wait()==0
    subprocess.run(["ffmpeg","-v","error","-xerror","-i",str(movie),"-f","null","-"],check=True)
    (out/"receipt.json").write_text(json.dumps({"parent_archive_sha256":PIN,"frames":total,"fps":30,"switches":receipts,"scope":"existing baked motion and same mesh visibility only, not shared skeleton or new garment fit","movie_sha256":sha(movie)},indent=2))
if __name__=="__main__":main()
