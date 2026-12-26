"""TSA01: twelve independent offline game-scale compounds. Exact R11 and 26
source libraries are immutable. New functional modules are explicitly candidates.
Render two 1280x720 views per compound; retain editable scene and floor artwork."""
import bpy, math, sys, json, hashlib, random, os, gzip
from pathlib import Path
from mathutils import Vector, Matrix
src,beauty,root,out,deps,group=sys.argv[sys.argv.index('--')+1:]
src,beauty,root,out,deps=map(Path,(src,beauty,root,out,deps))
sys.path.insert(0,str(deps))
from PIL import Image,ImageDraw,ImageOps,ImageEnhance,ImageChops,ImageStat
out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
r11=json.loads((src.parent/'receipt.json').read_text())
assert r11['revision']=='R11_GAME_SCALE_COMPOSITION'
assert sha(src)==r11['master_sha256']=='dbad30c47cbc67fe00f41ea998e8d46c0a2a189ea2afd69cf16fbcac251ee4f1'
capture=beauty/'EM01_ACTUAL_TOP_CAPTURE.png'
assert sha(capture)==r11['source_capture_sha256']
x,y,w,h=r11['source_capture_crop']
patch=Image.open(capture).convert('RGB').crop((x,y,x+w,y+h))
patch=Image.blend(ImageEnhance.Color(patch).enhance(.72),Image.new('RGB',patch.size,(148,139,119)),.13)
index=next(root.rglob('archive-index.json'))
manifests={}
catalog={}
for p in index.parent.glob('*.json'):
    m=json.loads(p.read_text())
    if isinstance(m,dict) and 'source_id' in m and 'assets' in m:
        manifests[m['source_id']]=m
        for a in m['assets']:catalog[a['collection']]=dict(a,source_id=m['source_id'])
assert len(manifests)==26 and len(catalog)==2058
files={p.name:p for p in root.rglob('*.blend')}
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
original=bpy.context.scene
world=original.world
verified=set();loaded={};derived={}
# Extract the approved hall/gate as reusable local-origin assemblies, including
# the actually visible AK instances. Do not modify the original objects/data.
def template(name,objects,pivot):
    c=bpy.data.collections.new(name);c.use_fake_user=True
    for ob in sorted(set(o for o in objects if o is not None),key=lambda o:o.name):
        if ob.hide_render or ob.type not in {'MESH','CURVE','EMPTY','SURFACE','FONT'}:continue
        dup=ob.copy();dup.parent=None;dup.matrix_world=Matrix.Translation(-Vector(pivot))@ob.matrix_world
        dup.hide_render=False;dup.hide_viewport=False;c.objects.link(dup)
    assert len(c.objects)>0,name
    return c
grand=bpy.data.collections['R06_GRAND_ALCHEMY_HALL_3_STOREYS']
prefix=('AK01_main_column_','AK01_second_tier_','AK01_third_tier_','AK02_top_ridge_','AK02_corner_','AK03_','AK04_palace_rail_','tier_','roof_corner_fin_','top_ridge_fin_','top_ridge_pearl_','hall_silk_lantern_')
hall=template('TSA_R11_GRAND_HALL',[*grand.all_objects,*[o for o in original.objects if o.name.startswith(prefix)]],(0,18.1,0))
gate=template('TSA_R11_THROUGH_GATE',bpy.data.collections['R06_THROUGH_GATE_CANDIDATE'].all_objects,(0,-23.5,0))
gallery=bpy.data.collections['AK06_COVERED_PREPARATION_GALLERY']
cabinet=bpy.data.collections['AK06_MEDICINE_CABINET']
prep=bpy.data.collections['AK06_PREPARATION_TABLE']
rack=bpy.data.collections['AK06_HERB_DRYING_RACK']
rail=bpy.data.collections['AK04_RELIEF_BALUSTRADE']
def source(sid,name):
    key=sid+'__'+name;a=catalog[key]
    if key not in loaded:
        path=files[sid+'.blend']
        if sid not in verified:
            assert sha(path)==manifests[sid]['library_sha256'],sid
            verified.add(sid)
        with bpy.data.libraries.load(str(path),link=False) as (inp,dst):
            assert key in inp.collections,key
            dst.collections=[key]
        c=dst.collections[0];assert c and any(o is not None and o.type=='MESH' for o in c.all_objects),key
        c.use_fake_user=True;loaded[key]=c
    return loaded[key],a
E=lambda n,name:source('EM_GLB_EM%02d'%n,name)
A=lambda n,name:source('AM_EDITABLE_AM%02d'%n,name)
G=lambda n,name:source('GV_EDITABLE_GV%02d'%n,name)
J=lambda name:source('JX3D_SECT_GOLDEN_R12',name)
B=lambda name:source('GOLDEN_A_GOLDEN_A',name)
# Shared PBR from approved R11. New worksite objects remain separate candidates.
# Retain every surviving R11 material. Blender can omit unused material
# datablocks when saving a scene; restore only missing entries by the exact
# existing premium_architecture_craft.py shader recipe, never edit R11.
M={}
restored_materials=[]
def mat(name,col,rough,metal=0,scale=12,variation=.15,bump=.025):
    m=bpy.data.materials.new('AK_'+name);m.use_nodes=True;m.diffuse_color=(*col,1)
    nt=m.node_tree;n=nt.nodes;p=n.get('Principled BSDF')
    p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
    tex=n.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=scale;tex.inputs['Detail'].default_value=3
    ramp=n.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color=(*(max(0,v*(1-variation)) for v in col),1)
    ramp.color_ramp.elements[1].color=(*(min(1,v*(1+variation)) for v in col),1)
    nt.links.new(tex.outputs['Fac'],ramp.inputs[0]);nt.links.new(ramp.outputs[0],p.inputs['Base Color'])
    bn=n.new('ShaderNodeBump');bn.inputs['Strength'].default_value=.22;bn.inputs['Distance'].default_value=bump
    nt.links.new(tex.outputs['Fac'],bn.inputs['Height']);nt.links.new(bn.outputs['Normal'],p.inputs['Normal'])
    M[name]=m;return m

recipes=[
 ('lacquer',(.29,.042,.021),.39,0,7,.19,.018),('timber',(.30,.14,.055),.59,0,8,.27,.03),
 ('teal',(.032,.165,.135),.43,0,10,.22,.012),('gold',(.58,.30,.067),.32,.76,13,.19,.018),
 ('bronze',(.19,.115,.055),.39,.80,18,.30,.03),('iron',(.037,.034,.028),.56,.63,15,.21,.022),
 ('stone',(.37,.39,.385),.75,0,16,.19,.035),('stone_edge',(.46,.46,.415),.73,0,15,.15,.025),
 ('recess',(.10,.12,.115),.78,0,14,.20,.018),('darkwood',(.105,.045,.021),.56,0,9,.2,.02),
 ('cream',(.68,.59,.40),.43,0,10,.15,.01),('herb',(.19,.28,.07),.83,0,15,.28,.015),
 ('ember',(.38,.045,.007),.42,0,15,.3,.02)]
for args in recipes:
    key=args[0]
    existing=bpy.data.materials.get('AK_'+key)
    if existing is not None:
        M[key]=existing
        continue
    m=mat(*args)
    restored_materials.append(m.name)
    if key=='ember':
        p=m.node_tree.nodes.get('Principled BSDF')
        p.inputs['Emission Color'].default_value=(1,.12,.012,1)
        p.inputs['Emission Strength'].default_value=1.9
print('TSA01_RESTORED_AK_MATERIALS',restored_materials,flush=True)
def material(name,color,rough=.8,metal=0):
    m=bpy.data.materials.new('TSA_'+name);m.use_nodes=True;m.diffuse_color=(*color,1)
    p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*color,1);p.inputs['Roughness'].default_value=rough;p.inputs['Metallic'].default_value=metal
    return m
M['water']=material('deep jade water',(.035,.18,.16),.22,.10)
M['soil']=material('garden soil',(.16,.12,.071),.92)
M['ore']=material('ore dark mineral',(.14,.18,.19),.58,.35)
M['cloth']=material('pale woven bedding',(.48,.44,.29),.87)
M['green']=material('garden inset',(.12,.22,.09),.9)
M['portal_shadow']=material('unlit deep mine recess',(.008,.006,.004),1)
M['cliff']=mat('TSA03_cliff',(.23,.20,.15),.91,0,3.6,.32,.17)
M['kiln']=mat('TSA03_firebrick',(.25,.12,.065),.85,0,7,.26,.045)
# Broad water response, actual material surface not a solid blue marker.
wp=M['water'].node_tree.nodes.get('Principled BSDF')
wp.inputs['Base Color'].default_value=(.012,.052,.032,1)
wp.inputs['Roughness'].default_value=.39
wp.inputs['Specular IOR Level'].default_value=.22
wn=M['water'].node_tree.nodes.new('ShaderNodeTexNoise');wn.inputs['Scale'].default_value=7
wb=M['water'].node_tree.nodes.new('ShaderNodeBump');wb.inputs['Strength'].default_value=.26;wb.inputs['Distance'].default_value=.045
M['water'].node_tree.links.new(wn.outputs['Fac'],wb.inputs['Height'])
M['water'].node_tree.links.new(wb.outputs['Normal'],wp.inputs['Normal'])
groups={'B':['linh_forest','mine'],'G2':['talisman_study','formation_study']}
G2=group=='G2'
G2G=G2 and os.environ.get('TMB_G2_GOLDEN_SECT')=='1'
G2P=G2 and os.environ.get('TMB_G2_PREMIUM')=='1' and not G2G
G2T=G2 and (G2G or G2P or os.environ.get('TMB_G2_TALISMAN_REFINE')=='1')
if G2T:groups['G2']=['talisman_study']
revision='G2_JX3D_PREMIUM_R3_SOURCE_CANDIDATE' if G2P else ('G2_TALISMAN_R2_SOURCE_CANDIDATE' if G2T else ('G2_WORKSPACE_SOURCE_CANDIDATE' if G2 else 'TSA04_TERRAIN_CLOSURE'))
if G2G:
    revision='G2_GOLDEN_PREMIUM_TALISMAN_ACADEMY_CANDIDATE'
    golden=Path(os.environ['TMB_G2_GOLDEN_INPUT'])
    study=golden/'study'
    gm=json.loads((golden/'exact'/'exact_manifest.json').read_text())
    assert gm['beauty_sha256']=='21a4b97b54b4244aeba2cb6ea53e45e75fa9c479297f4353272c093e2220d7e3'
    assert sha(golden/'exact'/'GOLDEN_EXACT_BEAUTY.png')==gm['beauty_sha256']
    assert sha(golden/'EM01_SOURCE_FLAGSTONE_COLOR.png')=='8db7be5fb8925087757ea43804d41691a2827331e00ee7f5de9a107d4905e66c'
    texrows=json.loads((study/'source_texture_index.json').read_text())
    assert len(texrows)==5
    for row in texrows:assert sha(study/row['file'])==row['sha256']
    assert json.loads((study/'transfer_receipt.json').read_text())['source_commit']=='3882274d58905ed8f01ed8d6dd57eb2c1db53c08'
    # Keep one source-based derivative per collection; do not import a second
    # copy of the existing academy or vegetation libraries.
