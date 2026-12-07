#!/usr/bin/env python3
"""Add exact existing sprite poses to frozen CI272 Blender scene, art review only."""
import ast,bpy,bmesh,hashlib,json,math,sys,shutil
import numpy as np
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
from collections import Counter
ROOT=Path(__file__).resolve().parent
args=sys.argv[sys.argv.index('--')+1:];PACK=Path(args[0]).resolve();OUT=Path(args[1]).resolve();OUT.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
SOURCE=Path(bpy.data.filepath);SOURCE_SHA='5dd2527f21684cc9a13e454bb34dc28e9e05990d23a1411290bd81fa5deea475';assert sha(SOURCE)==SOURCE_SHA
base=json.loads(SOURCE.with_name('art_receipt.json').read_text())
assert base['rendered'] and base['blend_sha256']==SOURCE_SHA and base['architecture_unchanged'] and base['core_grid']==[184,160] and base['placement_checks']['placements']==825
planfile=ROOT/'imperial_technical_plan.json';assert sha(planfile)=='429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f';plan=json.loads(planfile.read_text())
packet=json.loads((PACK/'worker_packet.json').read_text());assert packet['count']==40 and len(packet['records'])==40
scene=bpy.context.scene;cam=scene.camera;assert cam.data.type=='ORTHO';bpy.context.view_layer.update()
arch=[]
for k in plan['plots']:
    col=bpy.data.collections['CI265_guidance' if k=='guidance' else 'CI261_'+k]
    arch.extend(o for o in col.objects if o.type=='MESH')
assert len(arch)==11956
def digest(objects):
    h=hashlib.sha256()
    for o in sorted(objects,key=lambda o:o.name):
        m=o.data;v=np.empty(len(m.vertices)*3,dtype=np.float32);m.vertices.foreach_get('co',v);l=np.empty(len(m.loops),dtype=np.int32);m.loops.foreach_get('vertex_index',l)
        h.update(json.dumps([o.name,[list(r) for r in o.matrix_world],o.hide_render,[m.name if m else None for m in m.materials],[(mod.name,mod.type) for mod in o.modifiers]],separators=(',',':')).encode());h.update(v.tobytes());h.update(l.tobytes())
    return h.hexdigest()
before=digest(arch);assert before==base['architecture_digest_before_after'],before
original_meshes=[o for o in scene.objects if o.type=='MESH'];scene_digest=digest(original_meshes)
original_names={o.name for o in scene.objects}
scenery=bpy.data.collections['IMPERIAL_NATIVE_SCENERY'];assert len(scenery.objects)==825
scenic_before={o.name:tuple(v for row in o.matrix_world for v in row) for o in scenery.objects}
rot=cam.rotation_euler.to_matrix();right=rot@Vector((1,0,0));up=rot@Vector((0,1,0));to_cam=rot@Vector((0,0,1))
scene.render.resolution_x=4608;scene.render.resolution_y=2688;scene.render.resolution_percentage=100
def proj(v):
    p=world_to_camera_view(scene,cam,Vector(v));return Vector((p.x*4608,(1-p.y)*2688))
p0=proj((0,0,0));ax=proj((1,0,0))-p0;ay=proj((0,-1,0))-p0
assert abs(ax.y/ax.x-13/25)<.0002 and abs(ay.y/ay.x+13/25)<.0002
CANVAS=64/(25*math.sqrt(2)) # exact AT13 display size, world tile 50x26
targets={
 'mining':[(-4.3,-3.8),(4.3,-3.8),(-4.6,-7.1),(4.7,-7.8),(0.6,-12)],
 'forestry':[(3,-17.8),(3.1,-10.2),(3,-5),(3.1,3),(3.2,8.1)],
 'herbalism':[(-1.3,-16),(-1.3,-9),(-1.3,-2.7),(-1.3,4.8),(-1.3,12)],
 'forging':[(-13.5,-2.9),(-9.5,-2.4),(-5.5,-1.6),(-12,-.5),(-7.5,-.6)],
 'alchemy':[(9,-2.9),(13,-2.8),(16.5,-1.8),(8.2,-.3),(13.8,-.4)],
 'talisman':[(-13,1.9),(-9.4,2.1),(-5.2,2.2),(-15.1,1.8),(-10.8,3.0)],
 'formation':[(-1.6,-12.8),(1.7,-12.8),(-1.6,-15.1),(1.7,-15.1),(0,-10.3)],
 'logistics':[(-2.5,-9.8),(2.5,-9.7),(-2.4,-5.2),(2.4,-5.2),(0,-13.5)]}
