#!/usr/bin/env python3
"""Convert the renderer's raw straight-RGBA and 16-bit linear RGB samples to PNG.
Emission PNG values represent linear radiance * 65535 / 4. Do not use as a color-managed sRGB image.
"""
import argparse
from pathlib import Path
from PIL import Image
import numpy as np
import cv2
p=argparse.ArgumentParser();p.add_argument('raw',type=Path);p.add_argument('out',type=Path);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
for f in sorted(a.raw.glob('*.rgba')):
 rgba=np.fromfile(f,dtype=np.uint8).reshape(720,1280,4)
 Image.fromarray(rgba,'RGBA').save(a.out/(f.stem+'_body.png'),compress_level=7)
 em=np.fromfile(a.raw/(f.stem+'.em16'),dtype='<u2').reshape(720,1280,3)
 assert cv2.imwrite(str(a.out/(f.stem+'_emission16.png')),em[:,:,::-1],[cv2.IMWRITE_PNG_COMPRESSION,7])
