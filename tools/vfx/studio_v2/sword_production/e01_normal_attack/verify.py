import json, math, subprocess, sys
from pathlib import Path
out = Path(sys.argv[1])
for age, tier in (("nhan",0),("tien",1),("than",2)):
    for mode in ("normal","slow"):
        stem = age+"-"+mode
        r = json.loads((out/(stem+".json")).read_text())
        assert r["tier"]==tier and r["mode"]==mode and r["gameplay"] is False
        assert r["native"]=="EffekseerEmitter2D"
        e=r["events"]
        roots={(x["segment"],x["root"]):x for x in e if x["kind"]=="root"}
        groups={}
        for x in e:
            k=(x["segment"],x["root"])
            assert k in roots
            groups.setdefault(k,[]).append(x)
            if x["segment"]==1: assert math.isclose(x["interval"],.25,abs_tol=1e-8)
            if x["kind"] in ("primary","projection_launch"):
                off=.4 if x["kind"]=="primary" else .64
                assert math.isclose(x["t"],roots[k]["t"]+off*x["interval"],abs_tol=1e-5)
        for k, xs in groups.items():
            for kind in ("primary","projection_launch","primary_impact","projection_settle","projection_impact"):
                assert sum(x["kind"]==kind for x in xs)<=1
            for typ,imp in (("primary","primary_impact"),("projection_settle","projection_impact")):
                orig=[x for x in xs if x["kind"]==typ]
                actual=[x for x in xs if x["kind"]==imp]
                assert len(actual)==sum(bool(x["positive"]) for x in orig)
            if tier==0: assert not any(x["kind"].startswith("projection") for x in xs)
        assert any(x["kind"]=="primary" and not x["positive"] for x in e)
        if tier: assert any(x["kind"]=="projection_impact" for x in e)
        video = json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height,nb_frames,r_frame_rate","-of","json",str(out/(stem+".mp4"))]))["streams"][0]
        assert int(video["width"])==1280 and int(video["height"])==720
        assert int(video["nb_frames"])>=470 and video["r_frame_rate"]=="60/1",video
        print(stem,"PASS fixture receipts",len(e),"video",video["nb_frames"],"frames")
print("E01 TECHNICAL FIXTURE ONLY; no combat, no visual approval.")
