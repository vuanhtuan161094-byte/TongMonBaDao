#!/usr/bin/env python3
"""Restore exact accepted F19 source sprites; never regenerate hero art. Private inputs only."""
import argparse,hashlib,json,io,zipfile
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--f10',type=Path,required=True);p.add_argument('--background',type=Path,required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--manifest',type=Path,required=True);a=p.parse_args();out=a.out;out.mkdir(parents=True,exist_ok=True);m=json.loads(a.manifest.read_text());sha=lambda b:hashlib.sha256(b).hexdigest()
assert sha(a.base.read_bytes())==m['base_archive_sha256'];assert sha(a.f10.read_bytes())==m['f10_zip_sha256']
with zipfile.ZipFile(a.base) as z:
 assert z.testzip() is None
 for j in range(20):
  raw=z.read(f'master/sword_{j:02d}.png');im=Image.open(io.BytesIO(raw)).convert('RGBA');arr=np.array(im);aa=arr[:,:,3]/255.;edge=np.exp(-distance_transform_edt(aa>.18)/3.7)*aa
  (out/f'sword_{j:02d}.rgba').write_bytes(im.tobytes());(out/f'sword_{j:02d}.rim').write_bytes(np.uint8(edge*255).tobytes())
 for i,n in enumerate(['closed','wing_1','wing_2','hub']): (out/f'master_{i}.rgba').write_bytes(Image.open(io.BytesIO(z.read('master/'+n+'.png'))).convert('RGBA').tobytes())
 (out/'formation.rgba').write_bytes(Image.open(io.BytesIO(z.read('master/formation.png'))).convert('RGBA').tobytes())
 (out/'craft_layered.hpp').write_bytes(z.read('source/craft_layered.hpp'))
with zipfile.ZipFile(a.f10) as z:
 for i in [5,6,7,8,10,11,13,14,15,16]: (out/f'atlas_{i:02d}.rgb').write_bytes(Image.open(io.BytesIO(z.read(f'AT{i:02d}.png'))).convert('RGB').tobytes())
 (out/'source_masks.gray').write_bytes(Image.open(io.BytesIO(z.read('F10-Masks.png'))).convert('L').tobytes());(out/'source_seal.rgb').write_bytes(Image.open(io.BytesIO(z.read('Seal.png'))).convert('RGB').tobytes());(out/'core.hpp').write_bytes(z.read('core.hpp'))
(out/'background.rgb').write_bytes(Image.open(a.background).convert('RGB').tobytes())
for name,want in m['runtime_inputs_sha256'].items():assert sha((out/name).read_bytes())==want,name
print('exact input bytes verified; no regenerated masters')
