#!/usr/bin/env python3
"""VEG-R4 source coverage: reuse exact CI396 .blend and 3 original renders.
Only render the remaining 17 registered scenery groups. No source rebuild,
geometry modification, runtime activation or edits to canonical assets."""
import argparse, math, shutil, sys
from pathlib import Path
# Blender --python does not automatically add the script directory to sys.path.
# Import the exact sibling source from the checked-out commit, not a global module.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from redesign_vegetation_r1 import (
    SOURCE,GEOMETRY,LIVING,SCHEMA,CROPS,inputs,sha,load,dump,geometry_digest,limits,
)
ACCEPTED_COMMIT="a6ad1b7df8ae747a1d9de787e42dbe57af99d505"
ACCEPTED_RUN=48945076741
ACCEPTED_RECEIPT="26fca203bf1be9db0225c146305d7932bdacb08b823e8ff7e4caa667355746df"
ACCEPTED_BLEND="f9c744ddd6ec096740b8186b0ce62a242ede46071971f39387eb27a3e563b04d"
BLEND="TMB_IMPERIAL_VEGETATION_R1.blend"
RECEIPT="vegetation_receipt.json"
REVISION="VEG_R3_TOTAL_BOTANICAL_REBUILD"
SAMPLES={
    "scenery_1_0":"e8de2eb5750768c04a21446151cee5c795e599865f5cab89ed581f9dcdb6e872",
    "scenery_2_1":"66e98a6d225e2cb071bc621e2f9217a13acbe7b1abc048ec157f7dbbbb37157b",
    "scenery_1_2":"51b8438ff958e0154ee6a0ba40a3f6b098b5f53aa125ccb44cb51d9e34385fda",
}
def registered(row,base):
    n=base["size"][0]
    assert base["size"]==[n,n] and n>0
    assert base["projection"]==[25,13] and base["pixel_scale"]==1
    assert row["file"]==base["file"] and row["base_sha256"]==base["sha256"]
    assert row["base_size"]==base["size"] and row["size"]==[round(n*1.5)]*2
    assert max(row["size"])<=4096 and row["pixel_scale"]==1.5
    assert row["projection"]==[25,13] and row["world_zero_px"]==base["world_zero_px"]
    assert row["members"]==base["members"]
def prepare(a):
    g,ids,groups=inputs(a)
    assert sha(a.accepted/RECEIPT)==ACCEPTED_RECEIPT and sha(a.accepted/BLEND)==ACCEPTED_BLEND
    r=load(a.accepted/RECEIPT)
    assert r["schema"]==SCHEMA and r["art_revision"]==REVISION
    assert r["source_blend_sha256"]==SOURCE and r["geometry_sha256"]==GEOMETRY and r["living_manifest_sha256"]==LIVING
    assert r["source_unchanged"] and not r["runtime_activated"] and r["candidate_blend_sha256"]==ACCEPTED_BLEND
    assert r["placements"]==825 and r["core_grid"]==[184,160]
    assert set(r["templates"])==set(g["scenery_templates"]) and set(r["renders"])==set(SAMPLES)==set(CROPS)
    assert sum(bool(t["geometry_changes"]) for t in r["templates"].values())==30
    assert all(t["geometry_changes"]["geometry_reused"] is False for t in r["templates"].values() if t["kind"]!="lantern")
    for k,row in groups.items():
        assert row["file"]==k+".png" and sha(a.living/row["file"])==row["sha256"],k
        assert row["size"][0]==row["size"][1] and round(row["size"][0]*1.5)<=4096
    for k,h in SAMPLES.items():
        row=r["renders"][k];registered(row,groups[k])
        assert row["sha256"]==h and sha(a.accepted/row["file"])==h,k
    assert sum(len(groups[k]["members"]) for k in SAMPLES)==188
    assert sum(len(groups[k]["members"]) for k in groups if k not in SAMPLES)==637
    assert sum(round(v["size"][0]*1.5)**2 for v in groups.values())==119752704
    return g,ids,groups,r
def check_scene(bpy,g,ids,r):
    bpy.context.view_layer.update()
    inst={"_".join(o.name.split("_",2)[:2]):o for o in bpy.data.collections["IMPERIAL_NATIVE_SCENERY"].objects}
    assert set(inst)==set(ids)
    for k,o in inst.items():
        row=ids[k]
        assert o.instance_type=="COLLECTION" and o.instance_collection.name==row["template"],k
        assert max(abs(o.matrix_world[i][j]-row["matrix_world"][i][j]) for i in range(4) for j in range(4))<1e-5,k
    assert geometry_digest(inst.values())==r["placement_digest"]
    protected=[bpy.data.objects[row["name"]] for rows in [*g["architecture"].values(),*g["environment"].values()] for row in rows]
    protected.extend(bpy.data.objects[row["name"]] for k,rows in g["scenery_templates"].items() if "_lantern_" in k for row in rows)
    assert geometry_digest(protected)==r["protected_digest"]
    assert sum(map(len,g["architecture"].values()))==11956
    templates=[]
    for name,t in r["templates"].items():
        obs=[o for o in bpy.data.collections[name].objects if o.type=="MESH"]
        assert obs,name
        if t["kind"]!="lantern":
            q=t["geometry_changes"]
            assert len(obs)==1 and obs[0].name==q["new_mesh"],name
            assert len(obs[0].data.vertices)==q["vertices"] and len(obs[0].data.polygons)==q["faces"],name
        lo,hi,rad=limits([tuple(o.matrix_world@v.co) for o in obs for v in o.data.vertices])
        assert max(abs(lo[j]-t["new_bounds"][0][j]) for j in range(3))<3e-5,name
        assert max(abs(hi[j]-t["new_bounds"][1][j]) for j in range(3))<3e-5,name
        assert abs(rad-t["new_radius"])<3e-5,name
        templates.extend(obs)
    return inst,geometry_digest(templates)
