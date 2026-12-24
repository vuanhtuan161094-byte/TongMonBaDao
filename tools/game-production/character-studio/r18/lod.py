import glob,io,os,struct,zlib
from pathlib import Path
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
def bake(p):
 a=Path(p)
 if int(a.stem.split('_')[0]) in (12,13,14):return
 with a.open('rb') as f, (Path('fast')/a.name).open('wb') as g:
  scale,count=struct.unpack('<HH',f.read(4));g.write(struct.pack('<HH',scale,count))
  for i in range(count):
   x,y,length=struct.unpack('<hhI',f.read(8))
   im=Image.open(io.BytesIO(f.read(length)))
   w,h=im.size
   tile=im.resize((round(w*.42),round(h*.42)),Image.Resampling.LANCZOS)
   data=struct.pack('<HHHH',w,h,*tile.size)+tile.tobytes()
   g.write(struct.pack('<hhI',x,y,len(data)));g.write(data)
if __name__=='__main__':
 Path('fast').mkdir(exist_ok=True)
 with ProcessPoolExecutor(5) as pool:list(pool.map(bake,sorted(glob.glob('pack/*.bin')+glob.glob('links/*.bin'))))
