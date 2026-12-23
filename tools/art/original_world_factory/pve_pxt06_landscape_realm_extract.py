"""Extract exact Realm30 component dependencies only, not a complete map scene."""
import bpy,sys,json,hashlib
from pathlib import Path
root,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
rows=[]
for id,realm in (("G07","R05"),("G08","R19"),("F08","R06")):
    path=root/("GOLDEN_"+realm+".blend");assert path.is_file()
    with bpy.data.libraries.load(str(path),link=False) as (a,b):
        if id=="F08":
            names=[n for n in a.collections if n.startswith("AG03_REALM_")]
            assert names; b.collections=names
        else:
            names=[n for n in a.materials if n.startswith("Golden biome PBR and art pigments "+realm)]
            assert len(names)==1; b.materials=names
            if id=="G08":
                cols=[n for n in a.collections if n in ("AG05_REALM_HERO","PREMIUM_DEBRIS")]
                assert cols;b.collections=cols
    if id!="F08":
        for m in b.materials:m.name=id+" | "+m.name;m.use_fake_user=True
    if id in ("G08","F08"):
        for c in b.collections:c.name=id+" | "+c.name;c.use_fake_user=True
    rows.append({"id":id,"source_realm":realm,"source_blend_sha256":hashlib.file_digest(path.open("rb"),"sha256").hexdigest(),"material_or_collection_names":names,"status":"EXTRACTED_SOURCE_NOT_VISUALLY_ACCEPTED","requires_ground_attributes":["woodland","route","shore","court"] if id!="F08" else [],"canonical_activation":False})
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(out/"L02_realm_components.blend"))
(out/"extraction_receipt.json").write_text(json.dumps(rows,indent=2))