if G2P:
    premium=Path(os.environ['TMB_G2_PREMIUM_INPUT'])
    prior=json.loads((premium/'r2'/'receipt.json').read_text())
    assert sha(next((premium/'r2').glob('*.blend')))==prior['master_sha256']=='448ab3308d736dce6851fcd2dd449557dc6565778a4f930e211fd48156d2b125'
    minerals=premium/'G1_GRID_JX3D_MINERALS_RGB.png'
    assert sha(minerals)=='78ee652a93fd71fbc06477b5971eef3b09d9025bb64573e24acd62905857e205'
    srcman=json.loads((premium/'JX3D_SOURCE_MANIFEST.json').read_text())
    assert srcman['commit']=='3882274d58905ed8f01ed8d6dd57eb2c1db53c08' and srcman['tree']=='0fa06433693d9f48f2ceb6b42c03202cecc9057f'
    source_pins={r['path']:r['sha256'] for r in srcman['records']}
    assert len(source_pins)==177
sizes={'gate':(72,54),'main_hall':(80,68),'cultivation':(60,52),'ren_than_duong':(64,54),
       'forge':(64,54),'spirit_field':(66,54),'linh_forest':(66,60),'mine':(68,58),
       'warehouse':(62,50),'residence':(70,58),'medicine':(60,50),'guidance':(60,50),
       'talisman_study':(46,40),'formation_study':(46,40)}
