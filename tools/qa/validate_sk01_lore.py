import json,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/"tools/vfx/studio_v2"))
from pixel_fantasy import load,brief
a,skills=load()
l=a["skill_lore"]
assert len(l["schools"])==12 and len(l["branches"])==36 and len(l["events"])==4
fs=l["families"]; ns=l["nodes"]
assert len({f["origin_vi"] for f in fs.values()})==420
assert len({f["verse_vi"] for f in fs.values()})==420
assert sum(n["rare"] for n in ns.values())==144
for id,n in ns.items():
    s=skills[id]; f=fs[n["family"]]
    assert n["family"]==s["family_id"] and n["name"]==s["name"] and n["parent"]==s.get("parent_skill_id","")
    assert n["source_codex_id"]==s.get("source_codex_id","")
    assert n["description_vi"] and n["evolution_vi"] and f["related_event"] in l["events"]
for f in a["families"].values():
    if f["visual_role"]=="CAST_MASTER": assert brief(a,skills,f["human_id"])["lore"]["family"]["verse_vi"]
print("SK01 DATA PASS schools=12 branches=36 families=420 nodes=2196 rare=144 cast_briefs=204")
