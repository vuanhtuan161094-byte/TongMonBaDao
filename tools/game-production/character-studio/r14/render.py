import numpy as np,ctypes as ct
from pathlib import Path
import sys,os,math,json
lib=ct.CDLL('./raster.so')
names=['0979','0908','0914','0993','0947','0411']
src=[dict(np.load(n+'.npz')) for n in names]
def prepare(item):
 for key in ['F','tex','uv']:
  item[key]=np.ascontiguousarray(item[key],dtype=np.int32 if key=='F' else np.float32)
 t=item['tex'];t[:,:,:3]=np.clip(t[:,:,:3],0,1)*255
for item in src:prepare(item)
def ptr(x):return ct.c_void_p(x.ctypes.data)
shadow_ids=[[i for i in json.load(open('../regions.json'))[k+'_leg'] if src[0]['V'][i,2]<.08] for k in 'RL']
def render(pos,angle=-36,tilt=9,cx=0,cz=.83,span=1.97,w=720,h=600,ss=2):
 lib.init(w*ss,h*ss,*map(ct.c_float,[np.radians(angle),np.radians(tilt),ss*h/span,cx,cz]))
 if len(pos)>6 and len(pos)!=10:
  for ids in ([2643,2646],[2708,2711]):
   foot=pos[0][ids[0]-8:ids[0]+10]
   foot=pos[0][np.array(shadow_ids[int(ids[0]==2708)])]
   loc=foot.mean(0);alt=max(0,foot[:,2].min())
   lib.shadow(*map(ct.c_float,[loc[0],loc[1],.135+alt*.32,.19+alt*.28,.69*np.exp(-alt*8)]))
  if pos[3][:,2].mean()<.55:
   for p in [pos[3].mean(0),pos[0].mean(0)]:
    lib.shadow(*map(ct.c_float,[p[0],p[1],.32,.42,.56]))
 for i,(v,d) in enumerate(zip(pos,src)):
  if not len(v):continue
  v=np.ascontiguousarray(v,np.float32);f=d['F'];uv=d['uv'];t=d['tex']
  lib.draw(len(v),ptr(v),len(f),ptr(f),ptr(uv),t.shape[1],t.shape[0],ptr(t),i)
 buf=np.empty((h,w,3),np.uint8);lib.finish(ptr(buf),ss)
 return buf
def save(p,a):
 h,w=a.shape[:2];Path(p+'.ppm').write_bytes(('P6\n%d %d\n255\n'%(w,h)).encode()+a.tobytes())
if __name__=='__main__':save('rest',render([i['V'] for i in src],angle=0,h=780,w=780))
