"""MAP01 Golden Architecture Pilot: Dan Vien. Offline only; immutable locked source libraries."""
import bpy, json, hashlib, math, re, sys
from pathlib import Path
from mathutils import Vector, Matrix
root,out=map(Path,sys.argv[sys.argv.index('--')+1:])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name='DAN_VIEN_R05_THREE_STOREY_GRAND_HALL'
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
index=next(root.rglob('archive-index.json'))
idx=json.loads(index.read_text())
assert idx['asset_collections']==2058
catalog=[]
files={}
for p in sorted(root.rglob('*.blend')):
    assert p.name not in files,p.name
    files[p.name]=p
manifests={}
for p in index.parent.glob('*.json'):
    r=json.loads(p.read_text())
    if not isinstance(r,dict) or 'source_id' not in r or 'assets' not in r:continue
    sid=r['source_id']; manifests[sid]=r
    for a in r['assets']:catalog.append(dict(a,source_id=sid))
assert len(manifests)==26 and len(catalog)==2058
verified=set();loaded={};placements=[];holds=[];supplements=[];roles={}
def norm(s):return re.sub(r'[^a-z0-9]+',' ',s.lower()).strip()
def select(sid, names, role, required=True):
    # Exact suffix match only; no generic substitution if named asset absent.
    for name in names:
        for a in catalog:
            if a['source_id']==sid and norm(a['collection'].split('__',1)[-1])==norm(name):
                roles[role]=a['collection'];return a
    if required:holds.append({'role':role,'reason':'named source collection missing','source':sid,'names':names})
    return None
def choose(role, choices, required=True):
    for sid,names in choices:
        a=select(sid,names,role,False)
        if a:return a
    if required:holds.append({'role':role,'reason':'none of exact source alternatives found','choices':choices})
    return None
def load(a):
    name=a['collection'];sid=a['source_id']
    if name in loaded:return loaded[name]
    p=files[sid+'.blend']
    if sid not in verified:
        assert sha(p)==manifests[sid]['library_sha256'],sid
        verified.add(sid)
    with bpy.data.libraries.load(str(p),link=False) as (src,dst):
        assert name in src.collections,(sid,name)
        dst.collections=[name]
    c=dst.collections[0]
    assert c and any(o.type=='MESH' for o in c.all_objects),name
    c.use_fake_user=True
    # Locked library already contains base-centered geometry. Never modify its mesh/materials.
    loaded[name]=c
    return c
def inst(role,a,x,y,z,w,h=None,rot=0,planar=False,max_height=None):
    if a is None:return None
    c=load(a)
    dim=Vector(a['size'])
    assert min(dim.x,dim.y)>1e-5 and max(dim)<10000,a['collection']
    h=w if h is None else h
    t=math.radians(rot);co=abs(math.cos(t));si=abs(math.sin(t))
    dx=co*dim.x+si*dim.y;dy=si*dim.x+co*dim.y
    f=min(w/dx,h/dy)
    if max_height is not None and dim.z>0:f=min(f,max_height/dim.z)
    o=bpy.data.objects.new(role,None);scene.collection.objects.link(o)
    o.instance_type='COLLECTION';o.instance_collection=c
    o.location=(x,y,z);o.rotation_euler.z=t
    if planar and rot==0:
        # Only source paving/ground is allowed independent XY fit.
        o.scale=(w/dim.x,h/dim.y,min(w/dim.x,h/dim.y,1.0))
    else:o.scale=(f,f,f)
    placements.append({'role':role,'collection':a['collection'],'source_id':a['source_id'],'library_sha256':manifests[a['source_id']]['library_sha256'],'position':[x,y,z],'scale':list(o.scale),'rotation_degrees':rot,'source_size':list(dim),'source_pivot':a['source_pivot']})
    return o