regions={'mining':(-6,-15,6,0),'forestry':(2.1,-19,4.4,9.6),'herbalism':(-2.2,-19,-.3,13.7),'forging':(-17.5,-5,-4,1),'alchemy':(4,-5,17.5,1),'talisman':(-17.5,1.1,-4,4),'formation':(-3.4,-15.7,3.4,-9.3),'logistics':(-3.5,-15,3.5,0)}
dg=bpy.context.evaluated_depsgraph_get()
floor_prefix=('Imperial stone paving union','landscaped court','local review foundation','Approved 0.5-cell terrain','PLAN_main','PLAN_service')
def ground(x,y,pad):
    hit,loc,norm,index,ob,m=scene.ray_cast(dg,Vector((x,y,pad+40)),Vector((0,0,-1)),distance=45)
    if not hit or ob is None or not ob.name.startswith(floor_prefix):return None
    if norm.z<.85 or not pad-.045<=loc.z<=pad+.25:return None
    return loc.z
def unobscured(x,y,z):
    for h in (.48,1.1):
        point=Vector((x,y,z))+up*h+to_cam*.035
        hit,*_=scene.ray_cast(dg,point,to_cam,distance=330)
        if hit:return False
    return True
chosen=[];placements=[]
for row in packet['records']:
    role=row['profession'];i=int(row['id'][-2:])-1;plot=plan['plots'][row['plot']];ox,oy,pad=plot['placement']['origin'];tx,ty=targets[role][i];lo,bot,hi,top=regions[role]
    offsets=[(dx*.30,dy*.30) for dx in range(-5,6) for dy in range(-5,6)];offsets.sort(key=lambda q:q[0]**2+q[1]**2)
    grid=[(lo+(hi-lo)*u/16,bot+(top-bot)*v/28) for u in range(17) for v in range(29)];grid.sort(key=lambda q:(q[0]-tx)**2+(q[1]-ty)**2)
    result=None
    for lx,ly in [(tx+dx,ty+dy) for dx,dy in offsets]+grid:
        if not lo<=lx<=hi or not bot<=ly<=top:continue
        x,y=ox+lx,oy+ly
        if any(math.hypot(x-a,y-b)<1.55 for a,b in chosen):continue
        z=ground(x,y,pad)
        if z is None:continue
        probe=[ground(x+dx,y+dy,pad) for dx,dy in ((.22,0),(-.22,0),(0,.22),(0,-.22))]
        if any(v is None or abs(v-z)>.16 for v in probe) or not unobscured(x,y,z):continue
        result=(x,y,z);break
    assert result is not None,(role,i,'no clear exterior anchor')
    chosen.append(result[:2]);placements.append({**row,'position':list(result),'foot_support_checked':True,'camera_clearance_checked':True});print('WORKER_ANCHOR',row['id'],result,flush=True)
assert Counter(p['profession'] for p in placements)==Counter({k:5 for k in targets})

# Route evidence: same real scene raycasts as the anchor gate. Only actors
# with authored directional walk/carry clips can translate. All others keep
# their root fixed and animate their real work cels. Offline art fixture.
active=json.loads((PACK/'active_clips.json').read_text())['roles']
routes=[]
for p in placements:
    role=p['profession'];x,y,z=p['position'];p['route']=None
    if not active[role]['walk']:continue
    plot=plan['plots'][p['plot']];ox,oy,pad=plot['placement']['origin']
    lo,bot,hi,top=regions[role]
    # Try a short axis-aligned approach/return segment near the worksite.
    # Sample actual support, height continuity, other roots and camera LOS.
    for length in (2.6,2.2,1.8,1.4):
        if p['route']:break
        for dx,dy,direction in ((0,-1,0),(0,1,2),(1,0,1),(-1,0,3)):
            points=[];ok=True
            for j in range(14):
                xx=x+dx*length*j/13;yy=y+dy*length*j/13
                if not lo<=xx-ox<=hi or not bot<=yy-oy<=top:ok=False;break
                zz=ground(xx,yy,pad)
                if zz is None or abs(zz-z)>.14 or not unobscured(xx,yy,zz):ok=False;break
                probes=[ground(xx+a,yy+b,pad) for a,b in ((.22,0),(-.22,0),(0,.22),(0,-.22))]
                if any(v is None or abs(v-zz)>.16 for v in probes):ok=False;break
                if any(math.hypot(xx-q['position'][0],yy-q['position'][1])<1.2 for q in placements if q is not p):ok=False;break
                if any(math.hypot(xx-v[0],yy-v[1])<1.0 for route in routes for v in route):ok=False;break
                points.append([xx,yy,zz])
            if ok:
                p['route']={'points':points,'carry_direction':direction,'walk_direction':(direction+2)%4,'length':length}
                routes.append(points);break
    if not p['route']:print('WALK_HELD_NO_CLEAR_ROUTE',p['id'],flush=True)
    else:print('WALK_ROUTE',p['id'],p['route']['length'],flush=True)
