"""Read-only exact R2 module inventory, optional static scene visibility variants.
The BIN chunk and all mesh/material/accessor data are retained byte-for-byte.
No cutting fused body/garment; no weight fabrication.
"""
import argparse, hashlib, json, struct
from pathlib import Path
PIN="3c598f9119044777570ce9cd18ed28a3b33f28fdfc45db55046bf37c1ba61d00"
ROLES={"DrawCall_0908":"hair","DrawCall_0914":"head_module","DrawCall_0947":"back_weapon","DrawCall_0979":"body_clothing_mixed","DrawCall_0993":"face"}
PROFILES={"original":[],"back_off":["DrawCall_0947"],"head_off":["DrawCall_0914"]}
def main():
    p=argparse.ArgumentParser()
    p.add_argument("source",type=Path);p.add_argument("out",type=Path)
    a=p.parse_args();raw=a.source.read_bytes()
    assert hashlib.sha256(raw).hexdigest()==PIN,"Expected exact R2 GLB, not R4"
    magic,version,length=struct.unpack_from("<4sII",raw);assert (magic,version,length)==(b"glTF",2,len(raw))
    n,kind=struct.unpack_from("<II",raw,12);assert kind==0x4e4f534a
    d=json.loads(raw[20:20+n]);tail=raw[20+n:];assert set(x["name"] for x in d["nodes"])==set(ROLES)
    assert not d.get("skins") and not d.get("animations")
    a.out.mkdir(parents=True,exist_ok=False)
    rows=[]
    for x in d["nodes"]:
        mesh=d["meshes"][x["mesh"]];q=mesh["primitives"][0]
        rows.append({"node":x["name"],"role":ROLES[x["name"]],"vertices":d["accessors"][q["attributes"]["POSITION"]]["count"],"triangles":d["accessors"][q["indices"]]["count"]//3})
    # Static scene selections only; no deletion from asset or rebind.
    variants={}
    for name,hidden in PROFILES.items():
        variant=json.loads(json.dumps(d))
        scene=variant["scenes"][variant.get("scene",0)]
        scene["nodes"]=[i for i in scene["nodes"] if variant["nodes"][i]["name"] not in hidden]
        b=json.dumps(variant,separators=(",",":")).encode();b+=b" "*(-len(b)%4)
        result=struct.pack("<4sII",b"glTF",2,20+len(b)+len(tail))+struct.pack("<II",len(b),kind)+b+tail
        path=a.out/(name+".glb");path.write_bytes(result)
        variants[name]={"hidden":hidden,"sha256":hashlib.sha256(result).hexdigest(),"bin_chunk_unchanged":result[20+len(b):]==tail}
    (a.out/"receipt.json").write_text(json.dumps({"source_sha256":PIN,"source_status":"R2 static derivative, not R4 LOCK","slots":rows,"profiles":variants,"skin_count":0,"animation_count":0,"body_garment":"fused; no separate replacement authorized without fit and exact bind","motion_status":"not executed"},indent=2))
if __name__=="__main__":main()
