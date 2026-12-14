"""Original F01 optical masks. No input raster or third party content. Run from repo root."""
from pathlib import Path
import hashlib
import json
import numpy as np
from PIL import Image

ROOT = Path('godot/labs/combat_lab/sword_batch6_20261124/f01_sharp_energy')
manifest = {}
def coords(w,h):
    y,x = np.mgrid[:h,:w]
    return (x+.5)/w, (y+.5)/h

def write(name,alpha):
    # White RGB even outside the mask so filtered fringes cannot darken the core.
    a = Image.fromarray(np.rint(255*np.clip(alpha,0,1)).astype('uint8'))
    im = Image.new('RGBA',a.size,'white')
    im.putalpha(a)
    path = ROOT / (name+'.png')
    im.save(path,optimize=True)
    manifest[path.name] = dict(size=im.size,sha256=hashlib.sha256(path.read_bytes()).hexdigest())

x,y=coords(1024,512)
envelope = np.sin(np.pi*x)**.74*(.55+.6*x)
edge = .72+.025*np.sin(x*9)
w = .58*envelope
inside = np.minimum(y-edge+w,edge+.10*envelope-y)
write('shape',inside.clip(0,.02)/.02 * (1-np.exp(-x*350)))

x,y=coords(512,256)
# Seamless scroll. Stretched closed eddies and hairlines on a warped cylindrical domain.
a = 2*np.pi*x
b = y+.08*np.sin(2*a+y*8)+.035*np.sin(3*a-y*12)
flow = .22*np.exp(-np.square(np.sin(b*13+a)*3))
for cx,cy,rx,ry,tilt in [(.12,.35,.38,.17,.13),(.42,.25,.19,.11,-.14),
        (.6,.48,.31,.21,-.22),(.83,.72,.28,.10,.16),(.26,.65,.21,.12,-.18)]:
    dx=(x-cx+.5)%1-.5
    v=(b-cy-tilt*dx)/ry
    r=np.hypot(dx/rx,v)
    for ring,weight in [(1,.95),(.75,.50),(.43,.31)]:
        flow+=weight*np.exp(-np.square((r-ring)*16))*(.7-.26*np.sin(dx*9))
write('flow',flow)
x,y=coords(512,512)
f=y+.033*np.sin(x*13+y*14)+.02*np.sin(17*y-7*x)
write('erosion',.67*x+.21*f+.09*np.sin(49*f+5*x)+.035*np.cos(117*f-10*x))
x,y=coords(256,256)
u,v=x*2-1,y*2-1
width=np.maximum(.003,(1-abs(u))**1.35)
write('spark',(.95*np.exp(-(v/(.11*width))**2)+.29*np.exp(-(v/(.43*width))**2))*width**.4)
write('halo',np.maximum(0,1-np.hypot(u,v))**3.5)
(ROOT/'masks.json').write_text(json.dumps(dict(
    provenance='Original TMB F01. Authored UV fields, no sampled concept pixels.',
    license='Project-owned original masks. No external asset licence required.',
    source='tools/vfx/studio_v2/sword_production/sharp_masks.py',
    files=manifest),indent=2)+'\n')