EM=lambda n:'EM_GLB_EM%02d'%n
AM=lambda n:'AM_EDITABLE_AM%02d'%n
GV=lambda n:'GV_EDITABLE_GV%02d'%n
J='JX3D_SECT_GOLDEN_R12'
G=['GOLDEN_A_GOLDEN_A','GOLDEN_B_GOLDEN_B','GOLDEN_C_GOLDEN_C']
def em(n,role,names=['SOURCE_ASSEMBLY'],required=True):return select(EM(n),names,role,required)
def j(role,names,required=True):return choose(role,[(J,names)]+[(g,names) for g in G],required)
# Architecture: preserve named original assemblies; prefer specific workshop collection.
hall=select(AM(2),['JX3D academy reading hall'],'main_alchemy_hall'); production=select(AM(1),['SOURCE_ASSEMBLY'],'production_workshop'); logistics=em(12,'logistics_assembly')
store=choose('medicine_store',[(J,['AG05_JX_STOREHOUSE']),(EM(6),['Storehouse','SOURCE_ASSEMBLY'])])
cottage=choose('service_annex',[(J,['AG05_JX_DWELLING']),(EM(8),['Cottage','SOURCE_ASSEMBLY'])])
gate=choose('entry_architecture',[(J,['AG05_JX_GATE','AG05_GATE_PXT06']),(EM(7),['Minh Duc Thu Vien · entrance'])])
cloister=em(7,'covered_walk',['Minh Duc Thu Vien · cloister'],False)
herb=j('medicinal_herb_bed',['AG05_JX_HERB_PLOT'])
paving=em(1,'stone_paving',['Flagstones','SOURCE_ASSEMBLY'])
earth=em(2,'earth_base',['Source dry ground — static color bake','SOURCE_ASSEMBLY'])
well=em(9,'well')
garden=em(4,'planting',['Garden','SOURCE_ASSEMBLY'])
bloom=em(3,'blossom',['Blossom'])
maple=em(3,'maple',['Maple'])
bamboo=j('bamboo',['AG03_BAMBOO_FULL','AG03_BAMBOO_LEAN','AG03_BAMBOO_YOUNG'],False)
lantern=select(J,['silk lantern'],'lantern',False)
bamboo_lean=j('bamboo_lean',['AG03_BAMBOO_LEAN'],False)
bamboo_young=j('bamboo_young',['AG03_BAMBOO_YOUNG'],False)
rail=select(J,['arched lacquer rails'],'source_low_rail')
grass=select(GV(3),['New multi-segment tapered grass meadow'],'source_grass_meadow')
groundcover=select(GV(5),['Root-zone and path-margin groundcover'],'source_groundcover')
mossrock=select(GV(4),['Reused rock_moss_set_01.006'],'source_moss_rock')
yard=em(10,'working_yard',['Cartwright · hurdles and handcart'])
garden_rock=em(4,'garden_rocks',['Garden rock group'])
bench=choose('workbench',[(J,['workbench','AG05_JX_WORKBENCH']),(EM(10),['workbench','Cartwright · workbench'])],False)
# Find a full, named working prop without treating a piece of roof as equipment.
def find_prop(role, include, reject=()):
    ranked=[]
    for a in catalog:
        s=norm(a['collection'].split('__',1)[-1])
        if not any(re.search(p,s) for p in include) or any(re.search(p,s) for p in reject):continue
        if max(a['size'])>20 or min(a['size'][:2])<.02:continue
        ranked.append((0 if a['kind']=='SOURCE_NAMED_COLLECTION' else 1, len(s),a['collection'],a))
    if ranked:
        a=min(ranked,key=lambda r:r[:3])[3];roles[role]=a['collection'];return a
    return None
jar=find_prop('storage_vessel',[r'\bjar\b',r'\bpottery\b',r'\bceramic\b'],[r'roof|flower|lid|base|ground|fragment'])
cart=find_prop('handcart',[r'\bcart\b',r'\bhandcart\b'],[r'wheel|axle|shaft|barn|workshop|roof|handle'])
if not bench:bench=find_prop('workbench',[r'\bworkbench\b',r'\bwork table\b'],[r'leg|top|plank|roof'])
wall=find_prop('courtyard_wall',[r'\bboundary wall\b',r'\bcourtyard wall\b',r'\bwall segment\b',r'\bgarden wall\b'],[r'roof|corner|trim|foundation|window|interior'])
if not wall:
    holds.append({'role':'courtyard_boundary','reason':'no exact wall source; use genuine covered walk as spatial enclosure, not mislabeled wall'})
