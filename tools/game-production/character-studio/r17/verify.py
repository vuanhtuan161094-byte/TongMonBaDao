"""Run in the R17 pack directory. Checks the playback pages against the R16 action contract."""
from pathlib import Path
from PIL import Image
from io import BytesIO
import struct, ast, sys, hashlib
source=Path(sys.argv[1]) if len(sys.argv)>1 else Path('godot/src/presentation/p3/r16_motion.gd')
counts=ast.literal_eval(next(s.split(':=')[1].strip() for s in source.read_text().splitlines() if s.startswith('const FRAMES ')))
digests={name:digest for digest,name in map(str.split,Path('pages.sha256').read_text().splitlines())}
assert len(digests)==128 and len(counts)==16
total=0
for n,count in enumerate(counts):
 heights=[]
 for k in range(8):
  path=Path(f'pack/{n:02}_{k}.bin')
  data=path.read_bytes()
  assert hashlib.sha256(data).hexdigest()==digests[str(path)]
  stream=BytesIO(data)
  assert struct.unpack('<HH',stream.read(4))==(176,count)
  for i in range(count):
   x,y,size=struct.unpack('<hhI',stream.read(8))
   img=Image.open(BytesIO(stream.read(size)))
   assert img.mode=='RGBA'
   l,t,r,b=img.getchannel('A').getbbox()
   assert min(l,t,img.width-r,img.height-b)>=1,(n,k,i)
   assert -800<=x<=800 and -800<=y<=800
   heights.append(b-t)
   total+=1
  assert not stream.read()
 print(n,count,min(heights),max(heights),flush=True)
assert total==11720
print('PASS',total)
