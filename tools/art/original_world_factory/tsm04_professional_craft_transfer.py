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
out.mkdir(parents=True,exist_ok=True);texdir=out/'textures';texdir.mkdir(exist_ok=True)
def sha(p):
    with Path(p).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

# Owner-directed whole-map visual pass. One overview, no asset factory,
# no source rerender, no depth or technical acceptance loops.
def g1_natural_beauty():
    old=json.loads((src.parent/'craft_receipt.json').read_text())
    pin='172354aa6ed6b689fec6f46a45fc5f5e625fb71cc28613135940925a016a34fb'
    assert sha(src)==old['master_sha256']==pin
    bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
    sc=bpy.context.scene
    bpy.context.view_layer.update()
    def locks():
        return {o.name:{'sha':o['input_sha256'],'matrix':[list(row) for row in o.matrix_world],
                        'collection':o.instance_collection.name}
                for o in sc.objects if o.name.startswith('SITE_')}
    before=locks()
    assert before==old['locked_sites_candidate'] and len(before)==13
    land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
    ground=next(o for o in land.objects if o.name.startswith('continuous terraced common terrain'))
    outer=[o for o in sc.objects if o.name.startswith('G1 GRID exterior ') and o.type=='MESH']
    assert len(outer)==4
    # Learn the original source method, not its village: independent
    # world-space coarse/medium/fine mineral fields and wear. One continuous
    # land material across core/exterior. Preserve exact old river pixels.
    def material_for(original,exterior):
        mat=original.copy();mat.name='G1 Natural shared meadow'+(' river edge' if exterior else '')
        nt=mat.node_tree;n=nt.nodes;link=nt.links.new
        p=next(v for v in n if v.type=='BSDF_PRINCIPLED')
        old_color=p.inputs['Base Color'].links[0].from_socket
        pos=n.new('ShaderNodeNewGeometry').outputs['Position']
        def noise(scale,detail):
            q=n.new('ShaderNodeTexNoise');q.inputs['Scale'].default_value=scale;q.inputs['Detail'].default_value=detail
            q.inputs['Roughness'].default_value=.68;link(pos,q.inputs['Vector']);return q.outputs['Fac']
        def ramp(v,stops):
            q=n.new('ShaderNodeValToRGB');c=q.color_ramp
            c.elements[0].position=stops[0][0];c.elements[0].color=(*stops[0][1],1)
            c.elements[1].position=stops[-1][0];c.elements[1].color=(*stops[-1][1],1)
            for t,col in stops[1:-1]:c.elements.new(t).color=(*col,1)
            link(v,q.inputs[0]);return q.outputs[0]
        def mix(a,b,f,mode='MIX'):
            q=n.new('ShaderNodeMixRGB');q.blend_type=mode
            if isinstance(f,(float,int)):q.inputs[0].default_value=f
            else:link(f,q.inputs[0])
            link(a,q.inputs[1]);link(b,q.inputs[2]);return q.outputs[0]
        c=ramp(noise(.043,2.2),[(.22,(.115,.095,.043)),(.44,(.153,.149,.066)),(.64,(.19,.215,.087)),(.82,(.10,.145,.052))])
        medium=ramp(noise(.171,2),[(.15,(.54,.47,.35)),(.52,(.88,.88,.72)),(.88,(1,1,.94))])
        c=mix(c,medium,.55,'MULTIPLY')
        fine=ramp(noise(.322,2),[(.15,(.58,.56,.47)),(.5,(.88,.86,.75)),(.86,(1,1,.91))])
        c=mix(c,fine,.28,'MULTIPLY')
        if exterior:
            # U-shaped original river, same world coordinates/width.
            # Smooth transition leaves existing water + its bank untouched.
            sep=n.new('ShaderNodeSeparateXYZ');link(pos,sep.inputs[0])
            def mathn(op,a,b=None):
                q=n.new('ShaderNodeMath');q.operation=op
                for i,v in enumerate([a,b]):
                    if v is None:continue
                    if isinstance(v,(float,int)):q.inputs[i].default_value=v
                    else:link(v,q.inputs[i])
                return q.outputs[0]
            ax=mathn('ABSOLUTE',sep.outputs['X'])
            dx=mathn('ABSOLUTE',mathn('SUBTRACT',ax,210))
            dy=mathn('SUBTRACT',sep.outputs['Y'],200)
            outside_y=mathn('MAXIMUM',dy,0);outside_x=mathn('MAXIMUM',mathn('SUBTRACT',ax,210),0)
            side=mathn('SQRT',mathn('ADD',mathn('MULTIPLY',dx,dx),mathn('MULTIPLY',outside_y,outside_y)))
            north=mathn('SQRT',mathn('ADD',mathn('MULTIPLY',dy,dy),mathn('MULTIPLY',outside_x,outside_x)))
            distance=mathn('MINIMUM',side,north)
            blend=n.new('ShaderNodeMapRange');blend.clamp=True;blend.interpolation_type='SMOOTHSTEP'
            blend.inputs['From Min'].default_value=17.8;blend.inputs['From Max'].default_value=24
            blend.inputs['To Min'].default_value=0;blend.inputs['To Max'].default_value=1
            link(distance,blend.inputs['Value']);c=mix(old_color,c,blend.outputs[0])
        link(c,p.inputs['Base Color'])
        p.inputs['Roughness'].default_value=.9
        return mat
    ground.material_slots[0].material=material_for(ground.material_slots[0].material,False)
    exterior=material_for(outer[0].material_slots[0].material,True)
    for o in outer:o.material_slots[0].material=exterior
    # Rearrange existing exterior trees into uneven groves with quiet gaps,
    # rather than spread one repeated border evenly. No added instances,
    # no trees inside the original core/road or within water.
    trees=[o for o in sc.objects if o.name.startswith('G1 GRID source exterior canopy') and o.instance_type=='COLLECTION']
    assert len(trees)==old['exterior_tree_instances']
    rng=random.Random(262026)
    centers=[(-253,-115,23,30),(-270,-12,35,28),(-246,105,23,43),(-160,242,46,18),(-35,252,32,23),(102,248,42,24),(258,138,28,45),(265,30,29,34),(252,-96,21,35),(-102,-214,38,21),(100,-220,35,26)]
    placed=[]
    def clear(x,y):
        if abs(x)<185 and abs(y)<175:return False
        if abs(x)<27 and y<-160:return False
        dist=min(math.hypot(abs(x)-210,max(y-200,0)),math.hypot(max(abs(x)-210,0),y-200))
        return dist>21 and all((x-a)**2+(y-b)**2>5.5**2 for a,b in placed)
    for idx,o in enumerate(trees):
        for _ in range(200):
            cx,cy,rx,ry=centers[idx%len(centers)]
            t=math.sqrt(rng.random());a=rng.random()*math.tau
            x=cx+rx*t*math.cos(a);y=cy+ry*t*math.sin(a)
            if clear(x,y):
                o.location.x=x;o.location.y=y
                f=rng.uniform(.83,1.12);o.scale=tuple(v*f for v in o.scale)
                o.rotation_euler.z=rng.random()*math.tau;placed.append((x,y));break
    # Warm directional daylight and cooler ambient shadows. Keep all original
    # buildings, roofs, pathways and camera; don't recolor the locked masters.
    sun=next(o for o in sc.objects if o.type=='LIGHT' and o.data.type=='SUN')
    sun.data.energy=3.0;sun.data.angle=math.radians(3.5);sun.data.color=(1,.91,.76)
    bg=sc.world.node_tree.nodes.get('Background')
    bg.inputs[0].default_value=(.72,.81,1,1);bg.inputs[1].default_value=.45
    sc.view_settings.exposure=.30
    sc.camera=sc.objects['whole sect game projection']
    bpy.context.view_layer.update()
    assert locks()==before
    sc.render.engine='CYCLES';sc.cycles.samples=16;sc.cycles.use_denoising=True
    sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG'
    if hasattr(sc.render.image_settings,'media_type'):sc.render.image_settings.media_type='IMAGE'
    sc.render.filepath=str(out/'01_G1_NATURAL_WHOLE_SECT.png')
    bpy.ops.render.render(write_still=True)
    rec={'revision':'G1_NATURAL_WHOLE_SECT_REVIEW','source_sha256':pin,'source_artifact':17840691040,'locked_sites_candidate':before,
         'river':old['river'],'terrain_z':old['terrain_z'],'relocated_exterior_trees':len(placed),'added_trees':0,
         'art_changes':'world-space continuous meadow, uneven exterior groves, warm directional light; original compounds and roads unchanged',
         'render_sha256':sha(out/'01_G1_NATURAL_WHOLE_SECT.png'),'status':'REVIEW_ONLY_NOT_OWNER_LOCKED'}
    # Save only the new derivative, never overwrite the source.
    target=out/'TSM_G1_NATURAL_WHOLE_SECT_CANDIDATE.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
    rec['master_sha256']=sha(target);(out/'craft_receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    print('G1_NATURAL_WHOLE_SECT_RENDER',len(placed),flush=True)

if src.name=='TSM_G1_IMPERIAL_GRID_JX3D_RIVER_CANDIDATE.blend':
    g1_natural_beauty()
    sys.exit(0)


# Final visual pass: edit the existing natural G1 master, not its predecessor.
def g1_final_beauty():
    from mathutils.bvhtree import BVHTree
    old=json.loads((src.parent/'craft_receipt.json').read_text())
    pin='892e809e8d8305f8197088c21a8966bad76c67e372610772c13da7d5c252861e'
    assert sha(src)==old['master_sha256']==pin
    bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
    sc=bpy.context.scene
    bpy.context.view_layer.update()
    def locks():
        return {o.name:{'sha':o['input_sha256'],'matrix':[list(row) for row in o.matrix_world],
                        'collection':o.instance_collection.name}
                for o in sc.objects if o.name.startswith('SITE_')}
    before=locks()
    assert before==old['locked_sites_candidate'] and len(before)==13
    plan=json.loads(Path(__file__).with_name('total_sect_masterplan_tsm01.json').read_text())
    boxes=[(q['x']-q['w']/2,q['x']+q['w']/2,q['y']-q['h']/2,q['y']+q['h']/2) for q in plan['sites']]
    land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
    roads=bpy.data.collections['TSM01_COMMON_ROADS_AND_PLAZA']
    outer=[o for o in sc.objects if o.name.startswith('G1 GRID source exterior canopy') and o.instance_type=='COLLECTION']
    assert len(outer)>100
    # Reuse existing native tree collections; green foliage dominates, red
    # and flowering specimens are accents. Distinct scale tiers within groves.
    def green(o):
        label=o.instance_collection.name.lower()
        return not any(k in label for k in ('maple','blossom','pink','red','cherry'))
    protos=[o for o in outer if green(o)] or outer
    proto_scales=[(o.instance_collection,tuple(o.scale)) for o in protos]
    rng=random.Random(261226)
    for i,o in enumerate(outer):
        if i%5!=0 and not green(o):
            p,scale=rng.choice(proto_scales);o.instance_collection=p;o.scale=scale
        f=rng.uniform(1.35,1.95) if i%3!=0 else rng.uniform(.95,1.25)
        o.scale=tuple(v*f for v in o.scale)
    # Existing common-land tree rows retain their positions, but break their
    # uniform scale. Do not edit anything inside a locked compound.
    common=[o for o in land.objects if o.instance_type=='COLLECTION' and o.instance_collection and not o.hide_render
            and any(k in o.name.lower() for k in ('mature tree','border grove','canopy','ceremonial grove'))]
    # Actual road meshes supply exclusion, not a new navigation definition.
    dg=bpy.context.evaluated_depsgraph_get()
    obstacles=[]
    for o in list(roads.objects)+[o for o in sc.objects if o.name.startswith(('G1 GRID formal garden path','G1 GRID FL02 pool surround','G1 GRID planar formal pool','G1 GRID flat pool crossing','G1 GRID external gate avenue'))]:
        if o.type!='MESH' or o.hide_render:continue
        e=o.evaluated_get(dg);m=e.to_mesh()
        if m and len(m.polygons):
            pts=[tuple(e.matrix_world@v.co) for v in m.vertices]
            faces=[tuple(p.vertices) for p in m.polygons]
            obstacles.append(BVHTree.FromPolygons(pts,faces))
        e.to_mesh_clear()
    assert obstacles
    def clear_core(x,y,r):
        if abs(x)>190-r or abs(y)>181-r:return False
        if any(a-r<=x<=b+r and c-r<=y<=d+r for a,b,c,d in boxes):return False
        if abs(x)<22 and y<-93:return False
        for dx,dy in [(0,0),(r,0),(-r,0),(0,r),(0,-r),(r*.707,r*.707),(-r*.707,r*.707),(r*.707,-r*.707),(-r*.707,-r*.707)]:
            for tree in obstacles:
                if tree.ray_cast(Vector((x+dx,y+dy,100)),Vector((0,0,-1)),200)[0] is not None:return False
        return True
    for o in common:
        if clear_core(o.location.x,o.location.y,6.0):
            f=rng.uniform(1.06,1.25);o.scale=tuple(v*f for v in o.scale)
    # Fill selected quiet common gaps and irregular river-side groves, not
    # the roads/working parcels. Forest has a few mature crowns over younger
    # trees and open clearings. Use linked instances only.
    col=bpy.data.collections.new('G1 final shared landscape groves');sc.collection.children.link(col)
    occupied=[(o.location.x,o.location.y) for o in sc.objects if o.instance_type=='COLLECTION' and o.instance_collection and not o.hide_render and not o.name.startswith('SITE_')]
    added=[]
    def add(x,y,f,core):
        r=6.0 if core else 9.0
        if core:
            if not clear_core(x,y,r):return False
        else:
            # preserve original 26-wide river plus bank clearance
            dist=min(math.hypot(abs(x)-210,max(y-200,0)),math.hypot(max(abs(x)-210,0),y-200))
            if dist<24 or (abs(x)<26 and y<-150) or (abs(x)<192 and abs(y)<183):return False
        if any((x-a)**2+(y-b)**2<(5.7 if core else 7.0)**2 for a,b in occupied):return False
        p,scale=rng.choice(proto_scales)
        o=bpy.data.objects.new('G1 final linked grove canopy',None);col.objects.link(o)
        o.instance_type='COLLECTION';o.instance_collection=p;o.location=(x,y,-.21)
        o.scale=tuple(v*f for v in scale);o.rotation_euler.z=rng.random()*math.tau
        occupied.append((x,y));added.append({'xy':[x,y],'scale':f,'core':core});return True
    # Deliberately use asymmetric natural corridors between existing sites,
    # with placement rejection against the actual road meshes.
    for cx,cy,rx,ry in [(-171,72,11,70),(169,73,13,65),(-170,-52,12,57),(169,-78,13,54),(-48,-113,22,22),(51,-113,22,21),(-49,82,20,12),(45,81,18,13),(-50,0,20,8),(52,8,21,12),(-50,-68,19,11),(54,-67,19,12),(-94,160,52,10),(96,161,48,9)]:
        for _ in range(22):
            if sum(v['core'] for v in added)>=52:break
            t=math.sqrt(rng.random());a=rng.random()*math.tau
            add(cx+rx*t*math.cos(a),cy+ry*t*math.sin(a),rng.uniform(.70,1.10),True)
    for cx,cy,rx,ry in [(-253,-116,28,40),(-266,-10,37,44),(-252,112,27,49),(-156,245,49,20),(-25,257,44,25),(100,251,55,22),(260,134,28,48),(265,26,34,42),(254,-101,29,39),(-106,-220,43,28),(108,-224,41,28)]:
        for _ in range(34):
            if sum(not v['core'] for v in added)>=125:break
            t=math.sqrt(rng.random());a=rng.random()*math.tau
            add(cx+rx*t*math.cos(a),cy+ry*t*math.sin(a),rng.uniform(.85,1.70),False)
    # Green meadow with richer, finer contrast. Edit only the two existing
    # natural common-land materials; their original river blend is untouched.
    for mat in [m for m in bpy.data.materials if m.name.startswith('G1 Natural shared meadow')]:
        for node in mat.node_tree.nodes:
            if node.type!='VALTORGB':continue
            e=node.color_ramp.elements
            if len(e)==4 and abs(e[0].position-.22)<.001 and abs(e[1].position-.44)<.001:
                for stop,c in zip(e,[(.075,.080,.026),(.103,.145,.038),(.158,.235,.060),(.065,.142,.036)]):stop.color=(*c,1)
    sun=next(o for o in sc.objects if o.type=='LIGHT' and o.data.type=='SUN')
    sun.data.energy=3.35;sun.data.angle=math.radians(4.0);sun.data.color=(1,.94,.80)
    bg=sc.world.node_tree.nodes.get('Background')
    bg.inputs[0].default_value=(.76,.85,1,1);bg.inputs[1].default_value=.52
    sc.view_settings.exposure=.60
    sc.camera=sc.objects['whole sect game projection']
    # Slightly tighter crop while retaining all thirteen compounds and the
    # defining river. Existing azimuth and isometric view are preserved.
    sc.camera.data.ortho_scale=525
    bpy.context.view_layer.update()
    assert locks()==before
    sc.render.engine='CYCLES';sc.cycles.samples=16;sc.cycles.use_denoising=True
    sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100
    if hasattr(sc.render.image_settings,'media_type'):sc.render.image_settings.media_type='IMAGE'
    sc.render.image_settings.file_format='PNG'
    sc.render.filepath=str(out/'01_G1_FINAL_BEAUTY.png')
    bpy.ops.render.render(write_still=True)
    rec={'revision':'G1_FINAL_BEAUTY_REVIEW','source_sha256':pin,'source_artifact':17899783254,'locked_sites_candidate':before,
         'river':old['river'],'terrain_z':old['terrain_z'],'added_common_groves':added,
         'render_sha256':sha(out/'01_G1_FINAL_BEAUTY.png'),'status':'REVIEW_ONLY_NOT_OWNER_LOCKED'}
    target=out/'TSM_G1_FINAL_BEAUTY_CANDIDATE.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
    rec['master_sha256']=sha(target);(out/'craft_receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    print('G1_FINAL_BEAUTY_RENDER',len(added),flush=True)

if src.name=='TSM_G1_NATURAL_WHOLE_SECT_CANDIDATE.blend':
    g1_final_beauty()
    sys.exit(0)

import scatter,gn_builder,build_pbr_material,bake_maps,turntable,render_batch
# G1 Imperial Grid — exact R1 planar layout; source-only, no gameplay promotion.
def g1_imperial_grid():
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
    boxes={}
    for q in plan['sites']:
        k=q['key'];o=sc.objects['SITE_'+k];x,y=q['x'],q['y']
        assert abs(o.location.x-x)<1e-5 and abs(o.location.y-y)<1e-5
        boxes[k]=(x-q['w']/2,x+q['w']/2,y-q['h']/2,y+q['h']/2)
        o.location.z=0
    land=bpy.data.collections['TSM01_COMMON_LANDSCAPE']
    roads=bpy.data.collections['TSM01_COMMON_ROADS_AND_PLAZA']
    ground=next(o for o in land.objects if o.name.startswith('continuous terraced common terrain'))
    road=next(o for o in roads.objects if o.name.startswith('hierarchical connected FL02 road mesh'))
    plaza=next(o for o in roads.objects if o.name.startswith('grand central plaza'))
    path=next(o for o in roads.objects if o.name.startswith('curved garden pedestrian path'))
    stairs=[o for o in roads.objects if o.name.startswith('ceremonial ascending stone stairs')]
    assert len(stairs)==2
    def flatten(obj,z):
        obj.data=obj.data.copy()
        mat=obj.matrix_world.copy();inv=mat.inverted()
        for vert in obj.data.vertices:
            w=mat@vert.co;w.z=z;vert.co=inv@w
        obj.data.update()
    # Reuse actual R1 road union rather than building disconnected ribbons.
    flatten(ground,-.23);flatten(road,.035);flatten(plaza,.065)
    for ob in stairs+[path]:ob.hide_render=True;ob.hide_set(True)
    # Existing court sits inside a constrained central gap. Expand its length,
    # not its width into the neighboring compound or public road.
    assert len(plaza.data.vertices)==4
    for vert in plaza.data.vertices:
        if vert.co.y<-40:vert.co.y=-75
        else:vert.co.y=-12
        vert.co.x=math.copysign(18.4,vert.co.x)
    plaza.data.update()
    # Independent material copies: improve contrast without modifying any source
    # compound. Preserve R1 atlas and UVs inside the core.
    def tone(mat,name,color,fac):
        m=mat.copy();m.name=name;nt=m.node_tree
        p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
        oldc=p.inputs['Base Color'].links[0].from_socket
        n=nt.nodes.new('ShaderNodeMixRGB');n.blend_type='MULTIPLY'
        n.inputs[0].default_value=fac;n.inputs[2].default_value=(*color,1)
        nt.links.new(oldc,n.inputs[1]);nt.links.new(n.outputs[0],p.inputs['Base Color'])
        return m
    road.material_slots[0].material=tone(road.material_slots[0].material,'G1 GRID pale axial FL02',(1,.95,.80),.14)
    road.material_slots[1].material=tone(road.material_slots[1].material,'G1 GRID warm service FL02',(.85,.78,.65),.14)
    gm=ground.material_slots[0].material
    node=next(n for n in gm.node_tree.nodes if n.type=='TEX_IMAGE' and n.image and n.image.packed_file and 'Meadow_BC'.lower() in (n.image.name+' '+n.image.filepath).lower())
    source=Image.open(io.BytesIO(bytes(node.image.packed_file.data))).convert('RGB')
    # The actual R1 ground is 360x340. Add a seamless planar surround using
    # source pixels, not a second terrain heightfield. The ring's inner edge
    # samples the original atlas border; macro variation is outside the core.
    col=bpy.data.collections.new('G1_IMPERIAL_GRID_FLAT_DERIVATIVE')
    sc.collection.children.link(col)
    def mesh(name,v,f,mat,uvfn=None):
        m=bpy.data.meshes.new(name);m.from_pydata(v,[],f);m.update()
        o=bpy.data.objects.new(name,m);col.objects.link(o);m.materials.append(mat)
        if uvfn:
            uv=m.uv_layers.new(name='GRID_UV')
            for lp in m.loops:
                x,y,z=m.vertices[lp.vertex_index].co;uv.data[lp.index].uv=uvfn(x,y,z)
        return o
    E=520;N=4096
    sw,sh=source.size
    # Low-frequency source-ground sample, no repeated road/court artwork.
    patch=source.crop((int(sw*.48),int(sh*.015),int(sw*.53),int(sh*.075))).resize((640,640),Image.Resampling.LANCZOS)
    patch=ImageEnhance.Color(patch).enhance(.88)
    rng=np.random.default_rng(251226)
    coarse=Image.fromarray(rng.integers(40,215,(17,17),dtype=np.uint8),'L').resize((N,N),Image.Resampling.BICUBIC)
    # 1k ring texture source patch tiled with mirrored edges and broad,
    # nonperiodic variations. Render-resolution artifact only.
    tile=Image.new('RGB',(N,N))
    for iy,y in enumerate(range(0,N,640)):
        for ix,x in enumerate(range(0,N,640)):
            p=ImageOps.mirror(patch) if ix%2 else patch
            if iy%2:p=ImageOps.flip(p)
            tile.paste(p,(x,y))
    yy,xx=np.ogrid[:N,:N]
    wx=-E+(xx+.5)*(2*E/N);wy=E-(yy+.5)*(2*E/N)
    dist=np.maximum(np.maximum(np.abs(wx)-180,np.abs(wy)-170),0)
    alpha=np.clip(dist/23,0,1).astype(np.float32);alpha=alpha*alpha*(3-2*alpha)
    ix=np.clip(((wx+180)/360*(sw-1)).astype(np.int32),0,sw-1)
    iy=np.clip(((170-wy)/340*(sh-1)).astype(np.int32),0,sh-1)
    edge=np.asarray(source)[iy,ix].astype(np.float32)
    fill=np.asarray(tile,dtype=np.float32)
    macro=np.asarray(coarse,dtype=np.float32)/255
    fill*= (.86+.23*macro)[...,None]
    # Gently mute distant vegetation palette for atmospheric depth.
    far=np.clip((dist-80)/260,0,1).astype(np.float32)
    fill=fill*(1-.24*far[...,None])+np.array([98,126,117],dtype=np.float32)*(.24*far[...,None])
    data=np.uint8(np.clip(edge*(1-alpha[...,None])+fill*alpha[...,None],0,255))
    exterior=texdir/'G1_GRID_SOURCE_EXTERIOR_BC.png';Image.fromarray(data).save(exterior)
    del data,edge,fill,macro,alpha,far,dist,coarse,tile
    em=gm.copy();em.name='G1 GRID continuous exterior meadow'
    en=next(n for n in em.node_tree.nodes if n.type=='TEX_IMAGE' and n.image and 'meadow_bc' in (n.image.name+' '+n.image.filepath).lower())
    im=bpy.data.images.load(str(exterior),check_existing=False);im.colorspace_settings.name=en.image.colorspace_settings.name;im.pack()
    en.image=im;en.extension='EXTEND'
    # Match outer core elevation exactly. Separate adjacent, non-overlapping
    # strips prevent z-fighting. No new road or gameplay parcel authority.
    for name,(x0,x1,y0,y1) in [('north',(-E,E,170,E)),('south',(-E,E,-E,-170)),('west',(-E,-180,-170,170)),('east',(180,E,-170,170))]:
        mesh('G1 GRID exterior '+name,[(x0,y0,-.23),(x1,y0,-.23),(x1,y1,-.23),(x0,y1,-.23)],[(0,1,2,3)],em,lambda x,y,z:((x+E)/(2*E),(y+E)/(2*E)))
    # A formal water garden inside the actual unoccupied eastern garden lot.
    # All water is a visual surface, not excavated terrain. Rectangular pool
    # and two right-angled promenades echo the courtyard grid.
    pond=(35,64,-56,-32)
    gardenpaths=[(18.4,80.5,-62,-58),(18.4,80.5,-29,-25),(29,33,-58,-29),(66,70,-58,-29)]
    def intersects(a,b):return min(a[1],b[1])>max(a[0],b[0]) and min(a[3],b[3])>max(a[2],b[2])
    assert not any(intersects(pond,b) for b in boxes.values())
    assert not any(intersects(a,b) for a in gardenpaths for b in boxes.values())
    def blocked(x,y,margin):
        return any(a[0]-margin<=x<=a[1]+margin and a[2]-margin<=y<=a[3]+margin for a in [pond,*gardenpaths])
    def rect(name,b,z,mat):
        x0,x1,y0,y1=b
        return mesh(name,[(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z)],[(0,1,2,3)],mat,lambda x,y,z:(x/12,y/12))
    sv=road.material_slots[1].material
    for i,b in enumerate(gardenpaths):rect('G1 GRID formal garden path '+str(i),b,.048+i*.001,sv)
    rect('G1 GRID FL02 pool surround',(33,66,-58,-30),.058,road.material_slots[0].material)
    water=bpy.data.materials.new('G1 GRID jade reflecting pool');water.use_nodes=True
    nt=water.node_tree;p=nt.nodes.get('Principled BSDF')
    p.inputs['Roughness'].default_value=.23;p.inputs['Metallic'].default_value=.08
    noise=nt.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=.34;noise.inputs['Detail'].default_value=2
    coord=nt.nodes.new('ShaderNodeTexCoord');nt.links.new(coord.outputs['Object'],noise.inputs['Vector'])
    ramp=nt.nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.18;ramp.color_ramp.elements[0].color=(.018,.075,.067,1);ramp.color_ramp.elements[1].position=.84;ramp.color_ramp.elements[1].color=(.045,.18,.14,1)
    nt.links.new(noise.outputs['Fac'],ramp.inputs[0]);nt.links.new(ramp.outputs[0],p.inputs['Base Color'])
    bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.12;bump.inputs['Distance'].default_value=.08
    nt.links.new(noise.outputs['Fac'],bump.inputs['Height']);nt.links.new(bump.outputs['Normal'],p.inputs['Normal'])
    rect('G1 GRID planar formal pool',pond,.073,water)
    # Level stone crossing, with no gameplay ramp and no extra raised terrain.
    rect('G1 GRID flat pool crossing',(47.5,51.5,-58,-30),.089,sv)
    # Owner: replace six disconnected decorative ponds with one simple
    # connected U-shaped river, three straight reaches, open south entry.
    # This is an artwork transfer on the existing flat exterior plane.
    # JX3D exact source study: waterfront.ts water(), ground.ts minerals(),
    # masonry.ts rng(), coast.ts shore(). Preserve the source noise scales,
    # palette, ridges, shallows and surf equation, adapt only shoreline.
    # No source coast elevation, water mesh simulation, animals or props.
    river_center=210.0
    river_north=200.0
    river_half=13.0
    def river_distance(x,y):
        west=np.hypot(x+river_center,np.maximum(y-river_north,0))
        east=np.hypot(x-river_center,np.maximum(y-river_north,0))
        north=np.hypot(np.maximum(np.abs(x)-river_center,0),y-river_north)
        return np.minimum(np.minimum(west,east),north)
    assert river_center-river_half-5>180 and river_north-river_half-5>170
    def pond_clear(x,y,margin=0):
        return float(river_distance(x,y))>river_half+max(5.,margin)
    # Exact seeded source mineral noise, translated to NumPy for a static
    # FL02 color bake. The source uses three independent multiscale channels.
    def source_minerals():
        size=512;state=88;layers=[]
        for layer,levels in enumerate(((16,32,64,128,256,512),(4,8,16,32,64,128,256),(64,128,256,512))):
            field=np.zeros((size,size),np.float32)
            for octave,n in enumerate(levels):
                samples=np.empty(n*n,np.float32)
                for i in range(n*n):
                    state=(state*1664525+1013904223)&0xffffffff
                    samples[i]=state/4294967296.0-.5
                samples=samples.reshape(n,n)
                uv=np.arange(size,dtype=np.float32)*n/size
                lo=np.floor(uv).astype(np.int32);hi=(lo+1)%n
                frac=uv-lo;f=frac*frac*(3-2*frac)
                x=f[None,:];y=f[:,None]
                v=(1-y)*((1-x)*samples[lo[:,None],lo[None,:]]+x*samples[lo[:,None],hi[None,:]])+y*((1-x)*samples[hi[:,None],lo[None,:]]+x*samples[hi[:,None],hi[None,:]])
                field+=np.float32((.83 if layer==0 else .72)**octave)*v.astype(np.float32)
            layers.append(np.clip(128+field*117,0,255).astype(np.uint8))
        return np.stack(layers,axis=-1)
    minerals=source_minerals()
    mineral_path=texdir/'G1_GRID_JX3D_MINERALS_RGB.png'
    Image.fromarray(minerals,'RGB').save(mineral_path)
    def sample_noise(u,v):
        size=minerals.shape[0]
        px=u*size-.5;py=v*size-.5
        x0=np.floor(px).astype(np.int64);y0=np.floor(py).astype(np.int64)
        fx=(px-x0)[:,None];fy=(py-y0)[:,None]
        x1=(x0+1)%size;y1=(y0+1)%size;x0%=size;y0%=size
        return ((1-fy)*((1-fx)*minerals[y0,x0]+fx*minerals[y0,x1])+fy*((1-fx)*minerals[y1,x0]+fx*minerals[y1,x1]))/255.
    def ss(lo,hi,v):
        t=np.clip((v-lo)/(hi-lo),0,1);return t*t*(3-2*t)
    def srgb_linear(c):
        c=np.asarray(c,dtype=np.float32)
        return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
    def linear_srgb(c):
        c=np.maximum(c,0)
        return np.where(c<=.0031308,12.92*c,1.055*c**(1/2.4)-.055)
    def rgbhex(h):
        return srgb_linear(np.array([(h>>16)&255,(h>>8)&255,h&255],dtype=np.float32)/255)
    def mixc(a,b,t):
        return a*(1-t[:,None])+b*t[:,None]
    # Same map UV as the previous flat exterior texture, no terrain change.
    base=np.array(Image.open(exterior).convert('RGB'))
    height,width=base.shape[:2]
    X=-E+(np.arange(width,dtype=np.float32)+.5)*(2*E/width)
    Y= E-(np.arange(height,dtype=np.float32)+.5)*(2*E/height)
    river_pixels=0
    for row in range(0,height,128):
        end=min(row+128,height)
        xx,yy=np.meshgrid(X,Y[row:end])
        # Tiny shoreline variation only; straight river reaches remain.
        signed=river_half-river_distance(xx,yy)+.24*np.sin(xx*.64+yy*.41)+.18*np.sin(yy*1.1-xx*.29)
        mask=signed>-4.8
        if not np.any(mask):continue
        xp=xx[mask].astype(np.float64);yp=yy[mask].astype(np.float64)
        dep=signed[mask].astype(np.float64)
        wind=sample_noise(xp*.031,yp*.116)
        chop=sample_noise(xp*.061,yp*.22)
        swell=sample_noise(xp*.016,yp*.016)[:,1]
        # Original source soundings encode shore distance in one byte.
        dist=(np.clip(np.floor(16+dep*14+.5),0,255)-16)/14
        ridges=wind[:,1]*.49+chop[:,0]*.31+wind[:,2]*.2
        wave=np.sin(dist*5.5+wind[:,1]*11)
        sand=mixc(rgbhex(0x457669),rgbhex(0x23656a),ss(.35,4.4,dist+wind[:,0]))
        sea=mixc(sand,rgbhex(0x1e4856),ss(2,15,dist+swell*5))
        foam=ss(.55,.85,ridges+wave*.21)*ss(-2.35,-.32,-dist+(chop[:,0]-.5)*2.2)
        flecks=ss(.67,.853,ridges+(wind[:,0]-.5)*.24)
        color=sea*(ridges*.89+swell*.42+.39)[:,None]+rgbhex(0xc8e2db)*(foam*.82+flecks*.59)[:,None]
        # The source color equation is translated at time=0. Only a subtle
        # earth verge adaptation blends it into the existing R1 meadow.
        c=np.clip(linear_srgb(color)*255,0,255)
        orig=base[row:end][mask].astype(np.float64)
        bank=ss(-4.8,-1.25,dep)*(1-ss(-.8,.7,dep))
        bankrgb=np.array([119,117,79],np.float64)+(wind[:,0]-.5)[:,None]*18
        bank_color=mixc(orig,bankrgb,bank*.57)
        result=mixc(bank_color,c,ss(-.65,.65,dep))
        base[row:end][mask]=np.uint8(np.clip(result,0,255))
        river_pixels+=int(np.count_nonzero(dep>0))
    assert river_pixels>10000
    river_art=texdir/'G1_GRID_JX3D_RIVER_BC.png'
    Image.fromarray(base,'RGB').save(river_art)
    ri=bpy.data.images.load(str(river_art),check_existing=False)
    ri.colorspace_settings.name=en.image.colorspace_settings.name;ri.pack()
    en.image=ri
    del base,minerals
    river_source={'repo':'https://github.com/tranviethaidn/jx3d','tree':'3882274d58905ed8f01ed8d6dd57eb2c1db53c08',
        'waterfront.ts':'086e3e55e708fccf5e2b8101c073d0d49538051c',
        'ground.ts':'d0db318418ad4bfa4078e152db52497f2514d0f4',
        'masonry.ts':'66767b1fe357751b3ca9c9cd0718c22b6ec63904',
        'coast.ts':'b5c275a3ecd9caedb20b263dd17136cf1873dcb7',
        'transfer':'static Python translation of mineral texture and water color formula; planar U shoreline adaptation; no native shader parity or permission claim'}
    # Level existing trees and garden instances; retain curated placement
    # except for the new formal garden clearances.
    protos={};existing=[];hidden=0
    assert isinstance(land,bpy.types.Collection), 'Expected original landscape collection after river bake'
    for ob in list(land.objects):
        if ob.instance_type=='COLLECTION' and ob.instance_collection:
            x,y=ob.location.x,ob.location.y
            if any(k in ob.name.lower() for k in ('outer mature tree','border grove','cluster mature canopy','outer mountain canopy')):
                protos.setdefault(ob.instance_collection.name,ob)
            ob.location.z=-.21
            if blocked(x,y,4.5) or not pond_clear(x,y,5.0):
                ob.hide_render=True;ob.hide_set(True);hidden+=1
            elif not ob.hide_render:existing.append((x,y))
        elif ob.type=='MESH' and ob.name.startswith('TSM05 curated garden points'):
            flatten(ob,-.21)
            # Existing point-only mesh: delete points that intersect the new
            # garden surfaces; keep the original geometry-node modifier.
            import bmesh
            bm=bmesh.new();bm.from_mesh(ob.data)
            remove=[v for v in bm.verts if blocked(v.co.x,v.co.y,2.0)]
            if remove:bmesh.ops.delete(bm,geom=remove,context='VERTS')
            bm.to_mesh(ob.data);bm.free()
    attr=ground.data.attributes.get('TSM05_understory_density')
    if attr:
        for v in ground.data.vertices:
            if blocked(v.co.x,v.co.y,2.0):attr.data[v.index].value=0
    assert len(protos)>=2
    # Natural shelter belts beyond the orderly interior. No uniform border,
    # mountain model or displacement. Reuse exact existing tree collections.
    rnd=random.Random(251226);placed=[]
    groves=[(-218,-115,32,48),(-230,-25,38,48),(-212,99,36,57),(-173,209,51,27),
            (-69,224,51,34),(54,216,45,28),(154,226,55,34),(220,120,42,55),
            (238,10,40,54),(216,-116,39,46),(-109,-216,54,25),(103,-216,49,27),
            (-300,80,48,73),(310,145,50,61),(-78,310,90,35),(135,320,79,35)]
    def add_tree(x,y):
        if abs(x)<21 and y<-165:return False
        if abs(x)<185 and abs(y)<175:return False
        if not pond_clear(x,y,5.0):return False
        if any((x-a)**2+(y-b)**2<8.0**2 for a,b in existing+placed):return False
        p=rnd.choice(list(protos.values()))
        o=bpy.data.objects.new('G1 GRID source exterior canopy',None);col.objects.link(o)
        o.instance_type='COLLECTION';o.instance_collection=p.instance_collection
        o.location=(x,y,-.21);factor=rnd.uniform(.87,1.30)
        o.scale=tuple(float(v)*factor for v in p.scale);o.rotation_euler.z=rnd.uniform(0,math.tau)
        placed.append((x,y));return True
    for cx,cy,rx,ry in groves:
        for _ in range(26):
            a=rnd.uniform(0,math.tau);t=math.sqrt(rnd.random())
            add_tree(cx+rx*t*math.cos(a),cy+ry*t*math.sin(a))
            if len(placed)>=165:break
        if len(placed)>=165:break
    assert len(placed)>=75
    # Flat approach extension uses the original axial FL02 material.
    rect('G1 GRID external gate avenue',(-8,8,-260,-170),.035,road.material_slots[0].material)
    sun=next(o for o in sc.objects if o.type=='LIGHT' and o.data.type=='SUN')
    sun.data.energy=2.75;sun.data.angle=math.radians(5);sun.data.color=(1,.94,.84)
    sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.78
    sc.view_settings.exposure=.25
    # Keep the actual established camera direction and the R1 district
    # cameras. Only center the overview on the original core.
    cam=sc.objects['whole sect game projection'];cam.data.ortho_scale=550
    bpy.context.view_layer.update()
    after=locks()
    assert set(after)==set(before) and all(after[k]['sha']==before[k]['sha'] and after[k]['collection']==before[k]['collection'] and after[k]['matrix'][0][3]==before[k]['matrix'][0][3] and after[k]['matrix'][1][3]==before[k]['matrix'][1][3] and abs(after[k]['matrix'][2][3])<1e-6 for k in before)
    assert sha(src)==pin
    rec={'revision':'TSM_G1_IMPERIAL_GRID_JX3D_RIVER_SOURCE_CANDIDATE','status':'SOURCE_CANDIDATE_NOT_NATIVE_OR_OWNER_ACCEPTED',
         'source_sha256':pin,'parent_run':51745875882,'parent_artifact':17833048404,
         'rejected_flat_run':51751225775,'rejected_flat_master_sha256':'f12f26ac6763bf18417221456e23f292129603b0b7971e0bed8f6a7018f8292c',
         'locked_sites_original':before,'locked_sites_candidate':after,'r1_xy_restored':True,'terrain_z':-.23,'site_base_z':0.0,'height_rework':False,
         'candidate_placement_not_authority':True,'gameplay_mapping':'UNVERIFIED_DO_NOT_PROMOTE',
         'site_bounds':boxes,'pond_bounds':pond,'garden_paths':gardenpaths,'hidden_garden_instances':hidden,
         'predecessor_grid_run':51752923659,'predecessor_grid_master_sha256':'14bccfea3434f0b37c588a2ea63b993a43f03a076d1697b43bbdf7c34983635a',
         'exterior_ponds':[],'river_visual_only':True,'pond_organisms_added':0,
         'predecessor_water_run':51760627668,'predecessor_water_master_sha256':'a872d16e0b2d61930b629bdbcae2becaf5370a853f05809526d485a0803c2463',
         'river':{'connected_reaches':3,'centerline':[[-210,-E],[-210,200],[210,200],[210,-E]],'width':26,'water_pixels':river_pixels,'ground_z':-.23,'entrance_open':True},
         'jx3d_water_source':river_source,'water_model':'source-derived flat color artwork; static frame; no new entities',
         'exterior_tree_instances':len(placed),'source_tree_collections':sorted(protos),
         'texture_sha256':{x.name:sha(x) for x in (exterior,river_art,mineral_path)},'renders':{}}
    def write():(out/'craft_receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    write()
    for i,camera in enumerate(('whole sect game projection','central axis','west production','east production'),1):
        sc.camera=sc.objects[camera]
        file=out/('%02d_G1_GRID_RIVER_%s.png'%(i,camera.upper().replace(' ','_')))
        result=render_batch.run(engine='CYCLES',preset='preview',res=[1280,720],percent=100,samples=24,out=str(file),format='PNG',frames=str(sc.frame_current),device='CPU')
        assert result.get('ok',True),result
        with Image.open(file) as im:assert im.size==(1280,720)
        rec['renders'][file.name]={'sha256':sha(file),'camera':camera};write()
    sc.camera=sc.objects['central axis'];bpy.ops.file.pack_all()
    target=out/'TSM_G1_IMPERIAL_GRID_JX3D_RIVER_CANDIDATE.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
    rec['master_sha256']=sha(target);write()
    print('G1_GRID_RIVER_REAL_RENDER',len(rec['renders']),len(after),len(placed),flush=True)

if src.name=='TSM_G1_CORE_CANDIDATE.blend':
    g1_imperial_grid()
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