rack=find_prop('drying_rack',[r'\bdrying rack\b',r'\bherb rack\b',r'\bherb drying\b'],[r'leg|board|roof|support|pole'])
cabinet=find_prop('medicine_cabinet',[r'\bmedicine cabinet\b',r'\bherb cabinet\b',r'\bapothecary\b'],[r'door|drawer|handle|roof'])
furnace=find_prop('alchemy_furnace',[r'\balchemy furnace\b',r'\bpill furnace\b',r'\bdan furnace\b',r'\balchemy cauldron\b',r'\bmedicine furnace\b',r'\bdan lu\b'],[r'lid|leg|handle|base|roof|support'])
# R03: retain R05 footprint; open arrival, connected paths and inward production.
inst('courtyard_ground',earth,0,0,-.12,37,33,planar=True)
inst('main_court',paving,0,-.6,.025,15.2,14.0,planar=True)
inst('axis_inner',paving,0,-8.7,.018,6.9,6.6,planar=True)
inst('axis_entry',paving,0,-13.5,.009,6.9,6.0,planar=True)
inst('hall_forecourt',paving,0,6.5,.018,21.0,3.8,planar=True)
inst('herb_walk_south',paving,-12.2,-4.4,.008,1.5,7.5,planar=True)
inst('herb_walk_north',paving,-12.2,2.6,.014,1.5,7.5,planar=True)
inst('west_cross_walk',paving,-8.9,-8.8,.016,12.1,2.8,planar=True)
inst('east_cross_walk',paving,9.6,-8.8,.016,12.9,2.8,planar=True)
inst('west_hall_walk',paving,-10.4,6.4,.009,9.1,3.0,planar=True)
inst('east_hall_walk',paving,10.0,6.4,.009,9.2,3.0,planar=True)
# R05: replace one-storey reading hall only; reuse original roof craftsmanship.
# The existing factory contains a validated curved-tile roof generator.
import ast
from math import sin,cos,pi,sqrt
factory_path=Path(__file__).with_name('factory.py')
tree=ast.parse(factory_path.read_text())
wanted={'mat','palette','mesh','cube','rod','sphere','tube_batch','rail','post','lantern','roof'}
ns={'bpy':bpy,'math':math,'Vector':Vector,'Matrix':Matrix,'sin':sin,'cos':cos,'pi':pi,'sqrt':sqrt,'M':{}}
exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in wanted],type_ignores=[]),str(factory_path),'exec'),ns)
ns['palette']('indigo')
# Keep new architecture candidate isolated. Existing JX3D/AM/EM/GV source geometry is untouched.
for name,color,rough,metal,grain in [
    ('wood',(.27,.048,.025),.48,0,.16),('wood_light',(.44,.19,.065),.48,0,.13),
    ('tile',(.045,.14,.16),.39,.08,.15),('rib',(.075,.22,.23),.36,.08,.12),
    ('ridge',(.075,.11,.11),.38,.1,.1),('stone',(.44,.43,.38),.68,0,.12),
    ('ivory',(.74,.67,.49),.63,0,.1),('bronze',(.55,.31,.085),.3,.65,.12)]:
    ns['mat'](name,color,rough,metal,grain)
cube,rod,post,roof,tube,mesh=[ns[k] for k in ('cube','rod','post','roof','tube_batch','mesh')]
before=set(bpy.data.objects)
cy=10.7
# True stepped volumes, plinth, front stair and connected core. Coordinates local to hall.
def block(name,x,y,z,w,d,h,m,bev=.035):
    return cube(name,(x,cy+y,z),(w,d,h),m,bev)
block('grand stone platform',0,0,.38,21.4,10.4,.76,'stone',.11)
block('platform upper course',0,0,.84,20.5,9.6,.20,'ivory',.05)
for k in range(5):
    block('central ceremonial stair %d'%k,0,-5.7+k*.22,.09+k*.085,6.2,1.58-k*.21,.18+k*.17,'stone',.025)