assert group in groups
def build(key):
    W,H=sizes[key]; hw,hh=W/2,H/2
    prefix='G2' if G2 else 'TSA04'
    scene=bpy.data.scenes.new(prefix+'_'+key);scene.world=world
    site=bpy.data.collections.new(prefix+'_SITE_'+key);scene.collection.children.link(site)
    rng=random.Random(20261224+sum(ord(q) for q in key))
    placements=[];regions=[];new=[];features=[];r2_notes=[]
    def instance(c,name,x,y,z=0,scale=1,rot=0,provenance='R11 approved pilot module'):
        ob=bpy.data.objects.new(name,None);site.objects.link(ob)
        ob.instance_type='COLLECTION';ob.instance_collection=c
        ob.location=(x,y,z);ob.scale=(scale,)*3 if isinstance(scale,(int,float)) else scale
        ob.rotation_euler.z=math.radians(rot)
        placements.append(dict(name=name,collection=c.name,position=list(ob.location),scale=list(ob.scale),rotation=rot,provenance=provenance))
        return ob
    def asset(a,name,x,y,w,d=None,z=.03,rot=0,flat=False,maxh=None):
        c,m=a;dx,dy,dz=m['size'];d=w if d is None else d
        t=math.radians(rot);co=abs(math.cos(t));si=abs(math.sin(t))
        s=min(w/(co*dx+si*dy),d/(si*dx+co*dy))
        if maxh and dz>1e-6:s=min(s,maxh/dz)
        scale=(w/dx,d/dy,1) if flat and rot==0 else s
        return instance(c,name,x,y,z,scale,rot,m['source_id']+' / '+manifests[m['source_id']]['library_sha256'])
    def mesh(name,verts,faces,mat,smooth=False):
        me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update()
        o=bpy.data.objects.new(name,me);site.objects.link(o);me.materials.append(M[mat] if isinstance(mat,str) else mat)
        if smooth:
            for p in me.polygons:p.use_smooth=True
        new.append(name);return o
    def box(name,x,y,z,w,d,h,mat,bevel=.025):
        vs=[(x+i*w/2,y+j*d/2,z+k*h/2) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
        ob=mesh(name,vs,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)],mat)
        if bevel:
            b=ob.modifiers.new('broad edge bevel','BEVEL');b.width=min(bevel,min(w,d,h)*.15);b.segments=2
        return ob
    def cyl(name,x,y,z,r,h,mat,n=20,r2=None):
        r2=r if r2 is None else r2
        v=[(x+rr*math.cos(i*math.tau/n),y+rr*math.sin(i*math.tau/n),z+zz) for rr,zz in ((r,-h/2),(r2,h/2)) for i in range(n)]
        f=[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
        return mesh(name,v,f,mat,True)
    def pave(x,y,w,d,style='plain'):
        assert abs(x)+w/2<=hw+.01 and abs(y)+d/2<=hh+.01,(key,x,y,w,d)
        regions.append((x,y,w,d,style))
    def tree(x,y,w=5,kind='Oak',rot=0):
        asset(E(3,kind),kind,x,y,w,w,maxh=7.5,rot=rot)
    def bamboo(x,y,w=4):
        asset(B('AG03_BAMBOO_FULL'),'bamboo grove',x,y,w,w,maxh=6)
    def garden(x,y,w=5):
        asset(E(4,'Garden'),'planted rock garden',x,y,w,w*.8,maxh=1.5)
    def rock(x,y,w=4,z=.02,h=3):
        asset(G(4,'Reused rock_moss_set_01'),'natural stone',x,y,w,w,z=z,rot=rng.choice([0,90,180,270]),maxh=h)
    def house(x,y,w=9,d=8,kind='store',rot=0):
        a={'store':(6,'Storehouse'),'cottage':(8,'Cottage'),'workshop':(10,'Cartwright · workshop')}[kind]
        asset(E(*a),kind,x,y,w,d,rot=rot,maxh=6)
    def arcade(x,y,s=1,rot=0):
        instance(gallery,'covered corridor',x,y,.06,s,rot)
    def boundary():
        # Low broad plinth + posts, not micro ornament; entrance remains open.
        for side in (-1,1):
            box('side boundary base',side*(hw-.8),0,.14,.52,H-2,.28,'stone')
            box('side boundary timber rail',side*(hw-.8),0,.68,.16,H-2,.18,'lacquer')
            for i in range(9):
                y=-hh+1+i*(H-2)/8
                box('boundary stone post',side*(hw-.8),y,.55,.42,.42,1.1,'stone_edge')
            for y in (-hh+.8,hh-.8):
                length=hw-5.8
                box('end boundary base',side*(hw+5)/2,y,.14,length,.52,.28,'stone')
                box('end boundary rail',side*(hw+5)/2,y,.68,length,.16,.18,'lacquer')
    # Real source terrain, independently fitted only on planar ground.
    for ix,x in enumerate((-W/4,W/4)):
        for iy,y in enumerate((-H/4,H/4)):
            asset(E(2,'Source dry ground — static color bake'),'source ground panel',x,y,W/2+.08,H/2+.08,z=-.10-iy*.001,flat=True)
    if key not in ('linh_forest','mine') and not G2G:boundary()
    # No shared alchemy court: each compound has an individual production plan.
    if key=='gate':
        # One joined fortified ceremonial gate, not several disconnected shelters.
        pave(0,0,16,H-2,'axis');pave(0,-14,W-12,16,'court');pave(0,16,W-12,13,'court')
        for side in (-1,1):
            # Wide solid masonry shoulders support the gatehouse across a clear
            # 9-unit central passage. Side towers sit on the continuous wall.
            box('monumental gate shoulder',side*11.2,1,2.65,12.8,9.0,5.3,'stone',.18)
            box('gate wall cap',side*11.2,1,5.35,13.3,9.4,.42,'stone_edge',.08)
            box('continuous fortified wing',side*25.9,1,1.9,16.6,6.6,3.8,'stone',.14)
            box('wing upper parapet',side*25.9,1,3.95,17.0,6.9,.44,'stone_edge')
            instance(hall,'flanking gate tower',side*25,1,4.18,(.68,.75,.72))
            for y in (-11,13):
                garden(side*23,y,8);tree(side*25,y,9,'Blossom' if y<0 else 'Oak')
                bamboo(side*31,y+3,4.6)
            for x in (8.0,14.0,20.0,26.0):
                box('gate wall buttress',side*x,-3.7,1.75,1.1,.85,3.5,'stone_edge',.08)
            for j in range(3):
                box('side approach terrace',side*22,-7-j*.8,.13+j*.07,17.0,1.05,.24+j*.12,'stone_edge')
        # Structural beam above the passage. Entire middle opening remains unobstructed.
        box('central spanning lintel',0,1,5.0,12.0,9.0,1.0,'darkwood',.12)
        box('continuous gatehouse platform',0,1,5.58,34.8,10.0,.55,'stone_edge',.10)
        instance(hall,'central raised mountain gatehouse',0,1,5.86,(1.22,1.02,.82))
        for x in (-4.65,4.65):
            box('portal jamb',x,-3.58,2.5,.7,.55,5.0,'lacquer',.08)
        box('portal red lintel',0,-3.7,4.66,9.9,.55,.6,'lacquer')
        box('large dark gold framed gate tablet',0,-4.12,5.38,7.5,.30,.75,'gold',.06)
        box('gate tablet inset',0,-4.30,5.38,6.95,.12,.48,'darkwood')
        features=['continuous fortified gate wall with central raised gatehouse','open central passage','twin watch towers','ceremonial forecourt']
        r2_notes.append('TSA03 gate rebuilt as coherent architectural silhouette, no detached secondary gates')
    elif key=='main_hall':
        pave(0,-2,44,36,'ceremony');pave(0,-26,14,14,'axis');pave(0,23,68,9,'court')
        instance(hall,'grand sect palace',0,22,.40,(1.68,1.40,1.43))
        # Two low broad raised terraces frame the central stair; keep central approach open.
        for side in (-1,1):
            box('palace forecourt terrace',side*13.4,12.6,.28,17.2,6.0,.52,'stone_edge',.08)
            for i in range(3):
                box('palace broad stair tread',side*13.4,8.7+i*.65,.08+i*.08,15.8,.76,.15+i*.12,'stone',.03)
        r2_notes.append('grand hall silhouette and terraced approach')
        instance(gate,'ceremonial entrance',0,-30,.05,1.35)
        for s in (-1,1):
            instance(hall,'side council hall',s*30,19,.1,(.65,.80,.72))
            arcade(s*28,5,1.22,90);garden(s*30,-12,8);tree(s*31,-15,8,'Blossom')
            bamboo(s*36,26,5);tree(s*30,-27,7)
        features=['grand central palace','two subordinate council halls','large ceremonial inlay court']
    elif key=='cultivation':
        pave(0,-3,28,28,'formation');pave(0,-20,8,12,'axis');pave(0,15,48,9,'court')
        instance(hall,'meditation hall',0,17,.10,(.94,1.0,.97))
        for s in (-1,1):
            arcade(s*21,13,1.02);bamboo(s*26,17,5);tree(s*23,-16,6,'Blossom')
            for y in (-9,0,9):
                x=s*9;cyl('raised meditation platform',x,y,.19,2.25,.28,'stone_edge',8)
                cyl('jade meditation inset',x,y,.355,1.68,.055,'teal',32)
                cyl('raised meditation seat',x,y,.57,.95,.38,'stone_edge',8)
                cyl('meditation cushion',x,y,.81,.79,.14,'cloth',32)
                for ox in (-1,1):
                    box('meditation terrace border',x+ox*2.05,y,.28,.22,3.7,.48,'stone_edge')
            garden(s*22,-3,6)
        cyl('central formation dais',0,-3,.26,3.9,.44,'stone_edge',12)
        cyl('central jade seal',0,-3,.50,3.1,.06,'teal',48)
        cyl('central raised cultivation seat',0,-3,.81,1.85,.56,'stone_edge',12)
        cyl('central cushion',0,-3,1.18,1.5,.18,'cloth',32)
        r2_notes.append('raised readable meditation seats rather than basins')
        features=['six cultivation platforms','central formation dais','quiet garden and meditation hall']
    elif key=='ren_than_duong':
        pave(0,-2,35,31,'training');pave(0,-22,10,10,'axis');pave(0,17,50,10,'court')
        instance(hall,'training martial hall',0,18,.1,(1.05,1.0,.84))
        r2_notes.append('larger martial hall, distinct training courts')
        for s in (-1,1):
            arcade(s*24,10,1.18,90);tree(s*26,-19,6);garden(s*25,18,6)
            for y in (-10,-2,6):
                x=s*11;cyl('training post stone base',x,y,.17,.65,.26,'stone',12)
                cyl('solid wooden practice post',x,y,1.75,.42,3.1,'timber')
                box('cross arm',x,y,1.92,1.8,.24,.26,'darkwood')
                box('striking target pad',x,y-.39,1.9,.78,.22,1.1,'lacquer')
                box('training station timber platform',x,y,.095,4.3,4.0,.12,'timber')
            for y in (-7,1,9):
                x=s*19;box('weapon rack feet',x,y,.25,.8,2.2,.5,'timber')
                box('weapon rack top',x,y,1.15,.32,2.2,.12,'timber')
                for d in (-.68,0,.68):cyl('practice staff',x,y+d,1.05,.06,1.9,'darkwood',10)
        features=['open training arena','six striking posts','practice weapon racks and covered rest areas']
    elif key=='forge':
        pave(0,-1,34,33,'work');pave(0,-22,10,10,'axis');pave(0,19,56,11,'court')
        # Broader industrial hall, flanking production yards, central accessible working aisle.
        asset(A(1,'SOURCE_ASSEMBLY'),'large industrial forge workshop',0,18,31,14,maxh=11)
        instance(gallery,'main forge front portico',0,10.6,.1,(1.65,1.35,1.2))
        for side in (-1,1):
            house(side*25,19,12,9);arcade(side*24,7,1.34,90)
            for y in (-11,0,10):
                x=side*9.2
                box('raised forge working pad',x,y,.19,7.5,6.4,.30,'stone')
                box('firebrick foundation',x,y+.65,.62,3.8,3.3,.70,'kiln')
                cyl('dark refractory furnace',x,y+.65,1.66,1.62,1.62,'kiln',24,r2=1.5)
                cyl('heavy bronze furnace belt',x,y+.65,1.85,1.66,.27,'bronze',24)
                cyl('upper refractory hood',x,y+.65,2.77,1.60,.80,'kiln',24,r2=.70)
                cyl('tall iron smoke flue',x,y+.65,4.05,.66,2.05,'iron',20)
                cyl('flue cap',x,y+.65,5.13,.86,.18,'bronze',20)
                box('large black furnace mouth',x,y-1.04,1.43,2.1,.24,1.44,'iron',.10)
                box('heated chamber',x,y-1.18,1.38,1.44,.08,.88,'ember',.05)
                # Strong anvil silhouette with horn and visible steel stock.
                ax=x+side*3.0
                box('anvil timber stump',ax,y-1.2,.72,.96,.9,1.02,'darkwood')
                box('anvil waist',ax,y-1.2,1.35,.78,.56,.35,'iron')
                box('anvil flat working face',ax,y-1.2,1.66,1.85,.73,.29,'iron',.08)
                horn=cyl('anvil horn',0,0,0,.34,.8,'iron',12,r2=.09)
                horn.location=(ax+side*1.1,y-1.2,1.69);horn.rotation_euler.y=side*math.radians(90)
                for j in range(3):box('visible metal billet',ax,y+1.3+j*.32,.44,1.4,.20,.20,'iron')
            asset(E(12,'SOURCE_ASSEMBLY'),'materials staging',side*23,-17,13,7,maxh=2.7)
            rock(side*24,-9,5,h=2);tree(side*28,-21,6)
        features=['six monumental firebrick furnaces with tall chimneys','visible anvils and material billets','connected industrial workshop and staging yards']
        r2_notes.append('TSA03 distinct warm firebrick and dark bronze industrial silhouette')
    elif key=='spirit_field':
        pave(0,-1,4,H-4,'axis');pave(0,17,W-8,6,'court');pave(0,-20,W-8,4,'court')
        for s in (-1,1):
            for x in (8,21):
                for y in (-12,-2,8):
                    asset(J('AG05_JX_HERB_PLOT'),'cultivation field',s*x,y,10,7.5)
            house(s*22,21,11,7);tree(s*28,-22,6);bamboo(s*30,12,4)
            asset(E(9,'SOURCE_ASSEMBLY'),'irrigation well',s*7,-20,3,3)
        # Readable irrigation channels rather than rows of ornamental pavers.
        for s in (-1,1):
            box('irrigation stone trough',s*14.4,-2,.02,1.65,29,.15,'stone')
            box('irrigation water',s*14.4,-2,.115,1.18,28.6,.045,'water',0)
            for y in (-16,14):asset(E(11,'Plank crossing 1'),'channel footbridge',s*14.4,y,2.6,2.2,z=.12,rot=90)
        features=['twelve planted field modules','two water channels and wells','field access and storage']
    elif key=='linh_forest':
        # No enormous rectangular ceremonial plaza. Forest path is a connected
        # sequence of narrow landings; trees form large canopy clusters.
        pave(0,-26,7,6,'plain')
        # Connected curving FL02 footpath is built after the common atlas material.
        for side in (-1,1):
            for i in range(4):
                for j in range(5):
                    x=side*(12+i*5.6)+rng.uniform(-1.0,1.0)
                    y=-19+j*9.6+rng.uniform(-1.5,1.5)
                    if side>0 and x>17 and y<-14:continue
                    if side<0 and x<-16 and y>13:continue
                    if side>0 and x<23 and y>13:continue
                    if abs(x)>30:continue
                    # Full source tree assemblies, visually dominant canopy, no new tree mesh.
                    asset(E(3,'Oak' if (i+j)%4 else 'Maple'),'large spirit canopy',x,y,rng.uniform(9.0,12.0),rng.uniform(9.0,12.0),maxh=12.0,rot=rng.randint(0,359))
                    if (i+j)%2==0:
                        asset(E(4,'Grass, shrubs and flowers'),'natural vegetation cluster',x,y,4.6,4.2,maxh=.75)
            for j in range(4):
                x=side*27;y=-22+j*13
                # GV01 turf collection contains a visible rectangular base; omit it.
                rock(x,y,5,h=1.8)
                bamboo(side*29,y+1,5)
        # Layered organic shoreline. Source stone and grass assets hide the edge.
        cx,cy=0,17;n=64;rx,ry=10,6.8
        def rim(scale,z):
            return [(cx+scale*rx*(1+.06*math.sin(i*math.tau*3/n))*math.cos(i*math.tau/n),cy+scale*ry*(1+.08*math.cos(i*math.tau*5/n))*math.sin(i*math.tau/n),z) for i in range(n)]
        mesh('jade water surface',rim(1.0,.085),[tuple(range(n))],'water')
        # No pale geometric coping. Cluster source mossy rocks at irregular intervals.
        for i in range(21):
            a=i*math.tau/21+rng.uniform(-.055,.055)
            rr=1+.06*math.sin(a*3)
            xx=cx+rx*rr*math.cos(a);yy=cy+ry*(1+.08*math.cos(a*5))*math.sin(a)
            rock(xx,yy,rng.uniform(1.5,3.4),h=.9)
            if i%3==0:
                asset(E(4,'Grass, shrubs and flowers'),'shore vegetation',cx+(rx+1.1)*math.cos(a),cy+(ry+1.1)*math.sin(a),2.6,2.4,maxh=.6)
        asset(E(5,'SOURCE_ASSEMBLY'),'orchard clearing',-23,19,13,11,maxh=5.8)
        arcade(17,18,1.0);house(21,-21,12,8,kind='workshop')
        asset(E(12,'SOURCE_ASSEMBLY'),'forestry supplies',25,-17,8,5)
        features=['dense mature tree canopies','natural turf banks and layered forest floor','organic jade pond and winding narrow access','orchard and forestry service clearing']
        r2_notes.append('TSA04 removes rectangular terrain pads and pond coping; connected curved mapped path')
    elif key=='mine':
        pave(0,-12,25,22,'work');pave(0,-24,10,8,'axis')
        # Entire visible ridge is real textured source stone. No smooth gray
        # proxy core. Dense overlapping rows are arranged from foot to crest.
        def cliff_rock(side,x,y,z,w,d,stretch,idx):
            nm='Reused rock_moss_set_01'+('' if idx==0 else '.%03d'%idx)
            ob=asset(G(4,nm),'interlocking textured mountain rock',side*x,y,w,d,z=z,rot=rng.choice([0,90,180,270]))
            ob.scale.z*=stretch
            placements[-1]['scale']=list(ob.scale)
        for side in (-1,1):
            for i,x in enumerate((8,13,18,23,28)):
                cliff_rock(side,x,14.8+rng.uniform(-.7,.7),0,11.5,10.5,1.22,i%4)
                cliff_rock(side,x,21+rng.uniform(-.6,.6),0,13.0,13.0,1.35,(i+2)%4)
                cliff_rock(side,x,25.2,2.8,12,8.8,1.4,(i+3)%4)
                cliff_rock(side,x,19.1,3.9,12,11,1.18,(i+1)%4)
            for i,x in enumerate((9,15,21,27)):
                cliff_rock(side,x,21.9,7.0 if i<3 else 5.3,11.4,10.5,1.16,(i+2)%4)
            for i,x in enumerate((10.5,17,23)):
                cliff_rock(side,x,22.3,9.4 if i<2 else 7.7,10.8,9.3,1.0,(i+3)%4)
            house(side*23,-11,12,9,kind='workshop')
            asset(E(12,'SOURCE_ASSEMBLY'),'ore logistics',side*22,-20,12,7,maxh=2.6)
            for j in range(4):
                xx=side*(15+j*3.5);yy=-2+(j%2)*4
                rock(xx,yy,4.0,h=1.9)
                cyl('ore cluster',xx,yy,.55,1.0,.95,'ore',7,r2=.62)
            tree(side*29,4,6);bamboo(side*30,-22,4)
        # Real timber portal and enclosed dark recess; overhead rock arch
        # conceals every artificial ceiling. No exposed rectangular roof.
        box('deep mine rear shadow',0,23,2.45,8.0,.3,4.9,'portal_shadow')
        for x in (-4.25,4.25):
            box('massive timber entrance pier',x,12.5,2.6,.9,1.0,5.2,'darkwood')
            box('dark inner tunnel wall',x,18,2.45,.55,11,4.9,'portal_shadow')
        box('heavy timber lintel',0,12.5,5.05,9.6,1.25,.9,'timber')
        box('hidden shadow ceiling',0,18,4.86,8.0,10.0,.18,'portal_shadow')
        for i,(x,y,z,w) in enumerate([(-3.8,15,4.85,11),(3.8,15,4.85,11),(0,16.7,5.15,12),(0,20.5,5.15,13),(-3.5,24,6.0,11),(3.5,24,6.0,11),(0,25,8.6,10)]):
            asset(G(4,'Reused rock_moss_set_01.003' if i%2 else 'Reused rock_moss_set_01.002'),'natural arch crown',x,y,w,w,z=z,rot=i*57,maxh=5.6)
        for x in (-.8,.8):box('mine haul rail',x,0,.16,.11,43,.14,'iron')
        for y in range(-21,23,2):box('rail sleeper',0,y,.09,2.6,.30,.17,'timber',0)
        features=['continuous mountain mass with embedded real rock assets','shaded open timber mine facade','ore yard and connected haul rails']
        r2_notes.append('TSA04 no proxy core: overlapping textured source rock ridge; exterior only')
    elif key=='talisman_study' and G2G:
        # One 46x40 planning-unit module, no new construction authority.
        # Monumental focal reading hall, actual stone relief gateway, two
        # deep eaved wings, open paved courtyard and edge planting pockets.
        pave(0,-2,32,25,'court');pave(0,-16,12,8,'axis');pave(0,13,34,10,'court')
        asset(A(2,'JX3D academy reading hall'),'Golden main scripture hall',0,13.1,25.2,12.5,maxh=11.5)
        for side in (-1,1):
            for i,y in enumerate((-4.8,4.2)):
                asset(E(7,'Minh Duc Thu Vien · cloister' if i==0 else 'Minh Duc Thu Vien · cloister.001'),
                      'original tiled study wing',side*16.7,y,5.4,10.8,rot=90 if side<0 else -90,maxh=5.7)
            # Real existing preparation furniture, not oversized glyph blocks.
            instance(prep,'reused writing preparation bench',side*10.5,2,.08,1.05,0)
            instance(prep,'reused paper preparation bench',side*10.5,-5,.08,1.05,0)
            garden(side*19.3,13,5.4)
            tree(side*19.3,14.5,7.0,'Oak',rot=side*22)
            tree(side*19,-14.3,6.4,'Maple',rot=side*53)
            asset(E(4,'Garden'),'entry planting pocket',side*19.0,-14.0,6,5,maxh=1.6)
            asset(E(4,'Grass, shrubs and flowers'),'side layered planting',side*20.4,0,4.8,6.6,maxh=1.5)
        # Direct actual BufferGeometry recovered from the original renderer,
        # not a simplified gate made of boxes. Convert Three Y-up to Blender Z-up,
        # recenter and uniformly fit. Preserve authored normals and vertex colors.
        packed=study/'source_paifang_geometry.json.gz'
        payload=json.loads(gzip.decompress(packed.read_bytes()))
        assert payload['name']=='Paifang · limestone tracery'
        raw=payload['geometry']['data'];a=raw['attributes']
        pp=a['position']['array'];nn=a['normal']['array'];cc=a['color']['array'];ii=raw['index']['array']
        assert len(pp)//3==173176 and len(ii)==248412 and len(nn)==len(cc)==len(pp)
        mw=Matrix([payload['matrix'][i::4] for i in range(4)])
        coords=[mw@Vector(pp[i:i+3]) for i in range(0,len(pp),3)]
        xyz=[Vector((v.x,-v.z,v.y)) for v in coords]
        lo=Vector(tuple(min(v[k] for v in xyz) for k in range(3)))
        hi=Vector(tuple(max(v[k] for v in xyz) for k in range(3)))
        origin=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
        factor=12.6/(hi.x-lo.x)
        gateverts=[tuple((v-origin)*factor+Vector((0,-13.3,.05))) for v in xyz]
        meshdata=bpy.data.meshes.new('JX3D original limestone tracery exact topology')
        meshdata.from_pydata(gateverts,[],[tuple(ii[i:i+3]) for i in range(0,len(ii),3)])
        meshdata.update()
        color=meshdata.color_attributes.new(name='JX3D_Source_VertexColor',type='FLOAT_COLOR',domain='POINT')
        color.data.foreach_set('color',[c for i in range(0,len(cc),3) for c in (*cc[i:i+3],1.0)])
        normals=[]
        nm=mw.to_3x3().inverted().transposed()
        for i in range(0,len(nn),3):
            v=nm@Vector(nn[i:i+3]);normals.append(tuple(Vector((v.x,-v.z,v.y)).normalized()))
        for poly in meshdata.polygons:poly.use_smooth=True
        meshdata.normals_split_custom_set_from_vertices(normals)
        gateob=bpy.data.objects.new('Paifang original limestone tracery',meshdata);site.objects.link(gateob)
        # Vertex color is the actual source; source house-stone canvas is an
        # adapted microvariation, not a claim of original gate UV/material parity.
        gmstone=material('Golden direct limestone vertex color',(.50,.48,.42),.83)
        nt=gmstone.node_tree;bs=nt.nodes.get('Principled BSDF')
        vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name=color.name
        stone=next(row for row in texrows if row['sha256']=='b58700c27777a80eeccc6a5c7c742042aa9e0d5a30a7602960f245861ef01024')
        assert stone['label']=='Western market · L-shaped rural house/Foundation and working apron / stone/map' and stone['file']=='source_textures/texture_b58700c27777a80e.png'
        tex=nt.nodes.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(study/stone['file']),check_existing=False);tex.image.pack()
        tex.projection='BOX';tex.projection_blend=.25;tex.extension='REPEAT'
        tc=nt.nodes.new('ShaderNodeTexCoord');sc=nt.nodes.new('ShaderNodeVectorMath');sc.operation='SCALE';sc.inputs['Scale'].default_value=.7
        nt.links.new(tc.outputs['Object'],sc.inputs[0]);nt.links.new(sc.outputs[0],tex.inputs['Vector'])
        blend=nt.nodes.new('ShaderNodeMixRGB');blend.blend_type='MULTIPLY';blend.inputs[0].default_value=.22
        nt.links.new(vc.outputs['Color'],blend.inputs[1]);nt.links.new(tex.outputs['Color'],blend.inputs[2]);nt.links.new(blend.outputs[0],bs.inputs['Base Color'])
        meshdata.materials.append(gmstone)
        placements.append({'name':gateob.name,'source_geometry_sha256':sha(packed),'source_vertices':len(pp)//3,'source_triangles':len(ii)//3,'position':[0,-13.3,.05],'uniform_scale':factor,'source_to_blender':'x,-z,y; recenter base','material':'original linear vertex colors plus adapted source stone canvas'})
        # Outer scenery is a visual framing zone only, not additional parcels.
        for ix in (-1,0,1):
            for iy in (-1,0,1):
                if ix==iy==0:continue
                asset(E(2,'Source dry ground — static color bake'),'Golden context ground',ix*W,iy*H,W+.08,H+.08,z=-.112,flat=True)
        for x,y,ww,kind in [(-27,15,8.0,'Oak'),(-25,3,7.0,'Maple'),(-28,-12,7.8,'Oak'),(27,10,8.1,'Oak'),(26,-6,7.4,'Maple'),(-10,25,8.5,'Oak'),(9,25,7.6,'Maple'),(24,26,7.0,'Oak')]:
            tree(x,y,ww,kind,rot=rng.uniform(0,360))
            asset(E(4,'Grass, shrubs and flowers'),'context understorey',x,y-1,7.2,5.8,maxh=1.8)
        features=['grand source academy hall and four authentic tile-roof study wings','direct original limestone tracery entrance; original topology and colors','wide quiet open court and reused writing furniture','asymmetric layered gardens and perimeter groves']
        r2_notes.append('New Golden source-based composition, not R3 polish; 46x40 candidate envelope retained; no canonical plot allocation')
    elif key=='talisman_study':
        # Art-only study of the canonical shared forge workshop profession.
        # Broad open court; real R11 preparation modules, AM/EM architecture.
        # No actual seats, job slots, building IDs or new paid capacity.
        pave(0,-2,30,27,'work');pave(0,-15,8,8,'axis');pave(0,13,36,9,'court')
        asset(A(2,'JX3D academy reading hall'),'scripture preparation hall',0,13,25,11,maxh=8.5)
        if G2P:
            for side in (-1,1):
                asset(E(7,'Minh Duc Thu Vien · cloister'),'source tiled writing portico',side*6.0,7,11.6,4.7,maxh=4.5)
        else:instance(gallery,'writing hall portico',0,7,.06,(1.25,1.0,1.0))
        for side in (-1,1):
            if G2P:asset(E(7,'Minh Duc Thu Vien · cloister.001'),'source tiled side writing shelter',side*16,0,4.7,12.5,rot=90,maxh=4.2)
            else:arcade(side*16,0,.94,90)
            house(side*16,13,8,7)
            # Two visually readable writing worktables under each wing.
            # The existing R11 preparation table is reused without editing.
            for y in (-8,1):
                x=side*8.0
                instance(prep,'reused ink and paper preparation table',x,y,.06,1.0)
                # A separate large sample paper surface, not a gameplay item.
                # Rest on an independent low display stand instead of guessing
                # the height of the reused table's top.
                dx=x+side*3.1
                box('sample paper display stand',dx,y,.56,2.25,1.8,1.08,'darkwood',.06)
                box('broad ivory paper sample',dx,y,1.115,1.85,1.30,.045,'cream',0)
                for dy in (-.35,0,.35):
                    box('painted cinnabar glyph stroke',dx,y+dy,1.143,1.20,.10,.012,'lacquer',0)
                box('paper rack base',side*17,y,.42,1.4,2.9,.78,'timber',.05)
                for z in (1.0,1.65,2.3):
                    box('paper rack shelf',side*17,y,z,1.45,2.95,.12,'darkwood')
                    box('stacked paper bundles',side*17,y,z+.16,1.05,2.15,.18,'cream')
                for yy in (-1.28,1.28):
                    box('rack upright',side*17,y+yy,1.35,.18,.18,2.65,'darkwood')
            garden(side*18,-13,4.8);tree(side*19,-15,6,'Blossom')
        if G2T:
            # R1 image review: sparse generic storage courtyard, no readable
            # talisman silhouette. One prominent scroll-writing bench, broad
            # crimson sample and a clearly visible oversized ink/brush stand.
            # Keep the shared hall, roof, site boundary and four existing tables.
            # Large specimens are visual examples, NOT inventory or capacity.
            cy=-3.0
            box('central writing bench left support',-2.8,cy,.59,.65,2.8,1.14,'darkwood',.08)
            box('central writing bench right support',2.8,cy,.59,.65,2.8,1.14,'darkwood',.08)
            box('central broad writing bench',0,cy,1.22,7.4,3.25,.30,'timber',.09)
            box('central gold framed parchment',0,cy,1.405,6.45,2.60,.065,'gold',.04)
            box('central ivory scroll surface',0,cy,1.451,6.10,2.30,.035,'cream',0)
            for x in (-3.15,3.15):
                roller=cyl('scroll roller',0,0,0,.23,2.85,'darkwood',20)
                roller.location=(x,cy,1.57);roller.rotation_euler.x=math.pi/2
            # Large abstract seal strokes, not pseudo-Chinese text or emissive VFX.
            box('cinnabar central spine',0,cy,1.475,.19,1.83,.012,'lacquer',0)
            for x in (-1.85,0,1.85):
                box('cinnabar seal crossbar',x,cy-.46,1.477,1.24,.18,.012,'lacquer',0)
                box('cinnabar seal crossbar',x,cy+.46,1.477,1.24,.18,.012,'lacquer',0)
                box('cinnabar seal upright',x,cy,1.477,.18,1.1,.012,'lacquer',0)
            for side in (-1,1):
                x=side*4.7
                box('ink tool low stand',x,cy,.53,1.45,1.6,1.02,'timber',.06)
                cyl('large dark inkstone',x,cy,1.12,.49,.17,'recess',12)
                box('brush handle',x,cy-.48,1.18,.16,1.1,.13,'darkwood')
            r2_notes.append('R2 visible focal writing bench and scroll; preserve roof and side modules, no new game station or map placement')
        features=['AM reading hall and R11 covered preparation modules','large paper and cinnabar sample surfaces','open access around central working area' if G2T else 'open central delivery aisle']
        if G2P:
            # Reuse actual JX3D-derived source modules, not proxy shapes.
            # Context is a noninteractive preview, not additional G1 plots.
            for side in (-1,1):
                for yy in (-16,-4,9,17):
                    tree(side*20.0,yy,5.6 if yy<0 else 6.9,'Maple' if yy==9 else 'Oak',rot=side*(23+yy))
                    garden(side*20.7,yy+1,4.2)
                for yy in (-22,-9,5,19,28):
                    tree(side*(29+2*rng.random()),yy,7.8,'Maple' if yy==5 else 'Oak',rot=rng.uniform(0,360))
                    asset(E(4,'Grass, shrubs and flowers'),'source understorey',side*26.5,yy,7.4,5.6,maxh=1.9)
            for xx in (-23,-12,0,12,23):
                tree(xx,28,8.0,'Oak' if xx!=12 else 'Maple',rot=rng.uniform(0,360))
            for ix in (-1,0,1):
                for iy in (-1,0,1):
                    if ix==iy==0:continue
                    asset(E(2,'Source dry ground — static color bake'),'premium context ground',ix*W,iy*H,W+.06,H+.06,z=-.108,flat=True)
            r2_notes.append('Real JX3D tiled cloisters and clustered EM foliage; flat context only, no gameplay geometry')
        r2_notes.append('G2 art-only talisman workstation study; actual orders belong to primary r24_forge')
    elif key=='formation_study':
        # Art-only reusable formation courtyard. Actual life formation orders
        # remain at the existing forge and install at authorized targets.
        # No activation effects, pillars as gameplay emitters or raised ground.
        pave(0,-1,30,29,'formation');pave(0,-16,8,8,'axis');pave(0,14,36,8,'court')
        asset(A(2,'JX3D academy reading hall'),'array study hall',0,14,24,9,maxh=8)
        for side in (-1,1):
            arcade(side*17,3,.96,90)
            instance(prep,'array instrument preparation',side*16,8,.06,.9)
            house(side*17,14,8,6)
            garden(side*18,-12,4.8);tree(side*19,-14,6,'Oak')
        # The existing FL02 formation artwork is the primary silhouette:
        # large flat rings, radial motifs, open center, no tiny tile mesh.
        # Simple short engraved-marker silhouettes at the perimeter only.
        for i in range(8):
            a=math.tau*i/8;x=12.0*math.cos(a);y=-1+12.0*math.sin(a)
            # Leave the south and north center approach free.
            if i in (2,6):continue
            box('stone array marker base',x,y,.14,1.85,1.85,.28,'stone_edge',.07)
            cyl('octagonal array marker',x,y,.84,.58,1.15,'stone',8,r2=.48)
            cyl('jade marker inset',x,y,1.46,.43,.12,'teal',8)
        features=['flat broad eight-direction FL02 formation motif','six perimeter marker specimens; open front and rear access','reused reading hall and preparation modules']
        r2_notes.append('G2 art-only formation study; no capacity or new life-formation destination')
    elif key=='warehouse':
        pave(0,-1,26,30,'work');pave(0,-19,10,10,'axis');pave(0,17,W-8,8,'court')
        asset(A(2,'JX3D academy reading hall'),'warehouse administration',0,19,22,9,maxh=9)
        for s in (-1,1):
            for y in (-9,7):
                house(s*23,y,15,12,rot=90)
                arcade(s*15,y,1.10,90)
                for j in range(3):
                    x=s*(7+j*2.5)
                    box('timber shipping chest',x,y,.65,1.8,1.35,1.3,'timber',.08)
                    for dx in (-.65,.65):box('crate reinforcement',x+dx,y,.66,.12,1.4,1.35,'darkwood')
            asset(E(12,'SOURCE_ASSEMBLY'),'dispatch carts',s*22,-19,12,6,maxh=2)
            garden(s*26,19,5);tree(s*27,20,6)
        features=['four warehouse units','covered loading bays','central dispatch aisle and crate storage']
    elif key=='residence':
        pave(0,0,8,H-4,'axis')
        for y in (-17,0,17):pave(0,y,W-8,5,'plain')
        for s in (-1,1):
            for y in (-9,9,23):
                house(s*19,y,14,10,kind='store')
                # Attached roofed porch rather than standalone empty canopy.
                arcade(s*19,y-5.0,.84,0)
                garden(s*9.2,y,3.7)
                garden(s*28,y,5);tree(s*28,y+2,5.8,'Blossom' if y==9 else 'Oak')
            asset(E(9,'SOURCE_ASSEMBLY'),'residential well',s*12,-22,3,3)
        features=['six residential courts','shared paths and covered resting areas','garden/well amenities']
    elif key=='medicine':
        pave(0,0,27,26,'court');pave(0,-19,8,12,'axis');pave(0,16,49,8,'court')
        asset(A(2,'JX3D academy reading hall'),'medicine clinic',0,17,26,11,maxh=10)
        for s in (-1,1):
            arcade(s*18,8,1.25,90);house(s*22,18,10,8)
            for y in (-9,-1,7):
                x=s*8.8
                # Actual shelter over each treatment bay; leave viewing side open.
                arcade(x,y,.62,90)
                box('recovery couch',x,y,.53,1.4,2.8,.8,'timber')
                box('woven recovery mat',x,y,.98,1.26,2.6,.12,'cloth')
                box('head rest',x,y+1.0,1.12,1.12,.55,.16,'cream')
            instance(cabinet,'apothecary storage',s*17,10,.08,1,90 if s<0 else -90)
            instance(prep,'medical preparation',s*17,2,.06,1,90)
            asset(J('AG05_JX_HERB_PLOT'),'clinic medicinal plot',s*22,-10,8,7)
            garden(s*23,-19,6);tree(s*23,-19,6.2,'Blossom')
        features=['clinic and covered treatment wings','six sheltered recovery couches','medicine preparation and herb plots'];r2_notes.append('six beds placed beneath treatment roofs')
    elif key=='guidance':
        # Reception precinct: distinct low broad hall and two open reception wings;
        # no three-storey meditation hall or circular cultivation formation.
        pave(0,-5,30,27,'reception');pave(0,-20,10,10,'axis');pave(0,15,52,9,'court')
        asset(A(2,'JX3D academy reading hall'),'broad reception hall',0,17,27,12,maxh=9.5)
        instance(gallery,'reception entrance portico',0,10.8,.12,(1.62,1.15,1.0))
        instance(gate,'reception entrance',0,-22,.04,1.20)
        for side in (-1,1):
            house(side*23,18,11,8)
            arcade(side*20,4,1.3,90)
            for y in (-10,-3,4):
                x=side*9.0
                box('waiting bench',x,y,.57,3.3,1.15,.85,'timber')
                box('bench back',x,y+.5,1.0,3.3,.18,.78,'darkwood')
            instance(prep,'registration counter',side*7,9,.06,1.2)
            garden(side*23,-12,8);tree(side*24,-15,8,'Blossom');bamboo(side*27,9,5)
        # Long raised welcome dais and paired stone marker pillars, no lotus disk.
        box('induction dais foundation',0,2,.23,8.2,5.8,.42,'stone_edge',.10)
        for i in range(3):
            box('dais approach step',0,-1.35-i*.52,.10-i*.025,6.6,.65,.19-i*.04,'stone')
        for side in (-1,1):
            x=side*3.2
            box('reception pillar base',x,3,.68,1.55,1.55,.72,'stone_edge',.1)
            box('upright sect marker',x,3,2.28,.9,.85,2.5,'stone',.1)
            box('marker gilt cap',x,3,3.62,1.25,1.1,.22,'gold')
        box('central reception stone table',0,3,1.05,3.1,1.0,1.25,'darkwood')
        features=['distinct low broad reception hall','registration counters and waiting benches','rectangular induction dais and marker pillars','clear arrival axis']
        r2_notes.append('TSA03 replaces cultivation-like round court with reception-specific functional layout')
    # Large-scale landscape: fill bare side margins and frame the approach.
    # Keep working lanes, field rows, beds, ore hauling and gate portals clear.
    if key in ('gate','main_hall','cultivation','ren_than_duong','forge','warehouse','medicine','guidance'):
        for side in (-1,1):
            for i,yy in enumerate((-hh+7,-hh+15,0,hh-12)):
                xx=side*(hw-4.0)
                tree(xx,yy,5.7 if i%2 else 6.4,'Blossom' if i%3==0 else 'Oak',rot=side*(21+i*17))
                if i%2==0:bamboo(side*(hw-2.8),yy+3,3.6)
            garden(side*(hw-9),-hh+5,5.8)
        r2_notes.append('edge groves and entry gardens; functional routes retained')
    # FL02 raster mapping per actual footprint and function. Source texture
    # remains unaltered; no hundreds of tiny modeled flagstones.
    target=out/key;target.mkdir(exist_ok=True)
    iw=2048;ih=round(iw*H/W)
    tile=patch.resize((352,352),Image.Resampling.LANCZOS)
    if G2G:
        # Reuse the verified neutral actual EM01 source bake; no re-render of
        # R3 or the 14 original source views. Crop world extents are known.
        stone=Image.open(golden/'EM01_SOURCE_FLAGSTONE_COLOR.png').convert('RGBA').crop((350,300,1698,1404))
        assert ImageStat.Stat(stone.getchannel('A')).mean[0]>200
        tile=Image.new('RGB',stone.size,(119,110,101));tile.paste(stone,(0,0),stone)
        source_ppu=2048/25.2
        tile=tile.resize((round(stone.width/source_ppu*iw/W),round(stone.height/source_ppu*ih/H)),Image.Resampling.LANCZOS)
    if G2P:
        # Actual original EM01 color bake. Transfer authored material base
        # color to emission for a neutral top-view raster, no baked shadows
        # or second lighting pass in the albedo.
        c,_=E(1,'Flagstones')
        bake=bpy.data.scenes.new('G2_PREMIUM_SOURCE_FLAGSTONE_BAKE')
        inst=bpy.data.objects.new('EM01 exact source flagstones',None);bake.collection.objects.link(inst)
        inst.instance_type='COLLECTION';inst.instance_collection=c
        swapped=[]
        for ob in c.all_objects:
            if ob.type!='MESH':continue
            for slot in ob.material_slots:
                old=slot.material
                if old is None:continue
                mc=old.copy();mc.use_nodes=True;nt=mc.node_tree
                bs=next((n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'),None)
                if bs is None:continue
                em=nt.nodes.new('ShaderNodeEmission');base=bs.inputs['Base Color']
                if base.is_linked:nt.links.new(base.links[0].from_socket,em.inputs['Color'])
                else:em.inputs['Color'].default_value=base.default_value
                nt.links.new(em.outputs[0],next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL').inputs['Surface'])
                swapped.append((slot,old));slot.material=mc
        cd=bpy.data.cameras.new('G2 source top');cd.type='ORTHO';cd.ortho_scale=25.2
        co=bpy.data.objects.new('G2 source top',cd);bake.collection.objects.link(co)
        co.location=(0,0,45);co.rotation_euler=(0,0,0);bake.camera=co
        bake.render.engine='CYCLES';bake.cycles.samples=8
        bake.render.resolution_x=2048;bake.render.resolution_y=1704;bake.render.resolution_percentage=100
        bake.render.film_transparent=True;bake.render.image_settings.file_format='PNG';bake.render.image_settings.color_mode='RGBA'
        bake.view_settings.view_transform='Standard'
        source_tile=target/'EM01_SOURCE_FLAGSTONE_COLOR.png'
        bake.render.filepath=str(source_tile);bpy.ops.render.render(scene=bake.name,write_still=True)
        for slot,old in reversed(swapped):slot.material=old
        bpy.data.scenes.remove(bake)
        stone=Image.open(source_tile).convert('RGBA').crop((350,300,1698,1404))
        assert ImageStat.Stat(stone.getchannel('A')).mean[0]>200,'source flagstone coverage'
        tile=Image.new('RGB',stone.size,(119,110,101));tile.paste(stone,(0,0),stone)
        tile=tile.resize((1120,920),Image.Resampling.LANCZOS)
    atlas=Image.new('RGB',(iw,ih))
    tw,th=tile.size
    for iy,y in enumerate(range(0,ih,th)):
        for ix,x in enumerate(range(0,iw,tw)):
            t=ImageOps.mirror(tile) if ix%2 else tile
            if iy%2:t=ImageOps.flip(t)
            atlas.paste(t,(x,y))
    ov=Image.new('RGBA',atlas.size);d=ImageDraw.Draw(ov)
    dark=(35,58,50,224);gold=(192,157,88,235);jade=(46,91,72,144);light=(206,194,160,190)
    def xy(x,y):return ((x+hw)*iw/W,(hh-y)*ih/H)
    def rect(x,y,w,h,col,stroke):
        d.rectangle([xy(x-w/2,y+h/2),xy(x+w/2,y-h/2)],outline=col,width=max(1,round(stroke*iw/W)))
    def ellipse(x,y,r,col,stroke,fill=None):
        d.ellipse([xy(x-r,y+r),xy(x+r,y-r)],outline=col,width=max(1,round(stroke*iw/W)),fill=fill)
    for x,y,w,h,style in regions:
        if G2P or G2G:continue # source stone/grout instead of graphic board outlines
        rect(x,y,w-.25,h-.25,dark,.18 if style=='plain' else .28)
        if style in ('axis','court','ceremony','formation'):
            rect(x,y,w-.85,h-.85,gold,.14)
        if style in ('ceremony','formation'):
            r=min(w,h)*.37
            ellipse(x,y,r,dark,.65);ellipse(x,y,r-.65,gold,.40);ellipse(x,y,r-1.3,jade,.40)
            ellipse(x,y,r*.36,gold,.25,fill=jade)
            for i in range(8):
                a=i*math.tau/8
                pts=[(x+r*.39*math.cos(a),y+r*.39*math.sin(a)),(x+r*.68*math.cos(a-.12),y+r*.68*math.sin(a-.12)),(x+r*.92*math.cos(a),y+r*.92*math.sin(a)),(x+r*.68*math.cos(a+.12),y+r*.68*math.sin(a+.12))]
                d.polygon([xy(*p) for p in pts],fill=jade,outline=gold)
        if style=='reception':
            for side in (-1,1):
                rect(x+side*w*.28,y,w*.32,h*.82,gold,.25)
            rect(x,y,w*.20,h*.9,dark,.28)
        if style=='training':
            for s in (-1,1):
                rect(x+s*w*.23,y,w*.41,h*.82,gold,.23)
            ellipse(x,y,min(w,h)*.18,dark,.28)
        if style=='work':
            for s in (-1,1):
                rect(x+s*w*.29,y,w*.34,h*.84,dark,.20)
    atlas=Image.alpha_composite(atlas.convert('RGBA'),ov).convert('RGB')
    atlasfile=target/'FL02_SITE_ARTWORK.png';atlas.save(atlasfile,optimize=True)
    bounds=[(x-w/2,x+w/2,y-h/2,y+h/2) for x,y,w,h,_ in regions]
    xs=sorted({v for a,b,c,d in bounds for v in (a,b)});ys=sorted({v for a,b,c,d in bounds for v in (c,d)})
    verts=[];faces=[]
    for a,b in zip(xs,xs[1:]):
        for c,d in zip(ys,ys[1:]):
            if any(l<=(a+b)/2<=r and bot<=(c+d)/2<=top for l,r,bot,top in bounds):
                n=len(verts);verts.extend([(a,c,.045),(b,c,.045),(b,d,.045),(a,d,.045)]);faces.append((n,n+1,n+2,n+3))
    mat=material(key+' mapped stone',(.45,.44,.40),.84)
    nd=mat.node_tree.nodes.new('ShaderNodeTexImage');nd.image=bpy.data.images.load(str(atlasfile),check_existing=False);nd.image.pack()
    nd.extension='EXTEND';mat.node_tree.links.new(nd.outputs['Color'],mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
    floor=mesh('FL02 continuous site floor',verts,faces,mat)
    uv=floor.data.uv_layers.new(name='SiteArtworkUV')
    for loop in floor.data.loops:
        x,y,z=floor.data.vertices[loop.vertex_index].co;uv.data[loop.index].uv=((x+hw)/W,(y+hh)/H)
    if key=='linh_forest':
        # One continuous winding strip mapped to actual EM01 stone atlas.
        # No separated rectangular paving slabs. Width remains navigable.
        points=[(0,-29),(0,-23),(-1.6,-16),(-3.5,-9),(-3.2,-3),(-1.5,3),(0,9.2)]
        vv=[]
        for i,(x,y) in enumerate(points):
            a=Vector(points[max(i-1,0)]);b=Vector(points[min(i+1,len(points)-1)])
            t=(b-a).normalized();n=Vector((-t.y,t.x));half=2.15 if i not in (0,6) else 2.6
            for sign in (-1,1):vv.append((x+sign*half*n.x,y+sign*half*n.y,.053))
        path_mesh=mesh('continuous winding FL02 forest path',vv,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(points)-1)],mat)
        puv=path_mesh.data.uv_layers.new(name='SiteArtworkUV')
        for loop in path_mesh.data.loops:
            x,y,z=path_mesh.data.vertices[loop.vertex_index].co
            puv.data[loop.index].uv=((x+hw)/W,(y+hh)/H)
    if G2P:
        # Reuse exact source-derived mineral texture from verified G1 River.
        # Blender-space equivalent of finish.ts skew and three scales. Keep
        # authored maps/vertex colors, add only material variation and relief.
        grain=bpy.data.images.load(str(minerals),check_existing=False)
        grain.colorspace_settings.name='Non-Color';grain.pack()
        material_names=[]
        materials=set()
        for ob in site.objects:
            objs=ob.instance_collection.all_objects if ob.instance_type=='COLLECTION' and ob.instance_collection else [ob]
            for child in objs:
                if child.type=='MESH' and not any(k in child.name.lower() for k in ('canopy','foliage','leaf','grass','flowers')):
                    materials.update(m for m in child.data.materials if m and m.use_nodes)
        for m in sorted(materials,key=lambda m:m.name):
            nt=m.node_tree;bs=next((n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'),None)
            if bs is None or bs.inputs['Alpha'].is_linked or bs.inputs['Alpha'].default_value<.99:continue
            # Existing authored textures and normals are retained, as in JX3D.
            base=bs.inputs['Base Color'];old=base.links[0].from_socket if base.is_linked else None
            geo=nt.nodes.new('ShaderNodeTexCoord')
            sep=nt.nodes.new('ShaderNodeSeparateXYZ');nt.links.new(geo.outputs['Object'],sep.inputs[0])
            def f(op,a,b):
                n=nt.nodes.new('ShaderNodeMath');n.operation=op
                for i,v in enumerate((a,b)):
                    if isinstance(v,(int,float)):n.inputs[i].default_value=v
                    else:nt.links.new(v,n.inputs[i])
                return n.outputs[0]
            u=f('ADD',sep.outputs['X'],f('MULTIPLY',sep.outputs['Z'],.75))
            v=f('SUBTRACT',sep.outputs['Y'],f('MULTIPLY',sep.outputs['Z'],.87))
            uv=nt.nodes.new('ShaderNodeCombineXYZ');nt.links.new(u,uv.inputs[0]);nt.links.new(v,uv.inputs[1])
            samples=[]
            for scale in (.043,.171,.322):
                sca=nt.nodes.new('ShaderNodeVectorMath');sca.operation='SCALE';sca.inputs['Scale'].default_value=scale;nt.links.new(uv.outputs[0],sca.inputs[0])
                im=nt.nodes.new('ShaderNodeTexImage');im.image=grain;im.extension='REPEAT';nt.links.new(sca.outputs[0],im.inputs['Vector'])
                ch=nt.nodes.new('ShaderNodeSeparateColor');nt.links.new(im.outputs['Color'],ch.inputs[0]);samples.append(ch)
            variation=.96
            for channel,weight in [(samples[0].outputs['Red'],.37),(samples[1].outputs['Red'],.55),(samples[1].outputs['Blue'],.53),(samples[2].outputs['Red'],.36)]:
                variation=f('ADD',variation,f('MULTIPLY',f('SUBTRACT',channel,.5),weight))
            mul=nt.nodes.new('ShaderNodeMixRGB');mul.blend_type='MULTIPLY';mul.inputs[0].default_value=1
            if old:nt.links.new(old,mul.inputs[1])
            else:mul.inputs[1].default_value=base.default_value
            nt.links.new(variation,mul.inputs[2]);nt.links.new(mul.outputs[0],base)
            if not bs.inputs['Normal'].is_linked:
                bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.20;bump.inputs['Distance'].default_value=.035
                nt.links.new(samples[1].outputs['Red'],bump.inputs['Height']);nt.links.new(bump.outputs[0],bs.inputs['Normal'])
            material_names.append(m.name)
        # Source afternoon sun direction (-100,91.25,43.5), converted Y-up
        # to Blender Z-up. Intensities adapted to Cycles, not WebGPU parity.
        scene.world=bpy.data.worlds.new('G2 warm daylight sky');scene.world.use_nodes=True
        bg=scene.world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.69,.79,1,1);bg.inputs[1].default_value=.40
        light=bpy.data.lights.new('JX3D afternoon sunlight','SUN');light.energy=3.0;light.color=(1,.90,.72);light.angle=math.radians(5)
        sun=bpy.data.objects.new(light.name,light);site.objects.link(sun);sun.location=(-100,-43.5,91.25)
        sun.rotation_euler=(-sun.location).to_track_quat('-Z','Y').to_euler()
        r2_notes.append('Direct mineral texture; source-derived three-scale material variation, warm sun and cool sky; Cycles indirect/contact shadow, not exact GTAO')
    elif G2G:
        scene.world=bpy.data.worlds.new('Golden warm daylight sky');scene.world.use_nodes=True
        bg=scene.world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.69,.79,1,1);bg.inputs[1].default_value=.48
        light=bpy.data.lights.new('Golden source afternoon direction','SUN');light.energy=3.0;light.color=(1,.90,.72);light.angle=math.radians(3.5)
        sun=bpy.data.objects.new(light.name,light);site.objects.link(sun);sun.location=(-100,-43.5,91.25)
        sun.rotation_euler=(-sun.location).to_track_quat('-Z','Y').to_euler()
    else:
        for ob in original.objects:
            if ob.type=='LIGHT' and not ob.hide_render:
                dup=ob.copy();dup.parent=None;dup.matrix_world=ob.matrix_world;site.objects.link(dup)
    el=math.asin(13/25);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    def camera(name,top=False):
        d=bpy.data.cameras.new(name);d.type='ORTHO';d.clip_end=600
        d.ortho_scale=max(W,H*16/9)*1.08 if top else ((W+H)/math.sqrt(2)*(1.12 if G2G else 1.16))
        ob=bpy.data.objects.new(name,d);site.objects.link(ob)
        target=Vector((0,0,0 if top else 4.8))
        ob.location=target+(Vector((0,0,1)) if top else direction)*160
        ob.rotation_euler=(target-ob.location).to_track_quat('-Z','Y').to_euler()
        return ob
    views=[('01_GAME_SCALE',camera(key+' game scale')),('02_TOP',camera(key+' top',True))]
    if G2P:
        jc=camera(key+' JX3D preview');target_point=Vector((0,0,4.8));pitch=math.radians(28.35);yaw=math.radians(46)
        jc.location=target_point+Vector((math.sin(yaw)*math.cos(pitch),-math.cos(yaw)*math.cos(pitch),math.sin(pitch)))*160
        jc.rotation_euler=(target_point-jc.location).to_track_quat('-Z','Y').to_euler()
        views.append(('03_JX3D_CAMERA',jc))
    scene.render.engine='CYCLES';scene.cycles.samples=64 if (G2P or G2G) else 28;scene.cycles.use_denoising=True
    scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG';scene.render.film_transparent=False
    scene.view_settings.view_transform='AgX';scene.view_settings.exposure=.25 if (G2P or G2G) else .15
    scene.camera=views[0][1]
    bpy.ops.file.pack_all()
    master=target/(key+('_G2_CANDIDATE.blend' if G2 else '_TSA04_MASTER.blend'))
    bpy.data.libraries.write(str(master),{scene},fake_user=True,compress=True)
    rec={'status':'CANDIDATE_NOT_BEAUTY_LOCKED','revision':revision,'parent_run':51542858640,'r2_notes':r2_notes,'key':key,'site':[W,H],'planning_units':True,'features':features,'source_r11_sha256':sha(src),'source_index_sha256':sha(index),'indexed_libraries':26,'indexed_collections':2058,'restored_materials':restored_materials,'placements':placements,'new_candidate_geometry':new,'floor_quads':len(faces),'artwork_sha256':sha(atlasfile),'master_sha256':sha(master),'images':{},'note':'Independent offline composition, not integrated game or confirmed gameplay station counts; mine is exterior only.'}
    if G2:
        rec.update({'runtime_type':None,'canonical_workshop':'r24_forge','planning_only':True,'g1_master_unchanged':'172354aa6ed6b689fec6f46a45fc5f5e625fb71cc28613135940925a016a34fb','new_paid_capacity':False,'new_map_placement':False,'distribution_rights':'UNVERIFIED_SOURCE_STUDY_ONLY','existing_production_master_keys':['alchemy_hall','forge','spirit_field','mine','linh_forest','warehouse']})
    if G2P:
        rec.update({'prior_r2_master_sha256':prior['master_sha256'],'source_commit':srcman['commit'],'source_tree':srcman['tree'],'source_pins':source_pins,'source_flagstone_color_sha256':sha(source_tile),'source_mineral_sha256':sha(minerals),'enhanced_materials':material_names,'context_visual_only':True,'camera_jx3d':[28.35,46],'lighting':'Cycles physical indirect and contact shadow; adapted source sun/sky, AgX grade; not direct WebGPU GTAO','art_scope':'isolated premium pilot; no master replacement'})
    if G2G:
        rec.update({'source_commit':'3882274d58905ed8f01ed8d6dd57eb2c1db53c08','source_study_artifact':17891028002,'golden_depth_reference_artifact':17892303129,'source_ground_tile_sha256':sha(golden/'EM01_SOURCE_FLAGSTONE_COLOR.png'),'source_texture_index_sha256':sha(study/'source_texture_index.json'),'source_geometry_sha256':sha(packed),'beauty_pipeline':'One new full Cycles beauty, exact native transport, separately baked actual same-camera depth; no recomposition of foliage','blender_version':bpy.app.version_string,'art_scope':'single review-only modular parcel, no canonical placement'})
    def write():(target/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    write()
    for name,cam in views:
        scene.camera=cam;scene.render.filepath=str(target/(name+'.png'))
        bpy.ops.render.render(scene=scene.name,write_still=True)
        rec['images'][name+'.png']=sha(target/(name+'.png'));write()
    if G2G:
        # Proven PXT06 EXR pass recipe; the new full PNG is immutable for the
        # native review. Actual scene distance, not guessed foliage mask.
        scene.camera=views[0][1]
        cam=scene.camera
        # This scene is authored off the active context. matrix_world can be stale
        # until its dependency graph is evaluated. These cameras are unparented,
        # unconstrained and use authored Euler transforms; construct the exact TRS.
        assert cam.parent is None and not cam.constraints and cam.rotation_mode=='XYZ'
        camera_world=Matrix.LocRotScale(cam.location,cam.rotation_euler.to_quaternion(),cam.scale)
        assert (camera_world.translation-cam.location).length<1e-6
        rec['camera']={'location':list(cam.location),'rotation':list(cam.rotation_euler),'matrix_world':[[float(v) for v in row] for row in camera_world],'ortho_scale':cam.data.ortho_scale,'clip':[cam.data.clip_start,cam.data.clip_end],'size':[1280,720],'unit_per_pixel':cam.data.ortho_scale/1280}
        rec['fl02']={'size':[iw,ih],'bounds':[-hw,-hh,hw,hh],'density':[iw/W,ih/H],'source':'neutral EM01 actual bake, no double baked shadows','planning_units':True}
        for layer in scene.view_layers:layer.use_pass_z=True;layer.use_pass_object_index=True
        visible=[o for o in site.objects if o.type not in ('LIGHT','CAMERA') and not o.hide_render]
        ground=[o for o in visible if o==floor or 'ground' in o.name.lower()]
        assert floor in ground and len(ground)>1
        fmt=scene.render.image_settings
        if hasattr(fmt,'media_type'):fmt.media_type='MULTI_LAYER_IMAGE'
        fmt.file_format='OPEN_EXR_MULTILAYER'
        if hasattr(fmt,'use_exr_interleave'):fmt.use_exr_interleave=True
        fmt.color_depth='32';fmt.exr_codec='ZIP';scene.cycles.samples=12
        scene.render.filepath=str(target/'full_depth.exr');bpy.ops.render.render(scene=scene.name,write_still=True)
        for ob in visible:ob.hide_render=ob not in ground
        scene.render.filepath=str(target/'surface_depth.exr');bpy.ops.render.render(scene=scene.name,write_still=True)
        for ob in visible:ob.hide_render=False
        rec['depth_passes']={n:sha(target/n) for n in ('full_depth.exr','surface_depth.exr')}
        rec['depth_scope']='actual Cycles Z, new scene same camera; no dynamic actor claim'
        write()
    if G2P:
        # Same game camera, actual independently rendered ground, structures,
        # and front vegetation. Rear vegetation stays with compound to retain
        # static ordering. Compute a visible-ground lighting residual from
        # the actual beauty pass; not a runtime shadow map or actor occlusion.
        scene.camera=views[0][1];scene.render.image_settings.color_mode='RGBA';scene.render.film_transparent=True
        scene.cycles.samples=32
        visible=[o for o in site.objects if o.type not in ('LIGHT','CAMERA') and not o.hide_render]
        ground=[o for o in visible if o==floor or 'ground' in o.name.lower()]
        front=[o for o in visible if o not in ground and o.instance_type=='COLLECTION' and ('EM_GLB_EM03' in o.instance_collection.name or 'EM_GLB_EM04' in o.instance_collection.name) and o.location.x-o.location.y>18]
        architecture=[o for o in visible if o not in ground and o not in front]
        assert ground and front and architecture
        layers={}
        for name,obs in [('GROUND_RGBA',ground),('COMPOUND_RGBA',architecture),('FOREGROUND_RGBA',front)]:
            keep=set(obs)
            for ob in visible:ob.hide_render=ob not in keep
            f=target/(name+'.png');scene.render.filepath=str(f);bpy.ops.render.render(scene=scene.name,write_still=True)
            layers[name]=Image.open(f).convert('RGBA')
            rec['images'][f.name]=sha(f)
        for ob in visible:ob.hide_render=False
        full=Image.open(target/'01_GAME_SCALE.png').convert('RGBA')
        mask=ImageChops.lighter(layers['COMPOUND_RGBA'].getchannel('A'),layers['FOREGROUND_RGBA'].getchannel('A'))
        # Only fully visible ground pixels receive the observed shadow/color
        # residual. Edge mismatch remains measurable in the native composite.
        a=ImageChops.multiply(ImageOps.invert(mask),layers['GROUND_RGBA'].getchannel('A')).point(lambda v:255 if v>=250 else 0)
        residual=full.copy();residual.putalpha(a);residual.save(target/'GROUND_LIGHTING_RGBA.png')
        rec['images']['GROUND_LIGHTING_RGBA.png']=sha(target/'GROUND_LIGHTING_RGBA.png')
        comp=layers['GROUND_RGBA']
        for im in (residual,layers['COMPOUND_RGBA'],layers['FOREGROUND_RGBA']):comp=Image.alpha_composite(comp,im)
        comp.save(target/'04_LAYER_COMPOSITE.png')
        rec['images']['04_LAYER_COMPOSITE.png']=sha(target/'04_LAYER_COMPOSITE.png')
        rec['layer_mean_abs_rgb_error']=ImageStat.Stat(ImageChops.difference(full.convert('RGB'),comp.convert('RGB'))).mean
        rec['layer_order']=['GROUND_RGBA.png','GROUND_LIGHTING_RGBA.png','COMPOUND_RGBA.png','FOREGROUND_RGBA.png']
        rec['layer_scope']='static registered camera; lighting residual derived from real render, no actor depth acceptance'
        write()
        (target/'layer_manifest.json').write_text(json.dumps({'schema':'tmb.g2.premium.layers.v1','size':[1280,720],'source_master_sha256':rec['master_sha256'],'files':[{'file':n,'sha256':rec['images'][n]} for n in rec['layer_order']],'gameplay_active':False},indent=2))
    print('TSA04_REAL_RENDER',key,len(rec['images']),len(placements),len(faces),flush=True)
    return rec
results=[build(key) for key in groups[group]]
assert sha(src)==r11['master_sha256']
(out/'batch_receipt.json').write_text(json.dumps({'group':group,'sites':[r['key'] for r in results],'verified_source_libraries':sorted(verified),'restored_materials':restored_materials,'images':sum(len(r['images']) for r in results),'status':'CANDIDATE_NOT_BEAUTY_LOCKED'},indent=2))
