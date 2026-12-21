"""One-time exact native PNG transport from the owner-reviewed Realm30 set.
Only the small review ZIPs; no Blender, EXR, source re-render or gameplay.
--input-dir accepts the original downloaded review ZIPs for offline restoration.
"""
from __future__ import annotations
import argparse, concurrent.futures, hashlib, json, os, pathlib, struct, subprocess, tempfile, zipfile
ROOT=pathlib.Path(__file__).resolve().parents[3]
PINS=ROOT/"godot/art/pve_direct_map/approved_realm30_pins.json"
DEST=ROOT/"godot/art/pve_direct_map/approved_realm30"
def sha(data):return hashlib.sha256(data).hexdigest()
def require(test,message):
    if not test:raise ValueError(message)
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--input-dir",type=pathlib.Path)
    ap.add_argument("--output",type=pathlib.Path,default=DEST)
    args=ap.parse_args()
    pins=json.loads(PINS.read_text(encoding="utf-8"))
    rows=pins["maps"]
    require(len(rows)==30 and [r["id"] for r in rows]==["R%02d"%i for i in range(1,31)],"30 unique approved realm pins required")
    require(len({r["route_id"] for r in rows})==30,"route identity")
    repo=os.environ.get("GITHUB_REPOSITORY","vuanhtuan161094-byte/TongMonBaDao")
    require(repo=="vuanhtuan161094-byte/TongMonBaDao","unexpected source repository")
    with tempfile.TemporaryDirectory(prefix="realm30-approved-") as tmp:
        tmp=pathlib.Path(tmp)
        def get(row):
            k=row["id"]
            name=f"realm30-review-{k}.zip"
            zp=args.input_dir/name if args.input_dir else tmp/name
            if not args.input_dir:
                with zp.open("wb") as f:
                    subprocess.run(["gh","api",f"repos/{repo}/actions/artifacts/{row['artifact_id']}/zip"],stdout=f,check=True)
            payload=zp.read_bytes()
            require(len(payload)==row["archive_bytes"] and sha(payload)==row["archive_sha256"],f"{k}: ZIP identity mismatch")
            with zipfile.ZipFile(zp) as z:
                require(z.testzip() is None,f"{k}: corrupt archive")
                raw=z.read(k+".png")
                src=json.loads(z.read(k+"_source.json"))
                native=json.loads(z.read(k+"_native.json"))
                require(src["candidate"]==native["candidate"]==k and src["realm_profile"]["route_id"]==row["route_id"],f"{k}: route mismatch")
                require(src["asset_revision"]==pins["asset_revision"] and src["dimensions"]==[1280,720],f"{k}: wrong source revision")
                require(src["art_only"] and not src["physical_activation"] and native["exact_master_pixel_parity"],f"{k}: wrong evidence scope")
                require(sha(raw)==row["png_sha256"]==native["files"]["godot_master.png"],f"{k}: native PNG mismatch")
                require(raw[:8]==b"\x89PNG\r\n\x1a\n" and raw[12:16]==b"IHDR" and struct.unpack(">II",raw[16:24])==(1280,720),f"{k}: wrong PNG format")
                (tmp/(k+".png")).write_bytes(raw)
                return {**row,"name":src["name"],"biome":src["realm_profile"]["biome"],"file":k+".png","dimensions":[1280,720]}
        with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
            entries=list(pool.map(get,rows))
        dest=args.output
        dest.mkdir(parents=True,exist_ok=True)
        registry={"schema":pins["schema"],"source_run_id":pins["source_run_id"],"source_head_sha":pins["source_head_sha"],"asset_revision":pins["asset_revision"],"owner_decision":pins["owner_decision"],"usage":pins["usage"],"maps":{r["route_id"]:r for r in entries}}
        reg=(json.dumps(registry,ensure_ascii=False,indent=2)+"\n").encode()
        # Fail closed on any unexpected existing bytes. No replacement of live assets.
        planned=[(dest/(r["id"]+".png"),(tmp/(r["id"]+".png")).read_bytes()) for r in entries]+[(dest/"registry.json",reg)]
        for path,data in planned:
            require(not path.exists() or path.read_bytes()==data,f"{path}: different approved bytes already present")
        for path,data in planned:
            if not path.exists():
                path.write_bytes(data)
        print("REALM30_APPROVED_TRANSPORT",json.dumps({"count":len(entries),"bytes":sum(len(data) for _,data in planned),"source_run_id":pins["source_run_id"],"source_head_sha":pins["source_head_sha"],"registry_sha256":sha(reg),"navigation_changed":False},ensure_ascii=False))
if __name__=="__main__":main()
