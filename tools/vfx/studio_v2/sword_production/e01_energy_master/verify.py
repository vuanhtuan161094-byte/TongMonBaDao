import sys,json,subprocess
from pathlib import Path
from PIL import Image
import numpy as np
p=Path(sys.argv[1])
names=["E01_L%02d-slow"%i for i in range(1,7)]+["E01_COMPOSITE-"+m for m in ("slow","light","fast")]
for stem in names:
    video=p/"videos"/(stem+".mp4")
    q=json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height,nb_frames,r_frame_rate","-of","json",str(video)]))["streams"][0]
    assert (q["width"],q["height"],q["r_frame_rate"])==(1280,720,"60/1") and int(q["nb_frames"])>=230,q
    a=np.asarray(Image.open(p/"frames"/(stem+".png")).convert("RGB"),dtype=np.int16)[100:620,100:1180]
    bg=a[0,0]
    changed=int((np.max(np.abs(a-bg),axis=-1)>12).sum())
    assert changed>200, (stem,changed)
    print(stem,q["nb_frames"],"frames; visible pixels",changed)
print("E01 actual native render proof; visual approval remains owner decision.")
