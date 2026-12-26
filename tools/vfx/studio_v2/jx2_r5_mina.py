"""JX2 R5 MINA structural reader and exact source pose sampling.
Code only; no original assets. Native timing, emitter, blend and hierarchy parity unverified.
"""
import struct
import numpy as np

def read_mina(data):
    if len(data) < 62 or data[:4] != b"MINA" or data[-4:] != b"\xff"*4:
        raise ValueError("MINA envelope")
    size, version, kind = struct.unpack_from("<III", data, 4)
    if version != 1:
        raise ValueError("unsupported version")
    result = dict(kind=kind, raw=data, declared_size=size,
                  size_delta=len(data)-size, label_raw=data[16:46])
    if kind == 1:
        n, count, frames, step = struct.unpack_from("<IIIf",data,46)
        if not 0<n<=1000000 or count!=n or not 0<frames<=100000 or len(data)!=62+4*n+12*n*frames+4:
            raise ValueError("vertex layout")
        ids=np.frombuffer(data,"<u4",count=n,offset=62)
        if not np.array_equal(np.sort(ids),np.arange(n)):
            raise ValueError("vertex index map")
        poses=np.frombuffer(data,"<f4",count=n*frames*3,offset=62+4*n).reshape(frames,n,3)
        if not np.isfinite(poses).all():
            raise ValueError("nonfinite vertices")
        result.update(ids=ids,poses=poses)
    elif kind == 10:
        n, frames, step = struct.unpack_from("<IIf",data,46)
        if not 0<n<=100000 or not 0<frames<=100000 or len(data)!=58+30*n+64*n*frames+4:
            raise ValueError("matrix layout")
        names=[data[58+30*i:88+30*i].split(b"\0",1)[0] for i in range(n)]
        if len(set(names))!=n:
            raise ValueError("duplicate names")
        mats=np.frombuffer(data,"<f4",count=n*frames*16,offset=58+30*n).reshape(n,frames,4,4)
        if not np.isfinite(mats).all() or not np.allclose(mats[:,:,:3,3],0) or not np.allclose(mats[:,:,3,3],1):
            raise ValueError("non-affine matrix")
        result.update(names=names,mats=mats)
    else:
        raise ValueError("unknown MINA family")
    if not np.isfinite(step) or step<=0:
        raise ValueError("invalid raw step")
    result.update(count=n,frames=frames,step_raw=step)
    return result

def vertex_frames(clip, mesh_vertex_count):
    if clip["kind"]!=1 or clip["count"]!=mesh_vertex_count:
        raise ValueError("vertex mapping mismatch")
    out=np.empty_like(clip["poses"])
    out[:,clip["ids"]]=clip["poses"]
    return out

def weighted_frames(clip, vertices, bones, weights, inverse_bind):
    """Row-vector candidate: source bind inverse @ stored source matrix.
    bones are exact byte names; weights must map mesh vertex to bone.
    No retarget, parent inference, or synthesized source frames.
    """
    if clip["kind"]!=10:
        raise ValueError("not matrix family")
    v=np.asarray(vertices,dtype=np.float32)
    w=np.asarray(weights,dtype=np.float32)
    ib=np.asarray(inverse_bind,dtype=np.float32)
    if w.shape!=(len(v),len(bones)) or ib.shape!=(len(bones),4,4):
        raise ValueError("weight layout")
    if not np.isfinite(w).all() or (w<0).any() or not np.allclose(w.sum(1),1,atol=1e-4):
        raise ValueError("weight coverage")
    names={n:i for i,n in enumerate(clip["names"])}
    h=np.column_stack((v,np.ones(len(v),np.float32)))
    out=np.zeros((clip["frames"],len(v),4),np.float32)
    for j,name in enumerate(bones):
        ids=np.flatnonzero(w[:,j]>0)
        if not len(ids):
            continue
        if name not in names:
            raise ValueError("weighted bone missing")
        m=ib[j][None]@clip["mats"][names[name]]
        out[:,ids]+=np.einsum("vi,fij->fvj",h[ids],m)*w[ids,j][None,:,None]
    if not np.isfinite(out).all() or not np.allclose(out[:,:,3],1,atol=1e-4):
        raise ValueError("invalid skinned vertices")
    return out[:,:,:3]

def sample_frames(poses, frame, interpolate=False):
    """Explicit frame coordinate, NOT a verified JX2 clock or interpolation law."""
    if not np.isfinite(frame):
        raise ValueError("frame")
    x=float(np.clip(frame,0,len(poses)-1))
    i=int(x)
    if not interpolate or i==len(poses)-1:
        return poses[i].copy()
    return poses[i]*(1-(x-i))+poses[i+1]*(x-i)
