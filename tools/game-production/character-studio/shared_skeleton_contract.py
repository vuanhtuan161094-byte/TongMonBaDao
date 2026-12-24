"""CP04/06 exact bind contract for existing glTF/VRM candidates.
Semantic names are not proof of identical bind. No master mutation, no guessed
weights, no automatic retarget or garment collision acceptance.
"""
import hashlib, json, struct, urllib.request, sys
from pathlib import Path
import numpy as np
from collections import Counter
from mu_native_review import qmat

def read_doc(raw):
    assert raw[:4]==b'glTF'
    n=struct.unpack_from("<I",raw,12)[0]
    return json.loads(raw[20:20+n]),raw[28+n:]
def acc(d,b,i):
    a=d["accessors"][i];v=d["bufferViews"][a["bufferView"]]
    dt=np.dtype({5120:"i1",5121:"u1",5122:"<i2",5123:"<u2",5125:"<u4",5126:"<f4"}[a["componentType"]])
    k={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4,"MAT4":16}[a["type"]]
    x=np.ndarray((a["count"],k),dt,buffer=b,offset=v.get("byteOffset",0)+a.get("byteOffset",0),strides=(v.get("byteStride",k*dt.itemsize),dt.itemsize)).copy()
    if a.get("normalized"):
        x=np.maximum(-1,x.astype(float)/np.iinfo(dt).max)
    return x
def signature(d,b,s):
    nodes=d["nodes"];par={c:i for i,n in enumerate(nodes) for c in n.get("children",[])}
    ix=s["joints"]; names=[nodes[i].get("name","") for i in ix]
    # Exact ordered joint hierarchy + rest local matrices + inverse binds.
    # No direct attachment to a merely similarly named skeleton.
    rows=[{"name":nodes[i].get("name",""),"parent":nodes[par[i]].get("name","") if i in par else None,"rest":{k:nodes[i][k] for k in ("matrix","translation","rotation","scale") if k in nodes[i]}} for i in ix]
    ib=acc(d,b,s["inverseBindMatrices"]) if "inverseBindMatrices" in s else np.tile(np.eye(4).ravel(),(len(ix),1))
    sig=hashlib.sha256(json.dumps(rows,sort_keys=True,separators=(",",":")).encode()+ib.astype("<f4").tobytes()).hexdigest()
    return sig,names,ib.reshape((-1,4,4)).transpose(0,2,1)
def audit(raw):
    d,b=read_doc(raw);nodes=d["nodes"];skins=d.get("skins",[])
    vrm=d.get("extensions",{});roles={x["bone"]:x["node"] for x in vrm.get("VRM",{}).get("humanoid",{}).get("humanBones",[])}
    roles.update({k:v["node"] for k,v in vrm.get("VRMC_vrm",{}).get("humanoid",{}).get("humanBones",{}).items()})
    required=["hips","spine","head","leftUpperArm","leftLowerArm","leftHand","rightUpperArm","rightLowerArm","rightHand","leftUpperLeg","leftLowerLeg","leftFoot","rightUpperLeg","rightLowerLeg","rightFoot"]
    sigs=[signature(d,b,s) for s in skins]
    par={c:i for i,n in enumerate(nodes) for c in n.get("children",[])}
    def worlds(bend=False):
        cache={}
        def go(i):
            if i in cache:return cache[i]
            n=nodes[i]
            if "matrix" in n: M=np.array(n["matrix"]).reshape(4,4).T
            else:
                M=np.eye(4); M[:3,:3]=qmat(np.array(n.get("rotation",[0,0,0,1]),float))*np.array(n.get("scale",[1,1,1]))[None,:];M[:3,3]=n.get("translation",[0,0,0])
            if bend and i==roles.get("leftLowerArm"):
                a=np.deg2rad(25);R=np.eye(4);R[:3,:3]=np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]])
                M=M@R
            if i in par:M=go(par[i])@M
            cache[i]=M;return M
        return np.array([go(i) for i in range(len(nodes))])
    rest=worlds();posed=worlds(True)
    rows=[]
    for i,n in enumerate(nodes):
        if "mesh" not in n or "skin" not in n:continue
        s=skins[n["skin"]];sig,names,ib=sigs[n["skin"]]
        R=rest[s["joints"]]@ib;P=posed[s["joints"]]@ib
        for p in d["meshes"][n["mesh"]]["primitives"]:
            a=p["attributes"]
            if not all(k in a for k in ("POSITION","JOINTS_0","WEIGHTS_0")):continue
            v=acc(d,b,a["POSITION"]).astype(float);j=acc(d,b,a["JOINTS_0"]).astype(int);w=acc(d,b,a["WEIGHTS_0"]).astype(float)
            assert (j>=0).all() and (j<len(names)).all() and (w>=0).all()
            assert np.allclose(w.sum(1),1,atol=.012)
            # Source smooth LBS, including inverse binds, not MU rigid skin.
            vh=np.column_stack((v,np.ones(len(v))))
            def deform(m):
                return np.einsum("vi,vijk,vk->vj",w,m[j],vh)[:,:3]
            v0=deform(R);v1=deform(P)
            assert np.isfinite(v0).all() and np.isfinite(v1).all()
            mat=d.get("materials",[])[p["material"]].get("name","") if "material" in p else ""
            rows.append({"mesh":n.get("name",str(i)),"material":mat,"skin_signature":sig,"vertices":len(v),"mixed_weight_vertices":int(((w>.001).sum(1)>1).sum()),"max_influences":int((w>.001).sum(1).max()),"bend_max_displacement":float(np.linalg.norm(v1-v0,axis=1).max()),"rest_vs_mesh_world_max":float(np.linalg.norm(v0-(vh@rest[i].T)[:,:3],axis=1).max())})
    return {"source_sha256":hashlib.sha256(raw).hexdigest(),"semantic_roles":len(roles),"missing_core_roles":[x for x in required if x not in roles],"skins":[{"signature":s[0],"joints":len(s[1])} for s in sigs],"weighted_primitives":rows,"vertices":sum(x["vertices"] for x in rows),"mixed_weight_vertices":sum(x["mixed_weight_vertices"] for x in rows),"status":"technical candidate only"}
def main():
    out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
    registry=json.loads(Path(__file__).with_name("bpcf01_sources.json").read_text())
    result={}
    for k in ("male_base","female_base"):
        e=registry[k]
        with urllib.request.urlopen(e["url"],timeout=60) as f:raw=f.read()
        assert len(raw)==e["bytes"] and hashlib.sha1(f"blob {len(raw)}\0".encode()+raw).hexdigest()==e["sha1"]
        result[k]=audit(raw)
    m,f=result["male_base"],result["female_base"]
    result["direct_bind_compatible"]=bool(set(x["signature"] for x in m["skins"])&set(x["signature"] for x in f["skins"]))
    result["policy"]={"same_signature":"direct shared skin only within exact profile","different_signature":"require verified rest adapter and separately fitted/weighted garment; no silent reuse","skin":"body and deformable garment preserve normalized multi-bone weights, independent collision review","rigid":"weapon/accessory uses declared socket","golden_status":"not approved; R4 static LOCK unchanged; no accepted male/female common rig"}
    (out/"TMB_modular_bind_receipt.json").write_text(json.dumps(result,indent=2))
    print({k:{x:result[k][x] for x in ("semantic_roles","vertices","mixed_weight_vertices","missing_core_roles")} for k in ("male_base","female_base")},flush=True)
if __name__=="__main__":main()
