"""Extract physical source fields from exact approved Blender scene.
Read-only, no rendering or saving. Source-space geometry, NOT live navigation.
Conservative projected mesh bounds are obstacle candidates, not final colliders.
"""
import bpy,sys,json,math,hashlib
import numpy as np
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from bpy_extras.object_utils import world_to_camera_view
tag,source,out=sys.argv[sys.argv.index("--")+1:]
source,out=Path(source),Path(out);out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
r=json.loads((source/"receipt.json").read_text());blend=source/f"GOLDEN_{tag}.blend"
assert r["candidate"]==tag and r["asset_revision"]=="PROFESSIONAL_CRAFT_V2"
assert r["art_only"] and not r["physical_activation"] and sha(blend)==r["files"][blend.name]
bpy.ops.wm.open_mainfile(filepath=str(blend))
s=bpy.context.scene;cam=s.camera;dg=bpy.context.evaluated_depsgraph_get()
assert cam.data.type=="ORTHO"
ground=bpy.data.objects[f"GOLDEN {tag} continuous landscape"]
water=bpy.data.objects.get(f"GOLDEN {tag} shallow curved river")
def uv(p):
    # Offset-independent author axes: u=(x+y)*25, v=(x-y)*13.
    return ((p.x+p.y)*25,(p.x-p.y)*13)
def xy(u,v):return (u/50+v/26,u/50-v/26)
def world_bvh(obj):
    ev=obj.evaluated_get(dg);me=ev.to_mesh()
    try:
        vs=[ev.matrix_world@v.co for v in me.vertices]
        fs=[tuple(p.vertices) for p in me.polygons]
        return BVHTree.FromPolygons(vs,fs,all_triangles=False),vs
    finally:ev.to_mesh_clear()
gb,gv=world_bvh(ground)
wb=None
if water:wb,_=world_bvh(water)
uvs=np.asarray([uv(p) for p in gv]);lo=uvs.min(axis=0);hi=uvs.max(axis=0)
N=192;du,dv=(hi-lo)/N
U=lo[0]+(np.arange(N)+.5)*du;V=lo[1]+(np.arange(N)+.5)*dv
height=np.full((N,N),np.nan,dtype=np.float32)
slope=np.full_like(height,np.nan);wet=np.zeros((N,N),np.uint8);visible=np.zeros_like(wet)
screen=np.full((N,N,2),np.nan,dtype=np.float32)
top=max(p.z for p in gv)+100.0
for j,v in enumerate(V):
    for i,u in enumerate(U):
        x,y=xy(u,v);origin=Vector((x,y,top))
        hit,normal,_,_=gb.ray_cast(origin,Vector((0,0,-1)),top+100)
        if hit is None:continue
        height[j,i]=hit.z
        slope[j,i]=math.degrees(math.acos(max(-1,min(1,abs(normal.z)))))
        if wb:
            wh,_,_,_=wb.ray_cast(origin,Vector((0,0,-1)),top+100)
            if wh is not None and wh.z>hit.z+.005:wet[j,i]=1
        q=world_to_camera_view(s,cam,hit)
        screen[j,i]=[q.x*1280,(1-q.y)*720]
        visible[j,i]=int(0<=q.x<=1 and 0<=q.y<=1 and q.z>0)
# Evaluated render-scene instances, including collection/GN instances where
# exposed by depsgraph; not authoring anchor estimates. All mesh bounds are
# conservative, and canopy overlap is not a claimed solid obstruction.
delta=np.zeros((N+1,N+1),np.int32);instances=0;unbounded=0;examples=[]
for inst in dg.object_instances:
    obj=inst.object
    if obj.type!="MESH" or obj.original in (ground,water) or obj.hide_render:continue
    if not inst.is_instance and obj.original.hide_render:continue
    # Ignore the original point carriers: their evaluated geometry is represented
    # by depsgraph instances; empty/point-only meshes have no footprint.
    if not len(obj.data.polygons):continue
    bb=obj.bound_box
    if not bb or all(tuple(v)==(-1.0,-1.0,-1.0) for v in bb):
        unbounded+=1;continue
    pts=[inst.matrix_world@Vector(p) for p in bb]
    pos=np.asarray([uv(p) for p in pts])
    a=pos.min(axis=0);b=pos.max(axis=0)
    i0=max(0,math.floor((a[0]-lo[0])/du));i1=min(N,math.floor((b[0]-lo[0])/du)+1)
    j0=max(0,math.floor((a[1]-lo[1])/dv));j1=min(N,math.floor((b[1]-lo[1])/dv)+1)
    if i0>=i1 or j0>=j1:continue
    delta[j0,i0]+=1;delta[j1,i0]-=1;delta[j0,i1]-=1;delta[j1,i1]+=1
    instances+=1
    if len(examples)<12:examples.append({"object":obj.name,"source_uv_bounds":[a.tolist(),b.tolist()]})
