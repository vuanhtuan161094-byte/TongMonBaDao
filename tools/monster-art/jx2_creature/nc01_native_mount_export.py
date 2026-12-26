#!/usr/bin/env python3
"""NC01 native KSword3D HSEM + LTAM/TGA + MINA audition exporter.

Usage: python nc01_native_mount_export.py MESH MTL TGA MINA OUTPUT
Requires numpy, Pillow, ffmpeg, ffprobe. Inputs must be authorized private assets.
This offline software renderer supports only the validated HSEM layout (one geometry
block, explicit position/normal/UV/index/material arrays, variable-length bones)
and exact-name, bone-major MINA matrices. It rejects unsupported layouts.
No retarget, generated motion, or engine-parity claim. Key interval is interpreted
as ms, sample-and-hold in 60 fps preview. Shadow/native viewport pivot not recovered.
"""
import argparse, io, json, math, pathlib, struct, subprocess, hashlib
import numpy as np
from PIL import Image

def parse_bones(b,start,vertex_count):
    n=struct.unpack_from('<I',b,start)[0]
    o=start+4; bones=[]
    def read_name(p): return b[p:p+30].split(b'\0')[0]
    for i in range(n):
        start0=o
        name=read_name(o);parent=read_name(o+30);nc=struct.unpack_from('<I',b,o+60)[0];o+=64
        if nc>n:raise ValueError((i,nc,o))
        children=[read_name(o+30*j) for j in range(nc)];o+=30*nc
        matrices=np.frombuffer(b[o:o+128],dtype='<f4').reshape(2,4,4);o+=128
        nw=struct.unpack_from('<I',b,o)[0];o+=4
        if nw>vertex_count:raise ValueError((i,nw,o))
        vi=np.frombuffer(b[o:o+4*nw],dtype='<u4').copy();o+=4*nw
        weights=np.frombuffer(b[o:o+4*nw],dtype='<f4').copy();o+=4*nw
        if np.any(vi>=vertex_count) or np.any(weights<0) or np.any(weights>1):raise ValueError((i,'bad weights'))
        bones.append(dict(name=name,parent=parent,children=children,matrices=matrices,indices=vi,weights=weights,start=start0,end=o))
    return bones,o

def skin(anim_bone,fr,p,norm,hom,bones,anames,weight_total):
    dstp=np.zeros((len(p),4)); dstn=np.zeros((len(p),3))
    for bn in bones:
        i=anames.index(bn['name']); ids=bn['indices']; weights=bn['weights']
        M=bn['matrices'][0]@anim_bone[i,fr]
        dstp[ids]+=(hom[ids]@M)*weights[:,None]
        try:nm=np.linalg.inv(M[:3,:3]).T
        except: nm=M[:3,:3]
        dstn[ids]+=(norm[ids]@nm)*weights[:,None]
    return dstp[:,:3]/weight_total[:,None],dstn

