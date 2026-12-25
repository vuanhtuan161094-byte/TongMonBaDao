#!/usr/bin/env python3
"""TSM05 ENV12-15: source-registered 2.5D optical masks, no Blender rendering.
Height is a conservative projection of measured AABBs, not a depth pass.
Lake reflection is a shoreline-art mirror proxy, not planar 3D reflection.
Never change source master, gameplay authority, or the original CI artifacts.
"""
import argparse,hashlib,json,math,shutil
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
P=argparse.ArgumentParser()
for k in ('native','geometry','repair'):P.add_argument('--'+k,type=Path,required=True)
a=P.parse_args(); n=a.native
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_bytes())
def write(p,o):p.write_text(json.dumps(o,indent=2,ensure_ascii=False)+'\n')
pin='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
m=read(n/'manifest.json');g=read(a.geometry);r=read(a.repair/'corrected_compound_layers.json')
base=sha(n/'manifest.json')
assert base==r['native_manifest_sha256']=='ecc573ea956ddee1bc7d00b6ff5ae692a22cb191f731f7d789814ed25be2aeeb'
assert sha(a.geometry)==r['geometry_sha256']=='d43d757419e2f701f276467493243dcd72a301743ef5a4248acc457c10bb268a'
assert m['source_sha256']==g['source_sha256']==r['source_sha256']==pin
assert len(m['compounds'])==len(g['compounds'])==13
for row in m['ground']+m['compounds']+m['parity']+[m['heightfield']]:
    assert sha(n/row['file'])==row['sha256']
for fix in r['repaired']:
    row=next(v for v in m['compounds'] if v['key']==fix['key'])
    assert row['sha256']==fix['old_sha256'] and row['rect']==fix['old_rect'] and row['source_sha256']==fix['source_sha256']
    p=a.repair/fix['file'];assert sha(p)==fix['sha256']
    with Image.open(p) as im:
        assert im.size==tuple(fix['rect'][2:])
        alpha=np.array(im.getchannel('A'));assert not any(np.any(v) for v in (alpha[0],alpha[-1],alpha[:,0],alpha[:,-1]))
    shutil.copyfile(p,n/row['file']);row.update(rect=fix['rect'],sha256=fix['sha256'])
