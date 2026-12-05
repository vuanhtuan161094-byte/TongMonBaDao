"""Download exactly the previously validated source GLBs, no substitute models."""
import json,sys,pathlib,hashlib,urllib.request
F=pathlib.Path(__file__).parent
root=pathlib.Path("hybrid_models");root.mkdir(exist_ok=True)
group=sys.argv[1]
specs=[r for r in json.loads((F/"targets.json").read_text()) if r["group"]==group]
sources={r["id"]:r for r in json.loads((F/"sources.json").read_text())}
for sid in sorted({r["source"] for r in specs}):
    r=sources[sid]
    with urllib.request.urlopen(urllib.request.Request(r["url"],headers={"User-Agent":"TMB licensed model bake"}),timeout=60) as response:
        data=response.read(25_000_001)
    assert len(data)<=25_000_000 and data[:4]==b"glTF" and hashlib.sha256(data).hexdigest()==r["sha256"],sid
    (root/(sid+".glb")).write_bytes(data)
    print("PINNED_MODEL",sid,r["sha256"],flush=True)
