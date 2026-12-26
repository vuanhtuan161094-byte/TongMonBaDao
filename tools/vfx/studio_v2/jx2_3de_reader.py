#!/usr/bin/env python3
"""JX2 3DE R3 structural reader for existing VFX Studio V2.
Private local source only; no asset bytes, registry changes, or runtime approval.
The binary layout is validated by exact end-of-file and lossless reserialization.
Field names marked candidate describe inferred semantics, not engine parity.
"""
import struct, math, hashlib, json
WIDTHS=(12,4,4,12,4,12)
TRACK_NAMES=("vec3_A_position_candidate","float_B_rotation_candidate","u32_C_argb_candidate","vec3_D_scale_candidate","u32_E_discrete_unverified","vec3_F_unverified")
def clean(v):
    return v if not isinstance(v,float) or math.isfinite(v) else None
def slot(raw):
    return raw.split(b"\0",1)[0]
def parse_3de(data):
    if len(data)<32 or data[:4]!=b"3de\0":
        raise ValueError("Noncanonical 3DE header; preserved unchanged")
    version,n,duration=struct.unpack_from("<III",data,4)
    if n>10000: raise ValueError("Invalid primitive count")
    pos=32; primitives=[]
    for i in range(n):
        if pos+144>len(data):raise ValueError("Truncated primitive")
        code=struct.unpack_from("<I",data,pos)[0];typ=code&255
        if typ not in (1,2,3,4,5,6): raise ValueError("Unsupported primitive code")
        size=440 if typ==6 else 144
        raw=data[pos:pos+size]
        if len(raw)!=size:raise ValueError("Truncated primitive record")
        paths={"sprite":slot(raw[68:132]).hex()}
        if typ==6:
            paths.update(mesh=slot(raw[144:304]).hex(),animation=slot(raw[304:436]).hex())
        primitives.append({"index":i,"offset":pos,"code":code,"type_low":typ,
            "name":slot(raw[4:36]).decode("gbk","replace"),
            "base_fields_raw": [clean(v) for v in struct.unpack_from("<8f",raw,36)],
            "flags_raw_hex":raw[132:136].hex(),"scalar_candidate":clean(struct.unpack_from("<f",raw,136)[0]),
            "paths_hex":paths,"record_hex":raw.hex()})
        pos+=size
    for primitive in primitives:
        if pos+24>len(data):raise ValueError("Truncated keyframe counts")
        start=pos;counts=struct.unpack_from("<6I",data,pos);pos+=24;tracks=[]
        for k,(n,w) in enumerate(zip(counts,WIDTHS)):
            end=pos+n*(w+4)
            if n>100000 or end>len(data):raise ValueError("Truncated or invalid keyframe track")
            vals=data[pos:pos+n*w]; times=data[pos+n*w:end]
            fmt="I" if k in (2,4) else "f"
            unpacked=struct.unpack("<"+fmt*(n*w//4),vals)
            values=[list(map(clean,unpacked[i:i+w//4])) for i in range(0,len(unpacked),w//4)]
            tracks.append({"kind":TRACK_NAMES[k],"count":n,"values":values,
                "time_raw":list(struct.unpack("<"+"I"*n,times)),
                "values_hex":vals.hex(),"times_hex":times.hex()})
            pos=end
        primitive["track_offset"]=start;primitive["tracks"]=tracks
    if pos!=len(data):raise ValueError("Trailing data")
    result={"sha256":hashlib.sha256(data).hexdigest(),"size":len(data),"header_hex":data[:32].hex(),
        "version_raw":version,"primitive_count":len(primitives),"duration_candidate_ms":duration,
        "primitives":primitives,"structural_status":"EXACT","semantics":"PARTIAL_UNVERIFIED"}
    if serialize_3de(result)!=data:raise ValueError("Lossless roundtrip failed")
    return result
def serialize_3de(result):
    parts=[bytes.fromhex(result["header_hex"])]
    parts.extend(bytes.fromhex(p["record_hex"]) for p in result["primitives"])
    for p in result["primitives"]:
        tracks=p["tracks"]
        parts.append(struct.pack("<6I",*(t["count"] for t in tracks)))
        for t in tracks:parts.extend([bytes.fromhex(t["values_hex"]),bytes.fromhex(t["times_hex"])])
    return b"".join(parts)
if __name__=="__main__":
    import argparse, pathlib
    p=argparse.ArgumentParser();p.add_argument("file",type=pathlib.Path);p.add_argument("--json",type=pathlib.Path)
    a=p.parse_args();s=json.dumps(parse_3de(a.file.read_bytes()),ensure_ascii=False,allow_nan=False)
    if a.json:a.json.write_text(s,encoding="utf8")
    else:print(s)
