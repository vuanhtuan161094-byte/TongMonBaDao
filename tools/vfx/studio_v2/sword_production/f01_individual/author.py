import copy,hashlib,json,shutil,sys
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
master,out=map(Path,sys.argv[1:3])
assert hashlib.sha256((master/"E01_COMPOSITE.efkproj").read_bytes()).hexdigest()=="6233b2389de050bc149efb55d0c2afd97161948b7959f2ee6812c9c4c6ada5df"
out.mkdir(parents=True,exist_ok=True)
template=ET.parse(master/"E01_COMPOSITE.efkproj").getroot()
N=768
y,x=np.mgrid[-1:1:complex(0,N),-1:1:complex(0,N)].astype(np.float32)
r=np.hypot(x,y);th=np.arctan2(y,x);pi=np.pi
u=np.clip((x+.94)/1.88,0,1);taper=np.maximum(0,np.sin(pi*u))**.65
end=np.clip((x+.96)/.12,0,1)*np.clip((.97-x)/.12,0,1)
arc=-.24+.64*(x+.06)**2+.075*x;d=y-arc
def sat(v):return np.clip(v,0,1)
def g(v,w):return np.exp(-np.square(v/np.maximum(w,.001)))
def setv(n,path,val):
    for p in path.split("/"):
        c=n.find(p)
        if c is None:c=ET.SubElement(n,p)
        n=c
    n.text=str(val)
def curves(n,path,frames,values):
    root=n.find(path);assert root is not None,path;root.clear()
    for i,ax in enumerate("XYZ"):
        a=ET.SubElement(root,ax)
        for j,(t,v) in enumerate(zip(frames,values)):
            q=ET.SubElement(a,"Key"+str(j));v=round(float(v[i]),6)
            for tag,val in [("Frame",t),("Value",v),("LeftX",t),("LeftY",v),("RightX",t),("RightY",v),("InterpolationType",1)]:ET.SubElement(q,tag).text=str(val)
        ET.SubElement(a,"Sampling").text="1"
def texture(shape,k,folder,base):
    tex=folder/"Texture";tex.mkdir(parents=True,exist_ok=True)
    for name in ("Current.png","Silk.png","Veil.png"):shutil.copy2(master/base/"Texture"/name,tex/name)
    n=np.asarray(Image.open(tex/"Current.png").convert("RGB").resize((N,N)),dtype=np.float32)[...,2]/255
    silk=np.asarray(Image.open(tex/"Silk.png").convert("RGB").resize((N,N)),dtype=np.float32)[...,1]/255
    wave=.5+.5*np.sin(37*x+15*y+9*n)
    if shape=="COAT":
        v=y-.018*np.sin(5*x)
        a=[.78*end*taper*g(v,.07+.16*taper)*(.48+.52*n),.93*end*g(v,.017+.012*taper)+.31*end*taper*g(v,.065)][k]
    elif shape=="SEAL":
        fine=np.power(.5+.5*np.cos(32*th),18);gate=.55+.45*np.power(.5+.5*np.cos(4*th),6)
        runes=np.power(.5+.5*np.cos(12*th+.3),14)*g(r-.69,.036)
        a=[.60*g(r-.71,.12)*(.46+.54*silk)+.30*g(r-.43,.12),.88*g(r-.76,.012)*gate+.76*g(r-.64,.014)+.60*g(r-.45,.014),.82*fine*g(r-.82,.038)+.85*runes+.50*np.power(.5+.5*np.cos(8*th),16)*g(r-.49,.04)][k]
    elif shape=="GATHER":
        spiral=np.power(.5+.5*np.cos(3*(th-9*r)),7)
        a=[.70*g(r-.40,.27)*(.18+.82*spiral)*(.55+.45*n),.92*g(r-.35,.10)*spiral+.82*g(r,.10),.84*g(r-.55,.25)*np.power(.5+.5*np.cos(7*th-14*r),20)][k]
    elif shape=="RIBBON":
        twist=2*pi*2.2*u;v=.21*taper*np.sin(twist);front=.5+.5*np.cos(twist)
        a=[end*taper*((.36+.59*front)*g(y-v,.04+.05*taper)+(.30+.60*(1-front))*g(y+v,.045+.04*taper))*(.64+.36*n),end*taper*((.36+.58*front)*g(y-v,.013+.013*taper)+(.35+.54*(1-front))*g(y+v,.013+.013*taper))][k]
    elif shape=="CUT":
        q=(d+.125*taper)/(.075+.39*taper);fold=.075*np.sin(12*x+4*n)+.034*np.sin(25*x+8*n)
        a=[.95*end*taper*g(q,.80)*(.43+.57*n)*(.78+.22*wave),.74*end*taper*g(d+.15+fold,.05+.06*taper)*(.55+.45*silk)][k]
    elif shape=="EDGE":
        if k==0:a=.99*end*g(d,.013+.021*taper)+.40*end*g(d+.018,.043+.021*taper)
        else:
            a=np.zeros_like(x)
            for i in range(7):
                off=-.07-i*.042+.032*np.sin((8+i*.72)*x+i*.67)
                a+=g(d-off,.006+.002*(i%3))*g(x-.19*np.sin(i*2.1),.45+.023*i)*(.85-i*.073)
            a*=end*taper*(.63+.37*n)
    elif shape=="CONTACT":
        spoke=np.power(.5+.5*np.cos(11*th+1.4*r),25);fine=np.power(.5+.5*np.cos(19*th-2*r),32)
        a=[.66*g(r,.28)*(.53+.47*n),g(r,.09)+.88*g(r-.40,.21)*spoke,.75*g(r-.61,.24)*fine*(.50+.50*n)][k]
    elif shape=="DECAY":
        strands=np.power(.5+.5*np.sin(45*x+7*y+8*n),9);clusters=np.power(.5+.5*np.cos(17*th+8*r),13)
        a=[.62*end*taper*g(d+.17+.07*np.sin(12*x),.08)*strands,.66*g(r-.59,.18)*clusters*sat((n-.15)*2.4)][k]
    else:raise ValueError(shape)
    a=sat(a)*sat((.98-np.abs(y))/.10)*sat((.98-np.abs(x))/.10)
    if shape in ("SEAL","GATHER","CONTACT"):a*=sat((.98-r)/.08)
    core=(251,242,209);body=(197,149,83);fil=(245,199,113)
    pal=np.array(core if shape in ("EDGE","CONTACT") and k==0 else (body if k==0 else (core if k==1 else fil)),dtype=np.float32)/255
    if shape in ("CUT","COAT","RIBBON") and k==0:
        mix=sat(.20+.52*g(d if shape=="CUT" else y,.12)+.27*n)
        col=np.array(body,dtype=np.float32)/255*(1-mix[...,None])+np.array(core,dtype=np.float32)/255*mix[...,None]
    else:col=pal*(.83+.17*n[...,None])
    im=np.dstack((sat(col),a));assert np.isfinite(im).all() and int((a>.04).sum())>500,(shape,k)
    Image.fromarray(np.uint8(im*255+.5),"RGBA").save(tex/"Jade.png")
    mat=folder/"Materials";mat.mkdir(exist_ok=True);src=master/base/"Materials/Energy.efkmat"
    shutil.copy2(src,mat/"Energy.efkmat");assert (mat/"Energy.efkmat").read_bytes()==src.read_bytes()
