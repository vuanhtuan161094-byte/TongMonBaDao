"""Partition recovered PSKX by verified weapon material and native weighted subtree.
No model reconversion, no rig/weight edits. Retains all native bones/material slots.
Usage: python blackmyth_modular_split.py conversion.zip output [corrected-motion.zip]
Requires NumPy, and SciPy for optional source socket matrices.
"""
import sys, pathlib, zipfile, struct, hashlib, json
import numpy as np
def sha(b): return hashlib.sha256(b).hexdigest()
def chunks(b):
    out={};o=0
    while o<len(b):
        k,flag,s,n=struct.unpack_from("<20siii",b,o);o+=32
        k=k.rstrip(b"\0").decode("ascii")
        assert (k not in out or (k=="ACTRHEAD" and s==n==0)) and s>=0 and n>=0 and o+s*n<=len(b)
        out[k]=(flag,s,n,b[o:o+s*n]);o+=s*n
    assert o==len(b)
    return out
def split(raw,actor,out):
    c=chunks(raw)
    allowed={"ACTRHEAD","PNTS0000","VTXW0000","FACE3200","MATT0000","VTXNORMS","RAWWEIGHTS","VERTEXCOLOR","EXTRAUVS0","EXTRAUVS1","EXTRAUVS2","REFSKELT"}
    assert set(c)<=allowed
    assert c["VTXW0000"][1]==16 and c["FACE3200"][1]==18 and c["RAWWEIGHTS"][1]==12 and c["REFSKELT"][1]==120
    b=c["REFSKELT"][3]
    bones=[struct.unpack_from("<64siii4f3f",b,i) for i in range(0,len(b),120)]
    names=[x[0].split(b"\0")[0].decode() for x in bones]
    roots={names.index("weapon_r"),names.index("weapon_l")}
    tree=set(roots)
    for i,x in enumerate(bones):
        if i and x[3] in tree:tree.add(i)
    W=np.frombuffer(c["RAWWEIGHTS"][3],dtype=[("w","<f4"),("v","<i4"),("b","<i4")])
    nv=c["PNTS0000"][2];nw=c["VTXW0000"][2];nf=c["FACE3200"][2]
    assert np.all((W["v"]>=0)&(W["v"]<nv)) and np.all((W["b"]>=0)&(W["b"]<len(bones)))
    assert np.allclose(np.bincount(W["v"],weights=W["w"],minlength=nv),1,atol=1e-5)
    wd=np.dtype({"names":["v"],"formats":["<u4"],"offsets":[0],"itemsize":16})
    fd=np.dtype({"names":["w","m"],"formats":[("<u4",3),"u1"],"offsets":[0,12],"itemsize":18})
    wedge=np.frombuffer(c["VTXW0000"][3],dtype=wd)
    face=np.frombuffer(c["FACE3200"][3],dtype=fd)
    assert wedge["v"].max()<nv and face["w"].max()<nw
    mass=np.bincount(W["v"],weights=W["w"]*np.isin(W["b"],list(tree)),minlength=nv)
    m=mass[wedge["v"][face["w"]]]
    pure=(m>0.9999).all(axis=1);mixed=(m>0.0001).any(axis=1)&~pure
    assert pure.any() and not mixed.any()
    slot=np.unique(face["m"][pure]);assert len(slot)==1
    assert np.array_equal(pure,face["m"]==slot[0])
    assert not np.intersect1d(wedge["v"][face["w"][pure]],wedge["v"][face["w"][~pure]]).size
    mats=c["MATT0000"][3];stride=c["MATT0000"][1]
    material=mats[int(slot[0])*stride:int(slot[0])*stride+64].split(b"\0")[0].decode()
    def take(k,ids):
        _,s,n,b=c[k];return np.frombuffer(b,dtype=f"V{s}")[ids].tobytes()
    result={}
    for label,mask in (("body",~pure),("weapon",pure)):
        fi=np.flatnonzero(mask);wi=np.unique(face["w"][fi]);vi=np.unique(wedge["v"][wi])
        vmap=np.full(nv,-1,dtype=np.int64);vmap[vi]=np.arange(len(vi))
        wmap=np.full(nw,-1,dtype=np.int64);wmap[wi]=np.arange(len(wi))
        nwedge=wedge[wi].copy();nwedge["v"]=vmap[nwedge["v"]]
        nface=face[fi].copy();nface["w"]=wmap[nface["w"]]
        weights=W[vmap[W["v"]]>=0].copy();weights["v"]=vmap[weights["v"]]
        assert np.array_equal(vi[nwedge["v"]],wedge["v"][wi])
        assert np.array_equal(wi[nface["w"]],face["w"][fi])
        restored=weights.copy();restored["v"]=vi[weights["v"]]
        assert restored.tobytes()==W[vmap[W["v"]]>=0].tobytes()
        assert np.allclose(np.bincount(weights["v"],weights=weights["w"],minlength=len(vi)),1,atol=1e-5)
        replacements={"PNTS0000":(len(vi),take("PNTS0000",vi)),"VTXW0000":(len(wi),nwedge.tobytes()),"FACE3200":(len(fi),nface.tobytes()),"RAWWEIGHTS":(len(weights),weights.tobytes())}
        for k in ("VTXNORMS","VERTEXCOLOR","EXTRAUVS0","EXTRAUVS1","EXTRAUVS2"):
            if k not in c:continue
            ids=vi if k=="VTXNORMS" else wi
            assert c[k][2]==(nv if k=="VTXNORMS" else nw)
            replacements[k]=(len(ids),take(k,ids))
        parts=[]
        for k,(flag,s,n,b) in c.items():
            n,b=replacements.get(k,(n,b))
            assert len(b)==s*n
            parts.extend([struct.pack("<20siii",k.encode(),flag,s,n),b])
            if k=="ACTRHEAD":parts.append(struct.pack("<20siii",k.encode(),flag,s,n))
        data=b"".join(parts);p=out/(actor+"_"+label+".pskx");p.write_bytes(data)
        check=chunks(data);assert check["REFSKELT"][3]==c["REFSKELT"][3] and check["MATT0000"][3]==c["MATT0000"][3]
        result[label]={"filename":p.name,"sha256":sha(data),"vertices":len(vi),"wedges":len(wi),"faces":len(fi),"weight_records":len(weights),"bytes":len(data)}
    assert sum(x["faces"] for x in result.values())==nf
    return {"source_sha256":sha(raw),"bones":len(bones),"weapon_material_slot":int(slot[0]),"weapon_material":material,"mixed_faces":int(mixed.sum()),"unmodified_skeleton_and_material_slots":True,"source_faces":nf,"parts":result,"socket_bones":[n for n in names if n in ("weapon_r","weapon_l","weapon_root","weapon_01","weapon_rSocket","weapon_tou","weapon_wei")],"status":"SPLIT_BINARY_VERIFIED_PENDING_BLENDER_AND_RUNTIME"}
