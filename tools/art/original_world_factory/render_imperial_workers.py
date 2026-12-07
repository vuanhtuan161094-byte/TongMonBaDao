#!/usr/bin/env python3
"""Add exact existing sprite poses to frozen CI272 Blender scene, art review only."""
import ast,bpy,bmesh,hashlib,json,math,sys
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
    chosen.append(result[:2]);placements.append({**row,'position':list(result),'foot_support_checked':True,'camera_clearance_checked':True})
assert Counter(p['profession'] for p in placements)==Counter({k:5 for k in targets})
col=bpy.data.collections.new('IMPERIAL_WORKER_VISUAL_FIXTURE_ONLY');scene.collection.children.link(col)
def plane(name,vertices,mat):
    m=bpy.data.meshes.new(name);m.from_pydata(vertices,[],[(0,1,2,3)]);m.update();o=bpy.data.objects.new(name,m);col.objects.link(o);m.materials.append(mat)
    uv=m.uv_layers.new(name='UVMap')
    for i,coord in enumerate(((0,0),(1,0),(1,1),(0,1))):uv.data[i].uv=coord
    return o
def material(name,img):
    m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    t=n.new('ShaderNodeTexImage');t.image=img;t.interpolation='Linear';e=n.new('ShaderNodeEmission');e.inputs['Strength'].default_value=.9;l.new(t.outputs['Color'],e.inputs['Color'])
    tr=n.new('ShaderNodeBsdfTransparent');mix=n.new('ShaderNodeMixShader');l.new(t.outputs['Alpha'],mix.inputs[0]);l.new(tr.outputs[0],mix.inputs[1]);l.new(e.outputs[0],mix.inputs[2])
    lp=n.new('ShaderNodeLightPath');m2=n.new('ShaderNodeMixShader');l.new(lp.outputs['Is Shadow Ray'],m2.inputs[0]);l.new(mix.outputs[0],m2.inputs[1]);l.new(tr.outputs[0],m2.inputs[2])
    out=n.new('ShaderNodeOutputMaterial');l.new(m2.outputs[0],out.inputs['Surface']);return m
def shadow_mat():
    m=bpy.data.materials.new('Fixture soft contact');m.use_nodes=True;n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    uv=n.new('ShaderNodeTexCoord');d=n.new('ShaderNodeVectorMath');d.operation='DISTANCE';d.inputs[1].default_value=(.5,.5,0);l.new(uv.outputs['UV'],d.inputs[0])
    r=n.new('ShaderNodeMapRange');r.inputs['From Min'].default_value=.05;r.inputs['From Max'].default_value=.5;r.inputs['To Min'].default_value=.34;r.inputs['To Max'].default_value=0;l.new(d.outputs['Value'],r.inputs['Value'])
    mix=n.new('ShaderNodeMixShader');l.new(r.outputs['Result'],mix.inputs[0]);tr=n.new('ShaderNodeBsdfTransparent');dark=n.new('ShaderNodeEmission');dark.inputs['Color'].default_value=(.018,.025,.018,1);dark.inputs['Strength'].default_value=.4;l.new(tr.outputs[0],mix.inputs[1]);l.new(dark.outputs[0],mix.inputs[2]);out=n.new('ShaderNodeOutputMaterial');l.new(mix.outputs[0],out.inputs['Surface']);return m
sm=shadow_mat()
for p in placements:
    x,y,z=p['position'];foot=Vector((x,y,z+.014))+to_cam*.025;pth=PACK/p['asset'];assert sha(pth)==p['sha256']
    img=bpy.data.images.load(str(pth),check_existing=False);assert tuple(img.size)==(256,256);img.pack();mat=material(p['id'],img)
    left=-CANVAS/2;bottom=-(256-236)/256*CANVAS
    corners=[foot+right*lx+up*ly for lx,ly in [(left,bottom),(left+CANVAS,bottom),(left+CANVAS,bottom+CANVAS),(left,bottom+CANVAS)]]
    o=plane(p['id'],corners,mat);o['profession']=p['profession'];o['fixture_only']=True;o['source_png_sha256']=p['sha256']
    h=z+.008;sx=.39;sy=.26;plane(p['id']+'_contact',[(x-sx,y-sy,h),(x+sx,y-sy,h),(x+sx,y+sy,h),(x-sx,y+sy,h)],sm)
    p['image_foot_px']=[float(v) for v in proj((x,y,z))]
