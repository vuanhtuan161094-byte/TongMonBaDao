"""ART09 controlled material and render calibration on an unchanged source .blend.
No asset generator, external geometry, or replacement compositor."""
import bpy, numpy as np, math, hashlib, json, pathlib, sys, time
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view
args=sys.argv[sys.argv.index("--")+1:]
src=pathlib.Path(args[0]).resolve();out=pathlib.Path(args[1]).resolve();mode=args[2]
out.mkdir(parents=True,exist_ok=True)
expected="c168c044bcf252ddab4741d0e7e427bb20dba27520323b85aa297b8d0ca0a4f7"
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(src)==expected
assert mode in ("A","B","C","D")
bpy.ops.wm.open_mainfile(filepath=str(src))
s=bpy.context.scene;c=s.camera
assert c and c.data.type=="ORTHO"
N=s.render.resolution_x
assert N==s.render.resolution_y and s.render.resolution_percentage==100
def screen(p):
    v=world_to_camera_view(s,c,Vector(p));return np.array((v.x*N,(1-v.y)*N))
a=screen((0,0,0));p=screen((1,0,0))-a;q=screen((0,-1,0))-a
assert np.max(np.abs(np.array([p,q])/2-np.array([[25,13],[-25,13]])))<.015
assert s.render.engine=="CYCLES"
s.render.threads_mode="FIXED";s.render.threads=2
s.render.image_settings.file_format="PNG";s.render.image_settings.color_mode="RGBA";s.render.film_transparent=True
s.cycles.seed=19
meshes=[o for o in s.objects if o.type=="MESH" and not o.hide_render]
def geometry():
    bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();vs=[];fs=[];digest=hashlib.sha256()
    for o in sorted(meshes,key=lambda o:o.name):
        e=o.evaluated_get(dg);m=e.to_mesh()
        try:
            off=len(vs);v=[tuple(e.matrix_world@x.co) for x in m.vertices];f=[tuple(off+i for i in z.vertices) for z in m.polygons]
            vs.extend(v);fs.extend(f);digest.update(np.asarray(v,dtype=np.float32).tobytes())
            for z in f:digest.update(np.asarray([len(z),*z],dtype=np.int32).tobytes())
        finally:e.to_mesh_clear()
    return digest.hexdigest(),vs,fs
geom,vs,fs=geometry()
original={"samples":s.cycles.samples,"denoise":s.cycles.use_denoising,"threshold":s.cycles.adaptive_threshold,"view":s.view_settings.view_transform,"look":s.view_settings.look,"exposure":s.view_settings.exposure}
if mode!="A":
    s.cycles.samples=128;s.cycles.use_denoising=True;s.cycles.adaptive_threshold=.012
    s.cycles.denoiser="OPENIMAGEDENOISE"
if mode in ("C","D"):
    # Soft hand-painted color treatment: modify existing Principled inputs, retain all maps.
    s.view_settings.exposure=.18
    bg=s.world.node_tree.nodes.get("Background")
    bg.inputs["Strength"].default_value=.86
    bg.inputs["Color"].default_value=(.88,.93,1,1)
    for ob in s.objects:
        if ob.type=="LIGHT":
            key=ob.name.split(".")[0]
            if key=="Key":ob.data.energy*=1.04;ob.data.color=(1,.92,.82);ob.data.size*=1.12
            if key=="Fill":ob.data.energy*=1.28;ob.data.color=(.82,.91,1)
            if key=="Rim":ob.data.energy*=.85
    for mat in bpy.data.materials:
        if not mat.use_nodes:continue
        nt=mat.node_tree
        for bs in list(nt.nodes):
            if bs.type!="BSDF_PRINCIPLED":continue
            base=bs.inputs["Base Color"];rough=bs.inputs["Roughness"];metal=bs.inputs["Metallic"]
            if not rough.is_linked:rough.default_value=max(.52,rough.default_value)
            if not metal.is_linked:metal.default_value*=.8
            old=base.links[0].from_socket if base.is_linked else None
            hsv=nt.nodes.new("ShaderNodeHueSaturation");hsv.label="ART09 restrained pigment";hsv.inputs["Saturation"].default_value=1.13;hsv.inputs["Value"].default_value=1.035
            if old:nt.links.new(old,hsv.inputs["Color"])
            else:hsv.inputs["Color"].default_value=base.default_value[:]
            nt.links.new(hsv.outputs["Color"],base)
            if mode=="D":
                # Cycles-compatible stylized contact shading. Not EEVEE Shader-to-RGB.
                ao=nt.nodes.new("ShaderNodeAmbientOcclusion");ao.inputs["Distance"].default_value=.36;ao.samples=16
                ramp=nt.nodes.new("ShaderNodeValToRGB");ramp.color_ramp.elements[0].color=(.62,.65,.68,1);ramp.color_ramp.elements[1].color=(1,1,1,1)
                nt.links.new(ao.outputs["AO"],ramp.inputs["Fac"])
                mix=nt.nodes.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.42
                nt.links.new(hsv.outputs["Color"],mix.inputs[1]);nt.links.new(ramp.outputs["Color"],mix.inputs[2]);nt.links.new(mix.outputs["Color"],base)
assert geometry()[0]==geom,"geometry changed"
assert np.max(abs(screen((0,0,0))-a))<1e-4
s.render.filepath=str(out/(mode+".png"));t=time.monotonic()
bpy.ops.render.render(write_still=True)
elapsed=time.monotonic()-t
img=bpy.data.images.load(s.render.filepath,check_existing=False)
pixels=np.empty(N*N*4,dtype=np.float32);img.pixels.foreach_get(pixels);alpha=pixels.reshape(N,N,4)[::-1,:,3].copy();bpy.data.images.remove(img)
# Actual evaluated mesh BVH; shared camera-space ART09 depth convention.
bvh=BVHTree.FromPolygons(vs,fs,all_triangles=False)
quat=c.matrix_world.to_quaternion();right=quat@Vector((1,0,0));up=quat@Vector((0,1,0));direction=quat@Vector((0,0,-1))
PPU=50*math.sqrt(2);D=math.sqrt(2)*math.tan(math.asin(.52))
depth=np.full((N,N),-1e8,np.float32)
for y,x in zip(*np.nonzero(alpha>=8/255)):
    start=c.location+right*((float(x)+.5-N/2)/PPU)+up*((N/2-float(y)-.5)/PPU)
    hit,_,_,_=bvh.ray_cast(start,direction,200)
    if hit is not None:depth[y,x]=hit.x-hit.y+D*hit.z
opaque=alpha>=.5;coverage=float(np.count_nonzero(opaque&(depth>-1e7))/max(1,np.count_nonzero(opaque)))
assert coverage>.985,coverage
np.savez_compressed(out/(mode+"_depth.npz"),depth=depth)
assert sha(src)==expected
report={"mode":mode,"source_sha256":expected,"geometry_sha256":geom,"projection_100":[list(p/2),list(q/2)],"anchor_2x":a.tolist(),"size":[N,N],"original_settings":original,"samples":s.cycles.samples,"denoise":s.cycles.use_denoising,"depth_coverage":coverage,"render_seconds":elapsed,"png_sha256":sha(out/(mode+".png")),"depth_sha256":sha(out/(mode+"_depth.npz")),"blender":bpy.app.version_string,"scope":"R0 calibration; no four-direction production promotion"}
(out/(mode+".json")).write_text(json.dumps(report,indent=2))
print("CALIBRATION_PASS",mode,coverage,elapsed,flush=True)
