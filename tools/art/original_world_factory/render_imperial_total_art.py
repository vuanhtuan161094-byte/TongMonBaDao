#!/usr/bin/env python3
"""Native landscape polish on exact CI267 .blend; Blender 5 CPU, no runtime."""
import ast,bpy,bmesh,hashlib,json,math,random,sys
import numpy as np
from math import sin,cos,pi,sqrt
from mathutils import Vector
from pathlib import Path
from bpy_extras.object_utils import world_to_camera_view
ROOT=Path(__file__).resolve().parent
args=sys.argv[sys.argv.index('--')+1:];PACK=Path(args[0]);OUT=Path(args[1]);ISO=Path(args[2]);OUT.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
SOURCE=Path(bpy.data.filepath);source_hash='c81297c6ca67ca9fcee7a640119314aef2f9ea97fd5ef151401a685fce69d071';assert sha(SOURCE)==source_hash
assert sha(SOURCE.with_name('native_plan_receipt.json'))=='16c51f4e28dec530671ed36aeecfc56959e1cb4d9cce49109ffea6cf5939e939'
assert sha(ISO)=='257198394e27e74530fc696540b3b8ac4cd9446d3d33471364efb6021948e2a1'
base=json.loads(SOURCE.with_name('native_plan_receipt.json').read_text());camera_ref=json.loads(ISO.read_text());assert camera_ref['rendered'] and camera_ref['source_blend_sha256']==source_hash and camera_ref['image_sha256']=='243552536938e1a60407af370abfbbfb85373e17ddb53734df341fc3feba7ab1'
planfile=ROOT/'imperial_technical_plan.json';assert sha(planfile)=='429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f';plan=json.loads(planfile.read_text());packet=json.loads((PACK/'imperial_art_packet.json').read_text());assert packet['plan_sha256']==sha(planfile)
scene=bpy.context.scene;arch=[]
for k,r in base['compounds'].items():
    col=bpy.data.collections['CI265_guidance' if k=='guidance' else 'CI261_'+k];obs=[o for o in col.objects if o.type=='MESH'];assert len(obs)==r['mesh_count'] and r['scale']==1;arch+=obs
assert len(arch)==11956
# Strong geometry and transform fingerprint, not simply a count. No change to original architecture materials.
def digest(objects):
    h=hashlib.sha256()
    for o in sorted(objects,key=lambda o:o.name):
        m=o.data;v=np.empty(len(m.vertices)*3,dtype=np.float32);m.vertices.foreach_get('co',v);l=np.empty(len(m.loops),dtype=np.int32);m.loops.foreach_get('vertex_index',l)
        h.update(json.dumps([o.name,[list(r) for r in o.matrix_world],o.hide_render,[m.name if m else None for m in m.materials],[(mod.name,mod.type) for mod in o.modifiers]],separators=(',',':')).encode());h.update(v.tobytes());h.update(l.tobytes())
    return h.hexdigest()
bpy.context.view_layer.update();before=digest(arch)
# Load only immutable mesh helpers from original World Factory. Never invoke generators or reset scene.
f=(ROOT/'factory.py').read_bytes();assert hashlib.sha1(b'blob '+str(len(f)).encode()+b'\0'+f).hexdigest()=='9ce46f58daa4f89950585c97538e6d48e501e04c'
names={'mat','mesh','cube','rod','sphere','tube_batch','ellipsoids','polygon_cylinder','sanitize_render_geometry','bounds'};nodes=[n for n in ast.parse(f).body if isinstance(n,ast.FunctionDef) and n.name in names];assert len(nodes)==len(names);M={};exec(compile(ast.Module(body=nodes,type_ignores=[]),str(ROOT/'factory.py'),'exec'),globals())
def collection(name):
    c=bpy.data.collections.new(name);scene.collection.children.link(c);bpy.context.view_layer.active_layer_collection=bpy.context.view_layer.layer_collection.children[c.name];return c
