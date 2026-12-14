"""Convert the actual Blender 3D render sequences into native Effekseer
UV flipbooks. R2 native motes are preserved byte-for-byte. No Godot sprite player."""
import copy,hashlib,json,math,shutil,sys
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
master,blender,out=map(Path,sys.argv[1:4])
out.mkdir(parents=True,exist_ok=True)
manifest=json.loads((blender/"blender_manifest.json").read_text())
old=json.loads((master/"manifest.json").read_text())
assert old["revision"]=="R2_PREMIUM_NATIVE" and old["skill"]=="F01" and not old["gameplay"]
assert manifest["revision"]=="R3_TRUE3D_FLIPBOOK" and not manifest["weapon_replacement"]
W,H=manifest["size"];assert W==H==384
def setv(n,path,val):
    for p in path.split("/"):
        c=n.find(p)
        if c is None:c=ET.SubElement(n,p)
        n=c
    n.text=str(val)
def curves(n,path,life,xyz):
    root=n.find(path);assert root is not None;root.clear()
    for i,axis in enumerate("XYZ"):
        a=ET.SubElement(root,axis)
        for j,t in enumerate((0,life)):
            q=ET.SubElement(a,"Key"+str(j));v=xyz[i]
            for k,val in [("Frame",t),("Value",v),("LeftX",t),("LeftY",v),("RightX",t),("RightY",v),("InterpolationType",1)]:ET.SubElement(q,k).text=str(val)
        ET.SubElement(a,"Sampling").text="1"
sizes={"L02_COAT":5.80,"L03_SEAL":5.5,"L04_GATHER":3.8,"L05_RIBBON":5.80,
       "L06_CUT":7.4,"L07_EDGE":7.4,"L08_CONTACT":3.1,"L09_DECAY":7.4}