# Lower roof rings have real open inner boundaries; upper floors do not
# sit on or intersect a closed pitched roof. Each core rises from beams.
def eave_ring(w,d,iw,idd,z,rise):
    for side in range(4):
        def pt(u,t):
            xw=w/2+(iw-w)/2*t;yd=d/2+(idd-d)/2*t
            x,y=(u*xw,(1 if side==0 else -1)*yd) if side<2 else ((1 if side==2 else -1)*xw,u*yd)
            return (x,cy+y,z+rise*(.22*t+.78*t*t)+.38*abs(u)**6*(1-t)**2)
        nu=max(24,int((w if side<2 else d)*6));nt=12
        v=[pt(-1+2*i/nu,j/nt) for j in range(nt+1) for i in range(nu+1)]
        fs=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nt) for i in range(nu)]
        if side in (0,3):fs=[tuple(reversed(a)) for a in fs]
        o=mesh('open-core curved glazed eave',v,fs,'tile',True)
        mod=o.modifiers.new('Eave thickness','SOLIDIFY');mod.thickness=.12;mod.offset=-1
        n=max(18,round((w if side<2 else d)/.22))
        tube('ceramic tile runs',[[(x,y,z0+.05) for x,y,z0 in [pt(-1+2*i/n,j/16) for j in range(17)]] for i in range(n+1)],.043,'rib')
        tube('bronze capped eave edge',[[pt(-1+2*i/48,0) for i in range(49)]],.073,'bronze',8)
        for u in (-1,1):tube('hip ridge',[[pt(u,j/20) for j in range(21)]],.084,'ridge',8)
levels=[(0.94,18.5,8.2,3.65,7),(6.05,12.8,5.8,2.95,5),(10.45,8.4,3.9,2.65,3)]
for li,(z,w,d,h,bays) in enumerate(levels,1):
    block('storey %d floor beam'%li,0,0,z+.07,w+.34,d+.34,.14,'wood_light')
    # Enclosed interior set back from the column line, open front porch.
    corew=w*.81;cored=d*.68
    block('storey %d rear wall'%li,0,cored/2,z+h*.48,corew,.17,h*.90,'ivory')
    for side in (-1,1):
        block('side enclosure',side*corew/2,0,z+h*.48,.15,cored,h*.90,'ivory')
    for i in range(bays+1):
        x=-w/2+w*i/bays
        for y in (-d/2,d/2):
            post(x,cy+y,z+.10,h-.10)
            block('capital bracket',x,y,z+h-.20,.65,.60,.26,'wood_light')
            block('gold bracket seat',x,y,z+h-.43,.40,.43,.15,'bronze',.02)
    for y in (-d/2,d/2):
        block('long lintel',0,y,z+h-.08,w+.55,.32,.31,'wood')
        block('painted fascia',0,y,z+h+.10,w+.72,.24,.15,'bronze')
    for side in (-1,1):
        block('cross lintel',side*w/2,0,z+h-.08,.30,d+.55,.31,'wood')
    # Symmetric lattice panels on upper floors; leave central ground portal open.
    for i in range(bays):
        if li==1 and i==bays//2:continue
        x=-corew/2+(i+.5)*corew/bays;ww=corew/bays*.78
        block('lattice recessed panel',x,-cored/2,z+h*.49,ww,.13,h*.73,'ink')
        for j in range(5):
            block('lattice vertical',x-ww*.44+j*ww*.22,-cored/2-.085,z+h*.49,.05,.075,h*.73,'wood_light',.005)
        for j in range(4):
            block('lattice horizontal',x,-cored/2-.085,z+h*.20+j*h*.18,ww,.075,.05,'wood_light',.005)
    if li<3:
        nz,nw,nd,_,_=levels[li]
        eave_ring(w+2.25,d+1.75,nw-.12,nd-.12,z+h+.16,nz-(z+h+.16))
    else:
        roof(w+1.9,d+1.7,z+h+.18,1.95,ridge_ratio=.56,corner=.48,cx=0,cy=cy)
    # genuine JX3D silk lantern geometry, in the existing source library
    for side in (-1,1):
        inst('tier_%d_lantern_%s'%(li,side),lantern,side*w*.32,cy-d/2-.12,z+h-.83,.58,.58,max_height=.72)
