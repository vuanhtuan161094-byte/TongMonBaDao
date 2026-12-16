import sys, json, struct, copy, hashlib, math
from pathlib import Path
import xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
jade, out = map(Path,sys.argv[1:3])
out.mkdir(parents=True,exist_ok=True)
atlas_path=Path(sys.argv[3])
atlas=Image.open(atlas_path).convert("RGBA")
AW,AH=atlas.size
paint_cells=[(2,2),(1,2),(0,0),(0,2),(0,1),(0,3)]
def painted_field(k,u,q):
    row,col=paint_cells[k]
    box=(round(col*AW/4),round(row*AH/4),round((col+1)*AW/4),round((row+1)*AH/4))
    paint=np.asarray(atlas.crop(box),dtype=np.float32)/255
    h,w=paint.shape[:2]
    alpha=paint[:,:,3]
    # Normalize the painted material around its per-column center and width.
    # This preserves the authored filaments, folds, and highlights rather than mapping
    # the entire small illustration as a static sprite or inventing a new silhouette.
    yy=np.arange(h,dtype=np.float32)[:,None]
    weight=alpha**1.7
    total=np.maximum(weight.sum(axis=0),1.e-5)
    center=(yy*weight).sum(axis=0)/total
    width=np.sqrt(((yy-center[None,:])**2*weight).sum(axis=0)/total)
    valid=total>.4
    if valid.any():
        ix=np.arange(w)
        center=np.interp(ix,ix[valid],center[valid]);width=np.interp(ix,ix[valid],width[valid])
    else: raise ValueError("empty source cell")
    xx=np.clip(np.rint(u*(w-1)).astype(int),0,w-1)
    sy=np.clip(np.rint(center[xx]+q*np.maximum(width[xx],2)*1.35).astype(int),0,h-1)
    return paint[sy,xx]

N=768
y,x=np.mgrid[-1:1:complex(0,N),-1:1:complex(0,N)].astype(np.float32)
rng=np.random.default_rng(20261214)
def noise():
    z=np.zeros_like(x)
    for dim,amp in [(9,.5),(25,.26),(67,.14),(160,.07),(384,.03)]:
        a=Image.fromarray(np.uint8(rng.random((dim,dim))*255))
        z+=amp*np.asarray(a.resize((N,N),Image.Resampling.BICUBIC),dtype=np.float32)/255
    return z
def gauss(z,s):return np.exp(-np.square(z/np.maximum(s,.001)))
def sat(z):return np.clip(z,0,1)
def rgb(rgb):return np.asarray(rgb,dtype=np.float32)/255
def png(path,color,alpha=None):
    color=sat(color)
    if color.ndim==2:color=np.repeat(color[...,None],3,axis=2)
    if alpha is not None:color=np.dstack((color,sat(alpha)))
    Image.fromarray(np.uint8(color*255+.5)).save(path,optimize=True)
# The same moving stroke coordinate is shared by the arc layers. Six independent
# source maps describe different physical features, not six tints of one image.
u=sat((x+.95)/1.9)
arc=-.18+.48*np.power((x+.06),2)+.075*x
d=y-arc
taper=np.power(np.maximum(0.0,np.sin(np.pi*u)),.58)
end=gauss(x,.83)*sat((x+.97)/.12)*sat((.98-x)/.12)
layer_names=["Blade glint","Cutting core","Translucent qi volume","Trailing ribbon","Internal turbulence","Silver filaments"]
# blend, lifetime frames, rgba, panner1/panner2, distortion amplitude, size
settings=[
 (2,6,(230,244,255,248),(-.60,.03),(-1.20,.02),(.008,.012),(7.1,4.0)),
 (2,8,(236,246,255,240),(-.85,.00),(-1.35,.03),(.012,.017),(7.1,4.0)),
 (1,11,(215,233,252,238),(-.55,.06),(-1.1,.05),(.026,.045),(7.1,4.0)),
 (1,12,(196,222,250,225),(-.75,-.05),(-1.30,.04),(.025,.035),(7.1,4.0)),
 (1,10,(209,230,250,205),(-1.25,.08),(-1.80,.12),(.038,.052),(7.1,4.0)),
 (2,12,(230,245,255,235),(-1.30,-.06),(-1.75,.04),(.014,.023),(7.1,4.0)),
]
mat_orig=(jade/"Materials/Jade.efkmat").read_bytes()
assert mat_orig[:4]==b"EFKM"
start=mat_orig.rfind(b"DATA");assert start>0
length=struct.unpack_from("<I",mat_orig,start+4)[0]
assert start+8+length==len(mat_orig)
graph=json.loads(mat_orig[start+8:].decode("utf8").rstrip("\0"))
def create_material(path,k):
    g=copy.deepcopy(graph);nodes={n["GUID"]:n for n in g["Nodes"]}
    _,_,_,pan1,pan2,dist,_=settings[k]
    for guid,val in [(360,pan1),(630,pan2),(510,dist)]:
        nodes[guid]["Props"][0].update({"Value1":val[0],"Value2":val[1]})
    nodes[750]["Props"][0].update({"Value1":.49+.018*k,"Value2":.57+.022*k,"Value3":.68+.019*k})
    data=json.dumps(g,separators=(",",":"),ensure_ascii=False).encode("utf8")
    path.write_bytes(mat_orig[:start+4]+struct.pack("<I",len(data))+data)
    return {"panner1":pan1,"panner2":pan2,"distortion":dist,"graph_nodes":len(g["Nodes"]),"graph_links":len(g["Links"])}