configs={
 "L02_COAT":("COAT",20,(5.8,1.8),[.83,.97,1,1],[0]*4,("L03","L02"),(1,2),(210,240)),
 "L03_SEAL":("SEAL",26,(5.5,5.5),[.60,.92,1,1.07],[-10,-3,7,14],("L03","L02","L06"),(1,2,2),(165,226,220)),
 "L04_GATHER":("GATHER",12,(3.4,3.4),[1.2,.92,.64,.34],[-30,-8,17,38],("L03","L02","L06"),(1,2,2),(218,245,235)),
 "L05_RIBBON":("RIBBON",22,(5.9,2.4),[.85,1,1.02,1.06],[0]*4,("L04","L06"),(1,2),(225,235)),
 "L06_CUT":("CUT",18,(7.6,4.3),[.71,.98,1.09,1.13],[-23,-8,15,29],("L03","L05"),(1,1),(220,195)),
 "L07_EDGE":("EDGE",18,(7.6,4.3),[.71,.98,1.09,1.13],[-23,-8,15,29],("L02","L06"),(2,2),(245,220)),
 "L08_CONTACT":("CONTACT",15,(3.3,3.3),[.24,.82,1.13,1.28],[0,6,14,22],("L03","L02","L06"),(1,2,2),(190,248,228)),
 "L09_DECAY":("DECAY",25,(7.4,4.1),[.86,1,1.15,1.23],[18,23,32,43],("L05","L06"),(1,2),(150,195)),
}
records=[]
for key,(shape,life,size,sc,rot,bases,blends,alphas) in configs.items():
    name="F01_"+key;proj=copy.deepcopy(template);root=proj.find("Root");root.find("Name").text=name
    children=root.find("Children");children.clear();nodes=[];frames=[0,round(life*.28),round(life*.63),life]
    for k,base in enumerate(bases):
        ident=name+"_"+str(k+1);texture(shape,k,out/ident,base)
        n=copy.deepcopy(ET.parse(master/("E01_"+base+".efkproj")).getroot().find("Root/Children/Node"))
        setv(n,"Name",ident);setv(n,"RendererCommonValues/MaterialFile/Path",ident+"/Materials/Energy.efkmat")
        for part in ("Center","Min","Max"):setv(n,"CommonValues/Life/"+part,life)
        setv(n,"RendererCommonValues/AlphaBlend",blends[k]);setv(n,"RendererCommonValues/FadeIn/Frame",max(1,life//8))
        setv(n,"RendererCommonValues/FadeOut/Frame",max(3,life//2 if shape in ("EDGE","CONTACT") else life//3))
        for c,v in zip("RGBA",(255,240,190,alphas[k])):setv(n,"DrawingValues/ColorAll/Fixed/"+c,v)
        curves(n,"LocationValues/LocationFCurve/FCurve/Keys",frames,[(0,0,0)]*4)
        curves(n,"RotationValues/RotationFCurve/FCurve/Keys",frames,[(0,0,v) for v in rot])
        curves(n,"ScalingValues/FCurve/FCurve/Keys",frames,[(size[0]*v,size[1]*v,1) for v in sc])
        children.append(n);nodes.append(ident)
    proj.find("EndFrame").text=str(life+2);proj.find("IsLoop").text="False"
    ET.ElementTree(proj).write(out/(name+".efkproj"),encoding="utf-8",xml_declaration=True)
    records.append({"effect":name,"nodes":nodes,"life_frames":life,"material":"byte-identical E01 R2 compiled material"})
(out/"manifest.json").write_text(json.dumps({"skill":"F01","form":"NHAN","master":"7f357f788012be2ea2fd6313226a4f3b05c85e07","effects":records,"K01":"HOLD: exact spectral artwork archive absent; no replacement","held_sword":"G02 original reference only; no asset edits","IMP01":"unchanged; L08 is isolated contact accent, not replacement","locked_base_release_frame":12,"locked_action_end_frame":30,"gameplay":False,"actor_animation":False},indent=2))
print("F01_SOURCE_OK",len(records),"native effects",sum(len(x["nodes"]) for x in records),"independent alpha fields")
