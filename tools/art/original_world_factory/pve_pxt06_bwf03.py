"""BWF03: art-only landscape direction from verified BWF02. No game/runtime edits."""
import sys, math, json, hashlib, shutil, random
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector
from PIL import Image
sys.path.insert(0,str(Path(__file__).resolve().parent))
from pve_pxt06_layout import W,H,X0,Y0,STEP,NX,NY,ROAD,BRANCH,CREEK,COURT,field,sample,smooth
src,original,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
rec=json.loads((src/"BWF02_receipt.json").read_text())
assert rec["art_only"] and not rec["physical_activation"]
assert sha(src/"BWF02_R01_candidate.blend")==rec["files"]["BWF02_R01_candidate.blend"]=="f9e91e7eb93a634044cc706cbc4b73d3da66e35a40bf7a7f67d86e3898850cd1"
assert sha(src/"BWF02_R01_candidate.png")==rec["files"]["BWF02_R01_candidate.png"]=="a36dc11b576b275ef2886b81e43295c7d467b7cf09b021f6f238cecaee2ebffa"
org=json.loads((original/"source.json").read_text())
assert sha(original/"relief.npz")==org["relief_sha256"] and sha(original/"composition_mask.png")==org["mask_sha256"]
bed=np.load(original/"relief.npz")["bed"]
bpy.ops.wm.open_mainfile(filepath=str(src/"BWF02_R01_candidate.blend"))
s=bpy.context.scene;cam=s.camera
def camera():return {"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
assert cam.data.type=="ORTHO" and camera()==rec["camera"]
assert (s.render.resolution_x,s.render.resolution_y,s.render.resolution_percentage)==(1280,720,100)
shutil.copyfile(src/"BWF02_R01_candidate.png",out/"BWF02_before_same_camera.png")
# Maintain the actual editable terrain and camera. Material-only mask revision.
def srgb(v):return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
def rgba(h):
    return tuple(srgb(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
def link(tree,a,b):tree.links.new(a,b)
def noise(tree,vec,scale,detail=2,rough=.5):
    n=tree.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=scale;n.inputs["Detail"].default_value=detail;n.inputs["Roughness"].default_value=rough;link(tree,vec,n.inputs["Vector"]);return n
def ramp(tree,fac,stops,label):
    n=tree.nodes.new("ShaderNodeValToRGB");n.label=label
    r=n.color_ramp;r.interpolation="EASE"
    for i,(pos,col) in enumerate(stops):
        e=r.elements[i] if i<2 else r.elements.new(pos)
        e.position=pos;e.color=rgba(col)
    link(tree,fac,n.inputs["Fac"]);return n.outputs["Color"]
def mix(tree,a,b,f,label):
    n=tree.nodes.new("ShaderNodeMixRGB");n.label=label
    for socket,val in ((n.inputs[0],f),(n.inputs[1],a),(n.inputs[2],b)):
        if isinstance(val,(int,float,tuple,list)):socket.default_value=val
        else:link(tree,val,socket)
    return n.outputs[0]
def mathnode(tree,op,a,b):
    n=tree.nodes.new("ShaderNodeMath");n.operation=op
    for socket,val in ((n.inputs[0],a),(n.inputs[1],b)):
        if isinstance(val,(int,float)):socket.default_value=val
        else:link(tree,val,socket)
    return n.outputs[0]
def image_from_array(name,array):
    # RGBA ndarray is top-down source coordinates; Blender pixels are bottom-up.
    arr=np.ascontiguousarray(array[::-1],dtype=np.float32)
    im=bpy.data.images.new(name,width=arr.shape[1],height=arr.shape[0],alpha=True,float_buffer=True)
    im.colorspace_settings.name="Non-Color";im.alpha_mode="CHANNEL_PACKED"
    im.pixels.foreach_set(arr.ravel());im.update();im.pack();return im
def image_tex(tree,im,vec,label):
    n=tree.nodes.new("ShaderNodeTexImage");n.label=label;n.image=im;n.extension="EXTEND";n.interpolation="Linear";link(tree,vec,n.inputs["Vector"]);return n
# Authored original route and court remain in the same place. Soft shoulders and damp moss bank.
mw,mh=(NX-1)*STEP//2,(NY-1)*STEP//2
u,v=np.meshgrid(X0+np.linspace(0,(NX-1)*STEP,mw,dtype=np.float32),Y0+np.linspace(0,(NY-1)*STEP,mh,dtype=np.float32))
pd,_=field(u,v,ROAD);bd,_=field(u,v,BRANCH);rd,rw=field(u,v,CREEK)
z=sample(bed,u,v);edge=3*np.sin(u*.047+v*.023)+2*np.cos(v*.062-u*.031)
road=np.maximum(smooth((54-pd+edge)/22),smooth((32-bd+edge*.55)/15))
# actual visible shore follows relief intersection, not an arbitrary bright ribbon
depth=np.clip(.47-z,0,.24)
wet=smooth((rw+32-rd+edge)/23)*smooth((.76-z)/.24)
# retain the authored court and woodland masks from the exact original RGBA source
orig=np.asarray(Image.open(original/"composition_mask.png").convert("RGBA").resize((mw,mh),Image.Resampling.BILINEAR),dtype=np.float32)/255
masks=np.stack((road,wet,orig[:,:,2],orig[:,:,3]),axis=-1)
maskimg=image_from_array("BWF03 terrain zones",masks)
depthimg=image_from_array("BWF03 creek depth from original relief",np.stack((depth/.24,depth/.24,depth/.24,np.ones_like(depth)),axis=-1))
terrain=bpy.data.objects["R1 ridge meadow and carved creek"]
tm=bpy.data.materials["PXT06 curated terrain PBR"];t=tm.node_tree
bs=next(n for n in t.nodes if n.bl_idname=="ShaderNodeBsdfPrincipled")
# use unscaled world coordinates, stable broad pigments; keep actual packed PBR sources at restrained contrast
geo=t.nodes.new("ShaderNodeNewGeometry");pos=geo.outputs["Position"]
macro=noise(t,pos,.21,1.6,.48).outputs["Fac"]
meso=noise(t,pos,1.55,2,.52).outputs["Fac"]
tone=mathnode(t,"ADD",mathnode(t,"MULTIPLY",macro,.78),mathnode(t,"MULTIPLY",meso,.22))
uv=t.nodes.new("ShaderNodeUVMap");uv.uv_map="Composition mask"
mask=image_tex(t,maskimg,uv.outputs["UV"],"BWF03 art-only zone masks")
sep=t.nodes.new("ShaderNodeSeparateColor");sep.mode="RGB";link(t,mask.outputs["Color"],sep.inputs[0])
existing=[n for n in t.nodes if n.bl_idname=="ShaderNodeHueSaturation" and n.inputs["Color"].is_linked]
def texture_for(key):
    for n in existing:
        tex=n.inputs["Color"].links[0].from_node
        im=getattr(tex,"image",None)
        if im and key in (im.name+" "+im.filepath).lower():return tex.outputs["Color"]
    raise RuntimeError("missing packed material source "+key)
palettes=[
 ("leafy_grass",[(.13,"6E9145"),(.54,"92AD56"),(.88,"B0C47A")],.12),
 ("forest_floor",[(.13,"41683E"),(.54,"648B46"),(.88,"8CA55A")],.14),
 ("grass_path_2",[(.12,"A88D65"),(.54,"C2AA7F"),(.88,"D0BA95")],.16),
 ("mossy_rock",[(.12,"52624A"),(.54,"788064"),(.88,"9D9B72")],.18),
 ("grassy_cobblestone",[(.13,"777A68"),(.54,"989988"),(.88,"B2B0A1")],.30)]
cols=[]
for name,stops,f in palettes:
    color=ramp(t,tone,stops,"BWF03 "+name)
    cols.append(mix(t,color,texture_for(name),f,"restrained source texture "+name))
grass,wood,path,bank,court=cols
col=mix(t,grass,wood,sep.outputs[2],"woodland broad tint")
col=mix(t,col,path,sep.outputs[0],"soft authored route")
col=mix(t,col,bank,sep.outputs[1],"damp creek edge")
col=mix(t,col,court,mask.outputs["Alpha"],"preserve courtyard")
link(t,col,bs.inputs["Base Color"])
for n in t.nodes:
    if n.bl_idname=="ShaderNodeNormalMap":n.inputs["Strength"].default_value=.17
if bs.inputs["Roughness"].is_linked:
    old=bs.inputs["Roughness"].links[0].from_socket
    link(t,mathnode(t,"ADD",.72,mathnode(t,"MULTIPLY",old,.19)),bs.inputs["Roughness"])
# Actual transmissive water, depth-driven color and gentle flow-normal variations.
water=bpy.data.objects["Jade creek water surface"]
wm=bpy.data.materials["jade creek"];wt=wm.node_tree
wb=next(n for n in wt.nodes if n.bl_idname=="ShaderNodeBsdfPrincipled")
uvl=water.data.uv_layers.get("BWF03 creek domain") or water.data.uv_layers.new(name="BWF03 creek domain")
for loop in water.data.loops:
    p=water.matrix_world@water.data.vertices[loop.vertex_index].co
    pu=W/2+25*(p.x+p.y);pv=H/2+13*(p.x-p.y)
    uvl.data[loop.index].uv=((pu-X0)/((NX-1)*STEP),1-(pv-Y0)/((NY-1)*STEP))
wn=wt.nodes.new("ShaderNodeUVMap");wn.uv_map=uvl.name
dtex=image_tex(wt,depthimg,wn.outputs["UV"],"depth from existing creek bed")
dc=ramp(wt,dtex.outputs["Color"],[(0,"A6C7A3"),(.43,"5FAD91"),(1,"297C72")],"shallow jade water")
link(wt,dc,wb.inputs["Base Color"])
wb.inputs["Roughness"].default_value=.19
wb.inputs["IOR"].default_value=1.333
for key in ("Transmission Weight","Transmission"):
    if key in wb.inputs:wb.inputs[key].default_value=.78;break
g=wt.nodes.new("ShaderNodeNewGeometry");p=g.outputs["Position"]
vscale=wt.nodes.new("ShaderNodeVectorMath");vscale.operation="MULTIPLY";vscale.inputs[1].default_value=(.62,1.75,1);link(wt,p,vscale.inputs[0])
flow=noise(wt,vscale.outputs["Vector"],2.6,2,.47)
bump=wt.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.23;bump.inputs["Distance"].default_value=.026
link(wt,flow.outputs["Fac"],bump.inputs["Height"]);link(wt,bump.outputs["Normal"],wb.inputs["Normal"])
# Group bamboo into asymmetric belts and foreground framing; no all-over scatter.
# Tuple: screen-domain u,v, desired height, variant index. All anchors clearance-checked.
candidates=[
 (105,170,4.6,0),(174,291,3.8,1),(380,178,4.7,0),(432,202,5.0,2),(482,167,4.3,0),(537,241,3.7,1),(576,207,4.5,2),(630,165,4.5,0),
 (1070,212,4.5,0),(1120,188,5.1,2),(1155,232,4.7,1),(1210,230,4.8,0),(1242,277,3.9,2),(1290,290,4.2,1),(1354,343,4.7,0),(1404,430,3.7,2),
 (87,833,4.4,0),(150,935,4.8,2),(125,880,4.0,1),(388,970,4.5,0),(440,951,4.3,2),(485,922,3.9,1),(522,906,4.7,0),
 (1285,880,4.1,1),(1335,852,4.7,2),(1382,896,4.8,0),(1410,972,4.6,1)]
def dist(u,v,pts):
    return tuple(float(x) for x in field(np.asarray(u),np.asarray(v),pts))
def clear(u,v,margin=0):
    pd,_=dist(u,v,ROAD);bd,_=dist(u,v,BRANCH);rd,rw=dist(u,v,CREEK)
    c=((u-COURT[0])/(COURT[2]+40))**2+((v-COURT[1])/(COURT[3]+35))**2
    return pd>68+margin and bd>43+margin and rd>rw+27+margin and c>1
def xyz(u,v):return ((u-W/2)/50+(v-H/2)/26,(u-W/2)/50-(v-H/2)/26,float(sample(bed,u,v))-.025)
groups=[[],[],[]];rejected=[];accepted=[]
for u,v,h,i in candidates:
    if clear(u,v,8) and all(math.hypot(u-a[0],v-a[1])>39 for a in accepted):
        groups[i].append((u,v,h));accepted.append((u,v,h,i))
    else:rejected.append((u,v,h,i))
assert len(accepted)>=17,(accepted,rejected)
rng=random.Random(20261219);gn=[]
for i,row in enumerate(rec["geometry_nodes"]):
    name=row["collection"];o=bpy.data.objects["BWF02_"+name]
    assert len(o.modifiers)==1 and o.modifiers[0].type=="NODES"
    mesh=bpy.data.meshes.new("BWF03 "+name+" authored grove anchors")
    mesh.from_pydata([xyz(u,v) for u,v,h in groups[i]],[],[]);mesh.update()
    scale=mesh.attributes.new("bwf_scale","FLOAT_VECTOR","POINT")
    rot=mesh.attributes.new("bwf_rotation","FLOAT_VECTOR","POINT")
    for j,(u,v,h) in enumerate(groups[i]):
        k=h/row["source_height"];scale.data[j].vector=(k,k,k);rot.data[j].vector=(0,0,rng.uniform(-.78,.78))
    o.data=mesh;gn.append({"collection":name,"anchors":groups[i]})
# Small groups of existing low vegetation along high/dry shoulder, not inside water or path.
models=[o for o in s.objects if o.type=="MESH" and o.name.startswith(("fern_02_","weed_plant_02_","shrub_02_")) and not o.hide_render]
assert models
shore=[]
for j,(u,v) in enumerate([(123,358),(320,250),(332,370),(359,480),(190,770),(336,820),(310,930),(360,990),(1080,270),(1235,325),(1350,792),(1270,932)]):
    if not clear(u,v,-10):continue
    source=models[j%len(models)];o=source.copy();o.data=source.data;o.name="BWF03 shore understory "+str(j);s.collection.objects.link(o)
    o.location=xyz(u,v);o.rotation_euler.z=rng.uniform(-math.pi,math.pi);o.scale=tuple(x*.85 for x in source.scale);shore.append([u,v])
# Gentle warmer-neutral sun, cool fill; preserve shadow direction and readable contrast.
s.view_settings.view_transform="AgX";s.view_settings.look="AgX - Medium High Contrast";s.view_settings.exposure=.55
bg=s.world.node_tree.nodes.get("Background")
if bg:bg.inputs["Strength"].default_value=.65;bg.inputs["Color"].default_value=(.82,.91,1,1)
sun=bpy.data.lights["warm late morning"];sun.energy=2.85;sun.color=(1,.96,.87);sun.angle=math.radians(7.5)
s.cycles.samples=64;s.cycles.use_denoising=True;s.cycles.adaptive_threshold=.025
s.render.threads_mode="FIXED";s.render.threads=4
assert camera()==rec["camera"]
bpy.context.view_layer.update()
bpy.ops.file.pack_all()
s.render.filepath=str(out/"BWF03_R01_candidate.png")
bpy.ops.wm.save_as_mainfile(filepath=str(out/"BWF03_R01_candidate.blend"))
bpy.ops.render.render(write_still=True)
before=Image.open(out/"BWF02_before_same_camera.png").convert("RGB")
after=Image.open(out/"BWF03_R01_candidate.png").convert("RGB")
assert before.size==after.size==(1280,720)
sheet=Image.new("RGB",(2560,720));sheet.paste(before,(0,0));sheet.paste(after,(1280,0));sheet.save(out/"BWF03_before_after_sheet.png")
assert sha(out/"BWF02_before_same_camera.png")==rec["files"]["BWF02_R01_candidate.png"]
receipt={"art_only":True,"physical_activation":False,"owner_visual_accepted":False,"blender":bpy.app.version_string,"source_artifact":17300367036,"source_blend_sha256":rec["files"]["BWF02_R01_candidate.blend"],"camera":camera(),"dimensions":[1280,720],"geometry_nodes":gn,"accepted_anchors":len(accepted),"rejected_anchors":rejected,"understory_anchors":shore,"terrain_geometry_changed":False,"route_centerlines_changed":False,"render_method":"Cycles; original packed textures + macro pigments; bed-derived water depth; GN authored clusters","files":{p.name:sha(p) for p in sorted(out.iterdir()) if p.is_file()}}
(out/"BWF03_receipt.json").write_text(json.dumps(receipt,indent=2))
print("BWF03_RENDER_RECEIPT",json.dumps(receipt),flush=True)
