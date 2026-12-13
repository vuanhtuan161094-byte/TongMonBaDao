#!/usr/bin/env python3
"""Original solid jian mesh and orthographic RGBA source bake. No runtime 3D.
Uses explicit triangle geometry, z-buffer, view normals and stylized emissive
spectral materials. Deterministic source authoring, not generative images.
"""
import argparse, json, math, hashlib
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter, ImageDraw

W,H=512,192
# x is sword axis, y cross section, z thickness. Keep the established pommel anchor.
RINGS=[(153,8,5),(166,15,8),(178,23,12),(190,25.5,13),(216,25.5,12.7),(258,24.5,12),(304,23.7,11.2),(349,21.3,10),(388,18.4,8.5),(420,14.8,6.8),(450,9.4,4.4),(473,3.4,1.7),(486,.10,.10)]
V=[]; F=[]; M=[]

def triangle(a,b,c,m):
    F.append((a,b,c));M.append(m)

def rings(rows,profile,m):
    start=len(V);n=len(profile)
    for x,w,d in rows:
        V.extend([(x,y*w,z*d) for y,z in profile])
    for k in range(len(rows)-1):
        for i in range(n):
            a=start+k*n+i;b=start+k*n+(i+1)%n;c=a+n;d=b+n
            triangle(a,b,c,m);triangle(b,d,c,m)
    for k in (0,len(rows)-1):
        c=len(V); V.append((rows[k][0],0,0))
        for i in range(n):
            a=start+k*n+i;b=start+k*n+(i+1)%n
            triangle(c,b,a,m) if k==0 else triangle(c,a,b,m)

# Beveled double-edged central ridge, fuller facets and small flat cutting edges.
profile=[(0,1),(.50,.72),(.86,.34),(1,.055),(1,-.055),(.86,-.34),(.50,-.72),(0,-1),(-.50,-.72),(-.86,-.34),(-1,-.055),(-1,.055),(-.86,.34),(-.50,.72)]
rings(RINGS,profile[::-1],'spirit_blade')
circ=[(math.cos(2*math.pi*i/12),math.sin(2*math.pi*i/12)) for i in range(12)]
rings([(71,6,5),(79,7,6),(95,6.4,5.6),(118,6.7,5.8),(141,8,6),(153,7.5,6)],circ,'jade_grip')
rings([(48,.5,.5),(53,6,5),(61,9,7),(65,10,8),(71,7,6),(76,5,4)],circ,'jade_pommel')
for x,w in [(74,7.8),(140,8.3),(150,8.3)]:
    rings([(x-2.8,w-1,w*.7),(x-1.3,w,w*.83),(x+1.3,w,w*.83),(x+2.8,w-1,w*.7)],circ,'bronze_seal')

def tube(points,radii,m,n=10):
    start=len(V)
    for k,p in enumerate(points):
        p=np.array(p,float);a=np.array(points[max(0,k-1)]);b=np.array(points[min(len(points)-1,k+1)])
        t=b-a;t=t/max(1e-9,np.linalg.norm(t));ref=np.array([0.,0.,1.])
        if abs(np.dot(t,ref))>.92:ref=np.array([0.,1.,0.])
        u=np.cross(t,ref);u/=np.linalg.norm(u);v=np.cross(t,u)
        ra,rb=radii[k]
        for i in range(n):
            z=2*math.pi*i/n;V.append(tuple(p+u*ra*math.cos(z)+v*rb*math.sin(z)))
    for k in range(len(points)-1):
        for i in range(n):
            a=start+k*n+i;b=start+k*n+(i+1)%n;c=a+n;d=b+n
            triangle(a,b,c,m);triangle(b,d,c,m)
    for k in (0,len(points)-1):
        c=len(V);V.append(tuple(points[k]))
        for i in range(n):
            a=start+k*n+i;b=start+k*n+(i+1)%n
            triangle(c,b,a,m) if k==0 else triangle(c,a,b,m)

# Hilt flares away from the blade like a compact antique jian cloud guard.
for sign in (-1,1):
    pts=[(156,sign*y,z) for y,z in [(0,0),(8,0),(14,0)]]+[(153,sign*19,0),(148,sign*24,0),(141,sign*29,0),(134,sign*31,0)]
    tube(pts,[(8,7),(9,7),(8,6),(6.8,5.4),(5.2,4.1),(3.5,3),(0.5,.5)],'jade_guard',12)
    tube([(158,sign*7,5.4),(158,sign*14,5),(155,sign*19,4.4),(149,sign*24,3.5),(142,sign*28,2.5),(134,sign*31,0)],[(1.4,1.3),(1.5,1.1),(1.3,1),(1.1,.9),(.8,.6),(.3,.3)],'bronze_seal',8)
# The gem is a real faceted 3D stone, not a drawn icon.
rings([(147,5,5),(152,11,10),(160,12,12),(168,8.5,8),(172,4,4)],[(math.cos(2*math.pi*i/8),math.sin(2*math.pi*i/8)) for i in range(8)],'spirit_gem')
# Subtle spiralled bindings sculpted onto the grip.
for i in range(5):
    pts=[]
    for k in range(17):
        u=k/16;a=2*math.pi*u;pts.append((81+i*11+u*3,6.8*math.cos(a),5.9*math.sin(a)))
    tube(pts,[(.9,.8)]*len(pts),'binding',6)

