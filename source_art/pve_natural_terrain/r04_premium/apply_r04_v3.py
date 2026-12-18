"""Apply staged R04-only presentation candidate to the existing PR72 checkout.
Dry run by default. Does not commit, push, invoke CI, or modify gameplay.
"""
from pathlib import Path
import argparse, json, re, hashlib, subprocess, shutil, sys
P=Path(__file__).resolve().parent
ap=argparse.ArgumentParser();ap.add_argument('repo',type=Path);ap.add_argument('--apply',action='store_true');a=ap.parse_args();root=a.repo.resolve()
def git(*args):return subprocess.check_output(['git','-C',str(root),*args],text=True).strip()
branch='integration/pve-p0-playable-ui-20261103'
if git('branch','--show-current')!=branch:sys.exit('STOP: wrong branch')
if git('status','--porcelain'):sys.exit('STOP: checkout has changes; reconcile parallel writer first')
if 'vuanhtuan161094-byte/TongMonBaDao' not in git('remote','get-url','origin'):sys.exit('STOP: unexpected repo')
# Refuse stale/conflicting source. fetch first (read-only relative to working tree).
if git('rev-parse','HEAD')!=git('rev-parse','origin/'+branch):sys.exit('STOP: local/remote-tracking HEAD mismatch; fetch and reconcile first')
paths={'godot/src/presentation/p3/sect_isometric_world_v1.gd':'5b4e783524d9326faf7ee0816c93c08ddc9f2e3c','godot/tests/presentation/pve_realm_landscape_batch_capture.gd':'f6eaca68feccd6c66bf75ae4dd6e2189ff6c134c','godot/art/pve_direct_map/realm_landscape_profiles.json':'0fc4c6f4605a4973dae4e924a27b5caf025ec62d'}
for path,blob in paths.items():
 if git('hash-object',path)!=blob:sys.exit('STOP: changed source blob '+path+'; rebase patch manually')
def replace(s,old,new):
 if s.count(old)!=1:raise ValueError('anchor missing/ambiguous: '+old[:100])
 return s.replace(old,new,1)
layout=json.loads((P/'layout_candidate_v3.json').read_text());reg=json.loads((P/'atlas/r04_premium_atlas.json').read_text());assert len(reg['entries'])==73
for page in reg['pages'].values():assert hashlib.sha256((P/'atlas'/page['file']).read_bytes()).hexdigest()==page['sha256']
assert hashlib.sha256((P/'atlas'/layout['natural_ground']['file']).read_bytes()).hexdigest()==layout['natural_ground']['sha256']
rpath,tpath,ppath=paths
s=(root/rpath).read_text(); t=(root/tpath).read_text(); p=(root/ppath).read_text()
s=replace(s,'    for id in entries:\n        var row: Dictionary=entries[id]','''    if _pve_uses_premium_cave():
        # Additive realm-specific atlas. The original 126 registry entries stay intact.
        var premium: Variant=JSON.parse_string(FileAccess.get_file_as_string(PVE_ATLAS_ROOT+str(pve_realm_art_profile["premium_atlas"])))
        if not premium is Dictionary or (premium.get("entries",{}) as Dictionary).size()!=73 or (premium.get("pages",{}) as Dictionary).size()!=4:
            push_error("R04 premium atlas invalid")
            return
        entries=entries.duplicate(true)
        for premium_page_id in premium["pages"]:
            var page_info: Dictionary=premium["pages"][premium_page_id]
            var premium_texture:=load(PVE_ATLAS_ROOT+str(page_info["file"])) as Texture2D
            if pve_world_atlas_pages.has(premium_page_id) or premium_texture==null or premium_texture.get_size()!=Vector2(float(page_info["size"][0]),float(page_info["size"][1])):
                push_error("R04 premium page invalid "+str(premium_page_id))
                return
            pve_world_atlas_pages[premium_page_id]=premium_texture
        for premium_id in premium["entries"]:
            if entries.has(premium_id):
                push_error("R04 duplicate atlas region "+str(premium_id))
                return
            entries[premium_id]=premium["entries"][premium_id]
    for id in entries:
        var row: Dictionary=entries[id]''')
# R04 V2 mirrors organic silhouettes about their original ground pivot. No atlas duplication.
s=replace(s,'        result.append({"id":id,"cell":at,"height":float(row[3]),"scale":1.0})','''        result.append({"id":id,"cell":at,"height":float(row[3]),"scale":1.0,"flip_h":_pve_uses_premium_cave() and row.size()>4 and bool(row[4])})''')
s=replace(s,'                "direct_kind":art_id,','                "direct_kind":art_id,\n                "flip_h":bool(item.get("flip_h",false)),')
s=replace(s,'        var opacity := 1.0\n        if is_pve_open_field():','''        var opacity := 1.0
        var mirror_h:=is_pve_open_field() and _pve_uses_premium_cave() and bool(item.get("flip_h",false))
        if is_pve_open_field():''')
