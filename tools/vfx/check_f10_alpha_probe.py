#!/usr/bin/env python3
"""Measure visible background stripe contrast through actual rendered energy blades."""
import json
import statistics
import sys
from pathlib import Path
from PIL import Image

path=Path(sys.argv[1])
im=Image.open(path).convert("RGB")
assert im.size==(1280,720), im.size
def luminance(rgb):
    return sum(x*w for x,w in zip(rgb,(.2126,.7152,.0722)))
results=[]
for row in range(4):
    y=126+row*151
    ratios=[]
    change=[]
    # Adjacent stripe-center pairs inside the blade, away from its perimeter.
    # Same coordinates relative to the bare swatch on the left.
    for off in range(16,105,16):
        for dy in (5,8,11):
            x=320+off
            y0=y+dy
            a,b=im.getpixel((x,y0)),im.getpixel((x+8,y0))
            c,d=im.getpixel((x+640,y0)),im.getpixel((x+648,y0))
            base=abs(luminance(a)-luminance(b))
            if base<15: continue
            ratios.append(abs(luminance(c)-luminance(d))/base)
            change.extend(sum(abs(v-w) for v,w in zip(k,l))/3 for k,l in ((a,c),(b,d)))
    assert len(ratios)>=9, (row,len(ratios))
    ratio=statistics.median(ratios)
    delta=statistics.median(change)
    results.append(dict(background="light" if row>=2 else "dark",blade="celestial" if row%2 else "spirit",contrast_ratio=round(ratio,4),median_rgb_change=round(delta,3),pairs=len(ratios)))
    # Require meaningful effect AND transmission. Not a claim of exact physical opacity.
    assert .50<=ratio<=1.35 and delta>=1.5, results[-1]
receipt={"source":"Godot native frame; losslessly extracted from viewport movie MJPEG","tests":results,"pass":True}
path.with_suffix(".json").write_text(json.dumps(receipt,indent=2)+"\n")
print("F10_ALPHA_TRANSMISSION_PASS",json.dumps(receipt))