def create_texture(k,tex):
    n=noise();n2=noise();n3=noise()
    wave=np.sin(42*x+19*y+9*n)*.5+.5
    turbulence=sat(.28+.72*n2)
    pale=rgb((233,244,255));blue=rgb((35,68,103));mid=rgb((127,177,215))
    if k==0:
        # A concentrated edge flash follows the same curved cutting surface.
        # Short luminous segment, not an unrelated line crossing the slash.
        v=d-.008
        gate=gauss(x-.18,.27)*end
        a=gate*(1.18*gauss(v,.013)+.42*gauss(v,.036))
        col=np.broadcast_to(pale,(*x.shape,3))
    elif k==1:
        a=end*(.92*gauss(d-.006,.012+.012*taper)+.28*gauss(d+.005,.039*taper+.006))
        col=np.broadcast_to(pale,(*x.shape,3))
    elif k==2:
        # Wide translucent curved sheet, shaded from dark internal folds to edge.
        thickness=.06+.31*taper
        q=(d+.115*taper)/thickness
        a=.94*end*taper*gauss(q,.74)*sat(.33+.82*n)*(.9-.19*wave)
        a+=.22*end*gauss(d+.016,.045)
        mix=sat(.19+.57*gauss(q-.36,.5)+.32*n3)
        col=blue[None,None,:]*(1-mix[...,None])+pale[None,None,:]*mix[...,None]
    elif k==3:
        center=-.115-.095*np.sin(np.pi*u)
        twist=2*np.pi*(1.28*u)+.35
        separation=.085*taper*np.sin(twist)
        front=.5+.5*np.cos(twist)
        v1=d-center-separation
        v2=d-center+separation
        a=end*taper*((.48+.48*front)*gauss(v1,.019+.018*taper)
                     +(.48+.48*(1-front))*gauss(v2,.019+.018*taper))
        a*=.66+.34*n
        light=sat(.34+.66*front+.12*n2)
        col=mid+(pale-mid)*light[...,None]
    elif k==4:
        # Delicate coherent internal flow striations, with no opaque fill.
        folds=.065*np.sin(9*x+3*n)+.055*np.sin(19*x+5*n2)
        a=.96*end*taper*gauss(d+.115+folds,.055)*sat((n3-.08)*1.9)
        a*=.68+.32*wave
        col=blue+(pale-blue)*sat(.3+.6*n2)[...,None]
    else:
        a=np.zeros_like(x)
        for i in range(7):
            off=-.06-i*.037+.033*np.sin((8+i*.7)*x+i*.68)
            strand=gauss(d-off,.0065+.0012*(i%3))
            gate=gauss(x-.18*np.sin(i*2.1),.38+.025*i)
            a+=strand*gate*(.74-i*.052)*(.56+.44*n)
        a*=end*taper
        col=np.broadcast_to(pale,(*x.shape,3))
    # Atlas paint controls fine opacity and internal contrast. Separate authored masks
    # retain actual aligned core/body/ribbon shapes. No flat full effect is baked.
    q=(d+.10*taper)/(.065+.22*taper)
    pp=painted_field(k,u,q)
    lum=np.mean(pp[:,:,:3],axis=-1)
    paint_alpha=pp[:,:,3]
    if k in (2,3,4):
        a*=.37+.63*paint_alpha
        col=col*(.58+.42*lum[...,None])*.86+pp[:,:,:3]*(.14*paint_alpha[...,None])
    else:
        a*=.62+.38*paint_alpha
        col=col*(.78+.22*lum[...,None])
    # Explicit full-image alpha boundary for all layers, including corners.
    a=sat(a)*sat((1-abs(x))/.075)*sat((1-abs(y))/.075)
    png(tex/"Jade.png",col,a)
    # Offset field is signed around .5; six independently seeded anisotropic maps.
    c1=sat(.5+(n-.5)*1.25+.07*np.sin(17*x+4*n2))
    c2=sat(.5+(n2-.5)*1.3+.06*np.sin(9*y+4*n3))
    png(tex/"Current.png",np.stack((c1,c2,n3),axis=-1))
    silk=sat(.14+.52*n+ .24*np.power(.5+.5*np.sin(65*x+22*y+11*n2),6))
    png(tex/"Silk.png",np.stack((silk*.92,silk,silk),axis=-1))
    # Veil controls opacity without baking a dark background.
    veil=sat((.72+.28*turbulence)*sat((x+.99)/.075)*sat((.99-x)/.075))
    png(tex/"Veil.png",veil)
    assert (a>.03).sum()>200
