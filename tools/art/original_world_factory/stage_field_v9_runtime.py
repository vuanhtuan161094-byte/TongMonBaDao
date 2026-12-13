#!/usr/bin/env python3
"""Stage the exact CI377 Blender sidecar without rewriting immutable R1."""
import argparse,hashlib,json,shutil,zipfile,io
from pathlib import Path
from PIL import Image,ImageDraw,ImageChops

SOURCE="5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475"
COMPLETE="84ac24f3b1f83dc3a88968b77f23b011b0d6baa823ba4c9abf12328171bc5901"
ARCHIVE="6920a9713901015164245fb77fe90ea7b3391f6a2bb4c05a829f5458f9132464"
MODEL="a53828f6fc805d843de216502fb2e50dbcc3e0b4920f62b5bc9f9a0c549433bc"
SHA={"common_agroforestry_residual":"d26f20ce2dd8ad953b8087dbeed4d69b9d1f6eab442d919af14c7fa39c762741",
     "V9_A_empty_closed":"982e29bcb6c349b6a0ae3e44921821bd33cff29658f1e6e5c08bc8870f60b62f",
     "V9_A_empty_open":"e8a2af87dc51d743a84823db6e293d47117225b3e4954ada58a3682d9314b2a8"}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

PAINTERLY_SOURCES={
    "amber_tree":"281086acd48901ea747cc1cffa8be0271c7c5bbc57bfc3a9a0aeca6b750eb20f",
    "azure_lily":"0c10768032be5a133775abf28e4c38fb1017d24df8d27e0461014837a12c1e45",
    "golden_root":"d98cee4003d8a0a1591c9949574af8cffbe5efa81a3626d16fa29fbfe6319bbf",
    "jade_root":"05716bc52a274388ffa31f2556f8b74d965f26764181023db9d91244582aa786",
    "lavender_root":"176ed9ac10f9375b20ec8d6c590cc416a6e7d720b4a0a6aaf4f3ddfcb8050bd6",
    "ruby_lily":"f8b7b6955e6e4e1ec651a18657927b76483a1541bf8a74c1b0cf74232c781f43",
    "violet_herb":"1ded5e475a0dde0a1b9bd2ad4aadf461dd0f5fe4385e15e9948d9f1041c7ba76",
}
def stage_painterly(archive,render,out):
    target=out/"painterly";target.mkdir(parents=True,exist_ok=True)
    icon_dir=target/"icons";icon_dir.mkdir(exist_ok=True)
    evidence={"source_archive_sha256":ARCHIVE,"source_pngs":{},"variants":{},"ui_crops":{},
              "grain_fallback":["linh_coc","ngoc_tuy_linh_coc"],
              "stage_rule":"actual phase; size/density/tint of existing mature source, not independent growth drawings"}
    with zipfile.ZipFile(archive) as z:
        for name,expected in PAINTERLY_SOURCES.items():
            raw=z.read("assets/sprites/"+name+".png")
            assert hashlib.sha256(raw).hexdigest()==expected
            path=target/(name+".png");path.write_bytes(raw)
            with Image.open(path) as image:
                assert image.mode=="RGBA" and image.getbbox()
            evidence["source_pngs"][name]=expected
    # Restrained hue-only variants of existing source; preserve every alpha,
    # all geometry, lightness and green leaves. No newly drawn artwork.
    for name,base,dest_hue in [("blood_root","lavender_root",248),
                               ("violet_gold_herb","violet_herb",32)]:
        original=Image.open(target/(base+".png")).convert("RGBA")
        hsv=original.convert("RGB").convert("HSV")
        pixels=[]
        for h,s,v in hsv.getdata():
            if 135<=h<=221 and s>=28:
                h=dest_hue
            pixels.append((h,s,v))
        hsv.putdata(pixels)
        variant=hsv.convert("RGB").convert("RGBA")
        variant.putalpha(original.getchannel("A"))
        path=target/(name+".png");variant.save(path)
        evidence["variants"][name]={"source":base,"sha256":sha(path),"alpha_preserved":True}
    for name in list(PAINTERLY_SOURCES)+list(evidence["variants"]):
        im=Image.open(target/(name+".png")).convert("RGBA")
        im.thumbnail((40,40),Image.Resampling.LANCZOS)
        tile=Image.new("RGBA",(40,40))
        tile.alpha_composite(im,((40-im.width)//2,(40-im.height)//2))
        tile.save(icon_dir/(name+".png"))
    # Crop the exact CI377 native architecture and one empty LD07 bed.
    # The cut-out is from the accepted render, not a mockup or new building.
    path=render/"V9_A_empty_closed.png"
    assert sha(path)==SHA["V9_A_empty_closed"]
    im=Image.open(path).convert("RGBA")
    im.crop(im.getchannel("A").getbbox()).save(target/"architecture.png")
    bed=im.crop((145,1020,420,1210))
    mask=Image.new("L",bed.size)
    ImageDraw.Draw(mask).polygon([(15,74),(126,7),(246,76),(250,100),(126,163),(15,103)],fill=255)
    bed.putalpha(ImageChops.multiply(bed.getchannel("A"),mask))
    bed.crop(bed.getchannel("A").getbbox()).save(target/"bed.png")
    for name in ["architecture","bed"]:
        evidence["ui_crops"][name]=sha(target/(name+".png"))
    (target/"painterly_receipt.json").write_text(json.dumps(evidence,indent=2))
    return evidence

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--render",type=Path,required=True)
    ap.add_argument("--archive",type=Path,required=True)
    ap.add_argument("--native",type=Path,required=True)
    a=ap.parse_args()
    assert sha(a.archive)==ARCHIVE
    with zipfile.ZipFile(a.archive) as z:
        layout_bytes=z.read("layout.json");layout=json.loads(layout_bytes)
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
          "layout_sha256":hashlib.sha256(layout_bytes).hexdigest(),
          "route_status":"GLB_STATIC_IDLE_SUBSET_CANDIDATE; all other new routes HOLD"}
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
    pack["painterly"]=stage_painterly(a.archive,a.render,out)
    (out/"manifest.json").write_text(json.dumps(pack,separators=(",",":")))
    print("FIELD_V9_RUNTIME_SOURCE_STAGED exact CI377; original R1 manifests unchanged",flush=True)
if __name__=="__main__":main()
