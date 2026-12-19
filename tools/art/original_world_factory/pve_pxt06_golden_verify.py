"""Acceptance evidence only: approved pixel parity, actual shader occlusion in Godot."""
import json,sys,hashlib
from pathlib import Path
from PIL import Image
import numpy as np
p=Path(sys.argv[1])
def rgb(n):
    im=Image.open(p/n).convert("RGB");assert im.size==(1280,720);return np.asarray(im)
ref,base,no,yes=map(rgb,("approved_master.png","godot_master.png","godot_no_occlusion.png","godot_occlusion.png"))
diff=np.abs(ref.astype(np.int16)-base.astype(np.int16))
# Exact color preservation at this review viewport. Fail closed if renderer differs.
assert not np.any(diff),{"max":int(diff.max()),"changed":int(np.any(diff,axis=2).sum())}
config=json.loads((p/"pack_receipt.json").read_text())
aw,ah=config["actor_dimensions"];rows=[]
for q in config["probes"]:
    x,y=q["x"],q["y"];sl=(slice(y-ah,y),slice(x-aw//2,x-aw//2+aw))
    changed=np.any(no[sl]!=yes[sl],axis=2);visible=np.any(no[sl]!=base[sl],axis=2)
    n=int(changed.sum());v=int(visible.sum())
    assert v>100,(q,v)
    if q["expected_hidden_fraction"]>0:assert 0<n<v,(q,n,v)
    else:assert n<=3,(q,n,v)
    rows.append({**q,"native_changed_pixels":n,"native_unoccluded_sprite_pixels":v})
r={"candidate":config["candidate"],"exact_master_pixel_parity":True,"actual_occlusion_probes":rows,"art_only":True,"runtime_integrated_into_canonical_game":False,"web_runtime_verified":False,"files":{n:hashlib.sha256((p/n).read_bytes()).hexdigest() for n in ("godot_master.png","godot_no_occlusion.png","godot_occlusion.png")}}
(p/"native_acceptance.json").write_text(json.dumps(r,indent=2))
print("GOLDEN_NATIVE_ACCEPTANCE",json.dumps(r),flush=True)
