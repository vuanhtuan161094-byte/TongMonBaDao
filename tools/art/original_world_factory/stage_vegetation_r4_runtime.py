#!/usr/bin/env python3
"""MAP01 VEG-R4 runtime transfer. Immutable CI399 + CI393; no Blender rebake.
Only add sidecars. Preserve original manifest PNGs, registration and Save."""
import argparse, hashlib, json, math, shutil
from pathlib import Path
from PIL import Image
RECEIPT="2fc88c2b3168b1ace5f52a45e2939ce663a88941dbf37cd6c30aaf6cafdd85bb"
BLEND="f9c744ddd6ec096740b8186b0ce62a242ede46071971f39387eb27a3e563b04d"
BASE="c9f529f7c098330e525315cf4934fb7e1287236445b81716e6f5fdb11fac9552"
LIVING="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
ENV="f42c0918c6c7bafac02714933e427341ddef48823f892f002f829cb8ab0358cf"
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
BUDGET=112*1024**2
ANNEX=(
    ("scenery_3_1","art_0148",(365,137,127,180)),
    ("scenery_4_0","art_0183",(365,296,137,189)),
    ("scenery_1_1","art_0198",(82,242,108,157)),
    ("scenery_1_2","art_0267",(503,322,112,162)),
    ("scenery_2_0","art_0215",(798,1037,120,192)),
    ("scenery_4_0","art_0166",(848,405,56,64)),
    ("scenery_3_1","art_0734",(73,422,42,34)),
)
ENV_KEEP={"ground_2_1.png","ground_3_1.png","main_hall_0.png","living/common_hall.png"}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding="utf-8"))
def dump(p,d):p.write_text(json.dumps(d,indent=2,sort_keys=True),encoding="utf-8")
def verified(path,h):assert path.is_file() and sha(path)==h,path
def png(im,p):
    p.parent.mkdir(parents=True,exist_ok=True)
    assert im.mode=="RGBA"
    im.save(p,compress_level=5)
    return {"file":str(p.relative_to(ROOT)),"size":list(im.size),"sha256":sha(p),"bytes":im.width*im.height*4}