def render_pose(angle, p, norm, uv, faces, texture, width=512, height=512, transparent=True, scale=0.96):
    rad=np.deg2rad(angle)
    # y up; view looks toward model center. positive camera depth closer.
    cam=np.array([np.cos(rad)*np.cos(.31),np.sin(.31),np.sin(rad)*np.cos(.31)])
    up=np.array([0.,1.,0.]); right=np.cross(up,cam);right/=np.linalg.norm(right);vup=np.cross(cam,right)
    center=np.array([0.,100.,0.])
    xyz=p-center
    xs=xyz@right;ys=xyz@vup;zs=xyz@cam
    
    sx=xs*scale+width/2;sy=-ys*scale+height*.50
    positions=np.column_stack((sx,sy))
    if transparent: canvas=np.zeros((height,width,4),dtype=np.uint8)
    else: 
        canvas=np.full((height,width,4),255,dtype=np.uint8)
        grad=np.linspace(40,16,height)[:,None]
        canvas[:,:,:3]=np.clip(np.stack([grad+1,grad+5,grad+8],axis=-1),0,255)
    depth=np.full((height,width),-np.inf,np.float32)
    tex=np.array(texture)
    light=np.array([.65,.68,.35]);light/=np.linalg.norm(light)
    for tri in faces:
        q=positions[tri];x0=max(0,int(np.floor(q[:,0].min())));x1=min(width-1,int(np.ceil(q[:,0].max())))
        y0=max(0,int(np.floor(q[:,1].min())));y1=min(height-1,int(np.ceil(q[:,1].max())))
        if x1<x0 or y1<y0:continue
        v=q[1]-q[0];u=q[2]-q[0];det=v[0]*u[1]-v[1]*u[0]
        if abs(det)<1e-7:continue
        xx,yy=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
        dx=xx-q[0,0];dy=yy-q[0,1]
        b=(dx*u[1]-dy*u[0])/det;cc=(v[0]*dy-v[1]*dx)/det;a=1-b-cc
        z=a*zs[tri[0]]+b*zs[tri[1]]+cc*zs[tri[2]]
        dep=depth[y0:y1+1,x0:x1+1]
        mask=(a>=0)&(b>=0)&(cc>=0)&(z>dep)
        if not mask.any():continue
        abc=np.stack([a[mask],b[mask],cc[mask]],axis=1)
        texuv=abc@uv[tri,:2]; tx=np.clip((texuv[:,0]*(tex.shape[1]-1)).astype(int),0,tex.shape[1]-1);ty=np.clip((texuv[:,1]*(tex.shape[0]-1)).astype(int),0,tex.shape[0]-1)
        rgba=tex[ty,tx].copy()
        valid=rgba[:,3]>12
        if not valid.any():continue
        # lighting is preview-only; native material shader not asserted
        nrm=abc@norm[tri];nrm/=np.maximum(np.linalg.norm(nrm,axis=1,keepdims=True),1e-8)
        shade=.55+.45*np.maximum(0,nrm@light)
        rgba[:,:3]=np.clip(rgba[:,:3]*shade[:,None],0,255)
        idx=np.where(mask);rows,cols=idx[0][valid],idx[1][valid]
        canvas[y0+rows,x0+cols]=rgba[valid];dep[rows,cols]=z[rows,cols]
    return Image.fromarray(canvas,'RGBA')


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    for k in ("mesh","mtl","texture","animation","output"): ap.add_argument(k,type=pathlib.Path)
    args=ap.parse_args()
    h=args.mesh.read_bytes(); m=args.mtl.read_bytes(); t=args.texture.read_bytes(); ar=args.animation.read_bytes()
    if h[:8]!=b"KSword3D" or h[84:88]!=b"HSEM" or m[:4]!=b"LTAM" or ar[:4]!=b"MINA":
        raise ValueError("unsupported native signatures")
    _,_,_,groups,nv,ntri,nmat,posoff,noff,_,uvoff,_,_,faceoff,matidoff,boneoff=struct.unpack_from("<16I",h,128)
    if groups!=1 or not (0<nv<=100000 and 0<ntri<=200000) or nmat<1:
        raise ValueError("unsupported geometry layout")
    for start,end,count in ((posoff,noff,nv*12),(noff,uvoff,nv*12),(uvoff,faceoff,nv*12),(faceoff,matidoff,ntri*12),(matidoff,boneoff,ntri*4)):
        if end!=start+count+4 or h[end-4:end]!=b"\xff"*4:raise ValueError("unsupported geometry section or separator")
    def vec(off):return np.frombuffer(h[off:off+12*nv],dtype="<f4").reshape(nv,3)
    p,norm,uv=vec(posoff),vec(noff),vec(uvoff)
    faces=np.frombuffer(h[faceoff:faceoff+12*ntri],dtype="<u4").reshape(-1,3).astype(int)
    matids=np.frombuffer(h[matidoff:matidoff+4*ntri],dtype="<u4")
    if faces.max()>=nv or matids.max()>=nmat or not all(np.isfinite(x).all() for x in (p,norm,uv)):
        raise ValueError("invalid native geometry")
    bones,end=parse_bones(h,boneoff,nv)
    if h[end:]!=b"\x00"*4+b"\xff"*4:raise ValueError("unsupported trailing skeleton section")
    nb,nf,interval=struct.unpack_from("<IIf",ar,46)
    if not (0<nb<=2000 and 0<nf<=10000 and 0<interval<=2000) or len(ar)!=58+30*nb+64*nb*nf+4 or ar[-4:]!=b"\xff"*4:
        raise ValueError("unsupported MINA layout")
    anames=[ar[58+30*i:58+30*(i+1)].split(b"\0")[0] for i in range(nb)]
    if len(set(anames))!=nb or set(anames)!={b["name"] for b in bones}:raise ValueError("exact native bone set required")
    anim=np.frombuffer(ar[58+30*nb:-4],dtype="<f4").reshape(nb,nf,4,4)
    if not np.isfinite(anim).all():raise ValueError("nonfinite animation matrices")
    weight_total=np.zeros(nv)
    for b in bones:np.add.at(weight_total,b["indices"],b["weights"])
    if not np.all((weight_total>0.9)&(weight_total<1.1)):raise ValueError("unsupported weight totals")
    hom=np.column_stack((p,np.ones(nv,dtype=np.float32)))
    texture=Image.open(io.BytesIO(t)).convert("RGBA")
    # This single-texture candidate renderer is deliberately restricted.
    # Materials referencing multiple distinct textures require an explicit binding implementation.
    import re
    refs={s.lower() for s in re.findall(rb"[\w-]+\.tga",m,re.I)}
    if len(refs)!=1:raise ValueError("single distinct native texture reference required")
    out=args.output;out.mkdir(parents=True,exist_ok=False)
    poses=[skin(anim,i,p,norm,hom,bones,anames,weight_total) for i in range(nf)]
    # The initial key should preserve source topology scale; this is a narrow
    # acceptance condition for the validated candidate family, not all JX2 clips.
    e0=np.linalg.norm(p[faces[:,0]]-p[faces[:,1]],axis=1)
    e1=np.linalg.norm(poses[0][0][faces[:,0]]-poses[0][0][faces[:,1]],axis=1)
    ratios=e1[e0>1e-8]/e0[e0>1e-8]
    if not 0.95<float(np.median(ratios))<1.05:raise ValueError("initial native skinning sanity failed")
    nrgba=0
    for angle in range(0,360,45):
        folder=out/"rgba8"/f"{angle:03d}";folder.mkdir(parents=True)
        for i,(pp,nn) in enumerate(poses):
            im=render_pose(angle,pp,nn,uv,faces,texture)
            b=im.getchannel("A").getbbox()
            if b is None or b[0]<=0 or b[1]<=0 or b[2]>=512 or b[3]>=512:raise ValueError("empty or clipped RGBA")
            im.save(folder/f"{i:03d}.png");nrgba+=1
    frame_bytes=[]
    for pp,nn in poses:
        frame_bytes.append(render_pose(24,pp,nn,uv,faces,texture,1280,720,False,2.03).convert("RGB").tobytes())
    vid=out/"native_run_60fps.mp4"
    proc=subprocess.Popen(["ffmpeg","-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s","1280x720","-r","60","-i","-","-an","-c:v","libx264","-preset","fast","-crf","18","-pix_fmt","yuv420p","-movflags","+faststart",str(vid)],stdin=subprocess.PIPE)
    duration_ms=nf*interval
    nout=round(5*duration_ms*60/1000)
    for i in range(nout):proc.stdin.write(frame_bytes[int((i/60*1000)%duration_ms/interval)%nf])
    proc.stdin.close()
    if proc.wait()!=0:raise RuntimeError("ffmpeg failed")
    data={"vertices":nv,"triangles":ntri,"bones":len(bones),"source_frames":nf,"raw_interval":interval,"interval_assumption":"milliseconds per source key", "rgba_frames":nrgba,"output_frames":nout,"video_sha256":hashlib.sha256(vid.read_bytes()).hexdigest(),"status":"RENDERED_PENDING_OWNER; not native-engine parity"}
    (out/"receipt.json").write_text(json.dumps(data,indent=2))
    print(json.dumps(data))
if __name__=="__main__":
    main()
