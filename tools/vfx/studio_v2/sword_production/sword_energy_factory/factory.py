import copy,hashlib,json,shutil,sys
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
master,out=map(Path,sys.argv[1:3])
assert hashlib.sha256((master/"E01_COMPOSITE.efkproj").read_bytes()).hexdigest()=="6233b2389de050bc149efb55d0c2afd97161948b7959f2ee6812c9c4c6ada5df"
shutil.copytree(master,out,dirs_exist_ok=True)
template=ET.parse(master/"E01_COMPOSITE.efkproj").getroot()
N=512
y,x=np.mgrid[-1:1:complex(0,N),-1:1:complex(0,N)].astype(np.float32)
r=np.sqrt(x*x+y*y); theta=np.arctan2(y,x); pi=np.pi
def g(v,w):return np.exp(-np.square(v/np.maximum(w,.001)))
def sat(a):return np.clip(a,0,1)
def setv(n,path,val):
    for p in path.split("/"):
        child=n.find(p)
        if child is None:child=ET.SubElement(n,p)
        n=child
    n.text=str(val)
def curves(n,path,frames,values):
    root=n.find(path);assert root is not None;root.clear()
    for i,ax in enumerate("XYZ"):
        a=ET.SubElement(root,ax)
        for k,(t,v) in enumerate(zip(frames,values)):
            q=ET.SubElement(a,"Key"+str(k));v=round(float(v[i]),6)
            for tag,val in [("Frame",t),("Value",v),("LeftX",t),("LeftY",v),("RightX",t),("RightY",v),("InterpolationType",1)]:ET.SubElement(q,tag).text=str(val)
        ET.SubElement(a,"Sampling").text="1"
def texture(shape,k,folder,base):
    tex=folder/"Texture";tex.mkdir(parents=True,exist_ok=True)
    for name in ("Current.png","Silk.png","Veil.png"):shutil.copy2(master/base/"Texture"/name,tex/name)
    n=np.asarray(Image.open(tex/"Current.png").convert("RGB").resize((N,N)),dtype=np.float32)[...,2]/255
    u=sat((x+.91)/1.82);end=sat((x+.94)/.16)*sat((.96-x)/.15)
    f=.5+.5*np.cos(48*x+16*y+7*n)
    if shape=="CHARGE":
        s=np.power(.5+.5*np.cos(3*(theta-8*r)),7)
        a=[.66*g(r-.37,.28)*(.26+.74*s),g(r-.28,.085)*s+.58*g(r,.075),.75*g(r-.52,.25)*np.power(.5+.5*np.cos(6*theta-12*r),16)][k]
    elif shape=="RING":
        marks=np.power(.5+.5*np.cos(24*theta),18)*g(r-.79,.045)
        a=[.55*g(r-.68,.095)*(.6+.4*f),.93*g(r-.68,.014)*(.56+.44*np.power(.5+.5*np.cos(8*theta),5))+.68*g(r-.54,.012),.8*marks+.53*g(r-.61,.025)*np.power(.5+.5*np.sin(12*theta),9)][k]
    elif shape=="BARRIER":
        edge=.72+.016*np.sin(10*theta);fold=np.power(.5+.5*np.cos(12*theta+5*r),7)
        a=[.35*g(r-.48,.34)*sat((.82-r)/.11)*(.42+.58*n)+.33*g(r-edge,.10),.92*g(r-edge,.016)+.45*g(r-.64,.035)*fold,.62*g(r-.60,.15)*fold*(.46+.54*f)][k]
    elif shape in ("WAKE","THRUST"):
        axis=.065*np.sin(6*x+.6)*(1-u);width=.065+.27*(1-u) if shape=="WAKE" else .035+.16*np.sin(pi*u)
        d=y-axis;s=.11*np.sin(10*x)*(1-u)
        a=[.84*end*g(d,width)*(.36+.64*n),1.02*end*g(d,.021+.032*(1-u))+.22*g(x-.78,.11)*g(d,.14),.83*end*(g(d-s,.022)+.58*g(d+s,.024))*(.48+.52*f)][k]
    elif shape=="RESIDUE":
        s=np.power(.5+.5*np.cos(11*theta+2*r),20)
        a=[.47*g(r,.44)*(.3+.7*n),.82*g(r,.095)+.65*g(r-.45,.19)*s,.72*g(r-.64,.22)*s*(.35+.65*n)][k]
    else:raise ValueError(shape)
    a=sat(a)*sat((.99-r)/.10) if shape not in ("WAKE","THRUST") else sat(a)*sat((.98-np.abs(y))/.12)
    pal=np.array([(82,142,205),(234,249,255),(154,212,250)],dtype=np.float32)[k]/255
    im=np.dstack((sat(pal*(.83+.17*n[...,None])),a))
    assert np.isfinite(im).all() and int((a>.04).sum())>500,(shape,k)
    Image.fromarray(np.uint8(im*255+.5),"RGBA").save(tex/"Jade.png")
    mat=folder/"Materials";mat.mkdir(exist_ok=True)
    shutil.copy2(master/base/"Materials/Energy.efkmat",mat/"Energy.efkmat")
    assert (mat/"Energy.efkmat").read_bytes()==(master/base/"Materials/Energy.efkmat").read_bytes()
