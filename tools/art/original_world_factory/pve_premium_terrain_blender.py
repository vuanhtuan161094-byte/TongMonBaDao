"""Bake the exact authored classic open field with original 25:13 camera. Art only."""
import sys,json,math,hashlib
from pathlib import Path
import bpy
import numpy as np
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
out=Path(sys.argv[sys.argv.index("--")+1]).resolve()
rec=json.loads((out/"placement.json").read_text())
assert rec["authority"]=="art_study_only" and not rec["physical_activation"]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(out/"relief.npz")==rec["relief_sha256"] and sha(out/"pigment.png")==rec["pigment_sha256"]
W,H=rec["dimensions"];X0,Y0,STEP,NX,NY=rec["grid"]
data=np.load(out/"relief.npz")
realm=int(rec["map_id"][-2:])
z=data["bed"] if realm==3 else data["top"]
assert z.shape==(NY,NX) and np.isfinite(z).all()
bpy.ops.wm.read_factory_settings(use_empty=True)
vertices=[]
for j in range(NY):
    for i in range(NX):
        u=X0+i*STEP-W/2;v=Y0+j*STEP-H/2
        vertices.append((u/50+v/26,u/50-v/26,float(z[j,i])))
faces=[]
for j in range(NY-1):
    for i in range(NX-1):
        a=j*NX+i;b=a+1;c=a+NX;d=c+1
        faces.extend([(a,c,b),(b,c,d)])
me=bpy.data.meshes.new("PXT editable terrain relief");me.from_pydata(vertices,[],faces);me.update()
obj=bpy.data.objects.new("Premium terrain - art only",me);bpy.context.collection.objects.link(obj)
assert len(me.vertices)==NX*NY and len(me.polygons)==2*(NX-1)*(NY-1)
assert all(f.normal.z>0 for f in me.polygons)
uv=me.uv_layers.new(name="PXT original pigment UV")
for loop in me.loops:
    j,i=divmod(loop.vertex_index,NX)
    uv.data[loop.index].uv=(i/(NX-1),1-j/(NY-1))
for f in me.polygons:f.use_smooth=True
m=bpy.data.materials.new("Original terrain pigment + world-space stone microdetail");m.use_nodes=True
me.materials.append(m);n=m.node_tree.nodes;l=m.node_tree.links;n.clear()
tex=n.new("ShaderNodeTexImage");tex.image=bpy.data.images.load(str(out/"pigment.png"));tex.image.pack()
coord=n.new("ShaderNodeTexCoord");l.new(coord.outputs["UV"],tex.inputs["Vector"])
geo=n.new("ShaderNodeNewGeometry")
dot=n.new("ShaderNodeVectorMath");dot.operation="DOT_PRODUCT";dot.inputs[1].default_value=(0,0,1);l.new(geo.outputs["Normal"],dot.inputs[0])
slope=n.new("ShaderNodeMapRange");slope.inputs["From Min"].default_value=.40;slope.inputs["From Max"].default_value=.88;slope.inputs["To Min"].default_value=.65;slope.inputs["To Max"].default_value=.02;l.new(dot.outputs["Value"],slope.inputs["Value"])
noise=n.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=7.0;noise.inputs["Detail"].default_value=4.0;noise.inputs["Roughness"].default_value=.72;l.new(coord.outputs["Object"],noise.inputs["Vector"])
ramp=n.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].position=.15;ramp.color_ramp.elements[0].color=(.64,.70,.64,1);ramp.color_ramp.elements[1].position=.87;ramp.color_ramp.elements[1].color=(1.16,1.16,1.12,1);l.new(noise.outputs["Fac"],ramp.inputs["Fac"])
mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";l.new(slope.outputs["Result"],mix.inputs[0]);l.new(tex.outputs["Color"],mix.inputs[1]);l.new(ramp.outputs["Color"],mix.inputs[2])
diff=n.new("ShaderNodeBsdfDiffuse");diff.inputs["Roughness"].default_value=.68;l.new(mix.outputs[0],diff.inputs["Color"])
bump=n.new("ShaderNodeBump");bump.inputs["Distance"].default_value=.055;l.new(slope.outputs["Result"],bump.inputs["Strength"]);l.new(noise.outputs["Fac"],bump.inputs["Height"]);l.new(bump.outputs["Normal"],diff.inputs["Normal"])
emit=n.new("ShaderNodeEmission");emit.inputs["Strength"].default_value=.75;l.new(mix.outputs[0],emit.inputs["Color"])
shader=n.new("ShaderNodeMixShader");shader.inputs[0].default_value=.12;l.new(diff.outputs[0],shader.inputs[1]);l.new(emit.outputs[0],shader.inputs[2]);outnode=n.new("ShaderNodeOutputMaterial");l.new(shader.outputs[0],outnode.inputs["Surface"])
# Additional original editable scene geometry, static-baked into the terrain chunks.
sys.path.insert(0,str(Path(__file__).resolve().parent))
import pve_premium_terrain_landmarks as landscape
receipt=landscape.decorate(rec,data,tex.image)
s=bpy.context.scene;s.render.engine="CYCLES";s.cycles.device="CPU";s.cycles.samples=28;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.035;s.cycles.max_bounces=4;s.cycles.use_denoising=False
s.render.threads_mode="FIXED";s.render.threads=2;s.render.resolution_x=W*rec["bake_scale"];s.render.resolution_y=H*rec["bake_scale"];s.render.resolution_percentage=100
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGB";s.render.film_transparent=False
s.view_settings.view_transform="Standard";s.view_settings.exposure=.12
s.world=bpy.data.worlds.new("Soft sky");s.world.use_nodes=True;s.world.node_tree.nodes["Background"].inputs["Color"].default_value=(.83,.89,.93,1);s.world.node_tree.nodes["Background"].inputs["Strength"].default_value=.42
light=bpy.data.lights.new("Soft directional daylight","SUN");light.energy=2.12;light.angle=math.radians(7);light.color=(1,.95,.86)
lamp=bpy.data.objects.new("Soft directional daylight",light);s.collection.objects.link(lamp);lamp.rotation_euler=(-Vector((-.61,-.31,.733))).to_track_quat("-Z","Y").to_euler()
el=math.asin(26/50);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
camdata=bpy.data.cameras.new("25:13 orthographic");camdata.type="ORTHO";camdata.ortho_scale=W*2/(50*math.sqrt(2));camdata.clip_end=300
cam=bpy.data.objects.new("25:13 orthographic",camdata);s.collection.objects.link(cam);cam.location=60*direction;cam.rotation_euler=(-direction).to_track_quat("-Z","Y").to_euler();s.camera=cam;bpy.context.view_layer.update()
def screen(p):
    q=world_to_camera_view(s,cam,Vector(p));return (q.x*W,(1-q.y)*H)
o=screen((0,0,0));a=screen((1,0,0));b=screen((0,-1,0))
assert all(abs(o[i]-(W/2,H/2)[i])<.015 for i in range(2)),o
assert all(abs(q[i]-o[i]-t[i])<.015 for q,t in [(a,(25,13)),(b,(-25,13))] for i in range(2)),(o,a,b)
s.render.filepath=str(out/"terrain.png");bpy.ops.wm.save_as_mainfile(filepath=str(out/"terrain.blend"));bpy.ops.render.render(write_still=True)
receipt.update(terrain_sha256=sha(out/"terrain.png"),blend_sha256=sha(out/"terrain.blend"))
(out/"landmark_receipt.json").write_text(json.dumps(receipt,indent=2))
print("PXT_BLENDER",len(vertices),len(faces),sha(out/"terrain.png"),json.dumps(receipt),flush=True)
