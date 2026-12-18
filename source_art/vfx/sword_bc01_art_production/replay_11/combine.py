from pathlib import Path
Path("../delivery").mkdir(exist_ok=True)
import os, subprocess as sp,json,hashlib
from pathlib import Path
def run(args):
 sp.run(['ffmpeg','-loglevel','error','-y',*args],check=True)
def probe(f):
 return json.loads(sp.check_output(['ffprobe','-v','error','-show_entries','stream=nb_frames,width,height,r_frame_rate,duration','-of','json',f]))['streams'][0]
def stitch(paths,out):
 Path('../out/list.txt').write_text(''.join('file '+s+'.mp4\n' for s in paths))
 run(['-f','concat','-safe','0','-i','../out/list.txt','-c','copy','-movflags','+faststart','../delivery/'+out+'.mp4'])
m={}
for k in ['realm0','realm1','realm2','extra0','extra1','extra2','trial','crowd']:
 f='../out/'+k+'.mp4'
 m[k]=probe(f)
 print(k,m[k])
 assert int(m[k]['nb_frames'])==int(Path('capture/'+k+'.log').read_text().split('frames=')[1].split()[0])
stitch(['realm0','realm1','realm2','extra0','extra1','extra2'],'KiemTu-11')
stitch(['trial','crowd'],'KiemTu-Test')
run(['-i','../out/realm2.mp4','-vf','setpts=4*PTS','-r','15','-c:v','libx264','-preset','veryfast','-crf','15','-movflags','+faststart','../delivery/KiemTu-Slow.mp4'])
for f in Path('../delivery').glob('*.mp4'):
 m[f.name]=probe(f)
 print(f,m[f.name])
 sp.run(['ffmpeg','-loglevel','error','-xerror','-i',str(f),'-f','null','-'],check=True)
Path('videos.json').write_text(json.dumps(m,indent=2))