assert len(r['repaired'])==5
write(n/'manifest.json',m)
# Existing parity render: original real art used only for coverage and
# a bounded, view-dependent shoreline mirror. Never replaces the map layers.
W,H=m['size']; S=4; w,h=W//S,H//S
art=Image.new('RGBA',(w,h))
for row in m['parity']:
    x,y,ww,hh=row['rect']
    with Image.open(n/row['file']) as im:
        art.alpha_composite(im.convert('RGBA').resize((ww//S,hh//S),Image.Resampling.LANCZOS),(x//S,y//S))
coverage=np.asarray(art.getchannel('A'),dtype=np.float32)/255
origin=np.asarray(m['origin_px'])/S
axes=np.asarray(m['axes_px'])/S
def project(v):return tuple(origin+np.asarray(v)@axes)
yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
inv=np.linalg.inv(axes[:2].T)
xy=np.stack((xx-origin[0],yy-origin[1]),axis=-1)@inv.T
field=m['heightfield'];elev=np.fromfile(n/field['file'],dtype='<f4').reshape(field['shape'][1],field['shape'][0])
assert np.isfinite(elev).all()
def sample(x,y):
    ix=np.clip(np.rint(x-field['origin'][0]).astype(int),0,elev.shape[1]-1)
    iy=np.clip(np.rint(y-field['origin'][1]).astype(int),0,elev.shape[0]-1)
    return elev[iy,ix]
for _ in range(2):
    z=sample(xy[...,0],xy[...,1])
    xy=np.stack((xx-origin[0]-z*axes[2,0],yy-origin[1]-z*axes[2,1]),axis=-1)@inv.T
terrain=sample(xy[...,0],xy[...,1])
def hull(pts):
    p=sorted(set(pts))
    def cross(o,a,b):return (a[0]-o[0])*(b[1]-o[1])-(a[1]-o[1])*(b[0]-o[0])
    lo=[];hi=[]
    for q in p:
        while len(lo)>1 and cross(lo[-2],lo[-1],q)<=0:lo.pop()
        lo.append(q)
    for q in reversed(p):
        while len(hi)>1 and cross(hi[-2],hi[-1],q)<=0:hi.pop()
        hi.append(q)
    return lo[:-1]+hi[:-1]
# AABB height proxy is deliberately soft and bounded; no claim of mesh normals
# or true occlusion. Use source silhouette alpha to avoid fog over empty pixels.
height=np.zeros((h,w),np.float32)
for row in m['compounds']:
    group=g['compounds'][row['key']]
    assert group['lock_sha256']==row['source_sha256']
    tmp=Image.new('L',(w,h));d=ImageDraw.Draw(tmp)
    objects=[]
    for ob in group['source_objects']:
        lo,hi=ob['bounds']['min'],ob['bounds']['max']
        center=(np.asarray(lo)+np.asarray(hi))*0.5
        z0=float(sample(center[0],center[1]))
        rel=hi[2]-z0
        if rel<0.65 or hi[2]-lo[2]<0.22:continue
        verts=[project([x,y,z]) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])]
        objects.append((min(255,int(rel/18*255)),hull(verts)))
    for value,poly in sorted(objects,key=lambda v:v[0]):
        if len(poly)>=3:d.polygon(poly,fill=value)
    mask=Image.new('L',(w,h));x,y,ww,hh=row['rect']
    with Image.open(n/row['file']) as im:
        alpha=im.getchannel('A').resize((math.ceil(ww/S),math.ceil(hh/S)),Image.Resampling.LANCZOS)
        mask.paste(alpha,(x//S,y//S))
    height=np.maximum(height,np.asarray(tmp,dtype=np.float32)/255*np.asarray(mask,dtype=np.float32)/255)
# Common foliage anchors retain actual source location/height.
trees=Image.new('L',(w,h));d=ImageDraw.Draw(trees)
for row in m['blossoms']:
    x,y=project(row['xyz']);radius=max(1,row['radius']*np.linalg.norm(axes[0])*0.7)
    d.ellipse((x-radius,y-radius*.75,x+radius,y+radius*.75),fill=min(255,int(row['height']/18*255)))
height=np.maximum(height,np.asarray(trees,dtype=np.float32)/255)
height=np.asarray(Image.fromarray(np.uint8(height*255)).filter(ImageFilter.GaussianBlur(2)),dtype=np.float32)/255
# Fog is concentrated in low terrain, along the actual pond and outside
# exposed roofs. World-space field; no screen-relative veil.
low=np.clip((3.2-terrain)/3.8,0,1)
fog=.22+.42*low
water=Image.new('L',(w,h));draw=ImageDraw.Draw(water)
for row in m['water']:
    z=row['levels'][0][1];poly=[project([x,y,z]) for x,y in row['polygon']]
    draw.polygon(poly,fill=255)
wet=np.asarray(water,dtype=np.float32)/255
halo=np.asarray(water.filter(ImageFilter.GaussianBlur(13)),dtype=np.float32)/255
fog=np.clip(fog+halo*1.4,0,1)
lamp=np.zeros((h,w),np.float32)
for row in m['lanterns']:
    x,y=project(row['xyz'])
    # Actual projected source points, approximate local irradiance.
    lamp+=np.exp(-((xx-x)**2/55+(yy-y)**2/34))*0.95
lamp=np.clip(lamp,0,1)
atlas=np.stack((height,fog,lamp,coverage),axis=-1)
Image.fromarray(np.uint8(np.clip(atlas,0,1)*255),'RGBA').save(n/'atmosphere_fields.png')
# Source road mask via inverse projection of the measured terrain.
# Roof/fixture heights reject non-ground pixels; a soft edge avoids patch seams.
road=np.zeros((h,w),np.float32)
for row in m['roads']:
    x,y,ww,hh=row['rect']
    dx=np.minimum(xy[...,0]-x,x+ww-xy[...,0])
    dy=np.minimum(xy[...,1]-y,y+hh-xy[...,1])
    road=np.maximum(road,np.clip(np.minimum(dx,dy)/0.75,0,1))
road*=np.clip(1-height*9,0,1)*coverage*(1-wet)
Image.fromarray(np.uint8(road*255),'L').save(n/'atmosphere_road.png')
# Mirror upper shoreline along projected water boundary. Art proxy, not a
# physical reflected camera: only use inside exact water polygon.
rgb=np.asarray(art.convert('RGB')); refl=np.zeros((h,w,4),np.uint8)
# Snow catchment proxy for the baked isometric artwork: source height
# and pigment classify likely exposed surfaces, not true mesh normals.
# Water is explicitly excluded; warm vertical plaster/wood retains colour.
pig=rgb.astype(np.float32)/255
red,green,blue=np.moveaxis(pig,-1,0)
lum=pig@np.array([.2126,.7152,.0722],np.float32)
raised=np.clip((height-.045)/.15,0,1)
cool=np.clip((np.minimum(green,blue)-red+.025)/.12,0,1)
dark_neutral=np.clip((.48-lum)/.26,0,1)*np.clip((.13-(pig.max(axis=-1)-pig.min(axis=-1)))/.09,0,1)
roof=raised*np.maximum(cool,dark_neutral*.85)
leaf=np.clip((green-blue+.015)/.15,0,1)*np.clip((green-red+.02)/.14,0,1)
autumn=np.clip((red-green-.04)/.18,0,1)*np.clip((green-blue+.015)/.15,0,1)
canopy=raised*np.maximum(leaf,autumn*.75)
ground=np.clip(1-height*6,0,1)*np.clip((lum-.14)/.24,0,1)
# Roof/foliage are separate from roads so wear affects only the latter.
snowmask=np.stack((ground,roof,canopy),axis=-1)*coverage[...,None]*(1-wet[...,None])
snowmask=np.clip(snowmask,0,1)
assert np.all(snowmask.max(axis=(0,1))>.4)
Image.fromarray(np.uint8(snowmask*255),'RGB').save(n/'atmosphere_snow.png')
for x in range(w):
    ys=np.flatnonzero(wet[:,x]>.5)
    if len(ys)<2:continue
    top=int(ys[0]);sy=np.clip(top-(ys-top)-2,0,h-1)
    refl[ys,x,:3]=rgb[sy,x];refl[ys,x,3]=255
Image.fromarray(refl,'RGBA').filter(ImageFilter.GaussianBlur(.65)).save(n/'atmosphere_reflection.png')
# Repeatable, seamless multi-scale optical noise with no runtime allocation.
rng=np.random.default_rng(61705);N=256
def noise(k):
    grid=rng.random((k,k));a=np.arange(N)*k/N;i=a.astype(int);f=a-i;f=f*f*(3-2*f)
    x0=grid[i[:,None],i[None,:]];x1=grid[i[:,None],(i+1)[None,:]%k]
    y0=grid[(i+1)[:,None]%k,i[None,:]];y1=grid[(i+1)[:,None]%k,(i+1)[None,:]%k]
    return ((1-f[None,:])*x0+f[None,:]*x1)*(1-f[:,None])+((1-f[None,:])*y0+f[None,:]*y1)*f[:,None]
def fbm():
    return sum(noise(k)*a for k,a in [(4,.50),(8,.27),(16,.15),(32,.08)])
Image.fromarray(np.uint8(np.stack((fbm(),fbm(),fbm()),axis=-1)*255),'RGB').save(n/'atmosphere_noise.png')
doc={'schema':'tmb.tsm05.atmosphere.v1','source_sha256':pin,'base_manifest_sha256':base,'native_manifest_sha256':sha(n/'manifest.json'),'geometry_sha256':r['geometry_sha256'],'corrected_compounds':[q['key'] for q in r['repaired']],'size':[w,h],'files':{name:sha(n/name) for name in ['atmosphere_fields.png','atmosphere_reflection.png','atmosphere_noise.png','atmosphere_road.png','atmosphere_snow.png']},'water_polygons':len(m['water']),'lantern_anchors':len(m['lanterns']),'method':'source AABB height proxy + terrain/water fog + source lantern field + shoreline art mirror; not physical depth or planar reflection'}
write(n/'atmosphere_manifest.json',doc)
print('TSM05_ATMOSPHERE_SOURCE',json.dumps(doc),flush=True)
