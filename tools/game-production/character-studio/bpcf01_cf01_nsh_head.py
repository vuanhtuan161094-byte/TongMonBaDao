"""CF01: render exact published NetEase research head, not a new body or production master."""
import bpy, pathlib, sys, json, math, hashlib
from mathutils import Vector
src,out=map(pathlib.Path,sys.argv[sys.argv.index("--")+1:]);out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
# Read original OBJ indices, preserving group and UV corner correspondences.
def load(path):
 v=[];uv=[];groups={};g="default"
 for l in path.read_text().splitlines():
  a=l.split()
  if not a:continue
  if a[0]=="v":v.append(tuple(map(float,a[1:4])))
  elif a[0]=="vt":uv.append(tuple(map(float,a[1:3])))
  elif a[0]=="g":g=a[1]
  elif a[0]=="f":groups.setdefault(g,[]).append([tuple(int(n)-1 for n in x.split("/")[:2]) for x in a[1:]])
 return v,uv,groups
v,uv,g=load(src/"nsh_std.obj");v2,uv2,g2=load(src/"nsh_bfm_face.obj")
face=g["face_face"];other=next(iter(g2.values()))
assert len(v)==8520 and sum(map(len,g.values()))==16020 and len(face)==len(other)==11482
assert all(uv[x[1]]==uv2[y[1]] for a,b in zip(face,other) for x,y in zip(a,b))
# Rigid axis change only (Y up, +Z forward -> Z up, -Y forward); preserve proportions.
coords=[(x,-z,y-150.0) for x,y,z in v]
def mat(name,color,rough=.65):
 m=bpy.data.materials.new(name);m.use_nodes=True;bs=m.node_tree.nodes.get("Principled BSDF");bs.inputs["Base Color"].default_value=(*color,1);bs.inputs["Roughness"].default_value=rough;return m
clay=mat("Neutral study",(.57,.57,.57));textured=mat("Publisher face texture",(.57,.57,.57))
im=bpy.data.images.load(str(src/"nsh_bfm_face.png"),check_existing=True);n=textured.node_tree.nodes.new("ShaderNodeTexImage");n.image=im;textured.node_tree.links.new(n.outputs["Color"],textured.node_tree.nodes.get("Principled BSDF").inputs["Base Color"])
objects={}
for name,faces in g.items():
 used=sorted({i for f in faces for i,u in f});remap={i:j for j,i in enumerate(used)}
 mesh=bpy.data.meshes.new(name);mesh.from_pydata([coords[i] for i in used],[],[[remap[i] for i,u in f] for f in faces]);mesh.update()
 layer=mesh.uv_layers.new(name="Source UV")
 for poly,f in zip(mesh.polygons,faces):
  poly.use_smooth=True
  for k,(_,u) in zip(poly.loop_indices,f):layer.data[k].uv=uv[u]
 o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o);mesh.materials.append(clay);objects[name]=o
sc=bpy.context.scene;sc.render.engine="CYCLES";sc.cycles.device="CPU";sc.cycles.samples=24;sc.cycles.use_denoising=True
sc.render.resolution_x=768;sc.render.resolution_y=768;sc.render.resolution_percentage=100;sc.render.image_settings.file_format="PNG"
sc.world=bpy.data.worlds.new("Reference studio");sc.world.use_nodes=True;sc.world.node_tree.nodes["Background"].inputs[0].default_value=(.12,.15,.19,1);sc.world.node_tree.nodes["Background"].inputs[1].default_value=.5
pts=[Vector(x) for x in coords];lo=Vector([min(p[i] for p in pts) for i in range(3)]);hi=Vector([max(p[i] for p in pts) for i in range(3)]);c=(lo+hi)/2;h=hi.z-lo.z
def aim(o):o.rotation_euler=(c-o.location).to_track_quat("-Z","Y").to_euler()
bpy.ops.object.camera_add(location=c+Vector((0,-4,.05))*h);cam=bpy.context.object;cam.data.type="ORTHO";cam.data.ortho_scale=h*1.20;cam.data.clip_end=500;aim(cam);sc.camera=cam
for pos,power in [((2,-3,3),220),((-3,-2,1),100),((1,2,3),180)]:
 bpy.ops.object.light_add(type="AREA",location=c+Vector(pos)*h);o=bpy.context.object;o.data.energy=power*h*h;o.data.size=h*2.2;aim(o)
r={"scope":"published NetEase Fuxi research head; reference only; no body, hair, bones, skin weights or motion","vertices":len(v),"triangles":sum(map(len,g.values())),"face_uv_corners_exact":34446,"source_texture_size":list(im.size),"files":[]}
for name,angle,tex in [("CF01_Head_Front",0,False),("CF01_Head_ThreeQuarter",35,False),("CF01_Head_Profile",90,False),("CF01_Head_Texture",25,True)]:
 a=math.radians(angle);cam.location=c+Vector((4*math.sin(a),-4*math.cos(a),.05))*h;aim(cam)
 objects["face_face"].data.materials[0]=textured if tex else clay
 # Eye/lash/teeth materials not supplied by research repo. Keep them neutral, not fabricated.
 sc.render.filepath=str(out/(name+".png"));bpy.ops.render.render(write_still=True)
 r["files"].append({"name":name+".png","sha256":hashlib.sha256((out/(name+".png")).read_bytes()).hexdigest()})
(out/"receipt.json").write_text(json.dumps(r,indent=2))