# Move generated architectural geometry into its own candidate collection.
grand=bpy.data.collections.new('R05_GRAND_ALCHEMY_HALL_3_STOREYS');scene.collection.children.link(grand)
for o in set(bpy.data.objects)-before:
    # Only move geometry actually linked to the live construction collection.
    # Appended source-library meshes are never unlinked from their template.
    if o.type=='EMPTY' or o.name.startswith('tier_') or bpy.context.collection not in o.users_collection:continue
    for cc in list(o.users_collection):cc.objects.unlink(o)
    grand.objects.link(o)
supplements.append({'role':'grand_hall','collection':grand.name,'status':'NEW_ARCHITECTURE_CANDIDATE','reason':'AM02 is one-storey; use existing factory.py roof craft and independent tiered structural cores','storeys':3,'height_approx':15.3,'footprint':[21.4,10.4]})

inst('medicine_store',store,14.4,12.2,.08,6.7,6.6,max_height=5.7)
inst('small_annex',cottage,-14.4,12.0,.08,6.7,6.6,max_height=5.2)
holds.append({'role':'entry_gate','reason':'R02 entrance building obstructed axis; use open arrival and real railing until authentic gate recovered'})
for n,(x,y) in enumerate([(-14.6,-5.0),(-9.8,-5.0),(-14.6,1.25),(-9.8,1.25)],1):
    inst('herb_bed_%02d'%n,herb,x,y,.05,4.2,5.2)
inst('water_well',well,-13.9,-11.3,.05,3.0,2.7,max_height=2)
inst('service_court',paving,10.9,-.7,.014,9.6,12.3,planar=True)
inst('production_workshop',production,13.1,1.7,.10,8.1,12.4,-90,max_height=4.8)
inst('logistics_assembly',logistics,12.3,-11.8,.05,8.0,4.4,max_height=1.6)
inst('working_yard',yard,10.3,-5.3,.06,4.5,4.0,max_height=1.5)
inst('sorting_workbench',bench,8.4,1.8,.10,2.2,1.5,max_height=1.6)
inst('preparation_workbench',bench,8.4,-2.0,.10,2.2,1.5,max_height=1.6)
inst('drying_rack',rack,15.5,-5.1,.10,2.4,2.4,max_height=2.4)
inst('medicine_cabinet',cabinet,13.2,6.1,.10,2.8,1.4,max_height=2.6)
# Low railing is genuine source geometry, not a mislabeled wall.
for side in [-1,1]:
    inst('entry_rail_%s'%side,rail,side*7.0,-15.2,.05,6.6,.30,max_height=1.2)
    for n,y in enumerate([-9.3,-1.4,6.5]):
        inst('outer_rail_%s_%s'%(side,n),rail,side*17.6,y,.05,.3,7.2,90,max_height=1.2)
    inst('rear_rail_%s'%side,rail,side*11.9,15.5,.05,7.0,.3,max_height=1.2)
    inst('covered_walk_%s'%side,cloister,side*12.4,7.1,.08,5.3,2.5,max_height=3.7)
    inst('entry_plant_%s'%side,garden,side*7.8,-12.3,.035,5.8,3.7,max_height=1.6)
    inst('blossom_%s'%side,bloom,side*15.0,13.4,.035,4.6,4.6,max_height=5.6)
    inst('hall_silk_lantern_%s'%side,lantern,side*4.7,6.1,3.3,.55,.55,max_height=.65)
    inst('side_garden_rock_%s'%side,garden_rock,side*15.5,-13.5,.04,3.8,2.0,max_height=.8)
    # Leave the working aisle around the two furnace rows clear.
    inst('front_groundcover_%s'%side,groundcover,side*10.9,-14.1,.025,5.3,2.6,max_height=.35)
for i,(x,y,a,w) in enumerate([(-16.5,-10,bamboo,3.2),(-16.4,5.8,bamboo_lean,3.3),(16.2,-7.2,bamboo,3.0),(16.3,7.0,bamboo_lean,3.0),(-15.5,8.4,bamboo_young,2.3),(15.8,-15.0,bamboo_young,2.2)]):
    inst('bamboo_%d'%i,a,x,y,.035,w,w,max_height=4.6)
