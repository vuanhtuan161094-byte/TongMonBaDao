"""TSA01: twelve independent offline game-scale compounds. Exact R11 and 26
source libraries are immutable. New functional modules are explicitly candidates.
Render two 1280x720 views per compound; retain editable scene and floor artwork."""
import bpy, math, sys, json, hashlib, random
from pathlib import Path
from mathutils import Vector, Matrix
src,beauty,root,out,deps,group=sys.argv[sys.argv.index('--')+1:]
src,beauty,root,out,deps=map(Path,(src,beauty,root,out,deps))
sys.path.insert(0,str(deps))
from PIL import Image,ImageDraw,ImageOps,ImageEnhance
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
groups={'A':['gate','main_hall','cultivation','ren_than_duong'],
        'B':['forge','spirit_field','linh_forest','mine'],
        'C':['warehouse','residence','medicine','guidance']}
sizes={'gate':(72,54),'main_hall':(80,68),'cultivation':(60,52),'ren_than_duong':(64,54),
       'forge':(64,54),'spirit_field':(66,54),'linh_forest':(66,60),'mine':(68,58),
       'warehouse':(62,50),'residence':(70,58),'medicine':(60,50),'guidance':(60,50)}
assert group in groups
def build(key):
    W,H=sizes[key]; hw,hh=W/2,H/2
    scene=bpy.data.scenes.new('TSA01_'+key);scene.world=world
    site=bpy.data.collections.new('TSA01_SITE_'+key);scene.collection.children.link(site)
    rng=random.Random(20261224+sum(ord(q) for q in key))
    placements=[];regions=[];new=[];features=[]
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
    if key not in ('linh_forest','mine'):boundary()
    # No shared alchemy court: each compound has an individual production plan.
    if key=='gate':
        pave(0,0,18,H-2,'axis');pave(0,-10,W-12,17,'court');pave(0,17,W-12,12,'court')
        instance(gate,'central sect entrance',0,1,.25,(1.8,1.7,1.75))
        for s in (-1,1):
            instance(gate,'secondary gate',s*16,1,.20,(1.05,1.1,1.15))
            instance(hall,'flanking watch tower',s*23,14,.1,(.53,.65,.82))
            arcade(s*22,-10,1.15);garden(s*25,-20,7);tree(s*26,-19,7,'Blossom')
            tree(s*29,9,7);bamboo(s*31,22,4)
        features=['three open entrance portals','twin elevated guard towers','wide ceremonial approach']
    elif key=='main_hall':
        pave(0,-2,44,36,'ceremony');pave(0,-26,14,14,'axis');pave(0,23,68,9,'court')
        instance(hall,'grand sect palace',0,22,.40,(1.52,1.22,1.22))
        instance(gate,'ceremonial entrance',0,-30,.05,1.35)
        for s in (-1,1):
            instance(hall,'side council hall',s*28,20,.1,(.63,.8,.82))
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
            garden(s*22,-3,6)
        cyl('central formation dais',0,-3,.26,3.9,.44,'stone_edge',12)
        cyl('central jade seal',0,-3,.50,3.1,.06,'teal',48)
        features=['six cultivation platforms','central formation dais','quiet garden and meditation hall']
    elif key=='ren_than_duong':
        pave(0,-2,35,31,'training');pave(0,-22,10,10,'axis');pave(0,17,50,10,'court')
        asset(A(2,'JX3D academy reading hall'),'training hall',0,18,23,10,maxh=10)
        for s in (-1,1):
            arcade(s*24,10,1.18,90);tree(s*26,-19,6);garden(s*25,18,6)
            for y in (-10,-2,6):
                x=s*11;cyl('training post stone base',x,y,.17,.65,.26,'stone',12)
                cyl('solid wooden practice post',x,y,1.45,.25,2.5,'timber')
                box('cross arm',x,y,1.65,1.28,.16,.18,'darkwood')
            for y in (-7,1,9):
                x=s*19;box('weapon rack feet',x,y,.25,.8,2.2,.5,'timber')
                box('weapon rack top',x,y,1.15,.32,2.2,.12,'timber')
                for d in (-.68,0,.68):cyl('practice staff',x,y+d,1.05,.06,1.9,'darkwood',10)
        features=['open training arena','six striking posts','practice weapon racks and covered rest areas']
    elif key=='forge':
        pave(0,0,31,32,'work');pave(0,-22,10,10,'axis');pave(0,19,52,9,'court')
        asset(A(1,'SOURCE_ASSEMBLY'),'main forge workshop',0,17,23,13,maxh=8)
        for s in (-1,1):
            arcade(s*22,10,1.30,90);house(s*25,20,10,8);tree(s*28,-20,5)
            for y in (-10,1,11):
                x=s*8.4;box('forge stone base',x,y,.35,3.3,2.4,.6,'stone')
                box('forge body',x,y+.25,1.15,2.8,1.9,1.0,'iron')
                box('recessed hearth',x,y-.73,1.13,1.85,.09,.55,'ember')
                box('forge hood',x,y+.3,1.95,3.1,2.1,.5,'stone')
                box('chimney',x,y+.55,2.9,1.05,1.0,1.6,'stone')
                box('anvil support',x+s*3.4,y,.45,.8,.8,.8,'darkwood')
                box('anvil working face',x+s*3.4,y,.96,1.55,.62,.32,'iron',.12)
            asset(E(12,'SOURCE_ASSEMBLY'),'materials staging',s*22,-17,12,6,maxh=2.5)
        features=['six hearths with readable heat openings','anvils and material handling','covered industrial wing']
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
        pave(0,-19,9,19,'axis');pave(0,-3,17,13,'plain')
        for s in (-1,1):
            for i in range(5):
                x=s*(12+(i%2)*9);y=-13+i*8
                tree(x,y,7.4 if i%2 else 6.5,'Oak' if i%2 else 'Maple',rot=i*23)
                bamboo(s*(26+(i%2)*2),y+1,4.8)
                rock(x+s*3,y-2,3.3)
            garden(s*10,-17,5)
        # An organic pond with stone bank, open forest path and actual orchard.
        n=48;rx,ry=8.0,5.0;cx,cy=0,15
        rim=[(cx+rx*(1+.07*math.sin(i*math.tau*3/n))*math.cos(i*math.tau/n),cy+ry*(1+.06*math.cos(i*math.tau*5/n))*math.sin(i*math.tau/n),.04) for i in range(n)]
        mesh('spirit pond water',rim,[tuple(range(n))],'water')
        for i in range(12):
            a=i*math.tau/12;rock(cx+(rx+.4)*math.cos(a),cy+(ry+.4)*math.sin(a),2.8,h=.7)
        asset(E(5,'SOURCE_ASSEMBLY'),'source orchard',-19,17,13,12,maxh=5)
        arcade(17,16,1.0);house(18,-20,10,7,kind='workshop')
        asset(E(12,'SOURCE_ASSEMBLY'),'forestry supplies',23,-19,8,5)
        features=['dense tree groves','spirit pond and forest clearing','orchard and forestry service point']
    elif key=='mine':
        pave(0,-12,25,23,'work');pave(0,-24,10,8,'axis')
        # Rockwork frames an actual open portal. The underground interior is
        # deliberately not modeled; the dark end wall denotes a facade only.
        for s in (-1,1):
            for i in range(4):
                x=s*(8+5.3*i)
                rock(x,17,10,z=.02,h=6)
                rock(x,22,10,z=1.5 if i<2 else .6,h=6.5)
            house(s*23,-11,10,8,kind='workshop')
            asset(E(12,'SOURCE_ASSEMBLY'),'ore logistics',s*22,-20,10,6,maxh=2.4)
            for i in range(5):
                xx=s*(13+i*3.1);yy=-2+(i%2)*3
                rock(xx,yy,3,h=1.5)
                cyl('ore stockpile marker',xx,yy,.37,.8,.64,'ore',7,r2=.46)
            tree(s*29,4,5);bamboo(s*30,-22,4)
        box('mine rear recess',0,21,2.3,7.4,.55,4.6,'recess')
        for x in (-4.2,4.2):
            box('timber entrance pier',x,13,2.5,.85,.9,5.0,'darkwood')
            rock(x*1.6,15,8,h=5)
        box('heavy mine lintel',0,13,5.0,9.4,1.2,.9,'timber')
        rock(0,15,10,z=5.2,h=3.4)
        for x in (-.75,.75):box('mine haul rail',x,2,.14,.10,24,.13,'iron')
        for y in range(-9,14,2):box('wooden rail sleeper',0,y,.08,2.5,.26,.15,'timber',0)
        features=['rock-framed mine portal facade','ore sorting yard','haul rails and logistics']
    elif key=='warehouse':
        pave(0,-1,26,30,'work');pave(0,-19,10,10,'axis');pave(0,17,W-8,8,'court')
        asset(A(2,'JX3D academy reading hall'),'warehouse administration',0,19,22,9,maxh=9)
        for s in (-1,1):
            for y in (-9,7):
                house(s*23,y,12,10,rot=90)
                arcade(s*15,y,.88,90)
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
                house(s*19,y,14,10,kind='cottage' if y<0 else 'store')
                arcade(s*9.5,y,.68,90)
                garden(s*28,y,5);tree(s*28,y+2,5.8,'Blossom' if y==9 else 'Oak')
            asset(E(9,'SOURCE_ASSEMBLY'),'residential well',s*12,-22,3,3)
        features=['six residential courts','shared paths and covered resting areas','garden/well amenities']
    elif key=='medicine':
        pave(0,0,27,26,'court');pave(0,-19,8,12,'axis');pave(0,16,49,8,'court')
        asset(A(2,'JX3D academy reading hall'),'medicine clinic',0,17,22,10,maxh=9)
        for s in (-1,1):
            arcade(s*18,8,1.25,90);house(s*22,18,10,8)
            for y in (-9,-1,7):
                x=s*8.8;box('recovery couch',x,y,.53,1.4,2.8,.8,'timber')
                box('woven recovery mat',x,y,.98,1.26,2.6,.12,'cloth')
                box('head rest',x,y+1.0,1.12,1.12,.55,.16,'cream')
            instance(cabinet,'apothecary storage',s*17,10,.08,1,90 if s<0 else -90)
            instance(prep,'medical preparation',s*17,2,.06,1,90)
            asset(J('AG05_JX_HERB_PLOT'),'clinic medicinal plot',s*22,-10,8,7)
            garden(s*23,-19,6);tree(s*23,-19,6.2,'Blossom')
        features=['clinic and covered treatment wings','six recovery couches','medicine preparation and herb plots']
    elif key=='guidance':
        pave(0,-3,30,27,'ceremony');pave(0,-20,10,10,'axis');pave(0,15,49,8,'court')
        instance(hall,'reception and induction hall',0,17,.07,(.85,.85,.87))
        instance(gate,'reception entrance',0,-22,.04,1.1)
        for s in (-1,1):
            arcade(s*21,8,1.0,90);house(s*23,18,9,7)
            for y in (-8,0,8):
                x=s*8;box('waiting stone seat',x,y,.43,3.0,.75,.7,'stone_edge')
            garden(s*22,-12,7);tree(s*23,-15,6.8,'Blossom');bamboo(s*27,9,4)
        cyl('reception oath platform',0,1,.2,3.4,.33,'stone_edge',8)
        features=['induction and reception hall','open oath platform','waiting areas and approach garden']
    # FL02 raster mapping per actual footprint and function. Source texture
    # remains unaltered; no hundreds of tiny modeled flagstones.
    target=out/key;target.mkdir(exist_ok=True)
    iw=2048;ih=round(iw*H/W)
    tile=patch.resize((352,352),Image.Resampling.LANCZOS)
    atlas=Image.new('RGB',(iw,ih))
    for iy,y in enumerate(range(0,ih,352)):
        for ix,x in enumerate(range(0,iw,352)):
            t=ImageOps.mirror(tile) if ix%2 else tile
            if iy%2:t=ImageOps.flip(t)
            atlas.paste(t,(x,y))
    ov=Image.new('RGBA',atlas.size);d=ImageDraw.Draw(ov)
    dark=(44,67,59,196);gold=(182,151,87,198);jade=(49,100,80,104);light=(206,194,160,155)
    def xy(x,y):return ((x+hw)*iw/W,(hh-y)*ih/H)
    def rect(x,y,w,h,col,stroke):
        d.rectangle([xy(x-w/2,y+h/2),xy(x+w/2,y-h/2)],outline=col,width=max(1,round(stroke*iw/W)))
    def ellipse(x,y,r,col,stroke,fill=None):
        d.ellipse([xy(x-r,y+r),xy(x+r,y-r)],outline=col,width=max(1,round(stroke*iw/W)),fill=fill)
    for x,y,w,h,style in regions:
        rect(x,y,w-.25,h-.25,dark,.18 if style=='plain' else .28)
        if style in ('axis','court','ceremony','formation'):
            rect(x,y,w-.85,h-.85,gold,.14)
        if style in ('ceremony','formation'):
            r=min(w,h)*.37
            ellipse(x,y,r,dark,.42);ellipse(x,y,r-.65,gold,.24);ellipse(x,y,r-1.3,jade,.30)
            ellipse(x,y,r*.36,gold,.25,fill=jade)
            for i in range(8):
                a=i*math.tau/8
                pts=[(x+r*.39*math.cos(a),y+r*.39*math.sin(a)),(x+r*.68*math.cos(a-.12),y+r*.68*math.sin(a-.12)),(x+r*.92*math.cos(a),y+r*.92*math.sin(a)),(x+r*.68*math.cos(a+.12),y+r*.68*math.sin(a+.12))]
                d.polygon([xy(*p) for p in pts],fill=jade,outline=gold)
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
    for ob in original.objects:
        if ob.type=='LIGHT' and not ob.hide_render:
            dup=ob.copy();dup.parent=None;dup.matrix_world=ob.matrix_world;site.objects.link(dup)
    el=math.asin(13/25);direction=Vector((math.cos(el)/math.sqrt(2),-math.cos(el)/math.sqrt(2),math.sin(el)))
    def camera(name,top=False):
        d=bpy.data.cameras.new(name);d.type='ORTHO';d.clip_end=600
        d.ortho_scale=max(W,H*16/9)*1.12 if top else (W+H)/math.sqrt(2)*1.16
        ob=bpy.data.objects.new(name,d);site.objects.link(ob)
        target=Vector((0,0,0 if top else 4.8))
        ob.location=target+(Vector((0,0,1)) if top else direction)*160
        ob.rotation_euler=(target-ob.location).to_track_quat('-Z','Y').to_euler()
        return ob
    views=[('01_GAME_SCALE',camera(key+' game scale')),('02_TOP',camera(key+' top',True))]
    scene.render.engine='CYCLES';scene.cycles.samples=28;scene.cycles.use_denoising=True
    scene.render.resolution_x=1280;scene.render.resolution_y=720;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG';scene.render.film_transparent=False
    scene.view_settings.view_transform='AgX';scene.view_settings.exposure=.15
    scene.camera=views[0][1]
    bpy.ops.file.pack_all()
    master=target/(key+'_TSA01_MASTER.blend')
    bpy.data.libraries.write(str(master),{scene},fake_user=True,compress=True)
    rec={'status':'CANDIDATE_NOT_BEAUTY_LOCKED','key':key,'site':[W,H],'planning_units':True,'features':features,'source_r11_sha256':sha(src),'source_index_sha256':sha(index),'indexed_libraries':26,'indexed_collections':2058,'restored_materials':restored_materials,'placements':placements,'new_candidate_geometry':new,'floor_quads':len(faces),'artwork_sha256':sha(atlasfile),'master_sha256':sha(master),'images':{},'note':'Independent offline composition, not integrated game or confirmed gameplay station counts; mine is exterior only.'}
    def write():(target/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
    write()
    for name,cam in views:
        scene.camera=cam;scene.render.filepath=str(target/(name+'.png'))
        bpy.ops.render.render(scene=scene.name,write_still=True)
        rec['images'][name+'.png']=sha(target/(name+'.png'));write()
    print('TSA01_REAL_RENDER',key,len(rec['images']),len(placements),len(faces),flush=True)
    return rec
results=[build(key) for key in groups[group]]
assert sha(src)==r11['master_sha256']
(out/'batch_receipt.json').write_text(json.dumps({'group':group,'sites':[r['key'] for r in results],'verified_source_libraries':sorted(verified),'restored_materials':restored_materials,'images':sum(len(r['images']) for r in results),'status':'CANDIDATE_NOT_BEAUTY_LOCKED'},indent=2))
