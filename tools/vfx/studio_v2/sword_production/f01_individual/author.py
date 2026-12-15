import copy,hashlib,json,shutil,sys
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np
from PIL import Image, ImageDraw
from painted import painted,BLOBS
master,out=map(Path,sys.argv[1:3])
assert hashlib.sha256((master/"E01_COMPOSITE.efkproj").read_bytes()).hexdigest()=="6233b2389de050bc149efb55d0c2afd97161948b7959f2ee6812c9c4c6ada5df"
out.mkdir(parents=True,exist_ok=True)
template=ET.parse(master/"E01_COMPOSITE.efkproj").getroot()
N=768
y,x=np.mgrid[-1:1:complex(0,N),-1:1:complex(0,N)].astype(np.float32)
r=np.hypot(x,y);th=np.arctan2(y,x);pi=np.pi
u=np.clip((x+.94)/1.88,0,1);taper=np.maximum(0,np.sin(pi*u))**.65
end=np.clip((x+.96)/.12,0,1)*np.clip((.97-x)/.12,0,1)
arc=-.34+.54*(x+.12)**2+.125*x+.10*np.sin(2.65*x);d=y-arc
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
    # Distinct fields: blade sheath, etched ritual, converging flow, occluded
    # ribbon, curved fluid sheet, cutting rim, directional contact and erosion.
    edge_gate=end*(.42+.58*taper)
    edgebreak=.64+.36*np.power(.5+.5*np.sin(20*x+4*n),3)
    if shape=="COAT":
        bend=.026*np.sin(5*x)
        w=.045+.24*taper*(.88+.12*np.sin(7*x))
        z=y-bend
        shell=g(z-w,.027+.027*taper)+g(z+w,.030+.025*taper)
        inside=g(z,w*.72+.025)
        a=[end*taper*(.55*inside*(.38+.62*n)+.48*shell),
           end*(.96*g(z-w*.72,.014+.012*taper)+.74*g(z+w*.72,.013+.010*taper))*(.65+.35*wave),
           .63*end*taper*g(z-.09*np.sin(15*x+4*n),.046)*(.34+.66*silk)][k]
    elif shape=="SEAL":
        # Broken rings, four sword-like compass points, eight carved diamonds.
        # Broad underglow is kept separate from the thin carved metal lines.
        sector=.5+.5*np.cos(4*th)
        outer_gate=sat((sector-.10)*3.2)
        inner_gate=sat((.5+.5*np.cos(8*th+.7)-.16)*3.7)
        tick=np.power(.5+.5*np.cos(48*th),40)*g(r-.825,.030)
        sword_angle=np.arctan2(np.sin(4*th),np.cos(4*th))/4
        sword_w=.018+.085*g(r-.60,.12)
        sword= g(sword_angle,sword_w)*sat((r-.34)/.10)*sat((.88-r)/.10)
        petal=.42+.078*np.cos(4*th)
        diamonds=np.zeros_like(x)
        for i in range(8):
            ang=i*pi/4+pi/8
            xx=x*np.cos(ang)+y*np.sin(ang)-.63
            yy=-x*np.sin(ang)+y*np.cos(ang)
            diamonds+=g(np.abs(xx)/.060+np.abs(yy)/.037-1,.12)
        # Individually shaped, decorative inscription-like strokes, not text.
        marks=Image.new("L",(N,N));draw=ImageDraw.Draw(marks)
        for i in range(12):
            ang=(i+.5)*2*pi/12;ca=np.cos(ang);sa=np.sin(ang)
            def point(a,b):
                return (round((1+.72*ca+a*ca-b*sa)*(N-1)/2),round((1+.72*sa+a*sa+b*ca)*(N-1)/2))
            for seg in [((-.025,-.021),(.025,-.021)),((-.026,.021),(.025,.021)),((-.025,-.021),(.012,.021)),((.023,-.021),(.023,.008))] if i%2==0 else [((-.03,0),(.03,0)),((0,-.026),(0,.026)),((-.021,-.023),(.022,.023))]:
                draw.line([point(*seg[0]),point(*seg[1])],fill=255,width=3)
        glyph=np.asarray(marks,dtype=np.float32)/255
        a=[.56*g(r-.71,.105)*(.42+.58*silk)+.32*g(r-.43,.11)+.20*g(r,.28)*(.4+.6*n),
           .90*g(r-.785,.010)*outer_gate+.76*g(r-.68,.011)*inner_gate+.63*g(r-petal,.012)+.49*sword,
           .77*tick+.86*diamonds+.92*glyph+.58*g(r-.52,.010)*inner_gate][k]
    elif shape=="GATHER":
        # Curved inflow strands have sharp tips and a broader dimmer rear.
        phase=th-10.2*r+.8*n
        spiral=np.power(.5+.5*np.cos(3*phase),9)
        tendrils=np.power(.5+.5*np.cos(6*phase+.7),20)
        a=[.78*g(r-.41,.31)*(.15+.85*spiral)*(.48+.52*n),
           .93*g(r-.37,.16)*spiral+.74*g(r,.075)+.36*g(r,.19),
           .88*g(r-.56,.27)*tendrils*(.52+.48*wave)][k]
    elif shape=="RIBBON":
        # Two projected helical sheets. Front/back are separate masks, with
        # opposite highlight edges; the axial crossings are not solid lines.
        phase=2*pi*(1.65*u+.07)+.14*np.sin(5*x)
        z=np.cos(phase);v=.34*taper*np.sin(phase)
        front=sat(.5+.5*z);back=1-front
        v1=y-v;v2=y+v
        w=.035+.068*taper*(.72+.28*np.abs(z))
        if k==0:
            a=.86*end*taper*(front*g(v1,w)+back*g(v2,w))*(.57+.43*n)
        elif k==1:
            a=.54*end*taper*(back*g(v1,w*.82)+front*g(v2,w*.82))*(.42+.58*silk)
        else:
            a=.94*end*taper*(front*g(v1-w*.66,.013+.010*taper)+back*g(v2+w*.66,.013+.010*taper))*(.68+.32*wave)
    elif shape=="CUT":
        # Sharp leading edge, layered transparent sheet behind it, and
        # elongated flow ridges. No flat opaque fan or round smoke blob.
        trailing=.12+.42*taper*(1.04-.25*u)
        q=(d+.115*taper)/trailing
        fold=.042*np.sin(14*x+4*n)+.023*np.sin(28*x+6*n)
        gap=sat((.28+.70*n+.18*wave)-.13)
        soft_edge=sat((.075-d)/.13)
        a=[.96*end*taper*g(q,.75)*gap*soft_edge,
           .73*end*taper*g(d+.13+fold,.038+.07*taper)*(.47+.53*silk)*soft_edge,
           .53*end*taper*g(d+.25+.06*np.sin(8*x+4*n),.06+.045*taper)*np.power(.5+.5*np.sin(16*x+3*n),3)][k]
    elif shape=="EDGE":
        if k==0:
            a=end*(1.0*g(d-.008,.010+.014*taper)+.30*g(d+.014,.032+.020*taper))*edgebreak
        elif k==1:
            a=np.zeros_like(x)
            for i in range(8):
                off=-.042-i*.038+.029*np.sin((7.5+i*.63)*x+i*.76)
                gate=g(x-.25*np.sin(i*1.91),.36+.028*i)
                a+=g(d-off,.0045+.0013*(i%3))*gate*(.86-i*.067)
            a*=end*taper*(.61+.39*n)
        else:
            a=.83*g(d-.005,.018+.012*taper)*g(x-.35,.23)*end
    elif shape=="CONTACT":
        # Small asymmetric release: sparks leave along the cutting tangent,
        # rather than an evenly spaced starburst.
        angle=th-.16
        fan=.23+.77*np.power(.5+.5*np.cos(angle),1.8)
        spoke=np.power(.5+.5*np.cos(9*th+1.7*r),30)
        fine=np.power(.5+.5*np.cos(17*th-2.4*r+.6*n),40)
        a=[.65*g(r,.25)*(.42+.58*n),
           .96*g(r,.073)+.83*g(r-.34,.22)*spoke*fan,
           .79*g(r-.59,.25)*fine*fan*(.48+.52*n)][k]
    elif shape=="DECAY":
        # Eroding remains follow the cutting arc; independent moving motes
        # below break away from this trailing surface.
        breakup=np.power(.5+.5*np.sin(36*x+8*y+7*n),6)
        a=[.64*edge_gate*g(d+.13+.055*np.sin(11*x),.05+.04*taper)*breakup*(.33+.67*n),
           .70*edge_gate*g(d+.24+.08*np.sin(9*x+2*n),.032+.026*taper)*np.power(.5+.5*np.sin(23*x+9*n),7)][k]
    elif shape=="MOTE":
        # Shared tiny painted droplet, animated by independent native
        # trajectories (no Godot drawing or animated character).
        a=.93*g(y,.095+.12*taper)*g(x-.08,.44)+.45*g(y,.044)*g(x+.24,.58)
    else:raise ValueError(shape)
    a=sat(a)*sat((.98-np.abs(y))/.10)*sat((.98-np.abs(x))/.10)
    if shape in ("SEAL","GATHER","CONTACT"):a*=sat((.98-r)/.08)
    core=(255,247,221);body=(165,107,49);fil=(236,185,100)
    pal=np.array(core if shape in ("EDGE","CONTACT","MOTE") and k==0 else (body if k==0 else (core if k==1 else fil)),dtype=np.float32)/255
    if shape in ("CUT","COAT","RIBBON") and k==0:
        mix=sat(.18+.58*g(d if shape=="CUT" else y,.13)+.24*n)
        col=np.array(body,dtype=np.float32)/255*(1-mix[...,None])+np.array(core,dtype=np.float32)/255*mix[...,None]
    elif shape=="RIBBON" and k==1:
        col=(np.array((138,90,45),dtype=np.float32)/255)*(.78+.22*n[...,None])
    else:col=pal*(.79+.21*n[...,None])
    im=np.dstack((sat(col),a))
    im=painted(shape,k,x,y,d,taper,end,im)
    im[...,3]*=sat((.98-np.abs(y))/.10)*sat((.98-np.abs(x))/.10)
    # Preserve compiled E01 material graphs exactly. Their panners remain
    # animated; adjust only the effect-local maps to reduce dirty distortion
    # and restore bright clear front edges without flattening transparency.
    if shape in ("COAT","RIBBON","CUT","EDGE","DECAY","GATHER","SEAL"):
        current=np.asarray(Image.open(tex/"Current.png").convert("RGBA"),dtype=np.float32)/255
        strength=.30 if shape in ("EDGE","SEAL") else (.58 if shape in ("CUT","COAT","RIBBON") else .68)
        current[...,:2]=.5+(current[...,:2]-.5)*strength
        Image.fromarray(np.uint8(sat(current)*255+.5),"RGBA").save(tex/"Current.png")
        silkmap=np.asarray(Image.open(tex/"Silk.png").convert("RGBA"),dtype=np.float32)/255
        # Preserve moving tonal veins, but lift the darkest energy lobes.
        silkmap[...,:3]=sat(.20+.80*silkmap[...,:3])
        Image.fromarray(np.uint8(silkmap*255+.5),"RGBA").save(tex/"Silk.png")
        veil=np.asarray(Image.open(tex/"Veil.png").convert("RGBA"),dtype=np.float32)/255
        veil[...,:3]=np.power(veil[...,:3],.77)
        Image.fromarray(np.uint8(sat(veil)*255+.5),"RGBA").save(tex/"Veil.png")
    assert np.isfinite(im).all() and int((im[...,3]>.04).sum())>500,(shape,k)
    Image.fromarray(np.uint8(im*255+.5),"RGBA").save(tex/"Jade.png")
    mat=folder/"Materials";mat.mkdir(exist_ok=True);src=master/base/"Materials/Energy.efkmat"
    shutil.copy2(src,mat/"Energy.efkmat");assert (mat/"Energy.efkmat").read_bytes()==src.read_bytes()