inst('maple_accent',maple,-15.8,7.8,.04,4.5,4.5,max_height=5.2)
for i,(x,y,w,h) in enumerate([(-15.7,-.5,2.9,4.1),(-16.0,3.1,2.6,3.7),(-11.0,4.8,4.1,1.8),(16.1,3.2,2.4,4.2),(-5.3,-13.2,2.3,3.6),(5.3,-13.2,2.3,3.6),(-9.4,14.4,3.2,2.7),(9.2,14.5,3.2,2.7)]):
    inst('grass_margin_%02d'%i,grass,x,y,.035,w,h,max_height=.32)
for i,(x,y) in enumerate([(-16.5,-7.8),(-16,4.8),(-5.1,-12.4),(5.1,-12.4),(16.7,-4.2),(16.7,5.9)]):
    inst('moss_rock_%02d'%i,mossrock,x,y,.045,.8,.8,max_height=.38)
# A furnace is identity-critical. Search all 26 original manifest inventories
# including held objects first; only supplement if there is no identifiable source.
terms=re.compile(r'alchemy.{0,12}(furnace|cauldron)|pill.{0,8}furnace|dan[ _-]?lu|炼丹炉|炼丹|丹炉',re.I)
possible=[]
for sid,m in manifests.items():
    for r in m.get('source_inventory',[])+m.get('holds',[])+m.get('source_collections',[]):
        label=' '.join(str(r.get(k,'')) for k in ('name','object','group','collection'))
        if terms.search(label):possible.append({'source_id':sid,'name':label.strip()})
if furnace:
    inst('hero_furnace',furnace,0,-1,.09,5.9,5.9,max_height=5.8)
elif possible:
    holds.append({'role':'hero_furnace','reason':'possible original source in inventory; do not recreate until identified','matches':possible})
else:
    # One proposed new missing functional component, sculpted as traditional
    # bronze tripod vessel with lathed profile, lid, ring handles and banding.
    # It is a separate candidate, never part of the locked source libraries.
    c=bpy.data.collections.new('SUPPLEMENT_ALCHEMY_FURNACE_CANDIDATE')
    scene.collection.children.link(c)
    def mat(name,rgba,metal,rough):
        m=bpy.data.materials.new(name);m.diffuse_color=(*rgba,1);m.use_nodes=True
        p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*rgba,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
        return m
    bronze=mat('Furnace bronze',(.22,.13,.055),.78,.33)
    gild=mat('Furnace raised brass',(.49,.29,.085),.74,.27)
    dark=mat('Furnace darkened recess',(.035,.045,.037),.5,.43)
    stone=mat('Furnace stone plinth',(.25,.25,.22),.05,.65)
    def move(o,material):
        for cl in list(o.users_collection):cl.objects.unlink(o)
        c.objects.link(o);o.data.materials.append(material)
        for poly in o.data.polygons:poly.use_smooth=True
        return o
    def lathe(name,profile,material,segments=96):
        vs=[(r*math.cos(2*math.pi*j/segments),-1+r*math.sin(2*math.pi*j/segments),z) for r,z in profile for j in range(segments)]
        faces=[(i*segments+j,i*segments+(j+1)%segments,(i+1)*segments+(j+1)%segments,(i+1)*segments+j) for i in range(len(profile)-1) for j in range(segments)]
        mesh=bpy.data.meshes.new(name);mesh.from_pydata(vs,[],faces);mesh.update()
        ob=bpy.data.objects.new(name,mesh);c.objects.link(ob);mesh.materials.append(material)
        for p in mesh.polygons:p.use_smooth=True
        return ob
    # Plinth and cauldron silhouette are complete, with physically modeled layered rims.
    lathe('octagonal heat-resistant plinth',[(.01,.07),(1.48,.07),(1.48,.19),(1.30,.28),(.01,.28)],stone,8)
    lathe('bronze vessel',[(.01,.72),(.58,.70),(.86,.85),(1.05,1.12),(1.10,1.40),(1.04,1.63),(.88,1.84),(.82,1.95),(.90,2.00),(.90,2.09),(.77,2.09),(.76,1.94),(.01,1.94)],bronze)
    lathe('domed lid',[(.79,2.10),(.87,2.16),(.74,2.26),(.63,2.42),(.39,2.54),(.16,2.58),(.09,2.68),(.20,2.70),(.20,2.79),(.01,2.83)],bronze)
    for r,z in [(1.05,1.15),(1.095,1.43),(.91,2.05),(.78,2.20)]:
        lathe('raised engraved band',[(r-.04,z-.045),(r+.015,z-.035),(r+.025,z+.035),(r-.04,z+.045)],gild)
    for i in range(3):
        angle=2*math.pi*i/3+math.pi/2
        # Beveled, tapered curved feet follow the actual vessel shape.
        curve=bpy.data.curves.new('tripod foot','CURVE');curve.dimensions='3D';curve.bevel_depth=.14;curve.bevel_resolution=5
        sp=curve.splines.new('BEZIER');sp.bezier_points.add(3)
        for bp,(r,z) in zip(sp.bezier_points,[(.92,1.20),(.78,.86),(.94,.52),(1.13,.29)]):
            bp.co=(r*math.cos(angle),-1+r*math.sin(angle),z);bp.handle_left_type=bp.handle_right_type='AUTO'
        ob=bpy.data.objects.new('ornate tripod foot',curve);c.objects.link(ob);curve.materials.append(bronze)
    for x in [-1.08,1.08]:
        bpy.ops.mesh.primitive_torus_add(major_segments=48,minor_segments=16,location=(x,-1,1.78),major_radius=.26,minor_radius=.065,rotation=(math.pi/2,0,0))
        move(bpy.context.object,gild)
    for i in range(12):
        t=i*math.tau/12
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.09,location=(1.075*math.cos(t),-1+1.075*math.sin(t),1.35))
        move(bpy.context.object,gild)
    supplements.append({'role':'hero_furnace','collection':c.name,'status':'NEW_CANDIDATE_ONLY','reason':'No identifiable alchemy furnace in 2058 collections or source inventory/holds; unnamed merged geometry cannot be ruled out','position':[0,-1,0]})
