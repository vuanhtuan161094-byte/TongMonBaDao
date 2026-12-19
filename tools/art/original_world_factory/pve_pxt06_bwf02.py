"""BWF02: recover exact PXT06/PXT07 scene; art-only Geometry Nodes pilot.
Original source archives are immutable. No game scene, collider or activation writes.
"""
import sys, math, random, json, hashlib
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pve_pxt06_layout import W,H,sample
src,ag,out,baseline=map(lambda s:Path(s).resolve(),sys.argv[sys.argv.index("--")+1:])
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with open(p,"rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
old=json.loads((src/"scene_receipt.json").read_text())
asset=json.loads((ag/"receipt.json").read_text())
assert sha(src/"terrain.blend")==old["blend_sha256"]=="448440e82c11186b58c2febc75d0834be3d081feecc0256ab34e42847153a429"
assert sha(ag/"studio.blend")==asset["blend_sha256"]=="4cdf327a2a00469e7cc90b4e311d93b9e80bae5d3a71c3ac64a81b36c4925860"
assert asset["source_blend_sha256"]==old["blend_sha256"]
assert old["art_only"] and asset["art_only"] and not old["physical_activation"] and not asset["physical_activation"]
bpy.ops.wm.open_mainfile(filepath=str(src/"terrain.blend"))
s=bpy.context.scene
cam=s.camera
assert cam and cam.data.type=="ORTHO"
original_camera={"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=32
s.cycles.use_denoising=True;s.cycles.use_adaptive_sampling=True
s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB"
s.render.threads_mode="FIXED";s.render.threads=4
def render(name):
    s.render.filepath=str(out/name)
    bpy.ops.render.render(write_still=True)
render("PXT06_before_same_camera.png")
bed=np.load(src/"relief.npz")["bed"]
def xyz(u,v):
    return ((u-W/2)/50+(v-H/2)/26,(u-W/2)/50-(v-H/2)/26,float(sample(bed,u,v))-.025)
groves=[(105,170,4.6),(174,291,3.8),(380,178,4.3),(456,211,4.8),(537,241,3.7),(630,165,4.5),(1070,212,4.1),(1155,232,4.7),(1242,277,3.9),(1354,343,4.7),(1404,430,3.7),(87,833,4.4),(150,935,4.6),(440,951,3.8),(522,906,4.3),(1335,852,4.3),(1410,972,4.6)]
# Replace only the old grove silhouettes, preserving their authored habitat anchors.
culms=bpy.data.objects.get("R1 bamboo culms, joints and curved branches")
assert culms is not None
culms.hide_render=True
leaves=[o for o in s.objects if o.name.startswith("shrub_04_")]
assert len(leaves)==357,len(leaves)
for o in leaves:o.hide_render=True
rocks=[o for o in s.objects if o.name.startswith("rock_moss_set_01_")]
assert len(rocks)==23,len(rocks)
keep={0,3,7,11,14,16,18,20,22}
for o in rocks:
    i=int(o.name.rsplit("_",1)[1])
    if i not in keep:o.hide_render=True
    else:o.scale*=.67 if i<15 else .83
# Import only verified existing PXT07 bamboo collections, not the studio floor.
names=("AG03_BAMBOO_FULL","AG03_BAMBOO_YOUNG","AG03_BAMBOO_LEAN")
with bpy.data.libraries.load(str(ag/"studio.blend"),link=False) as (available,loaded):
    assert all(n in available.collections for n in names)
    # Blender replaces requested list entries with datablocks on library exit.
    loaded.collections=list(names)
rng=random.Random(19012026);groups=[[],[],[]]
for i,(u,v,height) in enumerate(groves):
    groups[[0,1,2,0,2,1,0,2,1,0,1,2,0,1,2,0,1][i]].append((xyz(u,v),height,rng.uniform(-.55,.55)))
receipts=[]
for name,col,items in zip(names,loaded.collections,groups):
    assert isinstance(name,str) and col is not None,(name,col)
    meta=next(x for x in asset["assets"] if x["collection"]==name)
    origin=Vector(meta["origin"]);col.instance_offset=origin
    # Imported collection remains unlinked from scene; only GN instances draw it.
    verts=[o.matrix_world@Vector(v) for o in col.all_objects if o.type=="MESH" for v in o.bound_box]
    assert verts,name
    height=max(v.z for v in verts)-min(v.z for v in verts)
    assert height>.1
    mesh=bpy.data.meshes.new(name+"_authored_anchors");mesh.from_pydata([x[0] for x in items],[],[]);mesh.update()
    scale=mesh.attributes.new("bwf_scale","FLOAT_VECTOR","POINT")
    rot=mesh.attributes.new("bwf_rotation","FLOAT_VECTOR","POINT")
    for i,(_,target,angle) in enumerate(items):
        k=target/height;scale.data[i].vector=(k,k,k);rot.data[i].vector=(0,0,angle)
    obj=bpy.data.objects.new("BWF02_"+name,mesh);s.collection.objects.link(obj)
    ng=bpy.data.node_groups.new("BWF02 "+name,"GeometryNodeTree")
    ng.interface.new_socket(name="Geometry",in_out="INPUT",socket_type="NodeSocketGeometry")
    ng.interface.new_socket(name="Geometry",in_out="OUTPUT",socket_type="NodeSocketGeometry")
    n=ng.nodes;l=ng.links
    inp=n.new("NodeGroupInput");outp=n.new("NodeGroupOutput")
    points=n.new("GeometryNodeMeshToPoints");points.mode="VERTICES"
    ci=n.new("GeometryNodeCollectionInfo");ci.inputs["Collection"].default_value=col
    ci.inputs["Separate Children"].default_value=False
    inst=n.new("GeometryNodeInstanceOnPoints")
    for key,socket in [("bwf_scale","Scale"),("bwf_rotation","Rotation")]:
        at=n.new("GeometryNodeInputNamedAttribute");at.data_type="FLOAT_VECTOR";at.inputs["Name"].default_value=key
        if socket=="Rotation":
            e=n.new("FunctionNodeEulerToRotation");l.new(at.outputs["Attribute"],e.inputs[0]);l.new(e.outputs[0],inst.inputs[socket])
        else:l.new(at.outputs["Attribute"],inst.inputs[socket])
    l.new(inp.outputs["Geometry"],points.inputs["Mesh"]);l.new(points.outputs["Points"],inst.inputs["Points"])
    l.new(ci.outputs["Instances"],inst.inputs["Instance"]);l.new(inst.outputs["Instances"],outp.inputs["Geometry"])
    obj.modifiers.new("BWF02 collection scatter","NODES").node_group=ng
    receipts.append({"collection":name,"anchors":len(items),"source_height":height,"origin":list(origin)})
# Improve material color while preserving authored road/shore/court masks.
mat=bpy.data.materials["PXT06 curated terrain PBR"]
for node in mat.node_tree.nodes:
    if node.bl_idname!="ShaderNodeHueSaturation" or not node.inputs["Color"].is_linked:continue
    tex=node.inputs["Color"].links[0].from_node
    ident=str(getattr(getattr(tex,"image",None),"filepath","")).lower()
    if "leafy_grass" in ident or "forest_floor" in ident:
        node.inputs["Saturation"].default_value=1.15
        node.inputs["Value"].default_value=1.08
    elif "grass_path" in ident:node.inputs["Saturation"].default_value=.95
for node in mat.node_tree.nodes:
    if node.bl_idname=="ShaderNodeNormalMap":node.inputs["Strength"].default_value=.38
s.view_settings.exposure=.26
if s.world and s.world.use_nodes:
    bg=s.world.node_tree.nodes.get("Background")
    if bg:bg.inputs["Strength"].default_value=.78;bg.inputs["Color"].default_value=(.82,.89,1,1)
sun=bpy.data.lights.get("warm late morning")
if sun:sun.energy=2.6;sun.color=(1,.96,.86);sun.angle=math.radians(11)
assert original_camera=={"location":list(cam.location),"rotation":list(cam.rotation_euler),"ortho_scale":cam.data.ortho_scale}
bpy.context.view_layer.update()
bpy.ops.file.pack_all()
s.render.filepath=str(out/"BWF02_R01_candidate.png")
bpy.ops.wm.save_as_mainfile(filepath=str(out/"BWF02_R01_candidate.blend"))
render("BWF02_R01_candidate.png")
# Current Godot images are separate source references, not claimed as identical layout/zoom.
import shutil
for n in ("R01_full.png","R01_detail.png"):
    shutil.copyfile(baseline/"realm_landscapes"/n,out/("CI593_"+n))
record={"art_only":True,"physical_activation":False,"owner_visual_accepted":False,"blender":bpy.app.version_string,"source_blend":old["blend_sha256"],"vegetation_blend":asset["blend_sha256"],"geometry_nodes":receipts,"replaced_old_leaf_instances":len(leaves),"rocks_before":len(rocks),"rocks_retained":len(keep),"camera":original_camera,"dimensions":[1280,720],"comparison":"exact same PXT06 camera before/after; CI593 separate Godot layout and zoom; not integrated runtime","files":{p.name:sha(p) for p in sorted(out.iterdir()) if p.is_file()}}
(out/"BWF02_receipt.json").write_text(json.dumps(record,indent=2))
print("BWF02_RENDER_RECEIPT",json.dumps(record),flush=True)
