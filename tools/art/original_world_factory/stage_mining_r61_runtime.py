#!/usr/bin/env python3
"""Transfer immutable CI450 art and sampled routes. No geometry rerun."""
import argparse,hashlib,json,shutil
from pathlib import Path
from PIL import Image
MANIFEST="27fce9af0b7e7b19d377bdc6185902097ca27a02c979aff0b9d1da04ddcca469"
RECEIPT="9c1b0442390018e98e7f9addd4493d119e3b1191601d1613b3427c5b6e01e16f"
COMPLETE="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding="utf-8"))
def main():
    p=argparse.ArgumentParser()
    p.add_argument("--source",type=Path,required=True)
    p.add_argument("--native",type=Path,required=True)
    a=p.parse_args()
    root=a.source/"candidate_layers";mp=root/"manifest.json";rp=a.source/"mining_physical_route_receipt.json"
    assert sha(mp)==MANIFEST and sha(rp)==RECEIPT
    m=read(mp);r=read(rp)
    assert m["schema"]=="tmb.mining.r61.layer_candidate.v2"
    assert m["original_complete_manifest_sha256"]==COMPLETE and m["capacity_unchanged"]
    assert m["connection_geometry_gate"]==r["geometry_gate"]=="PASS_SOURCE_SAMPLED_CONNECTION"
    assert r["source_unchanged"] and r["source_blend_sha256"]==SOURCE
    assert r["clear_station_routes"]==len(r["station_routes"])==10
    assert not r["warehouse_tail_holds"] and r["warehouse_tail_probe_count"]==1673
    assert m["render_membership"]["candidate_meshes"]==384 and m["render_membership"]["candidate_lights"]==12
    assert m["connected_source"]==r["connected_candidate_art"]["model"]
    assert m["layers"]["open_context_connected"]==r["connected_candidate_art"]["context"]
    assert m["layers"]["ramp_detail_240"]==r["connected_candidate_art"]["detail"]
    for row in [*m["layers"].values(),m["connected_source"]]:
        assert Path(row["file"]).name==row["file"] and sha(root/row["file"])==row["sha256"]
        if row["file"].endswith(".png"):
            with Image.open(root/row["file"]) as im:
                assert im.mode=="RGBA" and list(im.size)==row["size"] and im.getbbox()
                im.load()
    complete=a.native/"living"/"complete_manifest.json"
    assert sha(complete)==COMPLETE
    c=read(complete)
    assert set(m["common_members"])==set(c["groups"]["common_mining"]["members"])
    assert not set(m["retained_feature_members"])&set(m["replaced_feature_members"])
    assert set(m["retained_feature_members"])|set(m["replaced_feature_members"])==set(c["reused_features"]["mine"]["members"])
    assert all(v["status"]=="SOURCE_SAMPLED_CLEAR" and not v["local_holds"] and not v["camera_occluders"] and len(v["samples_xyz"])>2000 for v in r["station_routes"])
    out=a.native/"mining_r61";out.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(mp,out/"manifest.json");shutil.copyfile(rp,out/"routes.json")
    for key in ("open_context_connected","open_geometry","detail_review"):
        row=m["layers"][key];shutil.copyfile(root/row["file"],out/row["file"])
    print("CI450 EXACT MINE ART AND ROUTES STAGED; no geometry rerun")
if __name__=="__main__":main()
