"""AG00: evidence-based inventory of exact PXT04-06 review registries.
KEEP_SOURCE is an input permission, never visual acceptance.
"""
import argparse,hashlib,json
from pathlib import Path
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text())
def check_chunks(root,rows):
    for c in rows:assert sha(root/c["file"])==c["sha256"],c["file"]
def audit(a,b,c,out):
    r4=load(a/"registry.json");r5=load(b/"registry.json");r6=load(c/"registry.json");p6=load(c/"provenance.json")
    assert len(r4["assets"])==33 and len(r4["maps"])==30
    assert not any(m["physical_activation"] for m in r4["maps"])
    assert r5["art_iteration"]=="PXT05_R2_BLOCKER_REPAIR" and r6["revision"]=="PXT06_R1_ART_DIRECTION"
    assert r5["source_registry_sha256"]==r6["source_registry_sha256"]
    assert not r5["physical_activation"] and not r6["physical_activation"]
    for p in r4["pages"]:assert sha(a/p["file"])==p["sha256"]
    for s in r4["terrain_studies"]:check_chunks(a,s["chunks"])
    check_chunks(b,r5["chunks"]);check_chunks(c,r6["chunks"])
    assert len(p6["assets"])==11 and sha(c/"provenance.json")==r6["source_manifest_sha256"]
    records=[]
    def add(source,asset,group,decision,reason,metadata=None):
        records.append(dict(source=source,asset=asset,group=group,decision=decision,reason=reason,metadata=metadata or {},visual_approved=False))
    for x in r4["assets"]:
        aid=x["id"]
        if any(y in aid for y in ("bamboo","fern","pine","reed","fallen_tree")):g="AG03"
        elif any(y in aid for y in ("rock","boulder","crag","cliff")):g="AG02"
        elif "lotus_pool" in aid:g="AG04"
        else:g="AG05"
        add("PXT04",aid,g,"REFERENCE_ONLY","Retain exact atlas and pivot for comparison; no automatic import into new style.",{"size":x["size"],"lod":x["lod"]})
    for s in r4["surfaces"]:add("PXT04",s["chunk"],"AG01","REFERENCE_ONLY","Legacy original ground surface; not a new material approval.",{"sha256":s["sha256"]})
    for s in r4["terrain_studies"]:
        for f in s["baked_landscapes"]["features"]:
            add("PXT04",s["map_id"]+"/"+f["id"],"AG00","REFERENCE_ONLY","Historical baked feature; no full-map reuse.",f)
    for k,v in r5["scene"]["counts"].items():
        g="AG03" if k in ("bamboo_clumps","bamboo_culms","fern_clumps","flower_clumps","blossom_trees") else ("AG02" if k=="rock_formations" else "AG05")
        add("PXT05_R2",k,g,"REWORK","Retain silhouette and palette reference; author reusable modules independent of old map.",{"count":v})
    add("PXT05_R2","pigment","AG01","REWORK","Ground color direction better than raw PXT06 but flat.",r5["material_counts"])
    add("PXT05_R2","river_continuous_depth","AG04","DROP_FROM_NEW_KIT","Ribbon water and sharp banks rejected visually.")
    add("PXT05_R2","baked illumination","AG06","REFERENCE_ONLY","Retain comparison only.")
    for aid,x in p6["assets"].items():
        g="AG01" if x["kind"]=="material" else ("AG02" if "rock" in aid else "AG03")
        decision="KEEP_SOURCE" if x["kind"]=="material" or "rock" in aid or aid in ("fern_02","weed_plant_02","shrub_02") else "DROP_FROM_NEW_KIT"
        reason="Retain CC0 raw material/mesh; art-direct palette, scale and shading before approval." if decision=="KEEP_SOURCE" else "Rejected shrub_04 as bamboo canopy substitute."
        add("PXT06",aid,g,decision,reason,x)
    add("PXT06","double-eave pavilion","AG05","KEEP_SOURCE","Best architecture geometry candidate; extract individual asset and rework material.")
    add("PXT06","arched bridge","AG05","KEEP_SOURCE","Extract module, refine timber and foundations.")
    add("PXT06","stone lantern","AG05","REWORK","Author independent ornament module.")
    add("PXT06","jade creek","AG04","DROP_FROM_NEW_KIT","Flat uniform water and artificial shoreline.")
    add("PXT06","bamboo culms and shrub canopy","AG03","DROP_FROM_NEW_KIT","Bare stems, unsuitable canopy; new bamboo leaf sprays required.")
    add("PXT06","lighting","AG06","REWORK","Compare controlled warm, jade, and mist lighting in same small studio.")
    evidence={}
    for key,folder,run,commit in (("PXT04",a,49573049739,"282e77897bbb32f063ff6df0880048d733c0efc2"),("PXT05_R2",b,49583784574,"87ff7cb798667c35e9fcdd233e4d6ce3589e0ce8"),("PXT06",c,49608456187,"5227cdbecd7553d8135692548ef3a4a109f33a6a")):
        evidence[key]={"run":run,"commit":commit,"registry_sha256":sha(folder/"registry.json"),"captures":[{"file":p.name,"sha256":sha(p)} for p in sorted(folder.glob("*_godot.png"))]}
        assert len(evidence[key]["captures"]) in (9,5,7)
    out.mkdir(parents=True,exist_ok=True)
    data={"revision":"PXT07_AG00_SOURCE_AUDIT","authority":"art_study_only","physical_activation":False,"map_composition":False,"approval":"PENDING_PER_GROUP_VISUAL","source_evidence":evidence,"source_blend_sha256":r6["scene"]["blend_sha256"],"source_manifest_sha256":r6["source_manifest_sha256"],"records":records,"groups":["AG01","AG02","AG03","AG04","AG05","AG06A","AG06B","AG06C"]}
    (out/"audit.json").write_text(json.dumps(data,indent=2));(out/"provenance.json").write_bytes((c/"provenance.json").read_bytes())
    print("AG00_AUDIT",len(records),{d:sum(x["decision"]==d for x in records) for d in sorted(set(x["decision"] for x in records))},flush=True)
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("pxt04");p.add_argument("pxt05");p.add_argument("pxt06");p.add_argument("out");a=p.parse_args();audit(*(Path(x) for x in (a.pxt04,a.pxt05,a.pxt06,a.out)))