# All 18 distinct fields reuse the actual compiled R2 material, not a simulated shader.
configs={"CHARGE":(48,(3.6,3.6),[1.1,.85,.68,.52],[-34,-7,20,38]),
"RING":(66,(5.7,5.7),[.70,.85,1.05,1.07],[0,8,19,25]),
"BARRIER":(92,(5.5,5.5),[.80,.91,1.04,1.06],[-6,0,6,10]),
"WAKE":(28,(6.4,2.25),[.80,.94,1.08,1.1],[0]*4),
"THRUST":(28,(4.5,1.55),[.85,.94,1.0,1.02],[0]*4),
"RESIDUE":(30,(4.1,4.1),[.35,.7,1.15,1.35],[0,5,10,15])}
records=[]
for shape,(life,size,sc,rot) in configs.items():
    proj=copy.deepcopy(template);root=proj.find("Root");root.find("Name").text="SF_"+shape
    children=root.find("Children");children.clear();nodes=[]
    frames=[0,round(life*.28),round(life*.63),life]
    for k,base in enumerate(("L03","L02","L06")):
        ident="SF_"+shape+"_"+str(k+1);texture(shape,k,out/ident,base)
        n=copy.deepcopy(ET.parse(master/("E01_"+base+".efkproj")).getroot().find("Root/Children/Node"))
        setv(n,"Name",ident);setv(n,"RendererCommonValues/MaterialFile/Path",ident+"/Materials/Energy.efkmat")
        for part in ("Center","Min","Max"):setv(n,"CommonValues/Life/"+part,life)
        setv(n,"RendererCommonValues/AlphaBlend",1 if k==0 else 2)
        setv(n,"RendererCommonValues/FadeIn/Frame",max(2,life//7))
        setv(n,"RendererCommonValues/FadeOut/Frame",max(5,life//3))
        for key,val in zip("RGBA",(223,240,255,(185,245,214)[k])):setv(n,"DrawingValues/ColorAll/Fixed/"+key,val)
        curves(n,"LocationValues/LocationFCurve/FCurve/Keys",frames,[(0,0,0)]*4)
        curves(n,"RotationValues/RotationFCurve/FCurve/Keys",frames,[(0,0,v) for v in rot])
        curves(n,"ScalingValues/FCurve/FCurve/Keys",frames,[(size[0]*v,size[1]*v,1) for v in sc])
        children.append(n);nodes.append(ident)
    proj.find("EndFrame").text=str(life+2);proj.find("IsLoop").text="False"
    ET.ElementTree(proj).write(out/("SF_"+shape+".efkproj"),encoding="utf-8",xml_declaration=True)
    records.append({"effect":"SF_"+shape,"nodes":nodes,"life_frames":life})
(out/"factory_manifest.json").write_text(json.dumps({"master":"7f357f78","scope":"NHAN native energy modules only; isolated review","effects":records,"skills":["F01","F03","F05","F08","F10"],"K01":"untouched, exact approved source absent","IMP01":"untouched","gameplay":False,"actor_animation":False},indent=2))
print("FACTORY_SOURCE_OK",len(records),"native projects",sum(len(x["nodes"]) for x in records),"independent fields")