template=ET.parse(jade/"Jade.efkproj").getroot()
original=template.find("Root/Children/Node")
assert original is not None
def settext(n,path,value):
    target=n
    for p in path.split("/"):
        child=target.find(p)
        if child is None:child=ET.SubElement(target,p)
        target=child
    target.text=str(value)
def fcurve(n,path,axes):
    keys=n.find(path);assert keys is not None,path
    keys.clear()
    for axis,arr in zip("XYZ",axes):
        a=ET.SubElement(keys,axis)
        for i,(t,v) in enumerate(arr):
            q=ET.SubElement(a,"Key"+str(i))
            for field,val in [("Frame",t),("Value",v),("LeftX",t),("LeftY",v),("RightX",t),("RightY",v),("InterpolationType",1)]:ET.SubElement(q,field).text=str(round(val,5))
        ET.SubElement(a,"Sampling").text="1"
def curve(vals,life):return list(zip([round(life*i/4) for i in range(5)],vals))
nodes=[];records=[]
for k,name in enumerate(layer_names):
    id="L%02d"%(k+1);folder=out/id
    tex=folder/"Texture";mat=folder/"Materials";tex.mkdir(parents=True,exist_ok=True);mat.mkdir(exist_ok=True)
    create_texture(k,tex)
    props=create_material(mat/"Energy.efkmat",k)
    blend,life,rgba,p1,p2,dist,size=settings[k]
    n=copy.deepcopy(original)
    settext(n,"Name",id+" "+name)
    settext(n,"CommonValues/MaxGeneration/Infinite","False")
    settext(n,"CommonValues/MaxGeneration/Value",1)
    for field in ["Center","Min","Max"]:
        settext(n,"CommonValues/Generation/GenerationTime/"+field,1)
        settext(n,"CommonValues/Life/"+field,life)
    # Scale and motion curves remain in Effekseer, not Godot sprite animation.
    sx,sy=size
    # Shared pose as a function of absolute effect age: shorter-lived accents
    # remain attached to the core rather than rotating through it.
    ages=[round(life*i/4)/12 for i in range(5)]
    sc=[.80+.20*t for t in ages]
    rot=[-12+24*t for t in ages]
    px=[-.14+.28*t for t in ages]
    py=[.025-.06*t for t in ages]
    fcurve(n,"LocationValues/LocationFCurve/FCurve/Keys",[curve(px,life),curve(py,life),curve([0]*5,life)])
    fcurve(n,"RotationValues/RotationFCurve/FCurve/Keys",[curve([0]*5,life),curve([0]*5,life),curve(rot,life)])
    fcurve(n,"ScalingValues/FCurve/FCurve/Keys",[curve([sx*v for v in sc],life),curve([sy*v for v in sc],life),curve([1]*5,life)])
    settext(n,"RendererCommonValues/MaterialFile/Path",id+"/Materials/Energy.efkmat")
    settext(n,"RendererCommonValues/AlphaBlend",blend)
    settext(n,"RendererCommonValues/FadeInType",1)
    settext(n,"RendererCommonValues/FadeIn/Frame",1)
    settext(n,"RendererCommonValues/FadeOutType",1)
    settext(n,"RendererCommonValues/FadeOut/Frame",max(2,life//2))
    for key,val in zip("RGBA",rgba):settext(n,"DrawingValues/ColorAll/Fixed/"+key,val)
    nodes.append(n);records.append({"id":id,"name":name,"life_frames":life,"blend":blend,**props})
def project(name,items):
    p=copy.deepcopy(template);r=p.find("Root");r.find("Name").text=name
    c=r.find("Children");c.clear()
    for n in items:c.append(copy.deepcopy(n))
    p.find("EndFrame").text="15";p.find("IsLoop").text="True"
    ET.ElementTree(p).write(out/(name+".efkproj"),encoding="utf-8",xml_declaration=True)
for i,n in enumerate(nodes):project("E01_L%02d"%(i+1),[n])
# Alpha volumes below the bright accents; six separate tracks, no actor.
project("E01_COMPOSITE",[nodes[i] for i in [3,2,4,0,1,5]])
(out/"manifest.json").write_text(json.dumps({"scope":"E01 human energy only","editor":"1.80.7","fps":60,"attack_interval_frames":15,"layers":records,"gameplay":False,"actor_animation":False,"atlas_sha256":hashlib.sha256(atlas_path.read_bytes()).hexdigest(),"paint_cells":paint_cells,"source":"Modular R2 cleaned source atlas pigment, aligned core/body/flow/filament masks, separate material graph per layer"},indent=2))
print("AUTHOR_OK: 6 layers, 24 texture maps, 6 material graphs, 7 Effekseer projects")