def socket_tracks(raw,actor,motion,out):
    from scipy.spatial.transform import Rotation
    b=chunks(raw)["REFSKELT"][3]
    bones=[struct.unpack_from("<64siii4f3f",b,i) for i in range(0,len(b),120)]
    names=[x[0].split(b"\0")[0].decode() for x in bones]
    parent=[x[3] for x in bones];nb=len(names)
    chosen=[n for n in names if n in ("weapon_r","weapon_l","weapon_root","weapon_01","weapon_tou","weapon_wei","weapon_rSocket","Colider_Weapon_Head","Colider_Weapon_Tail","hand_r","hand_l")]
    indices=[names.index(n) for n in chosen]
    actorout=out/"sockets"/actor;actorout.mkdir(parents=True,exist_ok=True)
    count=frames=0
    with zipfile.ZipFile(motion) as z:
        for p in sorted(z.namelist()):
            if not p.startswith(actor+"/") or not p.endswith(".psa"):continue
            data=z.read(p);ch=chunks(data);assert ch["BONENAMES"][3]==b
            a=np.frombuffer(ch["ANIMKEYS"][3],dtype="<f4").reshape(-1,nb,8).astype(float)
            ss=np.frombuffer(ch["SCALEKEYS"][3],dtype="<f4").reshape(-1,nb,4).astype(float)[:,:,:3]
            assert np.isfinite(a).all() and np.isfinite(ss).all()
            q=a[:,:,3:7].copy();q[:,1:,:3]*=-1;q/=np.linalg.norm(q,axis=-1,keepdims=True)
            n=len(a);M=np.zeros((n,nb,4,4));M[:,:,3,3]=1
            M[:,:,:3,:3]=Rotation.from_quat(q.reshape(-1,4)).as_matrix().reshape(n,nb,3,3)*ss[:,:,None,:]
            M[:,:,:3,3]=a[:,:,:3]
            for i,k in enumerate(parent):
                if k>=0 and k!=i:
                    assert k<i
                    M[:,i]=M[:,k]@M[:,i]
            assert np.isfinite(M).all()
            d={"actor":actor,"clip":pathlib.Path(p).stem,"source_psa_sha256":sha(data),"source_fps":30,"frame_count":n,"space":"ActorX preview FK world, centimeters; Blender camera projection not yet verified","bones":chosen,"matrix_layout":"row major 3x4, column vector","matrices":M[:,indices,:3,:].round(6).tolist(),"runtime_projection_verified":False}
            (actorout/(pathlib.Path(p).stem+".json")).write_text(json.dumps(d,separators=(",",":")),encoding="utf-8")
            count+=1;frames+=n
    return {"clips":count,"source_frames":frames,"bones":chosen,"runtime_projection_verified":False}
def main():
    archive,out=map(pathlib.Path,sys.argv[1:3]);out.mkdir(parents=True,exist_ok=True);report={}
    motion=pathlib.Path(sys.argv[3]) if len(sys.argv)>3 else None
    sockets={}
    with zipfile.ZipFile(archive) as z:
        for actor in ("Wukong","Erlang"):
            p=max((n for n in z.namelist() if n.startswith("export/"+actor+"/") and n.endswith(".pskx")),key=lambda n:z.getinfo(n).file_size)
            data=z.read(p);report[actor]=split(data,actor,out)
            if motion:sockets[actor]=socket_tracks(data,actor,motion,out)
    if motion:report["native_socket_tracks"]=sockets
    (out/"receipt.json").write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding="utf-8")
    print(json.dumps(report,ensure_ascii=False,indent=2))
if __name__=="__main__":main()