def recolor(o,m):
    o.data.materials.clear();o.data.materials.append(m)
    for q in o.data.polygons:q.material_index=0
# Exact core terrain preserved. Exterior mountains have real relief and a continuous slope-based shader.
terrain=bpy.data.objects['Approved 0.5-cell terrain'];zfile=np.load(PACK/'polished_terrain.npz');xs,ys,Z=zfile['x'],zfile['y'],zfile['z'];nx=len(xs);assert len(terrain.data.vertices)==Z.size
old=np.empty(Z.size*3,dtype=np.float32);terrain.data.vertices.foreach_get('co',old);old=old.reshape(-1,3);X,Y=np.meshgrid(xs,ys);assert np.max(abs(old[:,0]-X.ravel()))<1e-5 and np.max(abs(old[:,1]+Y.ravel()))<1e-5
core=(X>=0)&(X<=184)&(Y>=0)&(Y<=160);assert np.max(abs(old[:,2].reshape(Z.shape)[core]-Z[core]))<2e-6
old[:,2]=Z.ravel();terrain.data.vertices.foreach_set('co',old.ravel());terrain.data.update()
def height_at(x,y):
    i=int(np.clip(np.searchsorted(xs,x)-1,0,len(xs)-2));j=int(np.clip(np.searchsorted(ys,y)-1,0,len(ys)-2));u=(x-xs[i])/(xs[i+1]-xs[i]);v=(y-ys[j])/(ys[j+1]-ys[j]);return float((1-u)*(1-v)*Z[j,i]+u*(1-v)*Z[j,i+1]+(1-u)*v*Z[j+1,i]+u*v*Z[j+1,i+1])
