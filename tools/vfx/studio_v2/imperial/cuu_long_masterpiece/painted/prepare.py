from pathlib import Path
import hashlib,json
from PIL import Image,ImageDraw
import numpy as np
import cv2
P=Path(__file__).resolve().parent
A=P/'assets'; A.mkdir(exist_ok=True)
names={'anatomy':['torso','mane','tail','cloud'],'energy':['water','vortex','lightning','wisps'],'release':['seal','core','spear','impact']}
meta={}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def clean(im,floor,edge=True):
 a=np.array(im.convert('RGBA')); al=a[:,:,3].astype(np.float32)
 # Remap only the matte/low-alpha floor, leaving high-alpha painted details intact.
 al=np.clip((al-floor)/(255-floor),0,1);al=al**1.13
 if edge:
  h,w=al.shape; yy,xx=np.mgrid[:h,:w];dist=np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy));k=np.clip(dist/13,0,1);al*=k*k*(3-2*k)
 a[:,:,3]=np.rint(al*255).astype(np.uint8);a[a[:,:,3]==0]=0
 return Image.fromarray(a)
def store(name,im,src,region,floor):
 bbox=im.getchannel('A').getbbox();assert bbox
 im=im.crop(bbox);im.save(A/(name+'.png'))
 meta[name]={'original':src,'original_sha256':sha(P/'originals'/src),'crop':list(region),'alpha_floor':floor,'trim':list(bbox),'size':list(im.size),'sha256':sha(A/(name+'.png'))}
im=Image.open(P/'originals/head.png');store('head',clean(im,9), 'head.png',(0,0,*im.size),9)
for group,ns in names.items():
 im=Image.open(P/'originals'/(group+'.png')); w,h=im.size
 for k,n in enumerate(ns):
  # The atlases are not perfectly separated; use the quadrant ownership contract
  # and feather only their boundary. Retain original sheets for later manual repair.
  x0=k%2*w//2;x1=(k%2+1)*w//2;y0=k//2*h//2;y1=(k//2+1)*h//2
  floor={'anatomy':14,'energy':50,'release':12}[group]
  if n=='vortex':x0+=105
  if n=='spear':y0+=54
  store(n,clean(im.crop((x0,y0,x1,y1)),floor),group+'.png',(x0,y0,x1,y1),floor)
# Straighten the painted torso's pre-bent central scale belt before applying a world-space mesh.
a=np.array(Image.open(A/'torso.png'));h,w=a.shape[:2];rgb=a[:,:,:3].astype(float);al=a[:,:,3]/255.
weight=al**2*np.maximum(0,(rgb[:,:,2]-rgb[:,:,0]+18)/100);weight*=np.clip((rgb[:,:,1]+rgb[:,:,2]-2*rgb[:,:,0])/150,0,1)
y=np.arange(h)[:,None];cent=(weight*y).sum(0)/np.maximum(weight.sum(0),.01)
valid=weight.sum(0)>2;cent=np.interp(np.arange(w),np.flatnonzero(valid),cent[valid]);cent=cv2.GaussianBlur(cent[None,:],(0,0),18).ravel()
# Keep enough transverse room for the dorsal mane and belly; use continuous remapping.
xx,yy=np.meshgrid(np.arange(w,dtype=np.float32),np.arange(h,dtype=np.float32));mapy=yy-h*.5+cent[None,:].astype(np.float32)
b=cv2.remap(a,xx,mapy,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=(0,0,0,0));Image.fromarray(b).save(A/'torso_straight.png')
meta['torso_straight']={'derived_from':'torso','method':'smoothed weighted scale-belt centerline, 2D remap','sha256':sha(A/'torso_straight.png')}
(P/'asset_manifest.json').write_text(json.dumps(meta,indent=2))
canvas=Image.new('RGB',(1200,4*210),(21,31,44));d=ImageDraw.Draw(canvas)
for k,n in enumerate(['head','torso','torso_straight','mane','tail','cloud','water','vortex','lightning','wisps','seal','core','spear','impact']):
 im=Image.open(A/(n+'.png'));im.thumbnail((280,176),Image.Resampling.LANCZOS);x=k%4*300;y=k//4*210;canvas.paste(im,(x+(300-im.width)//2,y+22+(176-im.height)//2),im);d.text((x+12,y+6),n,fill='white')
canvas.save(P/'asset_review.jpg',quality=94)
print(json.dumps({n:m.get('size') for n,m in meta.items()}))