bpy.context.view_layer.update()
assert digest(arch)==before and digest(original_meshes)==scene_digest and len(scenery.objects)==825
assert {o.name:tuple(v for row in o.matrix_world for v in row) for o in scenery.objects}==scenic_before and all(bpy.data.objects.get(name) is not None for name in original_names)
receipt={'status':'OFFLINE_VISUAL_FIXTURE_NOT_GAMEPLAY','rendered':False,'base_blend_sha256':SOURCE_SHA,'base_architecture_digest':before,'original_scene_mesh_digest':scene_digest,'original_architecture_count':11956,'original_scene_meshes_unchanged':True,'scenery_count':825,'core_grid':[184,160],'camera_projection':[list(ax),list(ay)],'actor_canvas_world_units':CANVAS,'workers':placements,'counts':dict(Counter(p['profession'] for p in placements)),'source_manifest_sha256':packet['source_manifest_sha256'],'source_hashes':packet['sources'],'limits':[packet['logistics_limit'],packet['walk_limit'],'No real job IDs or Save; exterior visual staging only. No pathfinding or interior open proof.'],'images':{}}
scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGB';scene.cycles.samples=16;scene.cycles.use_denoising=True;scene.cycles.transparent_max_bounces=12
blend=OUT/'TMB_IMPERIAL_R1_WORKERS_REVIEW.blend';png=OUT/'TMB_IMPERIAL_R1_EIGHT_PROFESSIONS.png'
scene.render.filepath=str(png);bpy.ops.wm.save_as_mainfile(filepath=str(blend));assert sha(SOURCE)==SOURCE_SHA
receipt['blend_sha256']=sha(blend);(OUT/'worker_receipt.json').write_text(json.dumps(receipt,indent=2))
f=(ROOT/'factory.py').read_bytes();assert hashlib.sha1(b'blob '+str(len(f)).encode()+b'\0'+f).hexdigest()=='9ce46f58daa4f89950585c97538e6d48e501e04c'
node=next(n for n in ast.parse(f).body if isinstance(n,ast.FunctionDef) and n.name=='sanitize_render_geometry')
exec(compile(ast.Module(body=[node],type_ignores=[]),str(ROOT/'factory.py'),'exec'),globals());sanitize_render_geometry(arch)
def render(path):
    scene.render.filepath=str(path);bpy.ops.render.render(write_still=True);receipt['images'][path.name]=sha(path);(OUT/'worker_receipt.json').write_text(json.dumps(receipt,indent=2))
render(png)
scene.render.resolution_x=1600;scene.render.resolution_y=1000
for name,key,scale,local_center in [('NONG_LAM','agroforestry',62,(0,-2,1.2)),('CHE_TAO','manufacturing',58,(0,0,2)),('KHAI_KHOANG','mining',58,(0,-2,2.2)),('HAU_CAN','logistics',50,(0,-5,1.2)),('TRAN_PHAP','cultivation',43,(0,-9,2))]:
    ox,oy,pad=plan['plots'][key]['placement']['origin'];cx,cy,cz=local_center
    cam.location=Vector((ox+cx,oy+cy,pad+cz))+to_cam*300;cam.data.ortho_scale=scale;bpy.context.view_layer.update();render(OUT/f'TMB_WORKERS_{name}.png')
assert sha(SOURCE)==SOURCE_SHA
receipt['rendered']=True;(OUT/'worker_receipt.json').write_text(json.dumps(receipt,indent=2))
print('IMPERIAL_WORKERS_COMPLETE',len(placements),flush=True)
