from pathlib import Path
import zipfile,struct,json
R=Path(__file__).parent
import sys
with zipfile.ZipFile(sys.argv[1]) as z:
    for suffix,out in [('nam_vo_tuong_combat.blend','actor.blend'),('kiem_ngan.glb','silver_sword.glb')]:
        n=next(n for n in z.namelist() if n.endswith(suffix));(R/out).write_bytes(z.read(n))
    b=z.read(next(n for n in z.namelist() if n.endswith('nam_vo_tuong_full_combat.glb')))
size=struct.unpack_from('<I',b,12)[0];j=json.loads(b[20:20+size]);v=j['bufferViews'][j['images'][0]['bufferView']]
off=20+size+8+v.get('byteOffset',0)
from PIL import Image
import io
Image.open(io.BytesIO(b[off:off+v['byteLength']])).save(R/'actor_albedo.png')
