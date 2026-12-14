#!/usr/bin/env python3
"""Verify and stage an exact, independently reviewed B2 physical forge pack.
A SHA256 pin is mandatory; no fallback to an arbitrary artifact or source.
"""
import argparse,hashlib,json,math,shutil
from pathlib import Path
from PIL import Image
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
COMPLETE="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
ROUTES="5b0d357d80937c183cd11e14a57d6c8784f6f15d5d689c274843f40052bccec1"
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    p=argparse.ArgumentParser();p.add_argument("--source",type=Path,required=True);p.add_argument("--native",type=Path,required=True);p.add_argument("--receipt-sha",required=True);a=p.parse_args()
    rp=a.source/"forge_physical_receipt.json"
    assert len(a.receipt_sha)==64 and sha(rp)==a.receipt_sha
    r=json.loads(rp.read_text(encoding="utf-8"))
    assert r["schema"]=="tmb.forge.physical.b2" and r["complete"] and r["source_unchanged"] and r["capacity_unchanged"]
    assert r["source_sha256"]==SOURCE and r["complete_manifest_sha256"]==COMPLETE and r["ci291_routes_sha256"]==ROUTES
    assert r["geometry_gate"]=="PASS_SOURCE_SAMPLED_CLEAR" and r["clear_stations"]==5 and r["clear_routes"]==15
    m=a.native/"living"/"complete_manifest.json";assert sha(m)==COMPLETE
    assert sha(a.native/"living"/"evaluated_routes.json")==ROUTES
    original=set(json.loads(m.read_text())["reused_features"]["forge"]["members"])
    assert original==set(r["closed_members"]) and len(original)==235
    kept=set(r["open_retained_members"]);removed=set(r["open_removed_members"]);assert not kept&removed and kept|removed==original
    assert (r["probe_radius"],r["body_height"],r["sample_step"],r["max_step"],r["max_spread"])==(.24,1.6,.10,.30,.28)
    stations={s["id"]:s for s in r["stations"]}
    assert set(stations)=={"F01","F02","F03","F04","F05"}
    assert all(s["status"]=="SOURCE_CLEAR" and s["camera_clear"] and s["foot_body_clear"] and not s["hold"] for s in stations.values())
    if r.get("premium_art"):
        assert r["premium_art"] in (
            {"revision":"FA01-08-R1","material_only":True,"same_geometry":True,"contact_profiles":5,"no_item_variants":True},
            {"revision":"FA01-08-R2","material_only":False,"same_geometry":True,"contact_profiles":5,"no_item_variants":True})
        for s in stations.values():
            c=s["contact_xyz"]
            assert len(c)==3 and all(math.isfinite(v) for v in c)
            assert math.dist(c[:2],s["xyz"][:2])<2.0 and .4<c[2]-s["xyz"][2]<1.2
    assert len(r["entry_routes"])==5 and len(r["pair_routes"])==10
    assert {q["id"] for q in r["entry_routes"]}=={"entry:"+s for s in stations}
    assert {q["id"] for q in r["pair_routes"]}=={a+":"+b for a in stations for b in stations if a<b}
    for q in r["entry_routes"]+r["pair_routes"]:
        assert q["status"]=="SOURCE_SAMPLED_CLEAR" and not q["holds"] and len(q["samples_xyz"])>1
        a_id,b_id=q["id"].split(":");start=r["entry_xyz"] if a_id=="entry" else stations[a_id]["xyz"]
        assert math.dist(q["samples_xyz"][0],start)<.035 and math.dist(q["samples_xyz"][-1],stations[b_id]["xyz"])<.035
        assert all(len(v)==3 and all(math.isfinite(x) for x in v) for v in q["samples_xyz"])
        for a0,b0 in zip(q["samples_xyz"],q["samples_xyz"][1:]):
            assert math.dist(a0[:2],b0[:2])<=.10001 and abs(a0[2]-b0[2])<=.30001
    assert set(r["layers"])=={"closed","open","detail","context"}
    for k,row in r["layers"].items():
        src=a.source/row["file"];assert Path(row["file"]).name==row["file"] and sha(src)==row["sha256"]
        with Image.open(src) as im:
            assert im.mode=="RGBA" and list(im.size)==row["size"] and im.getchannel("A").getbbox()
            im.load()
        assert row["pixel_scale"]==(2.4 if k=="detail" else 1.0)
        assert len(row["native_rect"])==4 and all(math.isfinite(v) for v in row["native_rect"])
    out=a.native/"forge_b2";out.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(rp,out/"manifest.json")
    (out/"pin.json").write_text(json.dumps({"receipt_sha256":a.receipt_sha,"schema":"tmb.forge.physical.b2.pin.v1"}),encoding="utf-8")
    for k in ("open","detail"):
        row=r["layers"][k];shutil.copyfile(a.source/row["file"],out/row["file"])
    print("FORGE_B2 EXACT SOURCE STAGED; 5 STATIONS / 15 SAMPLED ROUTES; NOT NATIVE ACCEPTANCE")
if __name__=="__main__":main()