for role,a in [('workbench',bench),('drying_rack',rack),('medicine_cabinet',cabinet),('jar',jar),('cart',cart),('courtyard_wall',wall),('lantern',lantern),('bamboo',bamboo)]:
    if a is None:holds.append({'role':role,'reason':'no verified identifiable source match; no proxy created'})
if hall is None or paving is None or earth is None or herb is None:
    raise RuntimeError('Core Dan Vien source binding missing: '+json.dumps(holds,ensure_ascii=False))
# Soft directional daylight, physically lit original materials, close actual game-like viewing angle.
scene.world=bpy.data.worlds.new('Dan Vien daylight');scene.world.use_nodes=True
wn=scene.world.node_tree.nodes;wn.clear();wo=wn.new('ShaderNodeOutputWorld');bg=wn.new('ShaderNodeBackground');sky=wn.new('ShaderNodeTexSky');sky.sky_type='MULTIPLE_SCATTERING';sky.sun_elevation=math.radians(40);sky.sun_rotation=math.radians(135);sky.altitude=.1
bg.inputs['Strength'].default_value=.23
if hasattr(sky,'sun_disc'):sky.sun_disc=False
scene.world.node_tree.links.new(sky.outputs['Color'],bg.inputs['Color']);scene.world.node_tree.links.new(bg.outputs[0],wo.inputs[0])
sun=bpy.data.lights.new('Sun key','SUN');sun.energy=1.9;sun.angle=math.radians(8);ob=bpy.data.objects.new('Sun key',sun);scene.collection.objects.link(ob);ob.rotation_euler=(math.radians(28),math.radians(-31),math.radians(-38))
scene.render.engine='CYCLES';scene.cycles.samples=40;scene.cycles.use_denoising=True
scene.view_settings.view_transform='AgX'
scene.view_settings.exposure=-.12
scene.render.image_settings.file_format='PNG'
scene.render.resolution_x=1440;scene.render.resolution_y=1080;scene.render.resolution_percentage=100
scene.render.film_transparent=False
def camera(name,target,direction,scale):
    d=bpy.data.cameras.new(name);d.type='ORTHO';d.ortho_scale=scale;d.clip_end=500
    o=bpy.data.objects.new(name,d);scene.collection.objects.link(o);o.location=Vector(target)+Vector(direction).normalized()*65;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();return o
