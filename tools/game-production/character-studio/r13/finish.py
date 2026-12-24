"""Frame-synchronous comparison. Full speed first, matching half-speed details last."""
import os,subprocess
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
font=os.getenv('FONT_DIR','/usr/share/fonts/truetype/artifacts')
serif=font+'/lora/Lora_400Regular.ttf'
sans=font+'/inter/Inter_700Bold.ttf'
titles=['Tĩnh tâm','Thủ kiếm','Đi bộ','Chạy','Chém chéo','Hoành kiếm','Phản kiếm','Hồi phong','Trảm địa','Né ngang','Trúng đòn','Gục ngã','Tay cầm kiếm','Vai và khuỷu tay','Chân trụ khi chạy','Tiếp đất']
def label(t,x,y,size,face=sans,c='ECD2A2'):
 return f"drawtext=fontfile={face}:text='{t}':x={x}:y={y}:fontsize={size}:fontcolor=0x{c}"
def box(x,y,w,h,c):return f'drawbox=x={x}:y={y}:w={w}:h={h}:color=0x{c}:t=fill'
def slate(n):
 close=n>=12
 filt=['pad=1440:810:0:78:0x0D1621',box(719,78,2,702,'374758'),
       label('R12',43,26,25,sans,'B7C6D7'),label('R13','1397-tw',26,25),
       label(titles[n],'(w-tw)/2',18,35,serif,'FEF9EE'),
       box(0,76,720,2,'64778C'),box(720,76,720,2,'D8B77F'),
       label('KIẾM TU',43,786,14,sans,'A8B9CA'),
       label(('CẬN CẢNH    /    0,5×' if close else f'{n+1:02d}    /    12      ·      1×'),'1397-tw',786,14,sans,'D6DDE6')]
 for j in range(16):filt.append(box(512+26*j,794,21,3,'EAC084' if j==n else '435265'))
 if close:filt+=['setpts=2*PTS','fps=60:round=near']
 if n==15:filt.append('fade=t=out:s=108:n=18')
 subprocess.run(['ffmpeg','-y','-v','error','-i',f'out/v{n:02d}.mp4','-vf',','.join(filt),'-an','-c:v','libx264','-threads','3','-crf','15','-pix_fmt','yuv420p','-preset','veryfast',f'out/c{n:02d}.mp4'],check=True)
if __name__=='__main__':
 with ThreadPoolExecutor(3) as pool:list(pool.map(slate,range(16)))
 Path('out/list.txt').write_text(''.join("file 'c%02d.mp4'\n"%n for n in range(16)))
 subprocess.run(['ffmpeg','-y','-v','error','-f','concat','-safe','0','-i','out/list.txt','-c','copy','-bsf:v','setts=pts=round(PTS/256)*256:dts=round(DTS/256)*256:duration=256','-movflags','+faststart','JX3-R12-R13.mp4'],check=True)
