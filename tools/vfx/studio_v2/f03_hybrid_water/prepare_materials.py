"""Restore exact private inputs, author the caustic mask, prepare contact cut alpha."""
from pathlib import Path
from PIL import Image
import numpy as np, zipfile, tarfile, shutil, sys
root=Path(__file__).parent
# Supply the three original user-owned archives by path:
# Wuxia source ZIP, Free Slash VFX unitypackage, F19 private ZIP, FX08 private ZIP.
wuxia,slash,f19,fx08=map(Path,sys.argv[1:5])
out=root/'inputs';out.mkdir(exist_ok=True)
with zipfile.ZipFile(wuxia) as z:
    for a,b in [('nam_vo_tuong_full_combat.glb','actor.glb'),('kiem_ngan.glb','sword.glb')]:
        m=next(x for x in z.namelist() if x.endswith('/'+a));(out/b).write_bytes(z.read(m))
with tarfile.open(slash) as z:
    for m in z.getmembers():
        if not m.name.endswith('/pathname'):continue
        q=z.extractfile(m).read().decode().split('/')[-1]
        n={'Slash Noise_Slash Noise.png':'flow.png','T_Lu_Noise_29.png':'noise.png','Droplet.png':'drop.png','Impact.png':'impact.png','Cut.png':'cut_original.png'}.get(q)
        if n:(out/n).write_bytes(z.extractfile(m.name.replace('/pathname','/asset')).read())
with zipfile.ZipFile(f19) as z:
    m=next(x for x in z.namelist() if x.endswith('/background.rgb'));Image.fromarray(np.frombuffer(z.read(m),np.uint8).reshape(720,1280,3)).save(out/'ground.jpg',quality=94)
with zipfile.ZipFile(fx08) as z:
    m=next(x for x in z.namelist() if x.endswith('/A2_expanded_crest.png'));(out/'pressure.png').write_bytes(z.read(m))
# Independent, original longitudinal water caustic design.
N=512;y,x=np.mgrid[0:N,0:N]/N
warp=.10*np.sin(2*np.pi*(x*2+y))+.04*np.sin(2*np.pi*(x*5-y*2));yy=y+warp
v=np.zeros_like(x);rng=np.random.default_rng(39)
for i in range(27):
    phase=rng.uniform(0,2*np.pi);a=rng.uniform(.02,.09);freq=rng.integers(1,5)
    center=rng.uniform(0,1)+a*np.sin(2*np.pi*(freq*x)+phase)+.025*np.sin(2*np.pi*(x*9)+phase*2)
    dist=np.abs((yy-center+.5)%1-.5)
    v+=rng.uniform(.4,1)*np.exp(-(dist/rng.uniform(.004,.013))**2)*(.3+.7*(.5+.5*np.sin(2*np.pi*(x*3+i*.213)))**2)
Image.fromarray(np.uint8(np.clip(v,0,1)*255)).save(out/'caustic.png')
cut=Image.open(out/'cut_original.png').convert('L');rgba=Image.new('RGBA',cut.size,(158,229,255,255));rgba.putalpha(cut);rgba.save(root/'contact_flash_rgba.png')
