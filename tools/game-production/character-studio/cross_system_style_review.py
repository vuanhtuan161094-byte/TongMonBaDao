"""Cross-system art audition: compare the exact existing map and concept board.
Offline diagnostic; no runtime assets, gameplay or canonical art changes.
Usage: python cross_system_style_review.py R01.zip golden_A.zip board.png out/
Requires Pillow, numpy, opencv-python. Use exact source bytes.
"""
import sys, io, json, zipfile, hashlib
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np
import cv2
r01,golden,board_path,out=map(Path,sys.argv[1:])
out.mkdir(parents=True,exist_ok=True)
sha=lambda b:hashlib.sha256(b).hexdigest()
with zipfile.ZipFile(r01) as z:
    map_bytes=z.read("approved_master.png")
    actor_bytes=z.read("runtime/actor.png")
    native=z.read("godot_occlusion.png")
with zipfile.ZipFile(golden) as z:
    golden_bytes=z.read("approved_master.png")
assert sha(map_bytes)=="115277087f053ab7f72b3067b6ecd98ebd673d720e26088596cf1c138b7e1af3"
assert sha(actor_bytes)=="dd2a932a0ede2efd5ffa048bce35b84bdf70380996e82d1fdfaffdd7c266cb2e"
assert sha(golden_bytes)=="d54d70e95ccf28fdcc2993b163b86f7887537eb5545a054fbe837e10d0bdfee3"
assert sha(board_path.read_bytes())=="6e2af1e52b233122d1b4efc482a84cde2c3bc4b5132e74feb4368a1537872450"
load=lambda b:Image.open(io.BytesIO(b)).convert("RGBA")
r01map=load(map_bytes); goldmap=load(golden_bytes); orig=load(actor_bytes)
board=np.array(Image.open(board_path).convert("RGB"))
assert board.shape==(887,1774,3)
actors=[orig]
for name,(x0,y0,x1,y1) in zip("ABC",[(105,225,480,840),(650,105,1065,840),(1200,10,1625,840)]):
    rgb=board[y0:y1,x0:x1].copy();h,w=rgb.shape[:2]
    mask=np.zeros((h,w),np.uint8)
    cv2.grabCut(cv2.cvtColor(rgb,cv2.COLOR_RGB2BGR),mask,(8,8,w-16,h-16),np.zeros((1,65),np.float64),np.zeros((1,65),np.float64),5,cv2.GC_INIT_WITH_RECT)
    alpha=np.where((mask==1)|(mask==3),255,0).astype(np.uint8)
    n,lab,stats,_=cv2.connectedComponentsWithStats(alpha)
    assert n>1
    alpha=np.where(lab==1+np.argmax(stats[1:,cv2.CC_STAT_AREA]),255,0).astype(np.uint8)
    im=Image.fromarray(np.dstack((rgb,alpha)),"RGBA");im=im.crop(im.getbbox())
    im.save(out/(name+"_diagnostic_cutout.png"));actors.append(im)
def stamp(canvas,im,x,y,h=70):
    s=im.resize((round(im.width*h/im.height),h),Image.Resampling.LANCZOS)
    canvas.alpha_composite(s,(x-s.width//2,y-s.height))
def compare(base,positions,name):
    canvas=base.copy()
    d=ImageDraw.Draw(canvas)
    for actor,xy,label in zip(actors,positions,("AS48","A","B","C")):
        x,y=xy;stamp(canvas,actor,x,y)
        d.text((x,y+8),label,anchor="mt",fill="#172b21",stroke_width=1,stroke_fill="#e9e8d2")
    canvas.save(out/name)
compare(r01map,[(480,433),(585,433),(690,433),(795,433)],"R01_70px.png")
compare(goldmap,[(355,363),(475,363),(595,385),(715,413)],"Golden_A_70px.png")
for height in (70,84):
    canvas=goldmap.copy()
    for x,y in [(470,345),(570,345),(670,345),(500,425),(600,425),(700,425)]:
        stamp(canvas,actors[2],x,y,height)
    canvas.save(out/f"B_six_clones_{height}px.png")
(out/"existing_native_R01.png").write_bytes(native)
(out/"receipt.json").write_text(json.dumps({"status":"OFFLINE_AUDITION_ONLY","map_sha256":sha(map_bytes),"golden_sha256":sha(golden_bytes),"board_sha256":sha(board_path.read_bytes()),"source_actor_sha256":sha(actor_bytes),"heights_px":[70,84],"no_native_candidate_test":True,"no_socket_or_animation_proof":True,"runtime_activation":False},indent=2))