configs={
 "L02_COAT":("COAT",18,(5.75,3.10),[.78,.96,1.02,.94],[0]*4,("L03","L02","L05"),(1,2,1),(235,250,190)),
 "L03_SEAL":("SEAL",24,(5.4,5.4),[.60,.92,1,1.03],[-12,-4,4,8],("L03","L02","L06"),(1,2,2),(151,232,216)),
 "L04_GATHER":("GATHER",12,(4.1,4.1),[1.18,.96,.54,.16],[-32,-8,18,38],("L03","L02","L06"),(1,2,2),(220,246,220)),
 "L05_RIBBON":("RIBBON",20,(5.75,3.05),[.80,.98,1.01,.94],[0]*4,("L04","L03","L06"),(1,1,2),(235,177,249)),
 "L06_CUT":("CUT",18,(7.5,5.0),[.59,.97,1.075,1.10],[-32,-6,14,21],("L03","L05","L04"),(1,1,1),(238,205,165)),
 "L07_EDGE":("EDGE",18,(7.5,5.0),[.59,.97,1.075,1.10],[-32,-6,14,21],("L02","L06","L01"),(2,2,2),(255,196,235)),
 "L08_CONTACT":("CONTACT",15,(2.95,2.95),[.19,.76,1.02,1.18],[0,3,8,12],("L03","L02","L06"),(1,2,2),(175,247,204)),
 "L09_DECAY":("DECAY",22,(7.5,5.0),[1.03,1.07,1.13,1.19],[14,20,27,33],("L05","L06"),(1,2),(158,155)),
}
records=[]
for key,(shape,life,size,sc,rot,bases,blends,alphas) in configs.items():
    name="F01_"+key;proj=copy.deepcopy(template);root=proj.find("Root");root.find("Name").text=name
    children=root.find("Children");children.clear();nodes=[];frames=[0,4,9,life] if shape in ("CUT","EDGE") else [0,round(life*.28),round(life*.63),life]
    # Effekseer 1.80.7 FCurveVector3D defaults to Percent timeline (0..100).
    # L04 was using absolute-frame keys 0..12, so it collapsed during the
    # first 12% of particle life. Correct L04 main sheets AND native motes.
    # The other seven accepted isolated layers are intentionally unchanged.
    if shape=="GATHER":frames=[0,25,67,100]
    for k,base in enumerate(bases):
        ident=name+"_"+str(k+1);texture(shape,k,out/ident,base)
        n=copy.deepcopy(ET.parse(master/("E01_"+base+".efkproj")).getroot().find("Root/Children/Node"))
        setv(n,"Name",ident);setv(n,"RendererCommonValues/MaterialFile/Path",ident+"/Materials/Energy.efkmat")
        for part in ("Center","Min","Max"):setv(n,"CommonValues/Life/"+part,life)
        setv(n,"RendererCommonValues/AlphaBlend",blends[k]);setv(n,"RendererCommonValues/FadeIn/Frame",max(1,life//8))
        setv(n,"RendererCommonValues/FadeOut/Frame",max(3,life*2//3 if shape in ("COAT","RIBBON","EDGE","CONTACT") else life//2))
        # Ivory vertex tint: avoid multiplying an already warm painted
        # source by a second muddy yellow filter.
        for c,v in zip("RGBA",(255,252,233,alphas[k])):setv(n,"DrawingValues/ColorAll/Fixed/"+c,v)
        drift=[(-.34,.12,0),(-.12,.025,0),(.08,-.02,0),(.19,-.04,0)] if shape in ("CUT","EDGE") else ([(.02,-.02,0),(.16,-.07,0),(.32,-.15,0),(.48,-.24,0)] if shape=="DECAY" else [(0,0,0)]*4)
        # Seal inscribed accents counter-rotate. Ribbon depth is modulated
        # in three independently moving fields rather than a single sine.
        rz=[-v*.75 for v in rot] if shape=="SEAL" and k==2 else rot
        # Front and rear volumes breathe in opposite phase. The bright
        # lip follows the front face exactly, so it does not detach.
        twist=[.70,1.06,.77,.63] if shape=="RIBBON" and k==1 else ([1.03,.81,1.12,.68] if shape=="RIBBON" else [1]*4)
        if shape=="RIBBON":
            rz=[-3,2,-1,3] if k!=1 else [2,-2,2,-3]
            drift=[(-.08,0,0),(0,.035,0),(.06,-.03,0),(.10,0,0)] if k!=1 else [(.06,0,0),(0,-.025,0),(-.04,.02,0),(-.07,0,0)]
        curves(n,"LocationValues/LocationFCurve/FCurve/Keys",frames,drift)
        curves(n,"RotationValues/RotationFCurve/FCurve/Keys",frames,[(0,0,v) for v in rz])
        curves(n,"ScalingValues/FCurve/FCurve/Keys",frames,[(size[0]*v,size[1]*v*z,1) for v,z in zip(sc,twist)])
        children.append(n);nodes.append(ident)
    if shape in ("GATHER","CONTACT","DECAY"):
        # Actual independently animated native Effekseer nodes. A single
        # reusable droplet texture is not a baked star-shaped overlay.
        part_id=name+"_MOTE";base="L06"
        texture("MOTE",0,out/part_id,base)
        count={"GATHER":8,"CONTACT":11,"DECAY":9}[shape]
        for j in range(count):
            q=copy.deepcopy(ET.parse(master/("E01_"+base+".efkproj")).getroot().find("Root/Children/Node"))
            ident=part_id+"_"+str(j+1)
            setv(q,"Name",ident);setv(q,"RendererCommonValues/MaterialFile/Path",part_id+"/Materials/Energy.efkmat")
            for field in ("Center","Min","Max"):setv(q,"CommonValues/Life/"+field,life)
            setv(q,"RendererCommonValues/AlphaBlend",2)
            setv(q,"RendererCommonValues/FadeIn/Frame",max(1,life//7))
            setv(q,"RendererCommonValues/FadeOut/Frame",max(3,life//2))
            for channel,value in zip("RGBA",(255,241,208,200-j%4*17)):setv(q,"DrawingValues/ColorAll/Fixed/"+channel,value)
            ang=2*pi*j/count
            if shape=="GATHER":
                rr=1.20+.43*(j%3)/2
                pts=[(rr*np.cos(ang+.90*f)*(1-f),rr*np.sin(ang+.90*f)*(1-f),0) for f in (0,.27,.67,.98)]
                angles=[float(np.degrees(ang+.90*f)+180) for f in (0,.27,.67,.98)]
                widths=[.32,.28,.20,.08]
            elif shape=="CONTACT":
                ang=-1.0+2.05*j/(count-1)
                rr=.95+.76*(j%4)/3
                pts=[(rr*np.cos(ang)*f,rr*np.sin(ang)*f+.15*f*f,0) for f in (0,.22,.65,1)]
                angles=[float(np.degrees(ang))]*4
                widths=[.34,.44,.26,.09]
            else:
                t=j/(count-1);xx=-2.2+4.4*t;yy=-.45+.8*(2*t-1)**2
                pts=[(xx+(.20+.58*t)*f,yy-(.25+.5*t)*f,0) for f in (0,.27,.65,1)]
                angles=[-12+18*t]*4
                widths=[.29,.24,.16,.07]
            curves(q,"LocationValues/LocationFCurve/FCurve/Keys",frames,pts)
            curves(q,"RotationValues/RotationFCurve/FCurve/Keys",frames,[(0,0,z) for z in angles])
            curves(q,"ScalingValues/FCurve/FCurve/Keys",frames,[(w,w*.54,1) for w in widths])
            children.append(q);nodes.append(ident)
    proj.find("EndFrame").text=str(life+2);proj.find("IsLoop").text="False"
    ET.ElementTree(proj).write(out/(name+".efkproj"),encoding="utf-8",xml_declaration=True)
    records.append({"effect":name,"nodes":nodes,"life_frames":life,"material":"byte-identical E01 R2 compiled material"})
(out/"manifest.json").write_text(json.dumps({"skill":"F01","form":"NHAN","revision":"PAINTED_R2_NATIVE","painted_source_blobs":BLOBS,"previous_revision":"a8e5794cf417c28d4230741f0d6a835eb4002295","material_graphs":"byte-identical E01 R2; effect-local animated map grade","master":"7f357f788012be2ea2fd6313226a4f3b05c85e07","effects":records,"K01":"HOLD: exact spectral artwork archive absent; no replacement","held_sword":"G02 original reference only; no asset edits","IMP01":"unchanged; L08 is isolated contact accent, not replacement","locked_base_release_frame":12,"locked_action_end_frame":30,"gameplay":False,"actor_animation":False},indent=2))
print("F01_SOURCE_OK",len(records),"native effects",sum(len(x["nodes"]) for x in records),"native nodes including animated motes")
