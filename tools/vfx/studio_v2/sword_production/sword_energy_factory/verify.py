import json,sys,subprocess
from pathlib import Path
import numpy as np
p=Path(sys.argv[1])
expected={"F01":5,"F03":6,"F05":5,"F08":7,"F10":22}
for name,count in expected.items():
    rec=json.loads((p/"receipts"/(name+".json")).read_text())
    assert rec["native"] and rec["skill"]==name and rec["frames"]==360
    assert not rec["gameplay"] and not rec["actor_animation"]
    assert len(rec["events"])==count*2,(name,len(rec["events"]))
    assert rec["active_frames"]>40
    if name=="F10":assert sum(e["moving"] for e in rec["events"])==18
    video=p/"videos"/(name+".mp4")
    q=json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height,nb_frames,r_frame_rate","-of","json",str(video)]))["streams"][0]
    assert (q["width"],q["height"],q["r_frame_rate"])==(1280,720,"60/1") and int(q["nb_frames"])>=350
    data=subprocess.check_output(["ffmpeg","-v","error","-i",str(video),"-vf","fps=12,scale=320:180","-f","rawvideo","-pix_fmt","rgb24","-"])
    frames=np.frombuffer(data,dtype=np.uint8).reshape((-1,180,320,3)).astype(np.int16)
    crop=frames[:,20:160,15:305,:];scores=[]
    for j,seg in enumerate((crop[:36],crop[36:72])):
        assert len(seg)>=34
        bg=np.median(seg[:,0:8,0:10,:],axis=(0,1,2))
        counts=(np.max(np.abs(seg-bg),axis=-1)>18).sum(axis=(1,2))
        peak=int(counts.argmax())
        assert int(counts[peak])>100,(name,j,int(counts[peak]))
        stamp=(j*36+peak)/12
        subprocess.run(["ffmpeg","-v","error","-y","-ss",f"{stamp:.3f}","-i",str(video),"-frames:v","1",str(p/"frames"/(name+("-dark.png" if j==0 else "-light.png")))],check=True)
        scores.append(int(counts[peak]))
    print(name,"native frames",q["nb_frames"],"events",len(rec["events"]),"peak emitters",rec["peak_emitters"],"dark/light pixels",scores)
print("FACTORY_NATIVE_PROOF_OK: 5/5 isolated Human energy tracks, no gameplay claim.")
