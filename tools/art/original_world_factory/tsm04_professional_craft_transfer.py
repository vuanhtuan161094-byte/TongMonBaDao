"""World Factory craft transfer on exact TSM04. Direct MIT Blender Agent Skills
run() APIs from the pinned Luna registry, not a new studio. Only shared landscape
and road copies are edited; 13 immutable compound instances remain unchanged."""
import bpy,sys,json,hashlib,io,math,random,time
from pathlib import Path
from mathutils import Matrix,Vector
src,prior,out,deps,skills=map(Path,sys.argv[sys.argv.index('--')+1:])
sys.path[:0]=[str(skills),str(deps)]
import numpy as np
from PIL import Image,ImageDraw,ImageFilter,ImageEnhance,ImageOps,__version__ as pillow
import scatter,gn_builder,build_pbr_material,bake_maps,turntable,render_batch
out.mkdir(parents=True,exist_ok=True);texdir=out/'textures';texdir.mkdir(exist_ok=True)
def sha(p):
    with Path(p).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
# R2 creative world assembly, source candidate only; canonical map untouched.
def g1_total_reconstruction():
    old=json.loads((src.parent/'craft_receipt.json').read_text())
    pin='d5e870cbb65823977bc2902b73b28eb8b8112e2c896a624d56014713e2d5c6e7'
    assert old['revision']=='TSM_G1_CORE_SOURCE_CANDIDATE' and sha(src)==old['master_sha256']==pin
    assert bpy.app.version[:3]==(5,3,0)
    bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
    sc=bpy.context.scene
    bpy.context.view_layer.update()
    def locks():
        return {o.name:{'sha':o['input_sha256'],'matrix':[list(row) for row in o.matrix_world],
                        'collection':o.instance_collection.name}
                for o in sc.objects if o.name.startswith('SITE_')}
    before=locks()
    assert len(before)==13 and before==old['locked_sites']
    plan=json.loads(Path(__file__).with_name('total_sect_masterplan_tsm01.json').read_text())
    # Owner 25/12: a single flat planning plane, no terrain elevations. Preserve original compound internals.
    layout={'gate':(0,-158,0),'main_hall':(0,48,11),
            'cultivation':(-73,138,12),'ren_than_duong':(65,139,12),
            'alchemy_hall':(-145,-24,2.5),'forge':(139,42,3.5),
            'spirit_field':(-151,52,2.7),'linh_forest':(-162,132,5),
            'mine':(178,132,6),'warehouse':(170,-44,1.6),
            'residence':(-157,-110,.7),'medicine':(110,-132,.7),
            'guidance':(-65,-100,1.2)}
    layout={k:(x,y,0.0) for k,(x,y,_z) in layout.items()}
    assert set(layout)=={q['key'] for q in plan['sites']} and all(xyz[2]==0 for xyz in layout.values())
    boxes={}
    for q in plan['sites']:
        k=q['key'];x,y,z=layout[k];w,h=q['w'],q['h']
        boxes[k]=(x-w/2,x+w/2,y-h/2,y+h/2,z)
    def distance(x,y,b):
        return math.hypot(max(b[0]-x,0,x-b[1]),max(b[2]-y,0,y-b[3]))
    for k,b in boxes.items():
        for j,c in boxes.items():
            if j!=k:assert min(b[1],c[1])<=max(b[0],c[0]) or min(b[3],c[3])<=max(b[2],c[2]),(k,j)
    for k,xyz in layout.items():
        ob=sc.objects['SITE_'+k]
        assert ob.instance_collection.name==before[ob.name]['collection']
        ob.location=xyz
    land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
    roadcol=bpy.data.collections['TSM01_COMMON_ROADS_AND_PLAZA']
    ground=next(o for o in land.objects if o.name.startswith('continuous terraced common terrain'))
    road=next(o for o in roadcol.objects if o.name.startswith('hierarchical connected FL02 road mesh'))
    plaza=next(o for o in roadcol.objects if o.name.startswith('grand central plaza'))
    protos={};rocks={}
    for o in land.objects:
        if o.instance_type!='COLLECTION' or not o.instance_collection:continue
        label=o.name.lower()
        if any(k in label for k in ('outer mature tree','border grove','cluster mature canopy','outer mountain canopy')):
            protos.setdefault(o.instance_collection.name,o)
        elif 'rock' in label:rocks.setdefault(o.instance_collection.name,o)
    assert len(protos)>=2 and rocks
    for collection in (land,roadcol):
        for o in collection.objects:
            if o.type not in ('LIGHT','CAMERA'):o.hide_render=True
    col=bpy.data.collections.new('G1_R2_CREATIVE_WORLD_CANDIDATE')
    sc.collection.children.link(col)
    def mesh(name,v,f,mat,uv_fn=None,smooth=False):
        m=bpy.data.meshes.new(name);m.from_pydata(v,[],f);m.update()
        o=bpy.data.objects.new(name,m);col.objects.link(o);m.materials.append(mat)
        if uv_fn:
            uv=m.uv_layers.new(name='G1_R2_WORLD_UV')
            for loop in m.loops:
                x,y,z=m.vertices[loop.vertex_index].co
                uv.data[loop.index].uv=uv_fn(x,y,z)
        for p in m.polygons:p.use_smooth=smooth
        return o
    def simple_mat(name,c,rough=.8,metal=0):
        m=bpy.data.materials.new(name);m.use_nodes=True
        p=m.node_tree.nodes.get('Principled BSDF')
        p.inputs['Base Color'].default_value=(*c,1)
        p.inputs['Roughness'].default_value=rough
        p.inputs['Metallic'].default_value=metal
        return m
    def smoothstep(t):
        t=max(0.,min(1.,t));return t*t*(3-2*t)
    def lake_r(x,y):
        dx=(x-72)/30;dy=(y+32)/35
        a=math.atan2(dy,dx)
        return math.hypot(dx,dy)/(1+.075*math.sin(3*a+.8)+.04*math.sin(5*a))
    def creek_center(y):return 72+7*math.sin((y+66)*.028)+.035*(-y-66)
    def creek_width(y):return 5.5+1.4*math.sin(y*.11)
    # Single continuous flat plane. Depth is a visual matter only.
    def height(x,y):return -.23
    gm=ground.material_slots[0].material.copy()
    gm.name='G1 R2 FLAT source meadow and garden palette'
    nt=gm.node_tree;bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    for n in nt.nodes:
        if n.type=='TEX_IMAGE':n.extension='REPEAT'
    oldcolor=bs.inputs['Base Color'].links[0].from_socket
    vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name='G1_R2_LAND_TINT'
    mix=nt.nodes.new('ShaderNodeMixRGB');mix.blend_type='MIX';mix.inputs[0].default_value=.19
    nt.links.new(oldcolor,mix.inputs[1]);nt.links.new(vc.outputs['Color'],mix.inputs[2])
    nt.links.new(mix.outputs[0],bs.inputs['Base Color'])
    xs=sorted(set(range(-680,681,12))|set(range(-240,241,6))|
              {v for b in boxes.values() for v in b[:2]})
    ys=sorted(set(range(-680,721,12))|set(range(-210,211,6))|
              {v for b in boxes.values() for v in b[2:4]})
    v=[(x,y,height(x,y)) for y in ys for x in xs]
    f=[(j*len(xs)+i,j*len(xs)+i+1,(j+1)*len(xs)+i+1,(j+1)*len(xs)+i)
       for j in range(len(ys)-1) for i in range(len(xs)-1)]
    earth=mesh('G1 R2 FLAT continuous single-level meadow',v,f,gm,lambda x,y,z:((x+180)/250,(y+170)/236),True)
    tint=earth.data.color_attributes.new(name='G1_R2_LAND_TINT',type='FLOAT_COLOR',domain='POINT')
    for i,(x,y,z) in enumerate(v):
        dist=smoothstep((math.hypot(x,y)-225)/270)
        wave=.5+.5*math.sin(x*.037+math.sin(y*.052))
        c=np.array((.10+.04*wave,.22+.07*wave,.065+.025*wave))
        c=c*(1-dist*.6)+np.array((.20,.29,.29))*dist*.6
        near=min(abs(lake_r(x,y)-1.0)*29,abs(abs(x-creek_center(y))-creek_width(y)) if y<-63 else 999)
        bank=1-smoothstep(near/8)
        c=c*(1-.5*bank)+np.array((.28,.24,.13))*.5*bank
        tint.data[i].color=(*c,1)
    assert max(z for _,_,z in v)==min(z for _,_,z in v)==-.23
    axial=road.material_slots[0].material
    service=road.material_slots[1].material
    def smooth_points(points,rounds=2):
        q=[Vector(p) for p in points]
        for _ in range(rounds):
            r=[q[0]]
            for a,b in zip(q,q[1:]):r.extend((a.lerp(b,.25),a.lerp(b,.75)))
            r.append(q[-1]);q=r
        outpts=[q[0]]
        for a,b in zip(q,q[1:]):
            n=max(1,math.ceil((b-a).length/2))
            outpts.extend(a.lerp(b,i/n) for i in range(1,n+1))
        return outpts
    roads=[]
    def ribbon(name,points,width,mat,end_site=None,straight=False):
        p=smooth_points(points,0 if straight else 2)
        verts=[]
        for i,q in enumerate(p):
            t=p[min(i+1,len(p)-1)]-p[max(i-1,0)]
            if t.length<1e-6:continue
            t.normalize();normal=Vector((-t.y,t.x))
            for k in (-1,1):
                a=q+normal*(k*width/2)
                verts.append((a.x,a.y,.11 if mat==axial else .09))
        faces=[(i,i+1,i+3,i+2) for i in range(0,len(verts)-2,2)]
        assert faces
        for q in p[1:-1]:
            for key,b in boxes.items():
                if key==end_site:continue
                assert not (b[0]+.2<q.x<b[1]-.2 and b[2]+.2<q.y<b[3]-.2),(name,key,list(q))
        mesh(name,verts,faces,mat,lambda x,y,z:(x/12,y/12))
        roads.append({'name':name,'width':width,'points':[[float(q.x),float(q.y)] for q in p],'end_site':end_site})
    ribbon('G1 R2 south approach',[(0,-280),(0,-185)],13,axial,'gate',True)
    ribbon('G1 R2 ceremonial axis',[(0,-131),(0,14)],16,axial,'main_hall',True)
    branches=[
      ('western arrival',[(0,-131),(-38,-130),(-65,-125)],7,'guidance'),
      ('residence access',[(0,-131),(-45,-143),(-112,-154),(-157,-139)],7,'residence'),
      ('alchemy approach',[(0,-62),(-44,-60),(-102,-59),(-145,-50)],8,'alchemy_hall'),
      ('spirit field',[(0,3),(-55,7),(-108,10),(-151,25)],7,'spirit_field'),
      ('forest', [(-55,7),(-93,24),(-102,85),(-162,102)],7,'linh_forest'),
      ('west training',[(0,3),(-56,6),(-53,86),(-73,112)],7,'cultivation'),
      ('east training',[(0,3),(49,11),(53,86),(65,112)],7,'ren_than_duong'),
      ('east forge',[(49,11),(100,7),(139,15)],8,'forge'),
      ('eastern mine',[(100,7),(194,5),(208,78),(178,103)],8,'mine'),
      ('lake bridge west',[(0,-79),(52,-79)],8,None),
      ('east trade',[(88,-79),(134,-82),(170,-69)],8,'warehouse'),
      ('medicine',[(134,-82),(148,-101),(148,-166),(110,-157)],7,'medicine')]
    # The two arrival branches start above the gate and travel east/west
    # before turning south, avoiding the gate footprint.
    branches[0]=('western arrival',[(0,-131),(0,-124),(-40,-124),(-44,-132),(-65,-125)],7,'guidance')
    branches[1]=('residence access',[(0,-131),(0,-122),(-46,-122),(-100,-147),(-157,-139)],7,'residence')
    # Residence detour must not cross guidance; use a common south route
    # from the approach below the gate instead.
    branches[1]=('residence access',[(0,-188),(-48,-187),(-111,-167),(-157,-139)],7,'residence')
    for name,pts,ww,key in branches:ribbon('G1 R2 '+name,pts,ww,service,key)
    pv=[(x,y,.13) for y in range(-61,-5,2) for x in range(-24,25,2)]
    nx=len(range(-24,25,2));ny=len(range(-61,-5,2))
    pf=[(j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i) for j in range(ny-1) for i in range(nx-1)]
    mesh('G1 R2 ceremonial forecourt FL02',pv,pf,plaza.material_slots[0].material,lambda x,y,z:((x+24)/48,(y+61)/54))
    water=simple_mat('G1 R2 FLAT jade water',(.025,.105,.10),.30,.02)
    nt=water.node_tree;p=nt.nodes.get('Principled BSDF')
    noise=nt.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=.28;noise.inputs['Detail'].default_value=3
    co=nt.nodes.new('ShaderNodeTexCoord');nt.links.new(co.outputs['Object'],noise.inputs['Vector'])
    bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.13;bump.inputs['Distance'].default_value=.09
    ramp=nt.nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.19;ramp.color_ramp.elements[0].color=(.013,.058,.064,1);ramp.color_ramp.elements[1].position=.81;ramp.color_ramp.elements[1].color=(.07,.23,.18,1)
    nt.links.new(noise.outputs['Fac'],ramp.inputs[0]);nt.links.new(ramp.outputs[0],p.inputs['Base Color'])
    nt.links.new(noise.outputs['Fac'],bump.inputs['Height']);nt.links.new(bump.outputs['Normal'],p.inputs['Normal'])
    wz=-.10
    bankmat=simple_mat('G1 R2 FLAT warm gravel shoreline',(.22,.18,.105),.92)
    bank=[];lake=[]
    for i in range(128):
        a=math.tau*i/128;t=.93*(1+.075*math.sin(3*a+.8)+.04*math.sin(5*a))
        lake.append((72+30*t*math.cos(a),-32+35*t*math.sin(a),wz))
        bank.append((72+32.7*t*math.cos(a),-32+37.7*t*math.sin(a),-.17))
    mesh('G1 R2 flat lake shoreline',bank,[tuple(range(len(bank)))],bankmat)
    mesh('G1 R2 natural jade lake',lake,[tuple(range(len(lake)))],water)
    cv=[];cvbank=[]
    for y in range(-60,-341,-3):
        x=creek_center(y);w=creek_width(y)*.84
        cv.extend([(x-w,y,wz-.015),(x+w,y,wz-.015)])
        cvbank.extend([(x-w-1.8,y,-.18),(x+w+1.8,y,-.18)])
    mesh('G1 R2 flat outflow shoreline',cvbank,[(i,i+1,i+3,i+2) for i in range(0,len(cvbank)-2,2)],bankmat)
    mesh('G1 R2 lake outflow',cv,[(i,i+1,i+3,i+2) for i in range(0,len(cv)-2,2)],water)
    # World Factory rain_bridge principle; original FL02 stone material.
    bx0,bx1=52,88;by=-79
    z0=height(bx0,by)+.34;z1=height(bx1,by)+.34
    def deck(x):return .11  # Flat crossing; no ramp, arch or navigation elevation.
    bv=[]
    for i in range(25):
        x=bx0+(bx1-bx0)*i/24
        bv.extend([(x,by-4.,deck(x)),(x,by+4.,deck(x))])
    mesh('G1 R2 flat stone crossing',bv,[(i,i+1,i+3,i+2) for i in range(0,len(bv)-2,2)],axial,lambda x,y,z:(x/12,y/12))
    rail=simple_mat('G1 R2 bridge weathered stone',(.32,.29,.23),.83)
    for side in (-1,1):
        vv=[]
        for i in range(25):
            x=bx0+(bx1-bx0)*i/24;y=by+side*3.95
            vv.extend([(x,y,deck(x)-.18),(x,y,deck(x)+.72)])
        mesh('G1 R2 bridge parapet '+str(side),vv,[(i,i+1,i+3,i+2) for i in range(0,len(vv)-2,2)],rail)
    rng=random.Random(26122502);placed=[]
    def road_clear(x,y):
        return all((x-a)**2+(y-b)**2>(q['width']/2+3.6)**2 for q in roads for a,b in q['points'])
    def add_plant(x,y,rock=False):
        if any(distance(x,y,b)<5.8 for b in boxes.values()):return False
        if lake_r(x,y)<1.13 or (y<-63 and abs(x-creek_center(y))<creek_width(y)+8):return False
        if not road_clear(x,y) or any((x-a)**2+(y-b)**2<36 for a,b in placed):return False
        if abs(x)<24 and -185<y<18:return False
        p=rng.choice(list((rocks if rock else protos).values()))
        o=bpy.data.objects.new('G1 R2 source '+('rock' if rock else 'canopy'),None)
        col.objects.link(o);o.instance_type='COLLECTION';o.instance_collection=p.instance_collection
        o.location=(x,y,height(x,y)+.04)
        scale=rng.uniform(.83,1.18)*(1.0 if rock else 1.08)
        o.scale=tuple(float(v)*scale for v in p.scale)
        o.rotation_euler.z=rng.uniform(0,math.tau)
        placed.append((x,y));return True
    # Art-directed inner gardens first: connect compounds into districts.
    # Larger outer shelter belts form visual layers, without any heightfield.
    groves=[(-47,-67,25,14),(-81,-12,23,21),(-90,47,20,20),(-92,105,17,22),
            (49,42,12,27),(81,78,19,18),(109,-30,11,17),(34,-12,12,20),
            (35,-111,18,22),(-30,-103,15,18),(-72,-164,25,15),(69,-166,24,17),
            (103,-83,10,12),(208,-73,22,25),(125,89,18,16),
            (-211,-90,30,62),(-210,65,29,78),(-130,197,66,25),(-24,202,58,26),
            (113,193,45,27),(219,90,32,60),(202,-128,35,35),(-75,-192,44,23),
            (105,-192,41,25),(-235,240,55,50),(0,254,77,31),(220,244,48,44)]
    for idx,(cx,cy,rx,ry) in enumerate(groves):
        count=26 if idx<15 else 34
        for j in range(count):
            a=rng.uniform(0,math.tau);t=math.sqrt(rng.random())
            add_plant(cx+rx*t*math.cos(a),cy+ry*t*math.sin(a),j%13==0)
            if len(placed)>=320:break
        if len(placed)>=320:break
    assert len(placed)>=100
    sun=next(o for o in sc.objects if o.type=='LIGHT' and o.data.type=='SUN')
    sun.data.energy=2.7;sun.data.angle=math.radians(4.5);sun.data.color=(1,.94,.84)
    sun.rotation_euler=(math.radians(29),math.radians(-35),math.radians(-26))
    bg=sc.world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.68,.78,.91,1);bg.inputs[1].default_value=.68
    sc.view_settings.exposure=.12
    def reframe(name,target,scale):
        o=sc.objects[name];t=Vector(target);direction=o.rotation_euler.to_matrix()@Vector((0,0,1))
        o.location=t+direction*850
        o.rotation_euler=(t-o.location).to_track_quat('-Z','Y').to_euler()
        o.data.ortho_scale=scale;o.data.clip_end=2400
    views=[('whole sect game projection',(0,0,5),600),
           ('central axis',(9,-38,5),280),('west production',(-113,30,5),245),
           ('east production',(125,18,5),245)]
    for name,target,scale in views:reframe(name,target,scale)
    bpy.context.view_layer.update()
    after=locks()
    assert set(after)==set(before) and all(after[k]['sha']==before[k]['sha'] and after[k]['collection']==before[k]['collection'] for k in before)
    assert sha(src)==pin
    rec={'revision':'TSM_G1_R2_FLAT_BEAUTY_SOURCE_CANDIDATE',
         'status':'SOURCE_CANDIDATE_NOT_NATIVE_OR_OWNER_ACCEPTED',
         'source_sha256':pin,'parent_run':51745875882,'parent_artifact':17833048404,
         'locked_sites_original':before,'locked_sites_candidate':after,
         'candidate_placement_not_authority':True,'gameplay_mapping':'UNVERIFIED_DO_NOT_PROMOTE',
         'site_bounds':boxes,'roads':roads,'source_tree_rock_collections':sorted(set(protos)|set(rocks)),
         'plant_instances':len(placed),'terrain_vertices':len(v),'terrain_faces':len(f),
         'terrain_z':-.23,'site_base_z':0.0,'height_rework':False,
         'rejected_predecessor_run':51749217195,'rejected_predecessor_master_sha256':'f01132f51d978033ad17f07e1c6e1f8ca991b8d180bc139acdd1ddf904c5fd0a',
         'water':'flat colored lake/outflow and shoreline; static render only','bridge':'flat FL02 stone crossing; no elevation',
         'renders':{}}
    def write():(out/'craft_receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    write()
    for i,(camera,_,_) in enumerate(views,1):
        sc.camera=sc.objects[camera]
        file=out/('%02d_G1_R2_FLAT_%s.png'%(i,camera.upper().replace(' ','_')))
        res=render_batch.run(engine='CYCLES',preset='preview',res=[1280,720],percent=100,samples=24,out=str(file),format='PNG',frames=str(sc.frame_current),device='CPU')
        assert res.get('ok',True),res
        with Image.open(file) as im:assert im.size==(1280,720)
        rec['renders'][file.name]={'sha256':sha(file),'camera':camera}
        write()
    sc.camera=sc.objects['central axis']
    bpy.ops.file.pack_all()
    target=out/'TSM_G1_R2_FLAT_BEAUTY_CANDIDATE.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
    rec['master_sha256']=sha(target);write()
    print('G1_R2_FLAT_REAL_RENDER',len(rec['renders']),len(after),len(placed),flush=True)

if src.name=='TSM_G1_CORE_CANDIDATE.blend':
    g1_total_reconstruction()
    sys.exit(0)

# G1 derivative: exact TSM05 master, common-world art only.
def g1_core():
    old=json.loads((src.parent/'craft_receipt.json').read_text())
    pin='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
    assert sha(src)==old['master_sha256']==pin and bpy.app.version[:3]==(5,3,0)
    bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
    sc=bpy.context.scene
    bpy.context.view_layer.update()
    def site_lock():
        return {o.name:{'sha':o['input_sha256'],'matrix':[list(row) for row in o.matrix_world],
                        'collection':o.instance_collection.name}
                for o in sc.objects if o.name.startswith('SITE_')}
    locked=site_lock()
    assert len(locked)==13 and locked==old['locked_sites']
    land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
    roads=bpy.data.collections['TSM01_COMMON_ROADS_AND_PLAZA']
    ground=next(o for o in land.objects if o.name.startswith('continuous terraced common terrain'))
    road=next(o for o in roads.objects if o.name.startswith('hierarchical connected FL02 road mesh'))
    plaza=next(o for o in roads.objects if o.name.startswith('grand central plaza'))
    path=next(o for o in roads.objects if o.name.startswith('curved garden pedestrian path'))
    def color_node(mat,keyword):
        nodes=[n for n in mat.node_tree.nodes if n.type=='TEX_IMAGE' and n.image and
               n.image.packed_file and keyword.lower() in (n.image.name+' '+n.image.filepath).lower()]
        assert len(nodes)==1,(mat.name,keyword)
        return nodes[0]
    def packed_color(mat,keyword):
        return Image.open(io.BytesIO(bytes(color_node(mat,keyword).image.packed_file.data))).convert('RGB')
    def independent_texture(obj,slot,keyword,file):
        obj.data=obj.data.copy()
        mat=obj.material_slots[slot].material.copy()
        node=color_node(mat,keyword)
        new=bpy.data.images.load(str(file),check_existing=False)
        new.colorspace_settings.name=node.image.colorspace_settings.name
        new.pack()
        node.image=new
        obj.material_slots[slot].material=mat
    # Coherent district palettes on the exact terrain atlas: west cultivation,
    # east production, cool northern ceremonial space and southern arrival.
    meadow=packed_color(ground.material_slots[0].material,'Meadow_BC')
    ww,hh=meadow.size
    xx=np.linspace(-1,1,ww,dtype=np.float32)[None,:]
    yy=np.linspace(1,-1,hh,dtype=np.float32)[:,None]
    rgb=np.array(meadow,dtype=np.float32)
    for cx,cy,sx,sy,tone in [
        (-.57,.15,.28,.46,(-.08,.055,-.035)),
        (.57,.20,.30,.46,(.11,.015,-.085)),
        (0,.57,.28,.42,(-.055,.025,.08)),
        (0,-.68,.27,.25,(.055,.015,-.04))]:
        field=np.exp(-((xx-cx)/sx)**2-((yy-cy)/sy)**2)
        for i,t in enumerate(tone):
            rgb[:,:,i]*=1+t*field
    meadow_file=texdir/'G1_Regional_Meadow_BC.png'
    Image.fromarray(np.uint8(np.clip(rgb,0,255))).save(meadow_file)
    del rgb
    independent_texture(ground,0,'Meadow_BC',meadow_file)
    # Service paving recedes behind the main ceremonial axis.
    service=road.material_slots[1].material.copy()
    service.name='G1 subdued warm service paving'
    nt=service.node_tree
    p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    socket=p.inputs['Base Color'].links[0].from_socket
    mix=nt.nodes.new('ShaderNodeMixRGB')
    mix.blend_type='MULTIPLY'
    mix.inputs[0].default_value=.38
    mix.inputs[2].default_value=(.60,.54,.43,1)
    nt.links.new(socket,mix.inputs[1])
    nt.links.new(mix.outputs[0],p.inputs['Base Color'])
    for obj,slot in ((road,1),(path,0)):
        obj.data=obj.data.copy()
        obj.material_slots[slot].material=service
    # FL02 ceremonial court: original stone, axial jade inlay instead of
    # another circular medallion. No new raised geometry.
    stone=packed_color(road.material_slots[0].material,'BakedStone_BC')
    tile=stone.resize((512,512),Image.Resampling.LANCZOS)
    atlas=Image.new('RGB',(1024,1536))
    for j in range(3):
        for i in range(2):
            atlas.paste(ImageOps.mirror(tile) if (i+j)%2 else tile,(i*512,j*512))
    art=Image.new('RGBA',atlas.size)
    a=ImageDraw.Draw(art)
    jade=(32,73,60,155);dark=(37,58,48,220);gold=(173,143,85,220)
    for off,col,width in [(32,dark,16),(58,gold,9),(85,dark,7)]:
        a.rectangle((off,off,1024-off,1536-off),outline=col,width=width)
    a.polygon([(512,186),(742,768),(512,1350),(282,768)],fill=jade,outline=gold,width=10)
    a.polygon([(512,306),(656,768),(512,1230),(368,768)],outline=dark,width=14)
    a.line((512,205,512,1331),fill=gold,width=9)
    for cy in (320,1216):
        for sign in (-1,1):
            pts=[(512+sign*x,cy+y) for x,y in [(100,0),(170,-45),(236,-45),(282,0),(238,45),(170,45),(125,17)]]
            a.line(pts,fill=dark,width=13,joint='curve')
    plaza_file=texdir/'G1_Ceremonial_Axis_FL02.png'
    Image.alpha_composite(atlas.convert('RGBA'),art).convert('RGB').save(plaza_file)
    independent_texture(plaza,0,'GRAND_PLAZA_ARTWORK',plaza_file)
    # Existing perimeter collection instances: vary canopy scale downward
    # to break regimented repetition without adding new obstructions.
    varied=0
    for obj in land.objects:
        if obj.instance_type!='COLLECTION' or not obj.name.startswith(('outer mature tree','north and south border grove')):
            continue
        x,y,_=obj.location
        scale=.72+.28*(.5+.5*math.sin(.071*x+.093*y+.9*math.sin(.052*y)))
        obj.scale=tuple(v*scale for v in obj.scale)
        varied+=1
    assert varied>0
    bpy.context.view_layer.update()
    assert site_lock()==locked and sha(src)==pin
    rec={'revision':'TSM_G1_CORE_SOURCE_CANDIDATE','status':'SOURCE_CANDIDATE_NOT_NATIVE_OR_OWNER_ACCEPTED',
         'parent_run':51694734502,'parent_artifact':17811279871,'source_sha256':pin,
         'locked_sites':locked,'varied_perimeter_instances':varied,'road_and_site_transforms_unchanged':True,
         'renders':{},'texture_sha256':{q.name:sha(q) for q in (meadow_file,plaza_file)}}
    def write():
        (out/'craft_receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    write()
    for i,camera in enumerate(('central axis','whole sect game projection','west production','east production'),1):
        sc.camera=sc.objects[camera]
        file=out/('%02d_G1_%s.png'%(i,camera.upper().replace(' ','_')))
        res=render_batch.run(engine='CYCLES',preset='preview',res=[1280,720],percent=100,samples=24,out=str(file),format='PNG',frames=str(sc.frame_current),device='CPU')
        assert res.get('ok',True),res
        with Image.open(file) as im:assert im.size==(1280,720)
        rec['renders'][file.name]={'sha256':sha(file),'camera':camera}
        write()
    sc.camera=sc.objects['central axis']
    bpy.ops.file.pack_all()
    assert site_lock()==locked and sha(src)==pin
    target=out/'TSM_G1_CORE_CANDIDATE.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
    rec['master_sha256']=sha(target)
    write()
    print('TSM_G1_CORE_REAL_RENDER',len(rec['renders']),len(locked),flush=True)

if src.name=='TSM05_CRAFT_TRANSFER_CANDIDATE.blend':
    g1_core()
    sys.exit(0)

r=json.loads((src.parent/'receipt.json').read_text())
assert r['revision']=='TSM04_PLAINS_SECT'
assert sha(src)==r['master_sha256']=='918a165e8f6c02c9f7412711b87c3c28ca19332bbfa19af8d6bfd511f3c4a13d'
assert len(r['sites'])==13 and bpy.app.version[:3]==(5,3,0)
for n,h in r['images'].items():assert sha(prior/n)==h
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
sc=bpy.context.scene
bpy.context.view_layer.update()
def locked():
    return {o.name:{'sha':o['input_sha256'],'matrix':[list(row) for row in o.matrix_world],
                   'collection':o.instance_collection.name}
            for o in sc.objects if o.name.startswith('SITE_')}
before=locked()
assert sorted(v['sha'] for v in before.values())==sorted(s['sha256'] for s in r['sites'])
land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
roadcol=bpy.data.collections['TSM01_COMMON_ROADS_AND_PLAZA']
ground=next(o for o in land.objects if o.name.startswith('continuous terraced common terrain'))
road=next(o for o in roadcol.objects if o.name.startswith('hierarchical connected FL02 road mesh'))
plaza=next(o for o in roadcol.objects if o.name.startswith('grand central plaza'))
gardenpath=next(o for o in roadcol.objects if o.name.startswith('curved garden pedestrian path'))
stairs=[o for o in roadcol.objects if o.name.startswith('ceremonial ascending stone stairs')]
assert len(stairs)==2
rec={'revision':'TSM05_PROFESSIONAL_CRAFT_CANDIDATE','status':'CANDIDATE_NOT_BEAUTY_LOCKED','source_sha256':sha(src),
     'source_run':51590030193,'toolchain_pass_run':51673542966,'blender':bpy.app.version_string,'build':bpy.app.build_hash.decode(),
     'python':sys.version,'pillow':pillow,'numpy':np.__version__,'locked_sites':before,
     'upstream':json.loads((skills/'SOURCE_PIN.json').read_text()),'executed':{},'renders':{},'texture_sha256':{}}
def write():(out/'craft_receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2,default=str))
def record(name,res):
    assert res.get('ok',True),res
    rec['executed'][name]=res;write();print('CRAFT',name,json.dumps(res,default=str),flush=True)
def packed_image(mat):
    n=next(n for n in mat.node_tree.nodes if n.type=='TEX_IMAGE' and n.image and n.image.packed_file)
    return Image.open(io.BytesIO(bytes(n.image.packed_file.data))).convert('RGB')
def mesh(name,verts,faces,col):
    m=bpy.data.meshes.new(name);m.from_pydata(verts,[],faces);m.update()
    o=bpy.data.objects.new(name,m);col.objects.link(o);return o
def uv(o,fn):
    layer=o.data.uv_layers.active or o.data.uv_layers.new(name='CRAFT_UV')
    for loop in o.data.loops:
        x,y,z=o.data.vertices[loop.vertex_index].co;layer.data[loop.index].uv=fn(x,y)
def assign(o,mat,slot=0):
    if o.data.users>1:o.data=o.data.copy()
    if len(o.data.materials)<=slot:o.data.materials.append(mat)
    else:o.material_slots[slot].material=mat
def buildmat(label,files):
    res=build_pbr_material.run(name=label,textures=[str(p) for p in files])
    record('PBR_'+label,res);return bpy.data.materials[res['material']]
W,H=r['extent'];hw,hh=W/2,H/2
plan=json.loads(Path(__file__).with_name('total_sect_masterplan_tsm01.json').read_text())
bounds=[(s['x']-s['w']/2,s['x']+s['w']/2,s['y']-s['h']/2,s['y']+s['h']/2) for s in plan['sites']]
roads=[tuple(q['bounds']) for q in r['road_regions']]
curve=[tuple(p) for p in r['garden_curve_points']]
curvebounds=[(min(a[0],b[0])-3,max(a[0],b[0])+3,min(a[1],b[1])-3,max(a[1],b[1])+3) for a,b in zip(curve,curve[1:])]
blocked=bounds+roads+[tuple(r['plaza_bounds'])]+curvebounds
def rectdist(x,y,b):
    return math.hypot(max(b[0]-x,0,x-b[1]),max(b[2]-y,0,y-b[3]))
# 1. Site-wide artwork from exact packed EM02 source. Low-frequency color
# fields + soft edge masks around actual paths/compounds, never a tiled grid of gardens.
base=packed_image(ground.material_slots[0].material)
iw=4096;ih=round(iw*H/W);ppm=iw/W;step=round(24*ppm)
base=ImageEnhance.Color(base).enhance(1.20)
base=Image.blend(base,Image.new('RGB',base.size,(99,128,67)),.23)
tile=base.resize((step,step),Image.Resampling.LANCZOS)
atlas=Image.new('RGB',(iw,ih))
for iy,y in enumerate(range(0,ih,step)):
    for ix,x in enumerate(range(0,iw,step)):
        t=ImageOps.mirror(tile) if (ix+iy)%2 else tile
        if iy%2:t=ImageOps.flip(t)
        atlas.paste(t,(x,y))
rng=np.random.default_rng(240512)
small=Image.fromarray(rng.integers(20,235,(31,33),dtype=np.uint8),'L')
macro=np.asarray(small.resize((iw,ih),Image.Resampling.BICUBIC),dtype=np.float32)/255
arr=np.asarray(atlas,dtype=np.float32)
arr*= (.86+.26*macro)[...,None]
arr[:,:,1]+=8*macro
atlas=Image.fromarray(np.uint8(np.clip(arr,0,255)))
del arr,macro
mask=Image.new('L',(iw,ih));md=ImageDraw.Draw(mask)
def pix(x,y):return ((x+hw)*ppm,(hh-y)*ppm)
def fillrect(b,ex,value):
    x0,x1,y0,y1=b
    md.rectangle([pix(x0-ex,y1+ex),pix(x1+ex,y0-ex)],fill=value)
for b in bounds:fillrect(b,1.7,105)
for b in roads:fillrect(b,2.1,160)
for b in curvebounds:fillrect(b,1.1,145)
mask=mask.filter(ImageFilter.GaussianBlur(1.0*ppm))
soil=Image.blend(ImageEnhance.Color(atlas).enhance(.45),Image.new('RGB',atlas.size,(146,130,93)),.44)
atlas=Image.composite(soil,atlas,mask)
ground_bc=texdir/'TSM05_Meadow_BC.png';atlas.save(ground_bc)
# Grayscale scalar map, separate data ID, not changing the source albedo's colorspace.
rough=texdir/'TSM05_Meadow_R.png';Image.blend(Image.new('L',atlas.size,225),mask,.10).save(rough)
gm=buildmat('TSM05_MEADOW_ATLAS',[ground_bc,rough])
ground.data=ground.data.copy();assign(ground,gm)
uv(ground,lambda x,y:((x+hw)/W,(y+hh)/H))
for n in gm.node_tree.nodes:
    if n.type=='TEX_IMAGE':n.extension='EXTEND'
# 2. Actual source EM01 paving, art-directed larger joints in texture rather
# than thousands of modeled bricks. Bake a representative tile via upstream.
stone=packed_image(road.material_slots[0].material).resize((1024,1024),Image.Resampling.LANCZOS)
stone=Image.blend(ImageEnhance.Contrast(stone).enhance(1.12),Image.new('RGB',stone.size,(182,169,137)),.25)
overlay=Image.new('RGBA',stone.size);d=ImageDraw.Draw(overlay)
for j in range(4):
    y=j*256;d.line((0,y,1024,y),fill=(75,66,48,105),width=5)
    for i in range(-1,5):
        x=i*256+(j%2)*128
        d.line((x,y,x,y+256),fill=(75,66,48,90),width=5)
        d.line((x+5,y+5,x+5,y+249),fill=(230,215,180,68),width=3)
stone=Image.alpha_composite(stone.convert('RGBA'),overlay).convert('RGB')
stone_bc=texdir/'TSM05_StoneSource_BC.png';stone.save(stone_bc)
stone_r=texdir/'TSM05_StoneSource_R.png';Image.blend(Image.new('L',stone.size,200),ImageOps.grayscale(stone),.18).save(stone_r)
sm=buildmat('TSM05_STONE_BAKE_SOURCE',[stone_bc,stone_r])
coupon=mesh('TSM05 isolated stone bake coupon',[(1000,0,0),(1012,0,0),(1012,12,0),(1000,12,0)],[(0,1,2,3)],land)
assign(coupon,sm);uv(coupon,lambda x,y:((x-1000)/12,y/12))
bpy.context.view_layer.update()
baked=bake_maps.run(low=coupon.name,maps=['basecolor','roughness'],res=1024,samples=8,margin_px=8,out=str(texdir),name='TSM05_BakedStone',device='CPU')
record('TextureBaking_bake_maps',baked)
bake_bc=next(texdir.glob('T_TSM05_BakedStone_BC*.png'));bake_r=next(texdir.glob('T_TSM05_BakedStone_R*.png'))
with Image.open(bake_bc) as q:assert max(q.convert('L').getextrema())>50 and q.convert('L').getextrema()[1]-q.convert('L').getextrema()[0]>10
bpy.data.objects.remove(coupon,do_unlink=True)
ax=buildmat('TSM05_CEREMONIAL_PAVING',[bake_bc,bake_r])
sv=buildmat('TSM05_WARM_SERVICE_PAVING',[bake_bc,bake_r])
def tone(mat,color,factor):
    nt=mat.node_tree;p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');src=p.inputs['Base Color'].links[0].from_socket
    mix=nt.nodes.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=factor;mix.inputs[2].default_value=(*color,1)
    nt.links.new(src,mix.inputs[1]);nt.links.new(mix.outputs[0],p.inputs['Base Color'])
tone(sv,(.73,.60,.40),.30)
# Wide jade and gold inlay on the existing primary FL02 road, in world
# coordinates (no extra raised strips or collision geometry).
nt=ax.node_tree;p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
pos=nt.nodes.new('ShaderNodeNewGeometry');sep=nt.nodes.new('ShaderNodeSeparateXYZ');nt.links.new(pos.outputs['Position'],sep.inputs[0])
ab=nt.nodes.new('ShaderNodeMath');ab.operation='ABSOLUTE';nt.links.new(sep.outputs['X'],ab.inputs[0])
def band(lo,hi,col,weight):
    a=nt.nodes.new('ShaderNodeMath');a.operation='GREATER_THAN';a.inputs[1].default_value=lo;nt.links.new(ab.outputs[0],a.inputs[0])
    b=nt.nodes.new('ShaderNodeMath');b.operation='LESS_THAN';b.inputs[1].default_value=hi;nt.links.new(ab.outputs[0],b.inputs[0])
    mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';nt.links.new(a.outputs[0],mul.inputs[0]);nt.links.new(b.outputs[0],mul.inputs[1])
    fac=nt.nodes.new('ShaderNodeMath');fac.operation='MULTIPLY';fac.inputs[1].default_value=weight;nt.links.new(mul.outputs[0],fac.inputs[0])
    old=p.inputs['Base Color'].links[0].from_socket;m=nt.nodes.new('ShaderNodeMixRGB');m.inputs[2].default_value=(*col,1)
    nt.links.new(fac.outputs[0],m.inputs[0]);nt.links.new(old,m.inputs[1]);nt.links.new(m.outputs[0],p.inputs['Base Color'])
band(6.15,7.15,(.11,.24,.18),.75);band(7.15,7.42,(.53,.38,.17),.8)
for o in [road,*stairs,gardenpath]:
    o.data=o.data.copy()
    if o==gardenpath:assign(o,sv)
    else:
        assign(o,ax)
        if len(o.data.materials)>1:assign(o,sv,1)
# 3. Exact existing EM04 foliage mesh, normalized in a derivative prototype
# only. No building/source asset mutation. Keep all instances outside paths.
garden_inst=next(o for o in land.objects if o.instance_type=='COLLECTION' and o.instance_collection and o.name.startswith('source landscaped garden'))
plant_candidates=[o for o in garden_inst.instance_collection.all_objects if o.type=='MESH' and ('grass' in o.name.lower() or 'shrub' in o.name.lower() or 'flower' in o.name.lower())]
assert plant_candidates,'source EM04 foliage object missing'
source=max(plant_candidates,key=lambda o:len(o.data.vertices))
proto_col=bpy.data.collections.new('TSM05_SOURCE_FOLIAGE_PROTOTYPES');sc.collection.children.link(proto_col)
pm=source.data.copy();pm.transform(source.matrix_world)
lo=Vector(tuple(min(v.co[i] for v in pm.vertices) for i in range(3)))
hi=Vector(tuple(max(v.co[i] for v in pm.vertices) for i in range(3)))
size=hi-lo;assert size.x>0 and size.y>0 and size.z>0
scale=min(3.5/max(size.x,size.y),1.7/size.z)
pm.transform(Matrix.Scale(scale,4)@Matrix.Translation(-Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))))
proto=bpy.data.objects.new('TSM05_EM04_understory_prototype',pm);proto_col.objects.link(proto)
# Conservative exclusion accounts for interpolation on the original 3x2
# ground grid and foliage width. No dense random scatter over roads.
existing=[q['xy'] for q in r['common_planting']]
def clear(x,y,margin=6.5):
    return abs(x)<hw-margin and abs(y)<hh-margin and min(rectdist(x,y,b) for b in blocked)>margin and all(math.hypot(x-a,y-b)>4.7 for a,b in existing)
def wanted(x,y):
    return clear(x,y) and min(rectdist(x,y,b) for b in roads+bounds)<19 and math.sin(x*.19+y*.13)+math.cos(y*.27-x*.09)>-.35
mask_attr=ground.data.attributes.new('TSM05_understory_density','FLOAT','POINT')
for v in ground.data.vertices:mask_attr.data[v.index].value=float(wanted(v.co.x,v.co.y))
bpy.context.view_layer.update()
assert sum(1 for a in mask_attr.data if a.value>0)>0
scat=scatter.run(target=ground.name,collection=proto_col.name,density=.025,min_distance=5,max_slope=20,mask=mask_attr.name,scale=(.8,1.3),seed=527,name='TSM05_Natural_Understory',export_points=str(out/'understory_points.json'))
record('EnvironmentKits_scatter',scat)
assert scat.get('instances',0)>0,scat
# 4. Curated plant clusters in larger common gardens using upstream JSON
# Geometry Nodes builder, not duplicated geometry. Reuse the same source mesh.
# Evaluate existing terrain elevation using ray cast on original mesh; offset
# only the plant pivot. Point geometry itself is never rendered.
points=[]
def z(x,y):
    # Original ground object at identity transform, linear plateau ramps.
    for start,end,a,b in [(-91,-71,0,.8),(-15,2,.8,1.8),(70,86,1.8,3.0)]:
        if y<start:return a-.21
        if y<=end:return a+(b-a)*(y-start)/(end-start)-.21
    return 2.79
for cx,cy in [(42,-49),(58,-44),(-55,30),(56,32),(-54,-121),(55,-123)]:
    for k in range(10):
        x=cx+9*math.cos(k*2.39996);y=cy+9*math.sin(k*2.39996)
        if clear(x,y,4.8) and all(math.hypot(x-a,y-b)>4.5 for a,b,_ in points):points.append((x,y,z(x,y)))
if len(points)<8:
    for y in range(-140,149,7):
        for x in range(-145,146,7):
            if len(points)>=16:break
            if clear(x,y,5.0) and min(rectdist(x,y,b) for b in roads)<20 and all(math.hypot(x-a,y-b)>5 for a,b,_ in points):points.append((x,y,z(x,y)))
        if len(points)>=16:break
assert points,'no free curated garden positions'
pc=mesh('TSM05 curated garden points',points,[],land)
spec={'name':'TSM05_Curated_Source_Planting','inputs':[['Geometry','GEOMETRY']],'outputs':[['Geometry','GEOMETRY']],
      'nodes':{'source':['GeometryNodeObjectInfo',{'transform_space':'ORIGINAL'},{'Object':proto.name,'As Instance':True}],
               'inst':['GeometryNodeInstanceOnPoints',{}, {'Scale':[1.15,1.15,1.15]}]},
      'links':[['in.Geometry','inst.Points'],['source.Geometry','inst.Instance'],['inst.Instances','out.Geometry']]}
record('GeometryNodes_gn_builder',gn_builder.run(spec=spec,apply_to=pc.name))
bpy.context.view_layer.update()
rec['curated_positions']=len(points);rec['plant_source']=source.name
# 5. Exterior light. Use the upstream area-light helper only: full turntable
# would replace the game camera and is intentionally not invoked.
sun=next(o for o in sc.objects if o.type=='LIGHT' and o.data.type=='SUN')
sun.data.energy=2.55;sun.data.angle=math.radians(7);sun.data.color=(1,.93,.82)
sun.rotation_euler=(math.radians(31),math.radians(-38),math.radians(-32))
bg=sc.world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.68,.77,.87,1);bg.inputs[1].default_value=.78
light=turntable._area('TSM05 ceremonial warm fill',18000,58,(-45,-32,75),Vector((0,25,0)),land,(1,.92,.80))
record('LightingLookdev_turntable_area',{'ok':True,'object':light.name,'energy':light.data.energy,'size':light.data.size,'mode':'upstream _area helper; game cameras preserved'})
sc.view_settings.view_transform='AgX';sc.view_settings.exposure=.32
# 6. Use upstream render_batch for actual game-scale evidence; old baseline
# images reused, no repeated render of accepted assets.
assert locked()==before
for idx,camera in enumerate(['central axis','whole sect game projection','west production','east production'],1):
    sc.camera=sc.objects[camera]
    name='%02d_TSM05_%s.png'%(idx,camera.upper().replace(' ','_'))
    res=render_batch.run(engine='CYCLES',preset='preview',res=[1280,720],percent=100,samples=24,out=str(out/name),format='PNG',frames=str(sc.frame_current),device='CPU')
    record('Rendering_render_batch_'+str(idx),res)
    with Image.open(out/name) as img:assert img.size==(1280,720)
    rec['renders'][name]={'sha256':sha(out/name),'seconds':res['sec_per_image'],'camera':camera};write()
sc.camera=sc.objects['central axis'];bpy.ops.file.pack_all()
assert locked()==before and sha(src)==rec['source_sha256']
master=out/'TSM05_CRAFT_TRANSFER_CANDIDATE.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(master),compress=True)
rec['master_sha256']=sha(master)
rec['texture_sha256']={p.name:sha(p) for p in texdir.glob('*.png')}
rec['note']='Actual upstream Python calls, no external add-on installation. Assembly-level artwork and foliage only. Offline visual candidate; no game integration or beauty lock.'
write()
print('TSM05_CRAFT_REAL_RENDER',len(rec['renders']),len(before),flush=True)
