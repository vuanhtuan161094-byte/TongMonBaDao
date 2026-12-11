#!/usr/bin/env python3
"""Stage the exact CI377 Blender sidecar without rewriting immutable R1."""
import argparse,hashlib,json,shutil,zipfile
from pathlib import Path
from PIL import Image

SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
COMPLETE="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
ARCHIVE="6920a9713901015164245fb77fe90ea7b3391f6a2bb4c05a829f5458f9132464"
MODEL="a53828f6fc805d843de216502fb2e50dbcc3e0b4920f62b5bc9f9a0c549433bc"
SHA={"common_agroforestry_residual":"d26f20ce2dd8ad953b8087dbeed4d69b9d1f6eab442d919af14c7fa39c762741",
     "V9_A_empty_closed":"982e29bcb6c349b6a0ae3e44921821bd33cff29658f1e6e5c08bc8870f60b62f",
     "V9_A_empty_open":"e8a2af87dc51d743a84823db6e293d47117225b3e4954ada58a3682d9314b2a8"}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--render",type=Path,required=True)
    ap.add_argument("--archive",type=Path,required=True)
    ap.add_argument("--native",type=Path,required=True)
    a=ap.parse_args()
    assert sha(a.archive)==ARCHIVE
    with zipfile.ZipFile(a.archive) as z:
        layout=json.loads(z.read("layout.json"))
        replacement=json.loads(z.read("source_replacement_members.json"))
        assert hashlib.sha256(z.read("Huyen_Ngoc_Linh_Vien_V9.glb")).hexdigest()==MODEL
    r=json.loads((a.render/"field_v9_blender_receipt.json").read_text())
    assert r["complete"] and r["source_unchanged"] and r["anchor_count"]==20 and r["plot_count"]==8
    assert r["source_blend_sha256"]==SOURCE and r["model_sha256"]==MODEL
    original=a.native/"living"/"complete_manifest.json"
    assert sha(original)==r["original_complete_manifest_sha256"]==COMPLETE
    base=json.loads(original.read_text())
    assert set(r["excluded_common"])==set(replacement["exclude_from_common_agroforestry"])
    assert set(r["excluded_primary"])==set(base["reused_features"]["spirit_field"]["members"])
    assert set(r["preserved_shared"])==set(replacement["preserve_shared_crossing"])
    assert len(layout["plots"])==8 and len(layout["interior"]["anchors"])==20
    out=a.native/"field_v9";out.mkdir(parents=True,exist_ok=True)
    pack={"schema":"tmb.field_v9.runtime_candidate.v1","original_complete_manifest_sha256":COMPLETE,
          "source_model_sha256":MODEL,"source_ci":377,"layout":layout,
          "route_status":"HOLD_NEW_INTERIOR_WALKING; visual staging only"}
    for key,name in [("residual","common_agroforestry_residual"),("closed","V9_A_empty_closed"),("opened","V9_A_empty_open")]:
        row=dict(r["renders"][name])
        src=a.render/row["file"]
        assert sha(src)==row["sha256"]==SHA[name]
        with Image.open(src) as im:
            assert im.mode=="RGBA" and list(im.size)==row["size"] and im.getbbox()
            row["alpha_bounds"]=list(im.getbbox())
        if key=="residual":
            old=base["groups"]["common_agroforestry"]
            assert row["size"]==old["size"]
            assert max(abs(x-y) for x,y in zip(row["world_zero_px"],old["world_zero_px"]))<0.04
            # Preserve exact original world registration rather than subpixel float drift.
            row["world_zero_px"]=old["world_zero_px"]
        shutil.copyfile(src,out/row["file"])
        pack[key]=row
    assert pack["closed"]["size"]==pack["opened"]["size"]
    assert pack["closed"]["world_zero_px"]==pack["opened"]["world_zero_px"]
    (out/"manifest.json").write_text(json.dumps(pack,separators=(",",":")))
    print("FIELD_V9_RUNTIME_SOURCE_STAGED exact CI377; original R1 manifests unchanged",flush=True)
if __name__=="__main__":main()