s=replace(s,'            draw_set_transform(place)\n            art_rect.position -= place','''            draw_set_transform(place,0.0,Vector2(-1.0,1.0) if mirror_h else Vector2.ONE)
            art_rect.position -= place''')
s=replace(s,'        # Fade only foreground props that would obscure a living combatant.','''        var world_art_rect:=Rect2(art_rect.position+(place if is_pve_open_field() else Vector2.ZERO),art_rect.size)
        if mirror_h:
            world_art_rect.position.x=place.x-art_rect.position.x-art_rect.size.x
        # Fade only foreground props that would obscure a living combatant.''')
s=replace(s,'Rect2(art_rect.position+(place if is_pve_open_field() else Vector2.ZERO),art_rect.size).intersects(Rect2(actor_foot-Vector2(22,80),Vector2(44,82)))','world_art_rect.intersects(Rect2(actor_foot-Vector2(22,80),Vector2(44,82)))')
s=replace(s,'func _pve_is_golden() -> bool:', '''func _pve_uses_premium_cave() -> bool:
    return _pve_uses_natural_cave() and not str(pve_realm_art_profile.get("premium_atlas", "")).is_empty()

func _pve_is_golden() -> bool:''')
s=replace(s,'        receipt["natural_page_sha256"]=str(pve_realm_art_profile["natural_ground"]["sha256"])','''        if _pve_uses_premium_cave():
            receipt["ground_derivative"]="R04_premium_v3_baked_chamber_lighting"
        receipt["natural_page_sha256"]=str(pve_realm_art_profile["natural_ground"]["sha256"])''')
s=replace(s,'tint=Color(0.53,0.64,0.72) if _pve_uses_natural_cave() else Color.WHITE','tint=Color(0.53,0.64,0.72) if _pve_uses_natural_cave() and not _pve_uses_premium_cave() else Color.WHITE')
s=replace(s,'        return Color(0.53,0.64,0.72)','        return Color.WHITE if _pve_uses_premium_cave() else Color(0.53,0.64,0.72)')
s=replace(s,'        elif _pve_uses_natural_cave():\n            var cave_page:', '        elif _pve_uses_natural_cave() and not _pve_uses_premium_cave():\n            var cave_page:')
# Verify original baseline hash stays pinned. Only new R04 paths are checked as an addition.
t=replace(t,'    var landscape_realms: Array=', '''    var r04_profile:=SectIsometricWorldV1.pve_biome_profile_for_route("hunt_r04")
    var premium_entries: Dictionary={}
    var premium_page_count:=0
    if not str(r04_profile.get("premium_atlas", "")).is_empty():
        var premium_manifest: Variant=JSON.parse_string(FileAccess.get_file_as_string(atlas_root+str(r04_profile["premium_atlas"])))
        if not premium_manifest is Dictionary:
            push_error("R04 premium registry unavailable")
            quit(1)
            return
        premium_entries=premium_manifest["entries"]
        premium_page_count=(premium_manifest["pages"] as Dictionary).size()
        for premium_page in premium_manifest["pages"]:
            var premium_info: Dictionary=premium_manifest["pages"][premium_page]
            var premium_hash:=FileAccess.get_sha256(atlas_root+str(premium_info["file"]))
            if premium_hash!=str(premium_info["sha256"]):
                push_error("R04 premium atlas hash mismatch "+str(premium_page))
                quit(1)
                return
            page_hashes[str(premium_page)]=premium_hash
        var r04_ground: Dictionary=r04_profile["natural_ground"]
        var r04_hash:=FileAccess.get_sha256(atlas_root+str(r04_ground["file"]))
        if r04_hash!=str(r04_ground["sha256"]):
            push_error("R04 premium ground hash mismatch")
            quit(1)
            return
        page_hashes["r04_premium_ground"]=r04_hash
    var landscape_realms: Array=''')
t=replace(t,'        var expected_regions:=43 if realm==1 else (84 if natural_active else 83)','''        var expected_regions:=43 if realm==1 else (84 if natural_active else 83)
        if realm==4 and not premium_entries.is_empty():
            expected_pages+=premium_page_count
            expected_regions+=premium_entries.size()''')
t=replace(t,'if not manifest["entries"].has(id) and not (natural_active and str(id)==natural_id):','if not manifest["entries"].has(id) and not (natural_active and str(id)==natural_id) and not (realm==4 and premium_entries.has(id)):')
t=replace(t,'        var row: Dictionary=world.pve_realm_art_profile.duplicate(true)', '''        if realm==4 and not premium_entries.is_empty():
            receipt=world.pve_world_atlas_receipt()
            if not (receipt["drawn_ids"] as Array).has("R04_H_05") or not (receipt["drawn_ids"] as Array).has("R04_W_05"):
                push_error("R04 premium hero or wall was not drawn")
                quit(1)
                return
        var row: Dictionary=world.pve_realm_art_profile.duplicate(true)''')
