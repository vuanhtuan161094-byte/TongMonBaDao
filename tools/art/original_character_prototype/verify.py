"""Fail-closed technical checks and sprite export; never marks artistic approval."""
import json, pathlib, hashlib, math
from PIL import Image, ImageDraw
P=pathlib.Path("character_prototype_output")
m=json.loads((P/"raw.json").read_text())
assert m["source"]=="original Blender Python meshes only"
assert m["mesh_objects"]>=60 and m["mesh_vertices"]>=10000
assert m["map_tile_px"]==[50,26] and m["rig"] is False
assert abs(m["camera_elevation_deg"]-math.degrees(math.asin(26/50)))<1e-6
assert len(m["directions"])==4
for a,b in zip(m["projection_game_px"],[[25,13],[-25,13]]):
    assert all(abs(x-y)<.02 for x,y in zip(a,b)),a
blend=P/"jade_cultivator.blend"
assert blend.stat().st_size>100000
with blend.open("rb") as f:
    assert f.read(7)==b"BLENDER"
def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
sheet=Image.new("RGB",(1152,1208),(220,224,219))
draw=ImageDraw.Draw(sheet)
anchors=[]
for i,r in enumerate(m["directions"]):
    assert r["rotation"]==i and r["yaw_degrees"]==-90*i
    im=Image.open(P/r["review"])
    assert im.mode=="RGBA" and im.size==(576,576),(im.mode,im.size)
    alpha=im.getchannel("A")
    bbox=alpha.getbbox()
    assert bbox and min(bbox[0],bbox[1],576-bbox[2],576-bbox[3])>=5,bbox
    assert alpha.getextrema()==(0,255)
    coverage=sum(alpha.histogram()[1:])/float(576*576)
    assert .025<coverage<.75,coverage
    raw=im.resize((192,192),Image.Resampling.LANCZOS)
    game=im.resize((96,96),Image.Resampling.LANCZOS)
    raw_name="jade_cultivator_r%d_2x.png"%i
    game_name="jade_cultivator_r%d.png"%i
    raw.save(P/raw_name);game.save(P/game_name)
    # One common ground anchor for every direction: never individually auto-crop.
    anchors.append(r["anchor_game_px"])
    ax,ay=r["anchor_game_px"]
    assert 0<ax<96 and 0<ay<96
    assert r["bounds_min"][2]>-.01, r["bounds_min"]
    assert r["bounds_max"][2]<2.0, r["bounds_max"]
    bg=Image.new("RGBA",im.size,(220,224,219,255))
    # Simple reference ground point is drawn only on review sheet, never baked into sprite.
    out=Image.alpha_composite(bg,im).convert("RGB")
    x=(i%2)*576;y=(i//2)*604
    sheet.paste(out,(x,y))
    draw.text((x+12,y+580),"MAP01 | R%d | yaw %d | 576 px original Blender render"%(i,r["yaw_degrees"]),fill=(36,45,40))
    r.update({"alpha_bbox_review":list(bbox),"alpha_coverage":coverage,"sprite_2x":raw_name,
              "sprite_game":game_name,"sha256_review":sha(P/r["review"]),
              "sha256_2x":sha(P/raw_name),"sha256_game":sha(P/game_name)})
assert all(all(abs(x-y)<1e-5 for x,y in zip(a,anchors[0])) for a in anchors)
sheet.save(P/"review.jpg",quality=95)
m["blend_sha256"]=sha(blend)
m["blend_bytes"]=blend.stat().st_size
m["technical_gate"]="PASS"
m["art_gate"]="PENDING_VISUAL_REVIEW"
m["animation_gate"]="NOT_IN_SCOPE"
m["review_sheet"]="review.jpg"
(P/"manifest.json").write_text(json.dumps(m,indent=2))
print("AT10_TECHNICAL_PASS: 4 genuine RGBA renders, fixed MAP01 projection, common anchor, editable blend")
print(json.dumps(m,indent=2))
