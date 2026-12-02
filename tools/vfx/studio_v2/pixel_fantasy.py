#!/usr/bin/env python3
"""Pixel Fantasy skill atlas / Studio production entry point. No balance or learning writes."""
import argparse, hashlib, json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[3]
LORE = ROOT / "godot/data/presentation/tmb_skill_lore_v1.json"
ATLAS = ROOT / "godot/data/presentation/pixel_fantasy_skill_atlas_v1.json"
CAT = ROOT / "godot/data/combat"
CATALOGUES = ("human","immortal","divine","sword","blade","dual_blade","spear","palm","formation","summon","curse","talisman")
def read(p): return json.loads(p.read_text(encoding="utf-8"))
def write(p,v):
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(v,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
def runtime():
    rows=[s for name in CATALOGUES for s in read(CAT/f"v63_{name}_combat_catalog.json")["skills"]]
    result={s["id"]:s for s in rows}
    if len(rows)!=len(result): raise ValueError("duplicate runtime ID")
    return result
def load():
    a=read(ATLAS); skills=runtime(); nodes=a["nodes"]; families=a["families"]; profiles=a["profiles"]
    assert a["schema"]=="tmb.pixel_fantasy_skill_atlas.v1"
    assert len(nodes)==2196 and set(nodes)==set(skills)
    assert len(profiles)==36 and len(families)==420
    assert sum(f["visual_role"]=="CAST_MASTER" for f in families.values())==204
    assert sum(f["visual_role"]=="PASSIVE_EVENT_ONLY" for f in families.values())==216
    for sid,n in nodes.items():
        s=skills[sid]; f=families[n["family"]]
        assert n["family"]==s["family_id"] and n["tier"]==s["tier"] and n["name"]==s["name"], sid
        assert n["parent"]==s.get("parent_skill_id","") and n["codex"]==s.get("source_codex_id",""), sid
        assert f["human_id"] in skills and skills[f["human_id"]]["tier"]=="human", sid
        assert f["school"]==s["school"] and f["branch"]==(s.get("branch") or "shared"),sid
        assert f["motif"] and len(f["palette"])==4 and f["pve"]=="HOLD",sid
        if f["branch"]!="shared": assert f["school"]+"/"+f["branch"] in profiles
        if n["parent"]:
            assert n["parent"] in nodes and nodes[n["parent"]]["family"]==n["family"],sid
            parent=skills[n["parent"]]
            compat=all(s[k]==parent[k] for k in ("effect","shape","target_limit"))
            assert n["parent_compatibility"]==("SAME_EVENT_SHAPE_CAP" if compat else "REVIEW_REQUIRED"),sid
    lore=read(LORE)
    assert lore["schema"]=="tmb.skill_lore.v1" and set(lore["nodes"])==set(nodes) and set(lore["families"])==set(families)
    a["skill_lore"]=lore
    return a,skills
def brief(a,skills,sid):
    n=a["nodes"][sid]; f=a["families"][n["family"]]; s=skills[sid]; h=skills[f["human_id"]]
    same=all(s[k]==h[k] for k in ("effect","shape","target_limit"))
    return {"skill_id":sid,"lore":{"node":a["skill_lore"]["nodes"][sid],"family":a["skill_lore"]["families"][n["family"]],"school":a["skill_lore"]["schools"][f["school"]],"branch":a["skill_lore"]["branches"].get(f["school"]+"/"+f["branch"],{})},"source_state":"SOURCE_PENDING" if not n["codex"] else "CATALOG_SOURCE_DECLARED_VERIFY_EARNING",
      "node":n,"family":f,"profile":a["profiles"].get(f["school"]+"/"+f["branch"],{}),"style":a["style"],
      "actual_contract":{k:s.get(k) for k in ("effect","shape","target_limit","element","cast_time","cooldown","projectile_speed","range","radius","duration","animation_key","vfx_key")},
      "human_fallback":"CANDIDATE_REQUIRES_ART_AND_RECEIPT_REVIEW" if s["tier"]!="human" and same else "HOLD" if s["tier"]!="human" else "NOT_APPLICABLE",
      "authoring":"Create independent RGBA source poses; no automatic recolor, no pixelation of legacy art",
      "approval":"SOURCE_PENDING; ART_PENDING; OWNER_PENDING; PVE_HOLD"}
def source_review(src,grid,display_width,output):
    # Intentionally no automated art pass; nearest preview only.
    from PIL import Image, ImageDraw
    cols,rows=grid
    if not 1<=cols<=32 or not 1<=rows<=32 or cols*rows>128: raise ValueError("grid out of range")
    if not 24<=display_width<=300: raise ValueError("display width")
    with Image.open(src) as im:
        if im.mode!="RGBA": raise ValueError("true RGBA required")
        if im.width%cols or im.height%rows: raise ValueError("non-divisible grid")
        atlas=im.copy()
    w,h=atlas.width//cols,atlas.height//rows
    if w>512 or h>512: raise ValueError("cell too large for source review")
    scale=max(1,round(display_width/w))
    if w*scale>360 or h*scale>360: raise ValueError("1x preview exceeds panel")
    tw=max(110,w*scale+16); th=h*scale+28
    contact=Image.new("RGB",(tw*min(cols*rows,6),th*((cols*rows+5)//6)*2),(24,30,38))
    frames=[]
    for i in range(cols*rows):
        x,y=i%cols*w,i//cols*h; cell=atlas.crop((x,y,x+w,y+h))
        lo,hi=cell.getchannel("A").getextrema()
        if lo!=0 or hi==0: raise ValueError(f"empty or opaque frame {i}")
        frames.append({"region":[x,y,w,h],"pixel_sha256":hashlib.sha256(cell.tobytes()).hexdigest()})
        preview=cell.resize((w*scale,h*scale),Image.Resampling.NEAREST)
        for b,color in enumerate(((24,30,38),(215,205,190))):
            xx=i%6*tw; yy=(i//6*2+b)*th
            panel=Image.new("RGBA",(tw,th),color+(255,))
            panel.alpha_composite(preview,(8,20))
            ImageDraw.Draw(panel).text((5,4),f"{i:02d} {'dark' if b==0 else 'light'}",fill="white" if b==0 else "black")
            contact.paste(panel.convert("RGB"),(xx,yy))
    output.mkdir(parents=True,exist_ok=True)
    contact.save(output/"pixel_source_review.png")
    write(output/"source_manifest.json",{"source":src.name,"sha256":hashlib.sha256(src.read_bytes()).hexdigest(),"cell":[w,h],"grid":grid,"nearest_scale":scale,"actual_display_width":w*scale,"frames":frames,"gate":"TECHNICAL_SOURCE_CHECK_ONLY; MANUAL_ART_PENDING"})
def main():
    p=argparse.ArgumentParser()
    p.add_argument("--skill");p.add_argument("--school");p.add_argument("--out",type=Path,required=True)
    p.add_argument("--source",type=Path);p.add_argument("--grid",type=int,nargs=2);p.add_argument("--display-width",type=int,default=144)
    args=p.parse_args();a,skills=load()
    if args.skill:
        b=brief(a,skills,args.skill)
        write(args.out/"brief.json",b)
        if args.source:
            if not args.grid: raise ValueError("--source requires --grid")
            if b["family"]["visual_role"]!="CAST_MASTER": raise ValueError("passive/innate no cast")
            source_review(args.source,args.grid,args.display_width,args.out)
    else:
        if args.source: raise ValueError("--source requires --skill")
        cast=[brief(a,skills,f["human_id"]) for f in a["families"].values() if f["visual_role"]=="CAST_MASTER" and (not args.school or f["school"]==args.school)]
        write(args.out/"production_queue.json",cast)
    print("PIXEL_FANTASY_DESIGN_CONTRACT_OK nodes=2196 families=420 branches=36 cast=204 ART=PENDING PVE=HOLD")
if __name__=="__main__":main()