def render(a):
    import bpy
    from mathutils import Vector
    from bpy_extras.object_utils import world_to_camera_view
    g,ids,groups,r=prepare(a)
    src=Path(bpy.data.filepath)
    assert src.resolve()==(a.accepted/BLEND).resolve() and sha(src)==ACCEPTED_BLEND
    assert not any(a.out.iterdir()),"coverage output must start empty"
    instances,template_digest=check_scene(bpy,g,ids,r)
    # Preserve exact accepted bytes, including the editable Blender source.
    shutil.copyfile(src,a.out/BLEND)
    shutil.copyfile(a.accepted/RECEIPT,a.out/"ci396-vegetation_receipt.json")
    for k in SAMPLES:
        name=r["renders"][k]["file"]
        shutil.copyfile(a.accepted/name,a.out/name)
        compare="compare_"+k+".png"
        shutil.copyfile(a.accepted/compare,a.out/compare)
        assert sha(a.out/name)==SAMPLES[k]
    r["coverage"]={"schema":"tmb.map01.vegetation_r3.full_coverage.v1","accepted_commit":ACCEPTED_COMMIT,
        "accepted_run":ACCEPTED_RUN,"accepted_receipt_sha256":ACCEPTED_RECEIPT,"accepted_blend_sha256":ACCEPTED_BLEND,
        "template_digest":template_digest,"reused_groups":sorted(SAMPLES),"rendered_groups":[],
        "placements":825,"coverage_complete":False,"runtime_activated":False,"source_blend_unmodified":False}
    dump(a.out/RECEIPT,r)
    scene=bpy.context.scene;oldcam=scene.camera;rotation=oldcam.rotation_euler.copy();R=rotation.to_matrix()
    right,up,toward=(R@Vector(v) for v in ((1,0,0),(0,1,0),(0,0,1)))
    cam=bpy.data.objects.new("VEG_R4_COVERAGE_CAMERA",bpy.data.cameras.new("VEG_R4_COVERAGE_CAMERA"))
    scene.collection.objects.link(cam);cam.rotation_euler=rotation;cam.data.type="ORTHO";cam.data.clip_end=1000;scene.camera=cam
    hidden={o.name:o.hide_render for o in scene.objects}
    # Exact CI396 rendering settings and projection; no retuning or rebake.
    scene.render.engine="CYCLES";scene.cycles.device="CPU";scene.cycles.samples=12;scene.cycles.use_denoising=True;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.10;scene.cycles.max_bounces=4
    scene.render.threads_mode="FIXED";scene.render.threads=4;scene.render.film_transparent=True;scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGBA";scene.render.resolution_percentage=100;scene.render.use_border=False
    for k in sorted(set(groups)-set(SAMPLES)):
        row=groups[k];allowed={instances[i].name for i in row["members"]}
        for ob in scene.objects:
            if ob.type not in {"CAMERA","LIGHT"}:ob.hide_render=hidden[ob.name] or ob.name not in allowed
        n=row["size"][0];N=round(n*1.5);assert N<=4096
        ppu=25*math.sqrt(2);ax,ay=row["world_zero_px"]
        cam.data.ortho_scale=n/ppu;cam.location=right*((n/2-ax)/ppu)+up*((ay-n/2)/ppu)+toward*200
        scene.render.resolution_x=N;scene.render.resolution_y=N;bpy.context.view_layer.update()
        def px(v):
            q=world_to_camera_view(scene,cam,Vector(v));return [q.x*n,(1-q.y)*n]
        zero=px((0,0,0));assert math.dist(zero,[ax,ay])<.04,k
        for d,e in [((1,0,0),(25,13)),((0,-1,0),(-25,13))]:
            q=px(d);assert math.dist([q[j]-zero[j] for j in range(2)],e)<.04,k
        path=a.out/row["file"];assert not path.exists()
        scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True);assert path.is_file()
        r["renders"][k]={"file":path.name,"sha256":sha(path),"base_sha256":row["sha256"],"base_size":row["size"],
            "size":[N,N],"pixel_scale":1.5,"projection":[25,13],"world_zero_px":row["world_zero_px"],"members":row["members"]}
        registered(r["renders"][k],row)
        r["coverage"]["rendered_groups"].append(k)
        dump(a.out/RECEIPT,r)
        print("VEG_R4_NEW_CHUNK",k,len(allowed),N,len(r["coverage"]["rendered_groups"]),"/17",flush=True)
    # Restore temporary capture visibility before comparing exact geometry.
    for ob in scene.objects:ob.hide_render=hidden[ob.name]
    scene.camera=oldcam
    _,end_digest=check_scene(bpy,g,ids,r)
    assert end_digest==template_digest and sha(src)==ACCEPTED_BLEND and sha(a.out/BLEND)==ACCEPTED_BLEND
    assert set(r["renders"])==set(groups) and len(r["coverage"]["rendered_groups"])==17
    r["coverage"]["source_blend_unmodified"]=True
    r["coverage"]["render_complete"]=True
    dump(a.out/RECEIPT,r)
    print("VEG_R4_RENDER_COMPLETE 17 new + 3 exact reused",flush=True)