views=[
 ('01_BEAUTY',camera('Beauty',(0,1.0,5.6),(.43,-1.0,.82),55)),
 ('02_TOP',camera('Top',(0,0,0),(0,0,1),50)),
 ('03_ALCHEMY_COURT',camera('Main court',(0,4.3,5.8),(.38,-1,.70),36)),
 ('04_HERB_GARDEN',camera('Herbs',(-11.5,0,1),(.45,-1,.85),18)),
 ('05_PREPARATION_STORAGE',camera('Service wing',(10.8,0,1.6),(-.80,-1,.76),22)),
]
# R04 appearance only: the existing game has 2+floor(level/10)
# worker slots (2..12); 8 shown working furnaces are an illustrative
# production-stage layout, not an alteration to worker/job capacity.
station_xy=[(side*5.85,y) for side in (-1,1) for y in (-6.0,-2.6,.8,4.2)]
station_records=[]
if furnace:
    # If a verified original furnace is found, use its unchanged collection.
    for n,(x,y) in enumerate(station_xy,1):
        o=inst('production_furnace_%02d'%n,furnace,x,y,.09,2.05,2.05,max_height=1.9)
        if o:station_records.append({'id':o.name,'position':[x,y,.09],'source':furnace['collection'],'scale':list(o.scale)})
elif any(a['role']=='hero_furnace' for a in supplements):
    c=bpy.data.collections.get('SUPPLEMENT_ALCHEMY_FURNACE_CANDIDATE')
    if c:
        # Reuse precisely the existing R01 candidate geometry/materials.
        # One detached template shared by all 8 instances, no new mesh data.
        center=Vector((0,-1,.07))
        template=bpy.data.collections.new('R04_SHARED_FURNACE_SOURCE')
        template.use_fake_user=True
        for ob in list(c.objects):
            dup=ob.copy()
            dup.parent=None
            dup.matrix_world=Matrix.Translation(-center)@ob.matrix_world
            template.objects.link(dup)
        for n,(x,y) in enumerate(station_xy,1):
            o=bpy.data.objects.new('production_furnace_%02d'%n,None)
            scene.collection.objects.link(o)
            o.instance_type='COLLECTION';o.instance_collection=template
            o.location=(x,y,.09);o.scale=(.58,.58,.58)
            station_records.append({'id':o.name,'position':list(o.location),'source':template.name,'scale':list(o.scale)})
        # 1.90x R01 hero, cauldron height ~5.3 and plinth width ~5.6.
        transform=Matrix.Translation(center)@Matrix.Diagonal((1.90,1.90,1.90,1.0))@Matrix.Translation(-center)
        for ob in c.objects:ob.matrix_world=transform@ob.matrix_world
        furnace_record=next(a for a in supplements if a['role']=='hero_furnace')
        furnace_record['revision']='R05 retains R04 grand furnace 1.90x and 8 shared-source production furnaces 0.58x'
        furnace_record['production_instances']=station_records
scene.camera=views[0][1]
bpy.ops.file.pack_all()
dest=out/'PILOT_DAN_VIEN_MASTER.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(dest),compress=True)
rec={'status':'BEAUTY_CANDIDATE_NOT_LOCKED','source_index_sha256':sha(index),'source_catalogue_count':len(catalog),'source_library_count':len(manifests),'used_libraries':sorted(verified),'layout':{'r05_footprint':[37,33],'coordinate_system':'local centered, north +Y, entrance south','units':'planning units, not real metres'},'placements':placements,'holds':holds,'supplements':supplements,'master_sha256':sha(dest),'architecture_revision':'R05_THREE_STOREY_GRAND_HALL','visual_production_stations':station_records,'gameplay_reference':{'file':'godot/src/simulation/building/building_system.gd','base_worker_slots':2,'worker_slot_every':10,'max_level':100,'note':'visual layout only; no worker, job, save or gameplay changes'},'images':{}}
def write(): (out/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
write()
for name,cam in views:
    scene.camera=cam
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
    rec['images'][name+'.png']=sha(out/(name+'.png'));write()
print('DAN_VIEN_REAL_RENDER',len(rec['images']),len(placements),len(holds),len(supplements),flush=True)
