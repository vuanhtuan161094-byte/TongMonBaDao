"""Recover only lost review PNGs from exact successful L01 editable artifacts."""
import bpy,sys,json,hashlib,shutil,traceback
from pathlib import Path
src,out,gv=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:-1])
group=sys.argv[-1];assert group in ("M","W")
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
source_sha=sha(src)
bpy.ops.wm.open_mainfile(filepath=str(src))
ids=["M01","M02","M04","M05","M06","M07","M08"] if group=="M" else ["W%02d"%i for i in range(1,9)]
assert set(s.name for s in bpy.data.scenes)==set(ids)
rows=[];errors=[]
def receipt():
    (out/"review_receipt.json").write_text(json.dumps(sorted(rows,key=lambda r:r["id"]),indent=2))
    (out/"errors.json").write_text(json.dumps(errors,indent=2))
if group=="M":
    row=next(r for r in json.loads((gv/"review_receipt.json").read_text()) if r["id"]=="GV04")
    assert sha(gv/"GV04.png")==row["image_sha256"]
    shutil.copy2(gv/"GV04.png",out/"M03.png")
    rows.append({"id":"M03","status":"REUSED_COMPONENT_LOCK","image_sha256":sha(out/"M03.png"),"rendered_this_run":False,"source_review_artifact":17536236672,"source_editable_artifact":17535573678,"source_blend_sha256":"4bfa7b7d73588196449bbb8bd39f2e5973076d147a67257b801030846dcbfccc","canonical_activation":False})
    receipt()
for id in ids:
    try:
        s=bpy.data.scenes[id];bpy.context.window.scene=s
        assert s.camera and s.camera.data.type=="ORTHO"
        assert (s.render.resolution_x,s.render.resolution_y,s.render.resolution_percentage)==(1280,720,100)
        obs=[o for o in s.objects if o.type=="MESH" and not o.name.startswith("REVIEW_GROUND")]
        for o in obs:o.data.calc_loop_triangles()
        pic=out/(id+".png");s.render.filepath=str(pic)
        bpy.ops.render.render(write_still=True)
        assert pic.is_file() and pic.stat().st_size>1000
        rows.append({"id":id,"status":"CANDIDATE_REVIEW","image_sha256":sha(pic),"source_blend_sha256":source_sha,"triangles":sum(len(o.data.loop_triangles) for o in obs),"mesh_objects":len(obs),"camera_ortho_scale":s.camera.data.ortho_scale,"camera_matrix":[list(v) for v in s.camera.matrix_world],"blender":bpy.app.version_string,"rendered_this_run":True,"recovery_only":True,"static_only":True,"canonical_activation":False})
        print("L01_RECOVERED",id,flush=True)
    except Exception as e:
        errors.append({"id":id,"error":str(e),"trace":traceback.format_exc()});print(traceback.format_exc(),flush=True)
    receipt()
assert sha(src)==source_sha,"saved master changed"
(out/"library_receipt.json").write_text(json.dumps({"source_ci":51224874912,"source_editable_artifact":17616873396 if group=="M" else 17618053158,"source_blend_sha256":source_sha,"source_unchanged":True,"recovery_only":True,"static_only":True,"canonical_activation":False},indent=2))
assert not errors,errors
assert len(rows)==8
