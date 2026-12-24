
import sys,subprocess
from pathlib import Path
import numpy as np, cv2
import complete_f03 as c
R=Path(__file__).parent
# mathematically equivalent support-cropped compositing (Gaussian radius < 26 px).
orig=c.m.add
def fast_add(b,g,e):
    yy,xx=np.nonzero((g>1e-7)|(e>1e-7))
    if not len(xx):return b
    a,z=max(0,xx.min()-28),min(g.shape[1],xx.max()+29)
    u,d=max(0,yy.min()-28),min(g.shape[0],yy.max()+29)
    b[u:d,a:z]=orig(b[u:d,a:z],g[u:d,a:z],e[u:d,a:z])
    return b
c.m.add=fast_add
for key in sys.argv[1:]:
    out=R/'render'/key;out.mkdir(parents=True,exist_ok=True)
    dst=out/'clip.mp4'
    enc=subprocess.Popen(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size','1280x720','-framerate','60','-i','-','-c:v','libx264','-threads','2','-preset','ultrafast','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(dst)],stdin=subprocess.PIPE)
    for i in range(c.FRAMES):
        im,ff=c.render(key,i)
        enc.stdin.write(im.tobytes())
        if i in [25,31,36,48,54,60]:
            im.save(out/f'preview_{i:04d}.jpg',quality=93)
        if i in [31,48,54]:
            for tag,g,e in [('rear',ff[0],ff[1]),('front',ff[2],ff[3])]:
                rgba,em=c.m.layer(g,e)
                rgba.save(out/f'{i:04d}_{tag}_rgba.png')
                cv2.imwrite(str(out/f'{i:04d}_{tag}_em16.png'),em)
    enc.stdin.close()
    assert enc.wait()==0
    print(key,'DONE',flush=True)
