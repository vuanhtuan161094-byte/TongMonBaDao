"""ACCF01: inspect exact pinned EXE container without executing it."""
import hashlib, io, json, pathlib, struct, sys, urllib.request, zipfile
out=pathlib.Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
url="https://github.com/FTthinker/frxy-neox-blender/releases/download/action-physics-v0.10.0/03_NeoX_Action_Physics_0.10.0.zip"
expected="f6ebb9f184fb98f0a6d7c30fd84e318a86681b9be19dee93bb3cc04f47ca7375"
with urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"TMB-ACCF01"}),timeout=45) as response:data=response.read(388128)
assert len(data)==388127 and hashlib.sha256(data).hexdigest()==expected
with zipfile.ZipFile(io.BytesIO(data)) as z:
    assert z.testzip() is None
    exe=z.read("neox_action_physics/acl_decode_210.exe")
    evidence={}
    for name in ("neox_action_physics/converter.py","neox_action_physics/native_motion/engine.py"):
        lines=z.read(name).decode("utf-8-sig").splitlines()
        indices={j for i,s in enumerate(lines) if "subprocess." in s or "acl_decode_210" in s for j in range(max(0,i-3),min(len(lines),i+9))}
        evidence[name]=[{"line":j+1,"text":lines[j]} for j in sorted(indices)]
assert exe[:2]==b"MZ"
off=struct.unpack_from("<I",exe,60)[0]
assert exe[off:off+4]==b"PE\0\0"
machine,nsec,stamp,_,_,optlen,flags=struct.unpack_from("<HHIIIHH",exe,off+4)
magic=struct.unpack_from("<H",exe,off+24)[0]
assert magic in (0x10b,0x20b)
dirs=off+24+(112 if magic==0x20b else 96)
cert_offset,cert_size=struct.unpack_from("<II",exe,dirs+8*4)
sections=[]
for i in range(nsec):
    pos=off+24+optlen+40*i
    n=exe[pos:pos+8].split(b"\0",1)[0].decode("ascii","replace")
    vs,va,rs,ro=struct.unpack_from("<IIII",exe,pos+8)
    sections.append({"name":n,"raw_bytes":rs,"raw_offset":ro,"virtual_address":va,"virtual_size":vs})
r={"scope":"static inspection, not malware clearance","archive_sha256":expected,"exe_bytes":len(exe),"exe_sha256":hashlib.sha256(exe).hexdigest(),"machine":hex(machine),"pe_magic":hex(magic),"certificate_table_present":bool(cert_offset and cert_size),"certificate_size":cert_size,"sections":sections,"caller_evidence":evidence,"opaque_exe_executed":False,"native_nsh_sample":False,"status":"PROVENANCE_UNVERIFIED_DO_NOT_EXECUTE"}
(out/"exe_audit.json").write_text(json.dumps(r,indent=2),encoding="utf-8")
print(json.dumps({k:v for k,v in r.items() if k not in ("caller_evidence","sections")},indent=2))