# Explicit world-space slope attribute, independent of the original mesh winding.
# Keep exactly the CI271 exterior height solution; improve only its surface character.
slope=np.hypot(*np.gradient(Z,ys,xs))
outer=np.maximum.reduce([np.zeros_like(X),-X,X-184,-Y,Y-160])
rockmask=np.clip((slope-.28)/.74,0,1)*np.clip(outer/2.4,0,1)
rockmask=rockmask*rockmask*(3-2*rockmask)
attr=terrain.data.attributes.new(name='imperial_exposed_rock',type='FLOAT',domain='POINT')
attr.data.foreach_set('value',rockmask.astype(np.float32).ravel())
mat('imperial_meadow',(.19,.29,.13),.95,0,0);mm=M['imperial_meadow'];n=mm.node_tree.nodes;l=mm.node_tree.links;p=n.get('Principled BSDF')
tc=n.new('ShaderNodeTexCoord')
noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=.14;noise.inputs['Detail'].default_value=4;l.new(tc.outputs['Object'],noise.inputs['Vector'])
r=n.new('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.17;r.color_ramp.elements[0].color=(.075,.18,.065,1);r.color_ramp.elements[1].position=.83;r.color_ramp.elements[1].color=(.23,.36,.15,1);l.new(noise.outputs['Fac'],r.inputs[0])
# Anisotropic, irregular horizontal stone seams rather than a uniform green hill.
stretch=n.new('ShaderNodeVectorMath');stretch.operation='MULTIPLY';stretch.inputs[1].default_value=(.65,.65,3.1);l.new(tc.outputs['Object'],stretch.inputs[0])
strata=n.new('ShaderNodeTexNoise');strata.inputs['Scale'].default_value=.72;strata.inputs['Detail'].default_value=4;strata.inputs['Roughness'].default_value=.72;l.new(stretch.outputs['Vector'],strata.inputs['Vector'])
rr=n.new('ShaderNodeValToRGB');rr.color_ramp.elements[0].position=.22;rr.color_ramp.elements[0].color=(.105,.135,.12,1);rr.color_ramp.elements[1].position=.82;rr.color_ramp.elements[1].color=(.35,.37,.31,1);l.new(strata.outputs['Fac'],rr.inputs[0])
a=n.new('ShaderNodeAttribute');a.attribute_name='imperial_exposed_rock'
mix=n.new('ShaderNodeMixRGB');l.new(a.outputs['Fac'],mix.inputs[0]);l.new(r.outputs['Color'],mix.inputs[1]);l.new(rr.outputs['Color'],mix.inputs[2]);l.new(mix.outputs[0],p.inputs['Base Color'])
fine=n.new('ShaderNodeTexNoise');fine.inputs['Scale'].default_value=2.6;fine.inputs['Detail'].default_value=3;l.new(tc.outputs['Object'],fine.inputs['Vector'])
grain=n.new('ShaderNodeMixRGB');l.new(a.outputs['Fac'],grain.inputs[0]);l.new(fine.outputs['Fac'],grain.inputs[1]);l.new(strata.outputs['Fac'],grain.inputs[2])
bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.28;bump.inputs['Distance'].default_value=.14;l.new(grain.outputs[0],bump.inputs['Height']);l.new(bump.outputs['Normal'],p.inputs['Normal']);recolor(terrain,mm)
# Upgrade water and paving only in common environment; never reuse shared architecture material slots.
# Calm deep jade palette; long ripples, not uniform coarse noise.
mat('imperial_water',(.018,.12,.11),.18,.14,0);mm=M['imperial_water'];n=mm.node_tree.nodes;l=mm.node_tree.links;p=n.get('Principled BSDF');tc=n.new('ShaderNodeTexCoord')
tex=n.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=.19;tex.inputs['Detail'].default_value=3;l.new(tc.outputs['Object'],tex.inputs['Vector'])
r=n.new('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.18;r.color_ramp.elements[0].color=(.008,.065,.078,1);r.color_ramp.elements[1].position=.82;r.color_ramp.elements[1].color=(.028,.21,.17,1);l.new(tex.outputs['Fac'],r.inputs[0]);l.new(r.outputs['Color'],p.inputs['Base Color'])
wave=n.new('ShaderNodeTexWave');wave.wave_type='BANDS';wave.bands_direction='Y';wave.inputs['Scale'].default_value=.88;wave.inputs['Distortion'].default_value=4.2;wave.inputs['Detail Scale'].default_value=1.2;l.new(tc.outputs['Object'],wave.inputs['Vector'])
bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.19;bump.inputs['Distance'].default_value=.043;l.new(wave.outputs['Fac'],bump.inputs['Height']);l.new(bump.outputs['Normal'],p.inputs['Normal'])
for w in plan['water']:recolor(bpy.data.objects['PLAN_'+w['id']],mm)
def stone_mat(name,c1,c2,mortar,scale):
    mat(name,c1,.77,0,0);m=M[name];n=m.node_tree.nodes;l=m.node_tree.links;tc=n.new('ShaderNodeTexCoord');t=n.new('ShaderNodeTexBrick');t.inputs['Scale'].default_value=scale;t.inputs['Mortar Size'].default_value=.014;t.inputs['Brick Width'].default_value=1.15;t.inputs['Row Height'].default_value=.70;t.inputs['Color1'].default_value=(*c1,1);t.inputs['Color2'].default_value=(*c2,1);t.inputs['Mortar'].default_value=(*mortar,1);l.new(tc.outputs['Object'],t.inputs['Vector']);p=n.get('Principled BSDF');l.new(t.outputs['Color'],p.inputs['Base Color']);b=n.new('ShaderNodeBump');b.inputs['Strength'].default_value=.22;b.inputs['Distance'].default_value=.025;b.invert=True;l.new(t.outputs['Fac'],b.inputs['Height']);l.new(b.outputs['Normal'],p.inputs['Normal'])
stone_mat('imperial_axis_stone',(.69,.58,.38),(.53,.43,.28),(.31,.25,.16),.85);stone_mat('imperial_lane_stone',(.32,.38,.34),(.24,.29,.26),(.17,.22,.19),1.15);stone_mat('imperial_bridge_stone',(.59,.61,.52),(.47,.49,.41),(.31,.34,.29),.95)
for name,key in [('main','imperial_axis_stone'),('service','imperial_lane_stone'),('external_entries','imperial_lane_stone')]+[(b['id'],'imperial_bridge_stone') for b in plan['bridges']]:
    ob=bpy.data.objects.get('PLAN_'+name)
    if ob:recolor(ob,M[key])
# Road inlays are flush decoration inside approved paved network, no new obstacle.
collection('IMPERIAL_FLUSH_ROAD_INLAYS');mat('axis_border',(.22,.145,.065),.72,0,.12);mat('lane_border',(.16,.23,.19),.79,0,.12);mat('imperial_compass',(.66,.38,.085),.49,.28,.09)
for name,s in packet['surfaces'].items():mesh('INLAY_'+name,s['vertices'],s['faces'],{'main_edge':'axis_border','service_edge':'lane_border','imperial_medallion':'imperial_compass'}[name])
# Preserve original bridge deck and rail geometry; finials alone get a distinct warm metal finish.
mat('bridge_finial_bronze',(.50,.32,.09),.43,.55,.07)
for o in bpy.data.collections['BRIDGE_DETAILS'].objects:
    if o.name.startswith('Bridge post finial'):recolor(o,M['bridge_finial_bronze'])
# Keep exact source blend on disk; replace only miniature shared scenery in candidate scene.
oldcol=bpy.data.collections['APPROVED_SCENERY_INSTANCES'];assert len(oldcol.objects)==254;scene.collection.children.unlink(oldcol)
# Native-sized individual landscape modules, coherent World T4 species/color palette.
colors={'bark':(.21,.11,.055),'pine_dark':(.055,.19,.075),'pine_lit':(.22,.39,.12),'gold_dark':(.61,.30,.025),'gold_lit':(.94,.67,.09),'pink_dark':(.48,.115,.18),'pink_lit':(.88,.43,.49),'white_dark':(.50,.54,.41),'white_lit':(.91,.89,.75),'willow_dark':(.19,.37,.08),'willow_lit':(.48,.65,.18),'bamboo_dark':(.10,.27,.065),'bamboo_lit':(.38,.58,.13),'stone_dark':(.20,.26,.22),'stone_lit':(.37,.40,.31),'moss':(.22,.38,.105),'lotus_leaf':(.10,.35,.18),'lotus_petal':(.89,.42,.54),'lotus_gold':(.92,.61,.12),'lantern_stone':(.56,.56,.43),'lantern_wood':(.32,.09,.045),'lantern_gold':(.66,.42,.10),'lantern_paper':(.88,.58,.20)}
for name,c in colors.items():mat(name,c,.77 if name!='lantern_gold' else .44,.32 if name=='lantern_gold' else 0,.14)
def foliage(kind,k):
    rng=random.Random(1009+int(hashlib.sha256(kind.encode()).hexdigest()[:8],16)+k);sign=-1 if k%2 else 1
    if kind in ('pine','gold','blossom','white','willow'):
        h={'pine':4.9,'gold':4.3,'blossom':3.65,'white':3.65,'willow':4.45}[kind]*(.88+.115*k);bend=.44 if kind=='pine' else .27;tr=[(0,0,-.18),(bend*sign,-.12,h*.32),(-.75*bend*sign,.19,h*.69),(.27*sign,.05,h*.98)]
        for i,(a,b) in enumerate(zip(tr,tr[1:])):rod(a,b,(.17-.035*i)*(h/4),'bark',n=12)
        for i in range(5):
            a=i*2*pi/5;rod((.03,0,.43),(cos(a)*.49,sin(a)*.49,-.38),.075,'bark',n=8)
        dark,lit={'pine':('pine_dark','pine_lit'),'gold':('gold_dark','gold_lit'),'blossom':('pink_dark','pink_lit'),'white':('white_dark','white_lit'),'willow':('willow_dark','willow_lit')}[kind];lobes=[];lights=[];droops=[]
        for i in range(10 if kind=='pine' else 9):
            a=i*2.399+k*.6+rng.uniform(-.20,.20);f=i/10;rad=(1.43-.83*f) if kind=='pine' else (1.08 if kind in ('blossom','white') else 1.28)*(1-.40*f);z=h*(.43+.051*i) if kind=='pine' else h*(.64+.030*i);x=rad*cos(a);y=rad*sin(a)
            bz=z-h*.20;tx=float(np.interp(bz,[q[2] for q in tr],[q[0] for q in tr]));ty=float(np.interp(bz,[q[2] for q in tr],[q[1] for q in tr]));mid=(tx*.4+x*.6,ty*.4+y*.6,z-h*.09)
            rod((tx,ty,bz),mid,.070 if i<5 else .045,'bark',n=8);rod(mid,(x,y,z),.040 if i<5 else .027,'bark',n=8)
            for j in range(6):
                t=2*pi*j/6;rr=(.31 if kind=='pine' else .28)*rng.uniform(.80,1.15);xx=x+rr*cos(t);yy=y+rr*sin(t);zz=z+rng.uniform(-.14,.15);rx=.40 if kind=='pine' else .34;rz=.15 if kind=='pine' else .30
                lobes.append((xx,yy,zz,rx,.31,rz));lights.append((xx-.03,yy,zz+rz*.56,rx*.70,.22,rz*.63))
            if kind=='willow':
                for j in range(7):
                    t=a+(j-3)*.12;L=rng.uniform(.85,1.75);rr=rad+.27;droops.append([(rr*cos(t),rr*sin(t),z),( (rr+.12)*cos(t),(rr+.12)*sin(t),z-.35),((rr+.08)*cos(t),(rr+.08)*sin(t),z-L)])
        ellipsoids(kind+' canopy volumes',lobes,dark,12,7);ellipsoids(kind+' canopy highlights',lights,lit,10,6)
        if droops:tube_batch('Willow trailing foliage',droops,.064,'willow_lit',5)
    elif kind=='bamboo':
        leaves=[]
        for i in range(9):
            a=i*2.399;x=.38*cos(a);y=.38*sin(a);h=rng.uniform(2.75,4.1);dx=.16*cos(a);dy=.16*sin(a);rod((x,y,-.06),(x+dx,y+dy,h),.043,'bamboo_lit',n=10)
            for j in range(1,8):
                t=j/8;px=x+dx*t;py=y+dy*t;rod((px,py,h*t-.018),(px,py,h*t+.018),.056,'bamboo_dark',n=10)
                if j>3:
                    angle=a+j*2.4;ex=px+.49*cos(angle);ey=py+.49*sin(angle);z=h*t;rod((px,py,z),(ex,ey,z+.1),.015,'bamboo_dark',n=6);leaves.extend([(ex+.11*cos(angle+i),ey+.11*sin(angle+i),z+.05,.17,.10,.055) for i in range(4)])
        ellipsoids('Bamboo leaf clusters',leaves,'bamboo_dark',8,5)
    elif kind=='rock':
        n=8;v=[];h=rng.uniform(.75,1.65)
        for i,(rr,z) in enumerate(((.73,-.18),(.81,h*.24),(.53,h*.76),(.24,h))):
            for j in range(n):
                a=j*2*pi/n;rad=rr*rng.uniform(.79,1.02);v.append((rad*cos(a)+.08*i/3,rad*sin(a),z+rng.uniform(-.05,.05)))
        f=[tuple(reversed(range(n)))]+[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(3) for j in range(n)]+[tuple(range(3*n,4*n))];o=mesh('Layered natural scholar stone',v,f,'stone_dark');o.data.materials.append(M['stone_lit']);o.data.polygons.foreach_set('material_index',[i%2 for i in range(len(o.data.polygons))]);ellipsoids('Low moss pockets',[(.28,-.22,.10,.32,.26,.10),(-.30,.19,.12,.25,.21,.09)],'moss',9,5)
    elif kind=='shrub':
        a=[(.32*cos(i*2.4),.32*sin(i*2.4),rng.uniform(.15,.36),.24,.24,.22) for i in range(6)];ellipsoids('Understory leaves',a,'pine_dark',9,5);ellipsoids('Understory new tips',[(x,y,z+.15,.15,.14,.12) for x,y,z,*_ in a],'pine_lit',9,5)
    elif kind=='reed':
        paths=[]
        for i in range(10):
            a=i*2.399;r=rng.uniform(.03,.13);x=r*cos(a);y=r*sin(a);h=rng.uniform(.48,1.0);paths.append([(x,y,-.12),(x+.07*cos(a),y+.07*sin(a),h*.55),(x+.23*cos(a),y+.23*sin(a),h)])
        tube_batch('Riverbank reeds',paths,.028,'willow_lit',5)
    elif kind=='lotus':
        polygon_cylinder('Lotus floating leaf',(0,0,.015),.25,.024,'lotus_leaf',16);ellipsoids('Lotus petals',[(.12*cos(i*pi/4),.12*sin(i*pi/4),.10,.11,.072,.06) for i in range(8)],'lotus_petal',9,5);sphere('Lotus center',(0,0,.13),.066,'lotus_gold')
    elif kind=='lantern':
        cube('Stone lamp base',(0,0,.07),(.49,.49,.20),'lantern_stone',.035);rod((0,0,.15),(0,0,1.27),.105,'lantern_wood',n=12);polygon_cylinder('Lamp foot',(0,0,1.14),.26,.13,'lantern_gold',8);polygon_cylinder('Warm lantern glass',(0,0,1.27),.22,.44,'lantern_paper',8);polygon_cylinder('Lamp canopy',(0,0,1.70),.28,.14,'lantern_gold',8);sphere('Lamp finial',(0,0,1.89),.08,'lantern_gold')
    else:raise ValueError(kind)
templates={}
for kind,r in packet['spec'].items():
    for v in range(3):
        col=collection('IMPERIAL_TEMPLATE_'+kind+'_'+str(v));foliage(kind,v);obs=[o for o in col.objects if o.type=='MESH'];assert obs;sanitize_render_geometry(obs);lo,hi=bounds(obs);rad=max(math.hypot(q.x,q.y) for o in obs for vtx in o.data.vertices for q in (o.matrix_world@vtx.co,));assert rad<=r+1e-5,(kind,v,rad,r);templates[kind,v]=(col,rad,float(lo.z),float(hi.z));scene.collection.children.unlink(col)
col=collection('IMPERIAL_NATIVE_SCENERY');records=[]
for p in packet['placements']:
    kind=p['kind'];temp,rad,base_z,top=templates[kind,p['variant']];x,y=p['xy'];z=height_at(x,y)
    if p['mode']=='water':
        w=next(w for w in plan['water'] if w['id']==p['cluster'][6:]);z=float(np.interp(y,*zip(*w['levels'])))
    ob=bpy.data.objects.new(p['id']+'_'+kind,None);ob.instance_type='COLLECTION';ob.instance_collection=temp;col.objects.link(ob);ob.location=(x,-y,z-(base_z if p['mode']=='water' else 0));ob.rotation_euler[2]=p['angle'];ob.scale=(1,1,1);records.append({**p,'actual_bound_radius':rad,'height':top-base_z,'scale':1})
assert len(records)==packet['validation']['placements'];bpy.context.view_layer.update();assert digest(arch)==before,'original architecture changed'
# World T4 clean warm daylight with richer environment palette. Same exact CI269 camera and top camera.
sun=next(o for o in scene.objects if o.type=='LIGHT' and o.data.type=='SUN');sun.data.energy=3.05;sun.data.angle=math.radians(6);sun.data.color=(1,.92,.81);scene.world.node_tree.nodes.get('Background').inputs['Strength'].default_value=.48
scene.view_settings.exposure=.05;scene.cycles.samples=24;scene.cycles.use_denoising=True;scene.cycles.adaptive_threshold=.085
oldcam=scene.camera;cd=bpy.data.cameras.new('IMPERIAL_25_13');cd.type='ORTHO';cd.ortho_scale=camera_ref['orthographic_scale'];cd.clip_end=1000;cam=bpy.data.objects.new('IMPERIAL_25_13',cd);scene.collection.objects.link(cam);cam.location=camera_ref['camera_location'];cam.rotation_euler=camera_ref['camera_rotation'];scene.camera=cam
scene.render.resolution_x=4608;scene.render.resolution_y=2688;scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGB';bpy.context.view_layer.update()
# Test visible evaluated bounds. Preserve camera framing if possible; enlarge only to avoid clipping.
def frame():
    pts=[]
    for i in bpy.context.evaluated_depsgraph_get().object_instances:
        if i.object.type!='MESH' or i.object.hide_render:continue
        pts.extend(world_to_camera_view(scene,cam,i.matrix_world@Vector(v)) for v in i.object.bound_box)
    return min(p.x for p in pts),max(p.x for p in pts),min(p.y for p in pts),max(p.y for p in pts)
a,b,c,d=frame();factor=max(1,(.5-a)/.48,(b-.5)/.48,(.5-c)/.48,(d-.5)/.48);cd.ortho_scale*=factor;bpy.context.view_layer.update();a,b,c,d=frame();assert a>=.015 and b<=.985 and c>=.015 and d<=.985,(a,b,c,d)
def px(v):p=world_to_camera_view(scene,cam,Vector(v));return Vector((p.x*4608,(1-p.y)*2688))
p0=px((0,0,0));a=px((1,0,0))-p0;b=px((0,-1,0))-p0;assert abs(a.y/a.x-13/25)<.0002 and abs(b.y/b.x+13/25)<.0002
receipt={'status':'ART_CANDIDATE_REVIEW_ONLY','base_ci267_blend_sha256':source_hash,'base_ci269_image_sha256':camera_ref['image_sha256'],'architecture_digest_before_after':before,'original_meshes':11631,'guidance_meshes':325,'architecture_unchanged':True,'visual_revision':'CI271_R1_TARGETED_SURFACE_AND_GROVE_POLISH','core_grid':[184,160],'placement_checks':packet['validation'],'modules':len(templates),'scenery':records,'camera_projection':[list(a),list(b)],'camera_scale_factor':factor,'blender':bpy.app.version_string,'images':{},'limits':['New individual original landscape modules adapted from World Factory primitives; not exact old T4 tree mesh recovery.','Exact original architecture and plan preserved. Exterior heightfield polish only; no navigation or runtime/Save validation.','Visual review required; no automatic art approval.']}
blend=OUT/'TMB_IMPERIAL_TOTAL_ART.blend';png=OUT/'TMB_IMPERIAL_TOTAL_ART_ISOMETRIC.png';top=OUT/'TMB_IMPERIAL_TOTAL_ART_TOP.png';scene.render.filepath=str(png);bpy.ops.wm.save_as_mainfile(filepath=str(blend));assert sha(SOURCE)==source_hash;receipt['blend_sha256']=sha(blend);(OUT/'art_receipt.json').write_text(json.dumps(receipt,indent=2));sanitize_render_geometry(arch);bpy.ops.render.render(write_still=True);receipt['images'][png.name]=sha(png);(OUT/'art_receipt.json').write_text(json.dumps(receipt,indent=2));scene.camera=oldcam;scene.render.resolution_x=3584;scene.render.resolution_y=3328;scene.render.filepath=str(top);bpy.ops.render.render(write_still=True);receipt['images'][top.name]=sha(top);assert sha(SOURCE)==source_hash;receipt['rendered']=True;(OUT/'art_receipt.json').write_text(json.dumps(receipt,indent=2));print('IMPERIAL_TOTAL_ART_COMPLETE',len(records),flush=True)
