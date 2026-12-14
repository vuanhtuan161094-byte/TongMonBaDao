import sys,json,struct,hashlib
from pathlib import Path
p=Path(sys.argv[1]);b=p.read_bytes();i=b.rfind(b"DATA");size=struct.unpack_from("<I",b,i+4)[0]
assert b[:4]==b"EFKM" and i>0 and size<=len(b)-i-8
g=json.loads(b[i+8:i+8+size].decode().rstrip("\0"))
nodes={n["GUID"]:n for n in g["Nodes"]}
assert len(nodes)==21 and len(g["Links"])==22
# Real editor save must have rebuilt the compiled chunks, not merely copied JSON.
before=Path(sys.argv[2]).read_bytes();j=before.rfind(b"DATA")
assert before[:j]!=b[:i], "Material Editor did not regenerate runtime graph"
for guid in (360,630,510):
    assert guid in nodes
print("MATERIAL_EDITOR_SAVE_OK",p,hashlib.sha256(b).hexdigest())
