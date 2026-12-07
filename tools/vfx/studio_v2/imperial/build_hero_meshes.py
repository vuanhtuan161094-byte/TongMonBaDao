#!/usr/bin/env python3
"""Generate Blender-importable OBJ/MTL source geometry. Original authoring candidates; no bpy required."""
import math
from pathlib import Path
import numpy as np
from math import sin,cos,pi
ROOT=Path(__file__).resolve().parent
MATS={'jade':(.18,.72,.62),'gold':(.76,.55,.20),'steel':(.65,.92,.86),'paper':(.92,.68,.32),'violet':(.40,.28,.82),'flame':(.97,.30,.045),'ice':(.48,.81,.95),'deepice':(.12,.37,.65),'stone':(.18,.23,.34),'soul':(.22,.45,.31)}
class Mesh:
 def __init__(self):self.v=[];self.f=[]
 def piece(self,vs,fs,mat):
  n=len(self.v);self.v.extend(vs);self.f.extend((mat,[n+i+1 for i in f]) for f in fs)
 def rings(self,rings,sides,mat,offset=(0,0,0),angle=0):
  vs=[(offset[0]+r*cos(2*pi*k/sides+angle),offset[1]+r*sin(2*pi*k/sides+angle),z+offset[2]) for z,r in rings for k in range(sides)];fs=[]
  for j in range(len(rings)-1):
   for k in range(sides):fs.append([j*sides+k,j*sides+(k+1)%sides,(j+1)*sides+(k+1)%sides,(j+1)*sides+k])
  fs+=[list(range(sides-1,-1,-1)),list(range((len(rings)-1)*sides,len(rings)*sides))];self.piece(vs,fs,mat)
 def write(self,p):
  p.write_text('mtllib imperial.mtl\n'+''.join('v %.6f %.6f %.6f\n'%tuple(v) for v in self.v)+''.join('usemtl '+m+'\nf '+' '.join(map(str,f))+'\n' for m,f in self.f),encoding='ascii')
def sword():
 m=Mesh();rings=[(-.72,.12),(-.55,.14),(1.25,.11),(1.7,.003)]
 vs=[(x,y,z) for z,r in rings for x,y in [(r,0),(0,r*.30),(-r,0),(0,-r*.30)]]
 for j in range(len(rings)-1):
  for k in range(4):m.piece([vs[j*4+k],vs[j*4+(k+1)%4],vs[(j+1)*4+(k+1)%4],vs[(j+1)*4+k]],[[0,1,2,3]],'steel' if k in (0,2) else 'jade')
 m.rings([(-1.14,.045),(-.72,.045)],8,'gold');m.rings([(-1.25,.035),(-1.17,.075),(-1.12,.052)],10,'gold');m.piece([(-.32,-.04,-.76),(.32,-.04,-.76),(.42,0,-.64),(0,0,-.70),(-.42,0,-.64),(-.32,.04,-.76),(.32,.04,-.76)],[[0,1,2,3,4],[5,4,3,2,6],[0,5,6,1]],'gold');return m
def paper():
 m=Mesh();vs=[];fs=[]
 for j in range(13):
  z=-.62+j/12*1.24;v=sin(j/12*pi*1.35)*.10
  vs.extend([(-.27,v,z),(.27,v+.035,z)])
 for j in range(12):fs.append([2*j,2*j+1,2*j+3,2*j+2])
 m.piece(vs,fs,'paper');return m
def ice():
 m=Mesh()
 for x,y,h,r in [(0,0,1.55,.26),(-.35,.04,1.08,.17),(.35,.15,.91,.15),(.17,-.31,.65,.13),(-.24,-.22,.68,.13)]:m.rings([(0,r*.72),(.18,r),(h*.62,r*.82),(h,.004)],6,'ice',(x,y,0),.3)
 return m
def pillar():
 m=Mesh();m.rings([(0,.31),(.10,.31),(.17,.24),(.27,.19)],8,'stone');m.rings([(.26,.15),(1.48,.13)],6,'stone');
 for z in [.29,.42,1.27,1.42]:m.rings([(z,.18),(z+.08,.18)],8,'gold')
 m.rings([(1.48,.20),(1.59,.25),(1.68,.16),(1.92,.004)],6,'violet');return m
def ribbon(kind):
 m=Mesh();vs=[];fs=[]
 for j in range(33):
  u=j/32;w=(sin(pi*u)**.8)*(.25 if kind=='flame' else .16);x=sin(2.1*pi*u)*.17;z=1.7*u;y=.16*sin(u*pi*1.3)
  vs.extend([(x-w,y,z),(x+w,y,z)])
 for j in range(32):fs.append([2*j,2*j+1,2*j+3,2*j+2])
 m.piece(vs,fs,kind);return m
if __name__=='__main__':
 out=ROOT/'meshes';out.mkdir(exist_ok=True);(out/'imperial.mtl').write_text(''.join(f'newmtl {k}\nKd {v[0]} {v[1]} {v[2]}\nKs .35 .35 .35\nNs 80\n' for k,v in MATS.items()),encoding='ascii')
 for n,m in [('sword',sword()),('talisman',paper()),('fire_ribbon',ribbon('flame')),('ice_cluster',ice()),('formation_pillar',pillar()),('soul_ribbon',ribbon('soul'))]:m.write(out/f'{n}.obj');print(n,len(m.v),len(m.f))