records=[]
for layer,size in sizes.items():
    name="F01_"+layer
    rows=sorted([p for p in manifest["poses"] if p["layer"]==layer],key=lambda p:p["index"])
    life=manifest["layers"][layer]["life"];count=len(rows);step=2
    assert count==life//step and [r["index"] for r in rows]==list(range(count))
    cols=4;ny=math.ceil(count/cols);atlas=Image.new("RGBA",(cols*W,ny*H),(0,0,0,0))
    hashes=[];metrics=[]
    for row in rows:
        file=blender/row["file"]
        assert hashlib.sha256(file.read_bytes()).hexdigest()==row["sha256"] and row["meshes"]>=2
        im=Image.open(file).convert("RGBA");assert im.size==(W,H)
        aa=np.asarray(im)[...,3]
        visible=int((aa>16).sum())
        assert visible>30,(name,row["index"],visible)
        assert int(aa.max())>28
        # Alpha is genuine render coverage and cannot touch the atlas cell edge.
        assert not np.any(np.concatenate((aa[0],aa[-1],aa[:,0],aa[:,-1]))>20),(name,row["index"],"clipped 3D render")
        i=row["index"];atlas.paste(im,((i%cols)*W,(i//cols)*H))
        hashes.append(row["sha256"]);metrics.append(visible)
    assert len(set(hashes))==count,(name,"nonchanging render")
    # Unused cells repeat the final pose (the particle lifetime ends earlier).
    last=Image.open(blender/rows[-1]["file"]).convert("RGBA")
    for i in range(count,cols*ny):atlas.paste(last,((i%cols)*W,(i//cols)*H))
    folder=out/"Texture";folder.mkdir(exist_ok=True)
    filename="Texture/"+name+"_3D.png";atlas.save(out/filename)
    proj=ET.parse(master/(name+".efkproj")).getroot()
    children=proj.find("Root/Children");original=list(children);children.clear()
    n=copy.deepcopy(original[0]);setv(n,"Name",name+"_BLENDER_3D_FLIPBOOK")
    for field in ("Center","Min","Max"):
        setv(n,"CommonValues/Life/"+field,life)
        setv(n,"CommonValues/Generation/GenerationTimeOffset/"+field,0)
    setv(n,"CommonValues/MaxGeneration/Infinite","False")
    setv(n,"CommonValues/MaxGeneration/Value",1)
    # Native standard texture material keeps the actual transparent colors of
    # the rendered geometry. A single particle plays the complete UV sequence.
    rc=n.find("RendererCommonValues");rc.clear()
    for path,value in {"Material":0,"ColorTexture":filename,"Filter":1,"Wrap":1,
                       "AlphaBlend":1,"FadeInType":0,"FadeOutType":1,"FadeOut/Frame":2,
                       "UV":2,"UVTextureReferenceTarget":1,
                       "UVAnimation/AnimationParams/Start/X":0,"UVAnimation/AnimationParams/Start/Y":0,
                       "UVAnimation/AnimationParams/Size/X":W,"UVAnimation/AnimationParams/Size/Y":H,
                       "UVAnimation/AnimationParams/FrameLength/Infinite":"False",
                       "UVAnimation/AnimationParams/FrameLength/Value":step,
                       "UVAnimation/AnimationParams/FrameCountX":cols,"UVAnimation/AnimationParams/FrameCountY":ny,
                       "UVAnimation/AnimationParams/LoopType":0,
                       "UVAnimation/AnimationParams/StartSheet/Center":0,
                       "UVAnimation/AnimationParams/StartSheet/Min":0,
                       "UVAnimation/AnimationParams/StartSheet/Max":0,
                       "UVAnimation/FlipbookInterpolationType":1}.items():setv(rc,path,value)
    for k in "RGBA":setv(n,"DrawingValues/ColorAll/Fixed/"+k,255)
    curves(n,"LocationValues/LocationFCurve/FCurve/Keys",life,(0,0,0))
    curves(n,"RotationValues/RotationFCurve/FCurve/Keys",life,(0,0,0))
    curves(n,"ScalingValues/FCurve/FCurve/Keys",life,(size,size,1))
    children.append(n)
    # Preserve only the native independently moving R2 particle nodes; the
    # old flat main bodies are explicitly replaced, not layered over the new art.
    motes=[]
    for node in original:
        if "_MOTE_" not in node.findtext("Name",""):continue
        path=node.findtext("RendererCommonValues/MaterialFile/Path")
        parent=Path(path).parts[0]
        if not (out/parent).exists():shutil.copytree(master/parent,out/parent)
        for file in (master/parent).rglob("*"):
            if file.is_file():assert file.read_bytes()==(out/parent/file.relative_to(master/parent)).read_bytes()
        children.append(copy.deepcopy(node));motes.append(node.findtext("Name"))
    proj.find("EndFrame").text=str(life+2);proj.find("IsLoop").text="False"
    ET.ElementTree(proj).write(out/(name+".efkproj"),encoding="utf-8",xml_declaration=True)
    records.append({"effect":name,"atlas":filename,"grid":[cols,ny],"cell":[W,H],"frame_count":count,
                    "sample_step":step,"life_frames":life,"frame_hashes":hashes,"visible_pixels":metrics,
                    "native_motes":len(motes),"renderer":"Effekseer native UV flipbook"})
    print("F01_R3_NATIVE_FLIPBOOK",name,count,"rendered poses",len(motes),"native motes",flush=True)
(out/"manifest.json").write_text(json.dumps({"skill":"F01","form":"NHAN","revision":"R3_TRUE3D_FLIPBOOK","source_commit":"b308138eb2a85cd3f6643d78f524fe39da03db82","energy_material":"E01 R2 preserved via R2 native motes","effects":records,"K01":"HOLD exact approved binary unavailable; no replacement","held_sword":"original G02 reference","gameplay":False,"character_animation":False},indent=2))
print("F01_R3_NATIVE_SOURCE_OK",len(records),sum(r["frame_count"] for r in records),sum(r["native_motes"] for r in records))
