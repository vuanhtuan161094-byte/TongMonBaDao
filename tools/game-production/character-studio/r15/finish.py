"""Package one private review, with the requested cultivation moves first."""
from motion import lengths
from pathlib import Path
import os,subprocess,json,hashlib
from concurrent.futures import ThreadPoolExecutor
font=os.getenv('FONT_DIR','/usr/share/fonts/truetype/artifacts')
serif=font+'/lora/Lora_400Regular.ttf'
sans=font+'/inter/Inter_700Bold.ttf'
titles=['Tĩnh tâm','Thủ kiếm','Đi bộ','Chạy','Chém chéo','Hoành kiếm','Phản kiếm','Hồi phong','Trảm địa','Né ngang','Trúng đòn','Gục ngã','Tọa thiền','Ngự kiếm','Cưỡi linh lộc','Phi kiếm']
order=[14,13,12,15,0,1,2,3,4,5,6,7,8,9,10,11]
def label(t,x,y,size,face=sans,c='FFE2A6'):
 return f"drawtext=fontfile={face}:text='{t}':x={x}:y={y}:fontsize={size}:fontcolor=0x{c}:shadowcolor=0x0A1934@0.8:shadowx=1:shadowy=2"
def encode(n):
 j=order.index(n)
 fx=[label('KIẾM TU   /   R15     ·     GODOT 4.8   /   CPU',46,37,15),label(titles[n],44,66,36,serif,'FFFCF2'),label('%02d   /   16'%(j+1),1148,37,16)]
 fx+=['drawbox=x=46:y=121:w=46:h=2:color=0xECD2A2:t=fill']
 if j==0:fx+=['fade=t=in:s=0:n=8']
 if n==11:fx+=['fade=t=out:s=61:n=15']
 subprocess.run(['ffmpeg','-y','-v','error','-i',f'out/v{n:02d}.mp4','-vf',','.join(fx),'-an','-c:v','libx264','-threads','2','-pix_fmt','yuv420p','-crf','14','-preset','veryfast',f'out/c{n:02d}.mp4'],check=True)
 return "file 'c%02d.mp4'\n"%n
with ThreadPoolExecutor(3) as pool:
 Path('out/playlist.txt').write_text(''.join(pool.map(encode,order)))
p=Path('Kiem-Tu-R15.mp4')
subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i','out/playlist.txt','-c','copy','-bsf:v','setts=pts=round(PTS/512)*512:dts=round(DTS/512)*512:duration=512','-movflags','+faststart',str(p)],check=True)
data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_name,width,height,r_frame_rate,nb_frames,avg_frame_rate,duration:frame=best_effort_timestamp_time','-of','json',str(p)]))
print(data['streams'])
assert len(data['frames'])==sum(lengths)//2+268
assert all(abs(float(x['best_effort_timestamp_time'])-i/30)<.000002 for i,x in enumerate(data['frames']))
print(hashlib.sha256(p.read_bytes()).hexdigest())
