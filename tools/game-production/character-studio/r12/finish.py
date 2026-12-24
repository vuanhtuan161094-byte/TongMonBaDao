"""Add Vietnamese shot slates and make a frame-accurate silent reel."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import os,subprocess
from motion import lengths
font=os.getenv('FONT_DIR','/usr/share/fonts/truetype/artifacts')
serif=font+'/lora/Lora_400Regular.ttf'
sans=font+'/inter/Inter_700Bold.ttf'
titles=['Tĩnh tâm','Thủ kiếm','Đi bộ','Chạy','Chém chéo','Hoành kiếm','Phản kiếm','Hồi phong','Trảm địa','Né ngang','Trúng đòn','Gục ngã']
groups=['ĐỨNG CHỜ','SẴN SÀNG','DI CHUYỂN','DI CHUYỂN','LIÊN CHIÊU   I','LIÊN CHIÊU   II','LIÊN CHIÊU   III','KỸ NĂNG   I','KỸ NĂNG   II','PHÒNG THỦ','PHẢN ỨNG','KẾT THÚC']
gold='ECD2A2'
def label(t,x,y,size,face=sans,c=gold):
 return f"drawtext=fontfile={face}:text='{t}':x={x}:y={y}:fontsize={size}:fontcolor=0x{c}"
def line(x,y,w,c=gold):return f'drawbox=x={x}:y={y}:w={w}:h=2:color=0x{c}:t=fill'
def encode(n):
 name='intro' if n<0 else '%02d'%n
 if n<0:
  filters=[label('T Ô N G   M Ô N    B Á   Đ Ạ O',74,259,15),label('Kiếm Tu',69,298,68,serif,'F8F6EC'),line(74,395,52),label('R12     /     12 ĐỘNG TÁC',74,422,16), 'fade=t=in:s=0:n=10']
 else:
  filters=[label('%02d   /   12     ·     '%(n+1)+groups[n],54,56,15),label(titles[n],52,91,38,serif,'FCF8F1')]
  filters.extend(line(54+15*j,153,11,gold if j<=n else '475669') for j in range(12))
  if n==11:filters+=['fade=t=out:s=129:n=23']
 subprocess.run(['ffmpeg','-v','error','-y','-i',f'takes/{name}.mp4','-vf',','.join(filters),'-an','-c:v','libx264','-threads','3','-preset','veryfast','-crf','14','-pix_fmt','yuv420p',f'takes/v{name}.mp4'],check=True)
 return f"file 'v{name}.mp4'\n"
with ThreadPoolExecutor(3) as workers:
 Path('takes/list.txt').write_text(''.join(workers.map(encode,range(-1,12))))
subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i','takes/list.txt','-c','copy','-bsf:v','setts=pts=round(PTS/256)*256:dts=round(DTS/256)*256:duration=256','-movflags','+faststart','JX3-R12.mp4'],check=True)
