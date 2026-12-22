#!/usr/bin/env python3
"""Prepare exact pinned F10 source + Studio craft extension for F19. Source-only candidate."""
from pathlib import Path
import argparse,hashlib,zipfile,shutil,io
from PIL import Image
import numpy as np
from author_celestial import generate
SHA='2e994cc41b497d225ae9d88fd0cf1506bb1a4ad2b5baa3ea15d0e34ee82fa8aa'
CRAFT_SHA='f891ccee8e2a45c56b0e827f0d68f0bef343dc5d49af0a566aded8dea943adef'
HERE=Path(__file__).resolve().parent

def prepare(archive,craft,bg,out):
 assert hashlib.sha256(archive.read_bytes()).hexdigest()==SHA,'F10 source mismatch'
 assert hashlib.sha256(craft.read_bytes()).hexdigest()==CRAFT_SHA,'craft source mismatch'
 out.mkdir(parents=True,exist_ok=True);master=out/'master';generate(master)
 with zipfile.ZipFile(archive) as z:
  assert z.testzip() is None
  def img(n,mode):return Image.open(io.BytesIO(z.read(n))).convert(mode)
  for n,mode,file in [('NguSac.png','RGB','source_blades.rgb'),('Seal.png','RGB','source_seal.rgb'),('F10-Masks.png','L','source_masks.gray')]:
   im=img(n,mode);(out/file).write_bytes(im.tobytes())
  for i in [5,6,7,8,10,11,13,14,15,16]:
   im=img(f'AT{i:02d}.png','RGB');(out/f'atlas_{i:02d}.rgb').write_bytes(im.tobytes())
  (out/'core.hpp').write_bytes(z.read('core.hpp'))
 for i,n in enumerate(['spine','door_left','door_right','clasp']):(out/f'master_{i}.rgba').write_bytes(Image.open(master/(n+'.png')).convert('RGBA').tobytes())
 im=Image.open(bg).convert('RGB');assert im.size==(1280,720),'need exact 1280x720 review background';(out/'background.rgb').write_bytes(im.tobytes())
 for i in range(10):(out/f'sword_{i:02d}.rgba').write_bytes(Image.open(master/f'sword_{i:02d}.png').convert('RGBA').tobytes())
 shutil.copyfile(HERE/'craft_layered.hpp',out/'craft_layered.hpp')
 shutil.copyfile(HERE/'render_f19_r3.cpp',out/'render_f19_r3.cpp')
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--archive',type=Path,required=True);p.add_argument('--craft',type=Path,required=True);p.add_argument('--background',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();prepare(a.archive,a.craft,a.background,a.out)