V=np.asarray(V,np.float64);F=np.asarray(F,np.int32)
PALETTE={'spirit_blade':(.15,.55,.75),'jade_grip':(.08,.22,.31),'jade_guard':(.12,.47,.53),'jade_pommel':(.09,.38,.50),'bronze_seal':(.72,.57,.29),'spirit_gem':(.25,.78,.68),'binding':(.28,.65,.66)}

def interp(x,knots,colors):
    return np.stack([np.interp(x,knots,np.array(colors)[:,i]) for i in range(3)],axis=-1)

def shade(mat,P,N):
    x,y,z=np.moveaxis(P,-1,0); nz=np.abs(N[2]);ny=abs(N[1]);
    # Emissive colour is designed in display RGB, not a physical metal BRDF.
    # Directional shading from actual facet normals is retained for a sculpted look.
    if mat=='spirit_blade':
        widths=np.interp(x,[q[0] for q in RINGS],[q[1] for q in RINGS]);
        q=np.clip(np.abs(y)/np.maximum(widths,.1),0,1);u=np.clip((x-153)/333,0,1)
        base=interp(q,[0,.12,.38,.68,.86,1],[[.73,.98,.96],[.27,.75,.83],[.07,.32,.56],[.16,.64,.76],[.13,.41,.68],[.65,.96,.97]])
        # Long coherent streaks and branching fluid veins; no per-frame random texture.
        signed=np.clip(y/np.maximum(widths,.1),-1,1)
        drift=.8*np.sin(u*13+signed*3)+.30*np.sin(u*31-signed*4)
        a=np.sin(q*12+u*9+drift); b=np.sin(signed*25-u*16+.7*np.sin(u*17));
        stream=np.clip((a-.63)/.37,0,1)**2*(.42+.58*np.sin(u*16+1.1)**2)
        thread=np.clip((b-.89)/.11,0,1)**3
        base=base*(.77+.23*nz)+np.stack([stream*.23,stream*.28,stream*.20],-1)
        base+=np.stack([thread*.12,thread*.16,thread*.13],-1)
        # Blade edge is crisp; narrow bright ridge and small ivory tip.
        ridge=np.exp(-(q/.065)**2);edge=np.exp(-((q-.94)/.050)**2)
        light=np.clip(ridge*.84+edge*.73+np.clip((u-.90)/.10,0,1)*.65,0,1)
        rgb=base*(1-light[...,None])+np.array([.95,1,.91])*light[...,None]
        # Side-specific optical depth avoids the old completely pale toy look.
        rgb=np.clip(rgb*(.87+.13*nz)+np.array([.012,.04,.06])*ny,0,1)
        alpha=np.clip(.56+.22*nz+.14*ridge+.16*edge+.08*stream,.55,.98)
        emit=np.clip(ridge*.85+edge*.70+stream*.40+thread*.20,0,1)
        return rgb,alpha,emit
    base=np.array(PALETTE[mat]);light=np.clip(np.dot(N,np.array([-.18,-.42,.89])),0,1)
    # Curved hilt facets have a restrained highlight instead of a solid white outline.
    fres=(1-nz)**2
    if mat=='bronze_seal':
        rgb=base*(.58+.55*light)+np.array([.25,.24,.17])*(light**5);alpha=.98;emit=.09*light
    elif mat=='spirit_gem':
        rgb=base*(.52+.65*light)+np.array([.58,.85,.64])*(light**4);alpha=.92;emit=.55*light
    elif mat=='binding':
        rgb=base*(.54+.54*light)+np.array([.25,.36,.31])*light**5;alpha=.92;emit=.14*light
    else:
        rgb=base*(.42+.83*light)+np.array([.27,.47,.55])*(light**3)+np.array([.05,.10,.19])*fres;alpha=.86;emit=.18*light
    return np.broadcast_to(np.clip(rgb,0,1),P.shape),np.full(x.shape,alpha),np.full(x.shape,emit)

