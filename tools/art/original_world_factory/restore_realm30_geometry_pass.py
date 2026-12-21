"""Reuse CI50846555680 passed geometry and capture receipts; no depth search.
Restore exact source archives for durable storage. Never replace approved art.
"""
from stage_realm30_finite_geometry import *
def main():
    pin={"id":17456374845,"bytes":12893858,"sha256":"a15645d2c4163038797ed0f0627fb55140b73f88d0cea1e1e8e97932afd538a2"}
    gp=json.loads((D/"realm30_geometry_runtime_pins.json").read_text())
    ap=json.loads((ART.parent/"approved_realm30_pins.json").read_text())
    ARCHIVE.mkdir(parents=True,exist_ok=True);DEST.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as t:
        zp=exact_zip(pin,pathlib.Path(t)/"pass.zip")
        with zipfile.ZipFile(zp) as z:
            raw=member(z,"arena_registry.json");binding=member(z,"binding_receipt.json")
            receipt=json.loads(member(z,"realm_art_receipt.json"))
            prior=json.loads(raw);summary=json.loads(binding)
            require(receipt["source_sha"]=="10edf6bbaf80e6b639c0272323c5023d372a607d","capture source")
            require(prior["geometry_run_id"]==gp["run_id"] and prior["geometry_head_sha"]==gp["head_sha"] and prior["art_run_id"]==ap["source_run_id"] and prior["art_head_sha"]==ap["source_head_sha"],"source provenance")
            require(len(prior["maps"])==30 and len(summary["finite_projection_ready"])==23,"prior count")
            captures=receipt["finite_encounters"]
            require(len(captures)==23 and {q["route_id"] for q in captures}=={r["route_id"] for r in prior["maps"].values() if r["activation"]=="verified_finite_projection"},"capture route coverage")
            for q in captures:
                require(q["unchanged_authority_at_attach"] and q["atlas"]["approved_finite_geometry_active"] and not q["atlas"]["legacy_atlas_surface_drawn"],"native route receipt")
                require(len(member(z,q["image"]))>0,"native PNG absent")
    def one(row):
        k=row["id"];route=row["route_id"];old=prior["maps"][route]
        require(old["png_sha256"]==row["png_sha256"]==sha((ART/(k+".png")).read_bytes()),"approved art mismatch")
        p=ARCHIVE/(k+".zip")
        if not p.exists():exact_zip(gp["maps"][k],p)
        require(sha(p.read_bytes())==gp["maps"][k]["sha256"]==old["geometry_archive_sha256"],"source archive mismatch")
        with zipfile.ZipFile(p) as z:
            raw=member(z,"source_geometry.json");g=json.loads(raw)
        require(g["id"]==k and sha(raw)==old["source_geometry_sha256"],"geometry identity")
        if k=="R01":
            g["_source_sha"]=sha(raw)
            require(r01_candidate(g)==old["r01_uv_navigation_candidate"],"R01 candidate mismatch")
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:list(pool.map(one,ap["maps"]))
    for path,data in ((DEST/"arena_registry.json",raw),(DEST/"binding_receipt.json",binding)):
        require(not path.exists() or path.read_bytes()==data,"existing registry differs")
        path.write_bytes(data)
    print("REALM30_RESTORE exact CI50846555680 registry; 23 finite rows; 30 source archives; zero depth searches")
if __name__=="__main__":main()