def verify(a):
    from PIL import Image,ImageDraw
    g,ids,groups,old=prepare(a);r=load(a.out/RECEIPT)
    c=r["coverage"]
    assert c["schema"]=="tmb.map01.vegetation_r3.full_coverage.v1"
    assert c["accepted_commit"]==ACCEPTED_COMMIT and c["accepted_run"]==ACCEPTED_RUN
    assert c["accepted_receipt_sha256"]==ACCEPTED_RECEIPT and c["accepted_blend_sha256"]==ACCEPTED_BLEND
    assert c["source_blend_unmodified"] and c["render_complete"] and not c["runtime_activated"]
    assert r["art_revision"]==REVISION and r["source_unchanged"] and not r["runtime_activated"]
    assert r["templates"]==old["templates"] and r["placement_digest"]==old["placement_digest"] and r["protected_digest"]==old["protected_digest"]
    assert sha(a.out/BLEND)==ACCEPTED_BLEND and sha(a.out/"ci396-vegetation_receipt.json")==ACCEPTED_RECEIPT
    assert set(c["reused_groups"])==set(SAMPLES) and set(c["rendered_groups"])==set(groups)-set(SAMPLES)
    assert len(c["rendered_groups"])==17 and len(set(c["rendered_groups"]))==17
    assert set(r["renders"])==set(groups) and len(r["renders"])==20
    assert r["placements"]==825 and r["core_grid"]==[184,160]
    assert sorted(i for row in r["renders"].values() for i in row["members"])==sorted(ids)
    sheet=Image.new("RGB",(1280,1040),(25,42,35));d=ImageDraw.Draw(sheet)
    pixels=0;total_bytes=0
    for index,(k,row) in enumerate(sorted(r["renders"].items())):
        registered(row,groups[k]);p=a.out/row["file"]
        assert sha(p)==row["sha256"],k
        if k in SAMPLES:assert row==old["renders"][k] and row["sha256"]==SAMPLES[k]
        with Image.open(p) as im:
            assert im.mode=="RGBA" and list(im.size)==row["size"],k
            alpha=im.getchannel("A");box=alpha.getbbox();assert box,k
            # Fit the actual visible alpha region, preserving aspect ratio.
            thumb=im.crop(box);thumb.thumbnail((240,224),Image.Resampling.LANCZOS)
            bg=Image.new("RGBA",(256,232),(33,55,46,255))
            bg.alpha_composite(thumb,((256-thumb.width)//2,(232-thumb.height)//2))
            x=(index%5)*256;y=(index//5)*260
            sheet.paste(bg.convert("RGB"),(x,y+24))
            d.text((x+8,y+6),k+" / "+str(len(row["members"]))+" / "+("CI396" if k in SAMPLES else "new"),fill="white")
        pixels+=row["size"][0]*row["size"][1];total_bytes+=p.stat().st_size
    assert pixels==119752704
    sheet.save(a.out/"coverage_contact.jpg",quality=88,optimize=True)
    c.update({"coverage_complete":True,"group_count":20,"reused_count":3,"new_count":17,"placement_count":825,
              "texture_pixels":pixels,"estimated_rgba_bytes":pixels*4,"png_bytes":total_bytes,
              "contact_sha256":sha(a.out/"coverage_contact.jpg")})
    dump(a.out/RECEIPT,r)
    print("VEG_R4_COVERAGE_PASS 20/20 groups; 3 reused; 17 new; 825 unchanged placements; NO RUNTIME ACTIVATION",flush=True)
if __name__=="__main__":
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    ap=argparse.ArgumentParser()
    for k in ("native","living","accepted","out"):ap.add_argument("--"+k,type=Path,required=True)
    ap.add_argument("--plan-only",action="store_true");ap.add_argument("--verify",action="store_true")
    a=ap.parse_args(argv);a.out.mkdir(parents=True,exist_ok=True)
    if a.plan_only:
        _,ids,groups,_=prepare(a);print("VEG_R4_PLAN_PASS",len(groups),len(SAMPLES),len(groups)-len(SAMPLES),len(ids),flush=True)
    elif a.verify:verify(a)
    else:render(a)