# Replace only R04 JSON object, preserve byte representation of all other profiles.
start=p.rfind('{',0,p.index('"realm": 4,'));old,end=json.JSONDecoder().raw_decode(p[start:]);assert old['realm']==4
new=old.copy();new.update(layout);new['grade']='d3d0de';replacement=json.dumps(new,ensure_ascii=False,indent=2);replacement=replacement.splitlines()[0]+'\n'+'\n'.join('    '+x for x in replacement.splitlines()[1:]);p2=p[:start]+replacement+p[start+end:];j0=json.loads(p);j1=json.loads(p2);assert len(j1['profiles'])==30 and all(a==b for a,b in zip(j0['profiles'],j1['profiles']) if a['realm']!=4)
updates={rpath:s,tpath:t,ppath:p2}
cp='docs/operations/luna/checkpoint/pve.md';ga='godot/art/pve_direct_map/GOLDEN_MAP_ART_DIRECTION.md'
cptext=(root/cp).read_text();gatext=(root/ga).read_text()
if 'CI568 R04 NATIVE VISUAL REVIEW' not in cptext or 'CI568 — R04 native visual review' not in gatext or 'R04 TOTAL ASSET INTEGRATION CANDIDATE' in cptext:
 sys.exit('STOP: checkpoint changed; reconcile PvE writer first')
updates[cp]=cptext.rstrip()+'; **R04 TOTAL ASSET INTEGRATION CANDIDATE — NATIVE PENDING** — 82 processed source assets (9 periodic materials, 73 RGBA props/decal), 4 additive atlas pages, independent R04 3072x3072 ground, 222 authored clearance-checked positions, 59 selective horizontal mirrors, 71 refined silhouette socket pairs, baked chamber lighting and contact shadows. Source manifest and reproducible scripts under source_art/pve_natural_terrain/r04_premium/. Preserve 126 original regions and R01–R03; no physical route, collision, Combat, Save or economy changes. Native Godot R04 three views and R01–R03 regression comparison still required; no visual LOCK.\n'
updates[ga]=gatext.rstrip()+'\n\n## R04 total asset integration candidate\n\n82 processed candidates, 9 ground tile edges match after periodic correction, 73 alpha sprites/decal, four separate R04 atlas pages and independent 3072x3072 terrain bake. 222 authored anchors pass reproduced static camp/trail/arena guards; 59 horizontal mirrors, 71 local socket refinements, five hanging modules, 20 baked floor decals, chamber ambient and contact-shadow field. No socket or runtime approval inferred. Source/manifest/reproducible scripts: `source_art/pve_natural_terrain/r04_premium/`. Original registries and R01–R03 remain protected. Native capture and owner visual gate pending.\n'
newfiles={}
for f in (P/'atlas').iterdir():
 if f.name!='R04_premium_ground.webp':newfiles['godot/art/pve_direct_map/atlas/'+f.name]=f
# Durable editable masters and receipts outside runtime export.
source_base='source_art/pve_natural_terrain/r04_premium/'
for folder in ['source','tiles','sprites']:
 for f in (P/folder).glob('*.png'):newfiles[source_base+folder+'/'+f.name]=f
for f in ['asset_manifest.json','layout_candidate.json','layout_candidate_v2.json','build_assets.py','compose_r04.py','compose_r04_v2.py','review/layout_clearance.json','review/layout_v2_receipt.json','layout_candidate_v3.json','compose_r04_v3.py','review/layout_v3_receipt.json']:
 newfiles[source_base+f]=P/f
# Retain V2 base and exact atlas inputs outside runtime export for V3 reproduction.
for f in (P/'atlas').iterdir():newfiles[source_base+'atlas/'+f.name]=f
for dest in newfiles:
 if (root/dest).exists():sys.exit('STOP: new path already exists: '+dest)
print('BASE',git('rev-parse','HEAD'),'modified',list(updates),'new files',len(newfiles),'R04 registry',len(reg['entries']),'pages',len(reg['pages']))
if not a.apply:print('Dry run only; use --apply after inspecting scope.');sys.exit(0)
for dest,content in updates.items():(root/dest).write_text(content)
for dest,src in newfiles.items():
 path=root/dest;path.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,path)
print('STAGED IN WORKTREE ONLY. Run existing Skill Router and Godot checks; review git diff; commit using [pve-video] [pve-atlas] [pve-map-batch] [pve-natural-r04]. No automatic commit or push.')