overlap=delta.cumsum(0).cumsum(1)[:N,:N]
assert np.isfinite(height).any() and instances>0,(tag,instances)
clear=np.isfinite(height)&(wet==0)&(overlap==0)&(visible==1)
# Fit the existing finite 36x20 logical rectangle into clear sampled source
# geometry. This is a candidate placement only: no changes to authority.
# A rectangle uses the same world X/Y basis as the original isometric camera.
# Evaluate the raster's conservative coverage with a half-cell boundary margin.
cfg=r["composition"];cx,cy=cfg["clear"][:2]
# Recover original art coordinate offsets from the source grid definition:
# W=1536,H=1024, source UV is centered by the author xyz() function.
cx-=768;cy-=512
best=None
for cell in (.40,.35,.30,.25,.20,.16,.12):
    # source UV basis for +/- one world axis
    dx=np.linspace(-18.5,18.5,75)*cell;dy=np.linspace(-10.5,10.5,43)*cell
    X,Y=np.meshgrid(dx,dy);a=(X+Y)*25;b=(X-Y)*13
    for offv in (0,-24,24,-48,48,-72,72):
        for offu in (0,-30,30,-60,60,-90,90):
            ii=np.floor((cx+offu+a-lo[0])/du).astype(int)
            jj=np.floor((cy+offv+b-lo[1])/dv).astype(int)
            if (ii<0).any() or (ii>=N).any() or (jj<0).any() or (jj>=N).any():continue
            if not clear[jj,ii].all():continue
            z=height[jj,ii];sl=slope[jj,ii]
            proposal={"center_source_uv":[cx+offu,cy+offv],"center_world_xy":list(xy(cx+offu,cy+offv)),"world_units_per_logical_cell":cell,"grid":[36,20],"sample_count":int(ii.size),"height_range":[float(z.min()),float(z.max())],"maximum_ground_slope_deg":float(sl.max()),"sampled_dry_unoccluded":True,"status":"candidate_not_activated"}
            if best is None or (abs(offu)+abs(offv))<best[0]:best=(abs(offu)+abs(offv),proposal)
    if best:break
def finite_grid(a):
    return [[None if not math.isfinite(float(v)) else round(float(v),5) for v in row] for row in a]
data={"schema":"tmb.realm30.source_geometry.v1","id":tag,"source_blend_sha256":sha(blend),"camera":r["camera"],"grid":[N,N],"source_uv_min":lo.tolist(),"source_uv_max":hi.tolist(),"source_uv_cell_size":[float(du),float(dv)],"height":finite_grid(height),"slope_degrees":finite_grid(slope),"water":wet.tolist(),"camera_visible":visible.tolist(),"conservative_mesh_overlap":overlap.tolist(),"finite_arena_candidate":best[1] if best else None,"physical_activation":False}
(out/"source_geometry.json").write_text(json.dumps(data,separators=(",",":")))
summary={"id":tag,"source_blend_sha256":data["source_blend_sha256"],"source_geometry_sha256":sha(out/"source_geometry.json"),"height_samples":int(np.isfinite(height).sum()),"water_samples":int(wet.sum()),"visible_samples":int(visible.sum()),"mesh_instances_sampled":instances,"unbounded_instances":unbounded,"conservative_mesh_cells":int((overlap>0).sum()),"dry_clear_visible_samples":int(clear.sum()),"finite_arena_candidate":data["finite_arena_candidate"],"example_bounds":examples,"limitations":"Mesh AABB footprints are conservative incl. foliage; evaluated viewport instances may differ from render-only geometry; no walkability, collision, continuous navigation or authoritative arena certified.","physical_activation":False}
(out/"geometry_receipt.json").write_text(json.dumps(summary,indent=2))
assert sha(blend)==r["files"][blend.name]
print("REALM30_GEOMETRY",json.dumps(summary),flush=True)