def main(a):
    global ROOT
    ROOT=a.runtime
    verified(a.coverage/"vegetation_receipt.json",RECEIPT)
    verified(a.coverage/"TMB_IMPERIAL_VEGETATION_R1.blend",BLEND)
    verified(ROOT/"manifest.json",BASE)
    verified(ROOT/"living/complete_manifest.json",LIVING)
    verified(a.environment/"manifest.json",ENV)
    r=load(a.coverage/"vegetation_receipt.json");c=r["coverage"]
    assert r["art_revision"]=="VEG_R3_TOTAL_BOTANICAL_REBUILD" and r["source_blend_sha256"]==SOURCE
    assert r["candidate_blend_sha256"]==BLEND and r["living_manifest_sha256"]==LIVING
    assert c["coverage_complete"] and c["render_complete"] and c["source_blend_unmodified"] and not c["runtime_activated"]
    assert c["group_count"]==20 and c["new_count"]==17 and c["reused_count"]==3 and c["placement_count"]==825
    manifest=load(ROOT/"living/complete_manifest.json")
    groups={k:v for k,v in manifest["groups"].items() if v["kind"]=="scenery"}
    assert set(groups)==set(r["renders"]) and len(groups)==20
    assert len(set(i for g in groups.values() for i in g["members"]))==sum(len(g["members"]) for g in groups.values())==825
    dst=ROOT/"vegetation_r4";envdst=ROOT/"environment_r1"
    assert not dst.exists() and not envdst.exists()
    dst.mkdir();envdst.mkdir()
    variants={};low_total=0;high_total=0
    for key,g in sorted(groups.items()):
        row=r["renders"][key];name=g["file"];rel="living/"+name
        assert name==key+".png" and row["file"]==name
        assert row["base_size"]==g["size"] and row["world_zero_px"]==g["world_zero_px"]
        assert row["members"]==g["members"] and row["projection"]==g["projection"]==[25,13]
        assert row["base_sha256"]==g["sha256"] and row["pixel_scale"]==1.5
        verified(ROOT/rel,g["sha256"]);verified(a.coverage/name,row["sha256"])
        with Image.open(a.coverage/name) as im:
            assert im.mode=="RGBA" and list(im.size)==row["size"]
            assert list(im.size)==[round(v*1.5) for v in g["size"]]
            box=im.getchannel("A").getbbox();assert box
            # Integer even base-pixel edges make both 0.5x and 1.5x exact.
            x0=max(0,2*math.floor(box[0]/3)-2);y0=max(0,2*math.floor(box[1]/3)-2)
            x1=min(g["size"][0],2*math.ceil(box[2]/3)+2);y1=min(g["size"][1],2*math.ceil(box[3]/3)+2)
            assert not any(v%2 for v in (x0,y0,x1,y1))
            w,h=x1-x0,y1-y0
            hi=im.crop(tuple(round(v*1.5) for v in (x0,y0,x1,y1)))
            assert hi.size==(w*3//2,h*3//2)
            assert hi.getchannel("A").getbbox()
            # Actual new CI399 pixels, not rescaled old scenery.
            lo=hi.resize((w//2,h//2),Image.Resampling.LANCZOS)
            hd=png(hi,dst/"hd"/name);ld=png(lo,dst/"low"/name)
        low_total+=ld["bytes"];high_total+=hd["bytes"]
        variants[rel]={"group":key,"base_size":g["size"],"crop":[x0,y0,w,h],"base_sha256":g["sha256"],
            "source_sha256":row["sha256"],"world_zero_px":g["world_zero_px"],"members":g["members"],"low":ld,"hd":hd}
    # The seven decorative annex regions were authored against original
    # alpha masks. CI399 changes silhouettes, and several old subregions
    # would cut off the new plant. Preserve those exact existing stamps
    # without retaining/loading entire legacy source atlases at runtime.
    annex={};annex_total=0
    for group,ident,(x,y,w,h) in ANNEX:
        g=groups[group];p=ROOT/"living"/g["file"];verified(p,g["sha256"])
        with Image.open(p) as im:
            assert im.mode=="RGBA" and x+w<=im.width and y+h<=im.height
            cut=im.crop((x,y,x+w,y+h));assert cut.getchannel("A").getbbox()
            row=png(cut,dst/"annex"/(ident+".png"))
        row.update({"group":group,"source_region":[x,y,w,h],"base_sha256":g["sha256"]})
        annex[ident]=row;annex_total+=row["bytes"]
    e=load(a.environment/"manifest.json")
    assert e["source_unchanged"] and e["source_blend_sha256"]==SOURCE
    assert e["base_manifest_sha256"]==BASE and e["living_manifest_sha256"]==LIVING
    assert e["schema"]=="tmb.map01.environment_r1.candidate.v1" and len(e["variants"])==7
    for rel,row in e["variants"].items():verified(a.environment/rel,row["sha256"]);verified(ROOT/rel,row["base_sha256"])
    # Do NOT stage the three superseded old-geometry ENV scenery textures.
    e["variants"]={k:v for k,v in e["variants"].items() if k in ENV_KEEP}
    assert set(e["variants"])==ENV_KEEP
    for rel,row in e["variants"].items():
        p=envdst/rel;p.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(a.environment/rel,p);verified(p,row["sha256"])
        with Image.open(p) as im:assert im.mode=="RGBA" and list(im.size)==row["size"]
    e["reused_manifest_sha256"]=ENV;e["scope"]="CI393 ground and hall only; CI399 replaces old scenery"
    dump(envdst/"manifest.json",e)
    assert low_total+annex_total<25*1024**2 and high_total<217*1024**2
    out={"schema":"tmb.map01.vegetation_r4.runtime.v1","source_receipt_sha256":RECEIPT,"source_blend_sha256":BLEND,
        "source_run":48948522907,"source_commit":"29addd80968ab55a47eaba3417908820f6fbeeae",
        "base_manifest_sha256":BASE,"living_manifest_sha256":LIVING,"placements":825,
        "variants":variants,"annex":annex,"annex_policy":"seven original isolated stamps; exact existing footprint/anchor",
        "low_bytes":low_total,"annex_bytes":annex_total,"reserved_bytes":low_total+annex_total,
        "all_hd_bytes":high_total,"budget":BUDGET,"environment_manifest_sha256":sha(envdst/"manifest.json"),
        "new_sidecar_png_bytes":sum(p.stat().st_size for p in [*dst.rglob("*.png"),*envdst.rglob("*.png")]),
        "source_unchanged":True}
    dump(dst/"manifest.json",out)
    verified(ROOT/"manifest.json",BASE);verified(ROOT/"living/complete_manifest.json",LIVING)
    for key,g in groups.items():verified(ROOT/"living"/g["file"],g["sha256"])
    print("MAP01_VEG_R4_RUNTIME_STAGE_PASS",20,825,low_total,annex_total,high_total,BUDGET,flush=True)
if __name__=="__main__":
    p=argparse.ArgumentParser()
    for key in ("runtime","coverage","environment"):p.add_argument("--"+key,type=Path,required=True)
    main(p.parse_args())