def render(roll=25,scale=3):
    r=math.radians(roll);c,s=math.cos(r),math.sin(r)
    Q=np.column_stack([V[:,0],V[:,1]*c-V[:,2]*s+H/2,V[:,1]*s+V[:,2]*c])
    h,w=H*scale,W*scale;depth=np.full((h,w),-1e9);rgb=np.zeros((h,w,3));alpha=np.zeros((h,w));em=np.zeros((h,w))
    for face,mat in zip(F,M):
        p=Q[face];xy=p[:,:2]*scale
        x0=max(0,int(np.floor(xy[:,0].min())));x1=min(w,int(np.ceil(xy[:,0].max()))+1)
        y0=max(0,int(np.floor(xy[:,1].min())));y1=min(h,int(np.ceil(xy[:,1].max()))+1)
        if x1<=x0 or y1<=y0:continue
        xx,yy=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5)
        a,b,d=xy;den=(b[1]-d[1])*(a[0]-d[0])+(d[0]-b[0])*(a[1]-d[1]);
        if abs(den)<1e-8:continue
        wa=((b[1]-d[1])*(xx-d[0])+(d[0]-b[0])*(yy-d[1]))/den
        wb=((d[1]-a[1])*(xx-d[0])+(a[0]-d[0])*(yy-d[1]))/den;wc=1-wa-wb
        zz=wa*p[0,2]+wb*p[1,2]+wc*p[2,2]
        dv=depth[y0:y1,x0:x1];ok=(wa>=-1e-7)&(wb>=-1e-7)&(wc>=-1e-7)&(zz>dv)
        if not ok.any():continue
        P=wa[ok,None]*V[face[0]]+wb[ok,None]*V[face[1]]+wc[ok,None]*V[face[2]]
        N=np.cross(p[1]-p[0],p[2]-p[0]);N/=max(1e-10,np.linalg.norm(N));N=N if N[2]>0 else -N
        col,aa,e=shade(mat,P,N)
        dv[ok]=zz[ok];rgb[y0:y1,x0:x1][ok]=col;alpha[y0:y1,x0:x1][ok]=aa;em[y0:y1,x0:x1][ok]=e
    rgba=np.uint8(np.clip(np.dstack([rgb,alpha])*255+.5,0,255));im=Image.fromarray(rgba,'RGBA')
    # Low-intensity light diffusion from actual emissive surface; no fake broad halo.
    ea=Image.fromarray(np.uint8(np.clip(em*alpha*255,0,255)),'L')
    layer=Image.new('RGBA',(w,h),(59,173,226,0));layer.putalpha(ea.filter(ImageFilter.GaussianBlur(3.0*scale)).point(lambda x:round(x*.20)))
    layer.alpha_composite(im);return layer.resize((W,H),Image.Resampling.LANCZOS)

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--out',type=Path,required=True);a=ap.parse_args();out=a.out;out.mkdir(parents=True,exist_ok=True)
    with (out/'jian.obj').open('w') as f:
        f.write('# Original spectral jian; coordinates in source pixels; true closed triangulated geometry\nmtllib jian.mtl\n')
        for v in V:f.write('v %.6f %.6f %.6f\n'%tuple(v))
        last=None
        for face,mat in zip(F,M):
            if mat!=last:f.write('usemtl '+mat+'\n');last=mat
            f.write('f %d %d %d\n'%tuple(face+1))
    with (out/'jian.mtl').open('w') as f:
        for mat,col in PALETTE.items():f.write('newmtl '+mat+'\nKd %.6f %.6f %.6f\nKs .45 .55 .6\nNs 40\n\n'%col)
    files=[]
    for deg in (0,25,60,90):
        im=render(deg);name='jian.png' if deg==25 else f'jian_roll_{deg}.png';im.save(out/name);files.append(name)
    # Same closed mesh at 24 sampled roll angles; fixed pivot and dimensions.
    # Maneki interpolates this deterministic geometry bake, not unrelated artwork.
    angles=[22,25,29,33,36,38,37,34,31,29,27,25,23,22,21,24,48,38,28,23,20,19,21,25]
    atlas=Image.new('RGBA',(W*6,H*4))
    for i,deg in enumerate(angles):
        atlas.paste(render(deg,2),(W*(i%6),H*(i//6)))
    atlas.save(out/'jian_roll_atlas.png');files.append('jian_roll_atlas.png')
    # Source review at original source pixels. Dark/light and independent views.
    im=Image.open(out/'jian.png');panel=Image.new('RGB',(1024,450),'#181f2b');d=ImageDraw.Draw(panel)
    for i,col in enumerate(['#1b2533','#d6cbb9']):
        tile=Image.new('RGBA',(1024,214),col);tile.alpha_composite(im.resize((1024,384),Image.Resampling.LANCZOS),(0,-85));panel.paste(tile.convert('RGB'),(0,i*220));
    panel.save(out/'mesh_material_review.png');files+=['mesh_material_review.png','jian.obj','jian.mtl']
    alpha=np.asarray(im.getchannel('A'));assert alpha.min()==0 and alpha.max()>=224 and np.count_nonzero((alpha>30)&(alpha<220))>100
    manifest={'scope':'actual original triangle mesh source bake only','vertices':len(V),'triangles':len(F),'materials':len(PALETTE),'renderer':'orthographic triangle z-buffer; spectral facet normals and emissive material; CPU offline','roll_degrees':25,'atlas_grid':[6,4],'atlas_roll_degrees':angles,'canvas':[512,192],'anchor':[256,96],'pommel':[65,96],'alpha_range':[int(alpha.min()),int(alpha.max())],'files':{n:hashlib.sha256((out/n).read_bytes()).hexdigest() for n in files}}
    (out/'mesh_receipt.json').write_text(json.dumps(manifest,indent=2));print(json.dumps(manifest))
if __name__=='__main__':main()
