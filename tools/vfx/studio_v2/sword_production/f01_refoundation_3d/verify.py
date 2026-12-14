import json,sys,subprocess
from pathlib import Path
import numpy as np
p=Path(sys.argv[1])
m=json.loads((p/"source/manifest.json").read_text());bm=json.loads((p/"blender_manifest.json").read_text())
assert m["revision"]==bm["revision"]=="R3_TRUE3D_FLIPBOOK" and len(m["effects"])==8
assert sum(r["frame_count"] for r in m["effects"])==len(bm["poses"])
assert sum(r["native_motes"] for r in m["effects"])==28
names=["F01_"+x+"-slow" for x in ("L02_COAT","L03_SEAL","L04_GATHER","L05_RIBBON","L06_CUT","L07_EDGE","L08_CONTACT","L09_DECAY")]+["F01_COMPOSITE_HIT-"+m for m in ("slow","fast","light")]+["F01_COMPOSITE_MISS-slow"]
for stem in names:
    rec=json.loads((p/"receipts"/(stem+".json")).read_text())
    assert rec["native"] and rec["revision"]=="R3_TRUE3D_FLIPBOOK" and rec["frames"]==240 and rec["active_frames"]>8
    assert not rec["gameplay"] and not rec["character_animation"] and not rec["K01_replaced"]
    if "COMPOSITE" in stem:
        cut=[e for e in rec["events"] if e["id"]=="F01_L06_CUT"];edge=[e for e in rec["events"] if e["id"]=="F01_L07_EDGE"]
        assert len(cut)==len(edge)==(2 if stem.endswith("-fast") else 1)
        assert all(e["author_frame"]==12 for e in cut+edge)
        accent=[e for e in rec["events"] if e["id"]=="F01_L08_CONTACT"]
        assert bool(accent)==("HIT" in stem)
    video=p/"videos"/(stem+".mp4")
    q=json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height,nb_frames,r_frame_rate","-of","json",str(video)]))["streams"][0]
    assert (q["width"],q["height"],q["r_frame_rate"])==(1280,720,"60/1") and int(q["nb_frames"])>=230,q
    data=subprocess.check_output(["ffmpeg","-v","error","-i",str(video),"-vf","fps=20,scale=320:180","-f","rawvideo","-pix_fmt","rgb24","-"])
    f=np.frombuffer(data,dtype=np.uint8).reshape((-1,180,320,3)).astype(np.int16);crop=f[:,20:160,15:305,:]
    bg=np.median(crop[-5:],axis=0);counts=(np.max(np.abs(crop-bg),axis=-1)>18).sum(axis=(1,2))
    peak=int(counts.argmax());assert int(counts[peak])>70,(stem,int(counts[peak]))
    if "COMPOSITE" not in stem:
        # Runtime playback must contain actual temporal image changes, not a static sheet.
        active=crop[counts>max(20,counts[peak]*.20)]
        assert len(active)>=3,(stem,"too few visible frames")
        changed=sum(int((np.max(np.abs(b-a),axis=-1)>12).sum())>20 for a,b in zip(active,active[1:]))
        assert changed>=2,(stem,"native animation not changing")
    subprocess.run(["ffmpeg","-v","error","-y","-ss",f"{peak/20:.3f}","-i",str(video),"-frames:v","1",str(p/"frames"/(stem+".png"))],check=True)
    print(stem,"frames",q["nb_frames"],"events",len(rec["events"]),"visible pixels",int(counts[peak]),"peak emitters",rec["peak_emitters"])
print("F01_R3_NATIVE_PROOF_OK: 8/8 3D-rendered native flipbooks and 4/4 composites. K01 HOLD, no final art or gameplay approval.")
