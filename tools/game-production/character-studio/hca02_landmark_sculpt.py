"""HCA02 reference-constrained facial deformation on the exact packed R2.
Use manually annotated source -> intended target controls, compact RBF
deformation, editable shape keys. No runtime activation or MPFB re-download.
The candidate is not a hand-sculpt or a recovered JX3 model.
"""
import bpy, sys, math, hashlib, json
from pathlib import Path
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

baseline,out=map(lambda x:Path(x).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
design=json.loads(Path(__file__).with_name("hca01_face_landmarks.json").read_text())
source=design["source"]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
src=baseline/"F01_lookdev_R2.blend"
assert sha(src)==source["blend_sha256"]
assert Path(bpy.data.filepath).resolve()==src
assert sha(baseline/"front_without_hair_material.png")==source["front_sha256"]
assert sha(baseline/"profile_clay.png")==source["profile_sha256"]
scene=bpy.context.scene
meshes=[o for o in scene.objects if o.type=="MESH"]
body=next(o for o in meshes if len(o.data.vertices)==19158 and o.data.shape_keys)
def part(suffix):
    matches=[o for o in meshes if o.name.split(".")[-1]==suffix]
    assert len(matches)==1,(suffix,[o.name for o in meshes])
    return matches[0]
eye,brow,lash,hair=[part(s) for s in ("high-poly","eyebrow001","eyelashes01","long01")]
def topo():
    return hashlib.sha256(json.dumps([list(p.vertices) for p in body.data.polygons],separators=(",",":")).encode()).hexdigest()
def uv_hash():
    h=hashlib.sha256()
    for layer in body.data.uv_layers:
        h.update(layer.name.encode())
        for uv in layer.data:h.update(("%0.9f,%0.9f;"%tuple(uv.uv)).encode())
    return h.hexdigest()
assert topo()==source["topology_sha256"]
uv0=uv_hash()
cam=scene.camera
assert cam.data.type=="ORTHO"
scale=float(cam.data.ortho_scale)
target=cam.location.copy()+Vector((0,1,0))
right=cam.rotation_euler.to_matrix()@Vector((1,0,0))
up=cam.rotation_euler.to_matrix()@Vector((0,1,0))
assert right.dot(Vector((1,0,0)))>.999 and up.dot(Vector((0,0,1)))>.999
assert (scene.render.resolution_x,scene.render.resolution_y)==(640,640)
ppu=640/scale
def pixels(p):
    d=p-target
    return np.array([320+d.dot(right)*ppu,320-d.dot(up)*ppu])
def profile_pixels(p):
    d=p-target
    return np.array([320+d.y*ppu,320-d.z*ppu])
# Compact Wendland C2 radial basis: solve from explicit displacement controls.
# The radius is local; zero anchors prevent broad changes elsewhere.
def kernel(d,r):
    q=np.maximum(0.,1.-d/r)
    return q**4*(4*d/r+1)
def fit(region):
    xy=np.asarray([p[1] for p in region["controls"]],dtype=float)
    dst=np.asarray([p[2] for p in region["controls"]],dtype=float)
    radius=float(region["radius"])
    mat=kernel(np.linalg.norm(xy[:,None]-xy[None,:],axis=2),radius)
    coef=np.linalg.solve(mat+np.eye(len(xy))*.0001,dst-xy)
    residual=np.max(np.linalg.norm(mat@coef-(dst-xy),axis=1))
    return xy,coef,radius,float(residual)
fields={r["id"]:fit(r) for r in design["regions"]}
profiles={r["id"]:fit(r) for r in design["profile_regions"]}
def field(p,fs):
    res=np.zeros(2)
    for xy,coef,radius,_ in fs:
        res+=kernel(np.linalg.norm(xy-p,axis=1),radius)@coef
    return res
def smooth(a,b,t):
    t=max(0.,min(1.,(t-a)/(b-a)))
    return t*t*(3-2*t)
def current_points(obj):
    mods=[(m,m.show_viewport) for m in obj.modifiers]
    for m,_ in mods:m.show_viewport=False
    bpy.context.view_layer.update()
    ev=obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    assert len(ev.data.vertices)==len(obj.data.vertices),obj.name
    pts=[ev.matrix_world@v.co for v in ev.data.vertices]
    for m,v in mods:m.show_viewport=v
    bpy.context.view_layer.update()
    return pts
# Build anterior visibility surface from the evaluated original mesh.
# Surface-depth attenuation protects the back of the skull, inner mouth,
# helper geometry and hidden portions of the eyeball region.
bpy.context.view_layer.update()
ev=body.evaluated_get(bpy.context.evaluated_depsgraph_get())
bvh=BVHTree.FromPolygons([ev.matrix_world@v.co for v in ev.data.vertices],
                         [list(f.vertices) for f in ev.data.polygons])
pts=current_points(body)
def visible_weight(p):
    hit,normal,idx,dist=bvh.ray_cast(Vector((p.x,target.y-1,p.z)),Vector((0,1,0)),2.)
    if hit is None:
        return 1.-smooth(target.y-.025,target.y+.045,p.y)
    depth=max(0.,p.y-hit.y)
    return 1.-smooth(.007,.045,depth)
# Preserve existing keys, add a new reversible displacement relative to Basis.
def apply_key(obj,name,deltas):
    assert len(deltas)==len(obj.data.vertices)
    if obj.data.shape_keys is None:obj.shape_key_add(name="Basis",from_mix=False)
    basis=obj.data.shape_keys.key_blocks[0]
    assert obj.data.shape_keys.use_relative
    key=obj.shape_key_add(name=name,from_mix=False)
    key.relative_key=basis
    inv=obj.matrix_world.to_3x3().inverted()
    changed=0;maxd=0.
    for i,d in enumerate(deltas):
        if d.length>1e-7:
            key.data[i].co=basis.data[i].co+inv@d
            changed+=1;maxd=max(maxd,d.length)
        else:key.data[i].co=basis.data[i].co
    key.value=1.
    return {"object":obj.name,"key":key.name,"vertices_changed":changed,"max_world_displacement_m":maxd}
receipt={"status":"PENDING_VISUAL","candidate":design["candidate"],"source":source,"uv_sha256":uv0,"master_approved":False,"runtime_activation":False,
         "method":"manual pixel correspondences + compact RBF, anterior surface mask, rigid eye translation, independent editable corrective keys",
         "control_residual_px":{k:f[-1] for k,f in {**fields,**profiles}.items()},"keys":[],"renders":[]}
def save():
    (out/"receipt.json").write_text(json.dumps(receipt,indent=2))
save()
def body_delta(p):
    q=pixels(p);w=visible_weight(p)
    a=field(q,fields.values())*w
    # The profile defines depth only, leaving height under the front constraints.
    # Attenuate across face width to protect ears and side skull.
    b=field(profile_pixels(p),profiles.values())[0]
    lateral=1.-smooth(32,115,abs(q[0]-320))
    depth=b*w*lateral
    d=np.array([a[0],depth,-a[1]])/ppu
    max_world=design["displacement_cap_px"]/ppu
    norm=np.linalg.norm(d)
    if norm>max_world:d*=max_world/norm
    return Vector(d)
receipt["keys"].append(apply_key(body,"HCA02 | measured face primary forms",[body_delta(p) for p in pts]))
# Lashes and eyebrows follow the same orbital field. Move the eyeballs
# rigidly, never stretch the sphere by the face's local RBF.
orbital=[fields["eye_L"],fields["eye_R"]]
for o in (brow,lash):
    pp=current_points(o);d=[]
    for p in pp:
        a=field(pixels(p),orbital)
        d.append(Vector((a[0]/ppu,0,-a[1]/ppu)))
    receipt["keys"].append(apply_key(o,"HCA02 | orbital follow",d))
pp=current_points(eye)
mid=(min(p.x for p in pp)+max(p.x for p in pp))/2
d=[]
for p in pp:
    a=design["eye_rigid_pixel_delta"]["left" if p.x<mid else "right"]
    d.append(Vector((a[0]/ppu,0,-a[1]/ppu)))
receipt["keys"].append(apply_key(eye,"HCA02 | rigid globe translation",d))
assert topo()==source["topology_sha256"] and uv_hash()==uv0
# Store controls and nearest projected native vertices for reproducibility.
# This is a coordinate diagnostic, NOT an image/beauty score.
diagnostics=[]
newpts=current_points(body)
for reg in design["regions"]:
    for label,a,b in reg["controls"]:
        if "anchor" in label:continue
        a=np.array(a);b=np.array(b)
        idx=min(range(len(pts)),key=lambda i:float(np.linalg.norm(pixels(pts[i])-a))+(1-visible_weight(pts[i]))*30)
        diagnostics.append({"region":reg["id"],"label":label,"vertex":idx,"source_control":a.tolist(),"target_control":b.tolist(),"native_vertex_before":pixels(pts[idx]).tolist(),"native_vertex_after":pixels(newpts[idx]).tolist()})
receipt["control_correspondence_diagnostic"]=diagnostics
save()
# Exact comparable camera/lighting; keep hair hidden in primary anatomy
# review. Hair-on renders are additional context, not a substitute for clay.
lights=[(o,o.location.copy()-target) for o in scene.objects if o.type=="LIGHT"]
def aim(o,p):o.rotation_euler=(p-o.location).to_track_quat("-Z","Y").to_euler()
body_mats=list(body.data.materials);eye_mats=list(eye.data.materials)
clay=bpy.data.materials.new("HCA02 neutral geometry");clay.use_nodes=True
bs=clay.node_tree.nodes.get("Principled BSDF")
bs.inputs["Base Color"].default_value=(.34,.34,.34,1)
bs.inputs["Roughness"].default_value=.7
def shot(name,angle,mode,hair_on):
    a=math.radians(angle)
    def rot(v):return Vector((math.cos(a)*v.x-math.sin(a)*v.y,math.sin(a)*v.x+math.cos(a)*v.y,v.z))
    cam.location=target+rot(Vector((0,-1,0)));aim(cam,target);cam.data.ortho_scale=scale
    for o,v in lights:o.location=target+rot(v);aim(o,target)
    is_clay=mode=="clay"
    for i,m in enumerate(body_mats):body.data.materials[i]=clay if is_clay else m
    for i,m in enumerate(eye_mats):eye.data.materials[i]=clay if is_clay else m
    hair.hide_render=is_clay or not hair_on
    brow.hide_render=is_clay;lash.hide_render=is_clay
    f=out/(name+".png");scene.render.filepath=str(f)
    bpy.ops.render.render(write_still=True)
    assert f.stat().st_size>1000
    receipt["renders"].append({"file":f.name,"sha256":sha(f)});save()
for name,angle,mode,hair_on in [
    ("front_without_hair_material",0,"material",False),
    ("profile_without_hair_material",90,"material",False),
    ("front_clay",0,"clay",False),
    ("profile_clay",90,"clay",False),
    ("threequarter_clay",45,"clay",False),
    ("front_material",0,"material",True),
    ("threequarter_material",45,"material",True)]:
    shot(name,angle,mode,hair_on)
for i,m in enumerate(body_mats):body.data.materials[i]=m
for i,m in enumerate(eye_mats):eye.data.materials[i]=m
hair.hide_render=False;brow.hide_render=False;lash.hide_render=False
cam.location=target+Vector((0,-1,0));aim(cam,target);cam.data.ortho_scale=scale
for o,v in lights:o.location=target+v;aim(o,target)
assert topo()==source["topology_sha256"] and uv_hash()==uv0
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version=0
blend=out/"HCA02_F01_landmark_sculpt.blend"
bpy.ops.wm.save_as_mainfile(filepath=str(blend))
receipt["blend_sha256"]=sha(blend);receipt["status"]="RENDERED_PENDING_VISUAL";save()