# Do not falsely claim coverage if geometry blocks a role: output partial
# proof, record the count; no static sprite slides to make the check pass.
counts=Counter(p['profession'] for p in placements if p['route'])
print('ACTIVE_ROUTE_COUNTS',dict(counts),flush=True)
assert digest(arch)==before and digest(original_meshes)==scene_digest and len(scenery.objects)==825
assert {o.name:tuple(v for row in o.matrix_world for v in row) for o in scenery.objects}==scenic_before
assert all(bpy.data.objects.get(name) is not None for name in original_names)
receipt={'status':'OFFLINE_ACTIVE_ART_FIXTURE_NOT_GAMEPLAY','rendered':False,'base_blend_sha256':SOURCE_SHA,'architecture_digest':before,'original_scene_mesh_digest':scene_digest,'original_scene_meshes_unchanged':True,'original_architecture_count':11956,'scenery_count':825,'core_grid':[184,160],'camera_projection':[list(ax),list(ay)],'actor_canvas_world_units':CANVAS,'workers':placements,'counts':dict(Counter(p['profession'] for p in placements)),'walk_route_counts':dict(counts),'views':{},'limits':['Static exact Blender environment plus animated RGBA atlas composition; NOT a per-frame 3D render or Godot runtime.','No roof opening, Save, actual jobs, resource grants, pathfinding implementation or new VFX.','Route samples and root clearance only; no full per-pixel occlusion or anatomical foot socket proof.']}
# Full view: byte-identical original R1 render. Five native Blender close-ups
# use the same camera rotation, materials and lights. Only camera framing differs.
def view(name,path,workers):
    bpy.context.view_layer.update()
    w=scene.render.resolution_x;h=scene.render.resolution_y
    def pixel(pos):
        v=Vector(pos);a=world_to_camera_view(scene,cam,v);return [float(a.x*w),float((1-a.y)*h),float(a.z)]
    p0=pixel((0,0,0));p1=pixel(right)
    unit=math.hypot(p1[0]-p0[0],p1[1]-p0[1])
    entries=[]
    for p in workers:
        entry={**p,'screen_root':pixel(p['position']),'canvas_px':CANVAS*unit}
        if p['route']:entry['screen_route']=[pixel(v) for v in p['route']['points']]
        entries.append(entry)
    receipt['views'][name]={'background':path.name,'sha256':sha(path),'size':[w,h],'actors':entries}
    (OUT/'active_scene_receipt.json').write_text(json.dumps(receipt,indent=2))
basepng=SOURCE.with_name('TMB_IMPERIAL_TOTAL_ART_ISOMETRIC.png')
assert sha(basepng)==base['images'][basepng.name]
full=OUT/'BLENDER_FULL.png';shutil.copyfile(basepng,full);view('FULL',full,placements)
# Save no mutated original .blend. Sanitize transient meshes exactly as R1
# did for offline close-up render. The immutable source remains untouched.
f=(ROOT/'factory.py').read_bytes();assert hashlib.sha1(b'blob '+str(len(f)).encode()+b'\0'+f).hexdigest()=='9ce46f58daa4f89950585c97538e6d48e501e04c'
node=next(n for n in ast.parse(f).body if isinstance(n,ast.FunctionDef) and n.name=='sanitize_render_geometry')
exec(compile(ast.Module(body=[node],type_ignores=[]),str(ROOT/'factory.py'),'exec'),globals());sanitize_render_geometry(arch)
scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGB';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_x=1280;scene.render.resolution_y=800
for name,key in [('NONG_LAM','agroforestry'),('CHE_TAO','manufacturing'),('KHAI_KHOANG','mining'),('HAU_CAN','logistics'),('TRAN_PHAP','cultivation')]:
    workers=[p for p in placements if p['plot']==key];assert workers
    points=[Vector(p['position']) for p in workers]+[Vector(v) for p in workers if p['route'] for v in p['route']['points']]
    xx=[v.dot(right) for v in points];yy=[v.dot(up) for v in points]
    center=right*((min(xx)+max(xx))/2)+up*((min(yy)+max(yy))/2+1.8)+to_cam*300
    cam.location=center
    cam.data.ortho_scale=max(25,max(xx)-min(xx)+12,(max(yy)-min(yy)+10)*1280/800)
    bpy.context.view_layer.update()
    path=OUT/f'BLENDER_{name}.png';scene.render.filepath=str(path);bpy.ops.render.render(write_still=True)
    view(name,path,workers)
assert sha(SOURCE)==SOURCE_SHA
receipt['rendered']=True;(OUT/'active_scene_receipt.json').write_text(json.dumps(receipt,indent=2))
print('IMPERIAL_ACTIVE_BLENDER_COMPLETE',len(placements),dict(counts),flush=True)
