"""MAP01 Golden Architecture Pilot: Dan Vien. Offline only; immutable locked source libraries."""
import bpy, json, hashlib, math, re, sys
from pathlib import Path
from mathutils import Vector, Matrix
root,out=map(Path,sys.argv[sys.argv.index('--')+1:])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name='DAN_VIEN_R07_EXPANSIVE_SECT_COURTYARD'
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
# R07: deliberately expand the OFFLINE site from R05 37x33 to 60x52.
# No game-map footprint, placement system or source mesh changes.
# Preserve paving texel density by repeating source panels, not one stretched slab.
for ix,x in enumerate((-15,15)):
    for iy,y in enumerate((-13,13)):
        inst('terrain_panel_%d_%d'%(ix,iy),earth,x,y,-.12-iy*.001,30.12,26.12,planar=True)
def paved(role,x,y,w,d,nx=1,ny=1,z=.025):
    for ix in range(nx):
        for iy in range(ny):
            px=x-w/2+(ix+.5)*w/nx;py=y-d/2+(iy+.5)*d/ny
            inst(role+'_%d_%d'%(ix,iy),paving,px,py,z+.001*(ix*ny+iy),w/nx+.12,d/ny+.12,planar=True)
# 24x24 open ceremonial and working court, with unobstructed approach.
paved('main_court',0,-1,24,24,3,3,.025)
paved('arrival_axis',0,-19.4,9,13.2,1,2,.018)
paved('hall_forecourt',0,13.1,26,4.5,3,1,.018)
paved('west_cross_walk',-20,-13.7,16,3.2,2,1,.014)
paved('east_cross_walk',20,-13.7,16,3.2,2,1,.014)
paved('west_hall_walk',-20,12.4,16,3.2,2,1,.012)
paved('east_hall_walk',20,12.4,16,3.2,2,1,.012)
paved('herb_central_walk',-20.7,-.8,2.3,24.0,1,3,.013)
# Side garden and working wings have their own contiguous walking surfaces.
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
    ('tile',(.032,.075,.061),.52,.04,.24),('rib',(.055,.14,.107),.44,.07,.21),
    ('ridge',(.045,.085,.070),.44,.10,.16),('stone',(.38,.36,.31),.77,0,.25),
    ('ivory',(.74,.67,.49),.63,0,.1),('bronze',(.55,.31,.085),.3,.65,.12)]:
    ns['mat'](name,color,rough,metal,grain)
cube,rod,post,roof,tube,mesh=[ns[k] for k in ('cube','rod','post','roof','tube_batch','mesh')]
# ACA Builder principles: separated pan/cap tiles, drip edge, ridge, beam
# and dougong hierarchy. Independent offline implementation, not ACA native output.
for n,col,r,m,g in [
    ('tile_light',(.071,.17,.12),.43,.06,.20),('tile_dark',(.033,.092,.073),.48,.04,.20),
    ('paint_teal',(.047,.19,.16),.52,0,.18),('paint_red',(.30,.055,.035),.50,0,.16),
    ('carved_stone',(.54,.50,.43),.76,0,.22),('stone_dark',(.25,.24,.21),.81,0,.20)]:
    ns['mat'](n,col,r,m,g)
ridge_fin=select(J,['upturned ridge fin'],'source_ridge_fin',False)
ridge_pearl=select(J,['bronze ridge pearl'],'source_ridge_pearl',False)
bridge_post=select(J,['bridge post'],'source_fence_post',False)
before=set(bpy.data.objects)
cy=18.1
# True stepped volumes, plinth, front stair and connected core. Coordinates local to hall.
def block(name,x,y,z,w,d,h,m,bev=.035):
    return cube(name,(x,cy+y,z),(w,d,h),m,bev)
block('grand stone platform',0,0,.38,21.4,10.4,.76,'stone',.11)
block('platform upper course',0,0,.84,20.5,9.6,.20,'carved_stone',.05)
block('platform lower moulding',0,0,.16,21.55,10.52,.17,'carved_stone',.045)
block('platform cornice',0,0,.68,21.60,10.56,.15,'carved_stone',.045)
for side in (-1,1):
    for i in range(11):
        x=side*(3.65+i*.61)
        block('stone plinth recessed panel',x,-5.22,.42,.53,.065,.34,'stone_dark',.025)
        block('stone plinth raised tablet',x,-5.27,.42,.41,.045,.24,'carved_stone',.025)
    for i in range(8):
        y=-4.65+i*1.28
        block('side stone recessed panel',side*10.73,y,.41,.06,1.08,.34,'stone_dark',.025)
        block('side stone relief panel',side*10.78,y,.41,.05,.92,.24,'carved_stone',.02)
# Stone balustrade: leave the central stair aperture unobstructed.
def stone_rail(x1,y1,x2,y2,z):
    a=Vector((x1,cy+y1,z));b=Vector((x2,cy+y2,z));length=(b-a).length
    count=max(1,round(length/1.24));along=(b-a).normalized()
    for i in range(count+1):
        pos=a+(b-a)*(i/count);x,y=pos.x,pos.y-cy
        block('stone balustrade pier',x,y,z+.39,.23,.23,.78,'carved_stone',.045)
        block('stone pier cap',x,y,z+.82,.31,.31,.13,'carved_stone',.045)
    for i in range(count):
        A=a+(b-a)*(i/count);B=a+(b-a)*((i+1)/count)
        for dz,r in [(.15,.075),(.60,.09)]:
            rod(A+Vector((0,0,dz)),B+Vector((0,0,dz)),r,'carved_stone','stone handrail',12)
        for j in (.27,.50,.73):
            pos=A+(B-A)*j
            rod(pos+Vector((0,0,.19)),pos+Vector((0,0,.55)),.055,'carved_stone','stone baluster',10)
for side in (-1,1):
    stone_rail(side*3.45,-4.72,side*10.10,-4.72,.94)
    stone_rail(side*10.10,-4.72,side*10.10,4.65,.94)
for k in range(5):
    block('central ceremonial stair %d'%k,0,-5.7+k*.22,.09+k*.085,6.2,1.58-k*.21,.18+k*.17,'stone',.025)
# Lower roof rings have real open inner boundaries; upper floors do not
# sit on or intersect a closed pitched roof. Each core rises from beams.
def eave_ring(w,d,iw,idd,z,rise,top=False):
    # Each roof panel has its own solid roof deck, alternating pan and cap
    # strips, discrete overlapping tiles, individual end disks and hip trim.
    for side in range(4):
        def pt(u,t):
            xw=w/2+(iw-w)/2*t;yd=d/2+(idd-d)/2*t
            x,y=(u*xw,(1 if side==0 else -1)*yd) if side<2 else ((1 if side==2 else -1)*xw,u*yd)
            return (x,cy+y,z+rise*(.22*t+.78*t*t)+.38*abs(u)**6*(1-t)**2)
        nu=max(24,int((w if side<2 else d)*6));nt=14
        v=[pt(-1+2*i/nu,j/nt) for j in range(nt+1) for i in range(nu+1)]
        fs=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nt) for i in range(nu)]
        if side in (0,3):fs=[tuple(reversed(a)) for a in fs]
        o=mesh('curved glazed roof deck',v,fs,'tile',True)
        mod=o.modifiers.new('Eave thickness','SOLIDIFY');mod.thickness=.14;mod.offset=-1
        n=max(14,round((w if side<2 else d)/.29))
        rows=max(5,round((Vector(pt(0,0))-Vector(pt(0,1))).length/.36))
        batches={m:([],[]) for m in ('rib','tile_light','tile_dark')}
        def add_tile(u,ta,tb,material,cap):
            vv,ff=batches[material];off=len(vv)
            # Arc across tile, with a small overlap along the slope.
            for t in (ta,(ta+tb)/2,tb):
                P=Vector(pt(u,t))
                A=Vector(pt(max(-1,u-.002),t));B=Vector(pt(min(1,u+.002),t))
                axis=B-A
                if axis.length<1e-7:axis=Vector((1,0,0)) if side<2 else Vector((0,1,0))
                axis.normalize()
                radius=max(.015,min(.12,(Vector(pt(min(1,u+1/n),t))-P).length*.83))
                for k in range(7):
                    q=math.pi*k/6
                    vv.append(tuple(P+axis*(math.cos(q)*radius)+Vector((0,0,.045+math.sin(q)*(.10 if cap else .027)))))
            for k in range(2):
                for j in range(6):
                    ff.append((off+k*7+j,off+k*7+j+1,off+(k+1)*7+j+1,off+(k+1)*7+j))
            ff.append(tuple(off+j for j in range(7)))
        for col in range(n):
            u=-1+(2*col+1)/n
            for row in range(rows):
                ta=row/rows;tb=min(.999,(row+1.12)/rows)
                if tb<=ta:continue
                add_tile(u,ta,tb,('rib','tile_light','tile_dark')[(col*13+row*7)%3],True)
                if col<n-1:add_tile(u+1/n,ta,tb,'tile_dark' if (col+row)%3 else 'rib',False)
        for matname,(vv,ff) in batches.items():
            if vv:mesh('individual overlapping ceramic tiles '+matname,vv,ff,matname,False)
        tube('dark eave fascia',[[pt(-1+2*i/48,0) for i in range(49)]],.12,'ridge',10)
        tube('gold eave fillet',[[tuple(Vector(pt(-1+2*i/48,0))+Vector((0,0,-.10))) for i in range(49)]],.035,'bronze',8)
        for u in (-1,1):
            tube('raised hip ridge',[[tuple(Vector(pt(u,j/24))+Vector((0,0,.10))) for j in range(25)]],.14,'ridge',10)
        # End discs at exposed caps, one merged mesh, facing outside.
        vv=[];ff=[]
        for col in range(n):
            u=-1+(2*col+1)/n;P=Vector(pt(u,0))+Vector((0,0,.065))
            axis=Vector(pt(min(1,u+.002),0))-Vector(pt(max(-1,u-.002),0));axis.normalize()
            off=len(vv)
            for k in range(12):
                q=math.tau*k/12;vv.append(tuple(P+axis*(.105*math.cos(q))+Vector((0,0,.105*math.sin(q)))))
            ff.append(tuple(range(off,off+12)))
        mesh('decorative roof tile end discs',vv,ff,'tile_light',False)
    # Recover genuine small JX3D crest components; separate from generated roof.
    for sx in (-1,1):
        for sy in (-1,1):
            inst('roof_corner_fin_%s_%s_%s'%(round(z,2),sx,sy),ridge_fin,sx*(w/2-.20),cy+sy*(d/2-.18),z+.30,.68,.40,0 if sx>0 else 180,max_height=.72)
    if top:
        tube('top roof ridge cap',[[(iw*(-.5+i/40),cy,z+rise+.13+.15*abs(-1+2*i/40)**6) for i in range(41)]],.18,'ridge',12)
        for sx in (-1,1):
            inst('top_ridge_fin_%s'%sx,ridge_fin,sx*(iw/2-.10),cy,z+rise+.08,1.1,.38,0 if sx>0 else 180,max_height=1.12)
            inst('top_ridge_pearl_%s'%sx,ridge_pearl,sx*(iw/2-.63),cy,z+rise+.18,.32,.32,max_height=.32)
# Layered bracket arms and blocks. Visual timber hierarchy, not structural certification.
def dougong(x,y,z,scale):
    for k in range(3):
        zz=z+k*.15*scale;ww=(.48+k*.29)*scale
        block('dougong bearing block',x,y,zz,.34*scale,.34*scale,.17*scale,'paint_teal',.018)
        block('dougong transverse arm',x,y,zz+.075*scale,ww,.20*scale,.13*scale,'paint_red',.025)
        block('dougong projecting arm',x,y,zz+.10*scale,.20*scale,ww,.14*scale,'paint_teal',.025)
        for side in (-1,1):
            block('dougong end seat',x+side*(ww*.42),y,zz+.14*scale,.20*scale,.25*scale,.13*scale,'wood_light',.018)
            block('dougong gold end',x,y+side*(ww*.42),zz+.14*scale,.23*scale,.11*scale,.11*scale,'bronze',.015)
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
            # Thicker lacquered column, separate foot, collar and capitals.
            rr=.205 if li==1 else (.17 if li==2 else .145)
            block('carved column foot',x,y,z+.09,.52,.52,.18,'carved_stone',.055)
            rod((x,cy+y,z+.18),(x,cy+y,z+h-.44),rr,'wood','main lacquer column',24)
            for dz in (.20,.33,h-.57):
                rod((x,cy+y,z+dz),(x,cy+y,z+dz+.065),rr*1.13,'bronze','column collar',20)
            dougong(x,y,z+h-.50,1.0 if li==1 else .82)
    for y in (-d/2,d/2):
        block('long lintel',0,y,z+h-.08,w+.55,.32,.31,'wood')
        block('painted fascia',0,y,z+h+.10,w+.72,.24,.20,'paint_teal')
        # Colored beam panels with gold framing and repeated geometric medallions.
        for i in range(bays):
            x=-w/2+(i+.5)*w/bays
            face_y=y+(.20 if y>0 else -.20)
            block('painted beam inset',x,face_y,z+h-.06,w/bays*.78,.055,.27,'paint_teal',.025)
            block('gold framed beam medallion',x,face_y+(.04 if y>0 else -.04),z+h-.06,.40,.05,.20,'bronze',.035)
            block('red medallion core',x,face_y+(.07 if y>0 else -.07),z+h-.06,.22,.05,.12,'paint_red',.025)
            dougong(x,y,z+h-.43,.71 if li==1 else .62)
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
    # Lower central entrance has its own door frame, lintel and plaque.
    if li==1:
        yy=-cored/2-.16
        for x in (-1.20,1.20):
            block('central portal frame',x,yy,z+1.35,.19,.22,2.65,'wood_light',.035)
        block('central portal lintel',0,yy,z+2.73,2.75,.24,.25,'wood_light',.03)
        block('ceremonial plaque frame',0,-d/2-.23,z+h-.68,3.25,.23,.66,'bronze',.045)
        block('ceremonial plaque dark inset',0,-d/2-.37,z+h-.68,2.98,.10,.47,'ink',.025)
        # Abstract seal relief, no unsupported glyph or font dependency.
        for side in (-1,1):
            block('plaque border ornament',side*1.23,-d/2-.45,z+h-.68,.20,.06,.33,'bronze',.025)
        for j in range(3):
            block('plaque central seal',0,-d/2-.45,z+h-.80+j*.12,.67-.10*j,.06,.058,'bronze',.012)
    else:
        # Open upper gallery front rails with posts anchored on floor beam.
        for i in range(bays):
            a=-w/2+w*i/bays;b=-w/2+w*(i+1)/bays
            for dz,rr in ((.15,.045),(.65,.062)):
                rod((a,cy-d/2,z+dz),(b,cy-d/2,z+dz),rr,'wood_light','upper gallery rail',10)
            for j in (.22,.43,.65,.83):
                x=a+(b-a)*j
                rod((x,cy-d/2,z+.16),(x,cy-d/2,z+.64),.033,'wood','upper gallery spindle',10)
    if li<3:
        nz,nw,nd,_,_=levels[li]
        eave_ring(w+2.25,d+1.75,nw-.12,nd-.12,z+h+.16,nz-(z+h+.16))
    else:
        eave_ring(w+1.9,d+1.7,(w+1.9)*.56,.035,z+h+.18,1.95,top=True)
    # genuine JX3D silk lantern geometry, in the existing source library
    for side in (-1,1):
        inst('tier_%d_lantern_%s'%(li,side),lantern,side*w*.32,cy-d/2-.12,z+h-.83,.58,.58,max_height=.72)
# Move generated architectural geometry into its own candidate collection.
grand=bpy.data.collections.new('R06_GRAND_ALCHEMY_HALL_3_STOREYS');scene.collection.children.link(grand)
for o in set(bpy.data.objects)-before:
    # Only move geometry actually linked to the live construction collection.
    # Appended source-library meshes are never unlinked from their template.
    if o.type=='EMPTY' or o.name.startswith('tier_') or bpy.context.collection not in o.users_collection:continue
    for cc in list(o.users_collection):cc.objects.unlink(o)
    grand.objects.link(o)
supplements.append({'role':'grand_hall','collection':grand.name,'status':'NEW_ARCHITECTURE_CANDIDATE','reason':'R05 craft upgrade: segmented cap/pan tiles, JX3D crest pieces, layered dougong, stone balustrades, thick lacquer posts; ACA Builder principles implemented independently','storeys':3,'height_approx':15.3,'footprint':[21.4,10.4]})

inst('medicine_store',store,21.7,18.0,.08,9.2,8.1,max_height=6.4)
inst('small_annex',cottage,-21.7,18.0,.08,9.2,8.1,max_height=6.0)
# Build an actual through-gate candidate, as the original matching gate
# is still unresolved. Preserve the clear axis and matching hall palette.
gate_before=set(bpy.data.objects)
gy=-23.5
for x in (-3.40,3.40):
    cube('gate carved stone foot',(x,gy,.16),(.68,.68,.32),'carved_stone',.06)
    rod((x,gy,.32),(x,gy,2.95),.20,'wood','gate lacquer pillar',20)
    rod((x,gy,2.66),(x,gy,2.80),.24,'bronze','gate collar',20)
    for k in range(3):
        cube('gate bracket arm',(x,gy,2.75+k*.15),(.65+k*.24,.33,.14),'paint_teal' if k%2 else 'wood_light',.025)
        cube('gate projecting bracket',(x,gy,2.80+k*.15),(.30,.62+k*.25,.13),'paint_red',.025)
cube('gate main cross beam',(0,gy,3.12),(7.4,.38,.30),'wood',.045)
cube('gate plaque frame',(0,gy-.26,2.77),(2.7,.18,.44),'bronze',.035)
cube('gate plaque inset',(0,gy-.37,2.77),(2.44,.09,.31),'ink',.02)
roof(8.2,2.25,3.36,1.03,ridge_ratio=.58,corner=.33,cx=0,cy=gy)
for side in (-1,1):
    inst('gate_silk_lantern_%s'%side,lantern,side*2.58,gy-.36,2.00,.50,.50,max_height=.55)
entry_col=bpy.data.collections.new('R06_THROUGH_GATE_CANDIDATE');scene.collection.children.link(entry_col)
for ob in set(bpy.data.objects)-gate_before:
    if ob.type=='EMPTY' or bpy.context.collection not in ob.users_collection:continue
    for cc in list(ob.users_collection):cc.objects.unlink(ob)
    entry_col.objects.link(ob)
supplements.append({'role':'entry_gate','collection':entry_col.name,'status':'NEW_CANDIDATE_ONLY','reason':'R05 open entry lacks true gate; reuse factory roof and JX3D lantern, clear central passage'})
# Use real straight timber boundaries rather than R05 curved bridge rails.
def boundary(role,x1,y1,x2,y2):
    a=Vector((x1,y1,.03));b=Vector((x2,y2,.03));n=max(1,math.ceil((b-a).length/1.75))
    for i in range(n+1):
        q=a+(b-a)*i/n
        if bridge_post:
            inst(role+'_post_%d'%i,bridge_post,q.x,q.y,q.z,.19,.19,max_height=.74)
        else:
            rod(q,q+Vector((0,0,.70)),.075,'wood','boundary post',12)
    for dz,rr in ((.25,.044),(.53,.065)):
        rod(a+Vector((0,0,dz)),b+Vector((0,0,dz)),rr,'wood','straight timber rail',12)

# Six full-sized herb beds, a central aisle and clear distribution route.
for n,(x,y) in enumerate([(x,y) for y in (-9,-1.4,6.2) for x in (-24.1,-17.3)],1):
    inst('herb_bed_%02d'%n,herb,x,y,.05,5.7,5.6)
inst('water_well',well,-24.0,-17.9,.05,3.5,3.5,max_height=2.8)
paved('service_court',20.4,-1.0,14.6,24.0,2,3,.014)
inst('production_workshop',production,22.9,2.8,.10,9.8,13.5,-90,max_height=5.7)
inst('logistics_assembly',logistics,22.3,-18.8,.05,10.0,5.8,max_height=2.0)
inst('working_yard',yard,17.5,-7.5,.06,5.2,5.0,max_height=1.8)
inst('sorting_workbench',bench,16.3,1.8,.10,2.7,1.8,max_height=1.8)
inst('preparation_workbench',bench,16.3,-2.6,.10,2.7,1.8,max_height=1.8)
inst('drying_rack',rack,24.4,-9.3,.10,3.0,3.0,max_height=2.6)
inst('medicine_cabinet',cabinet,22.2,9.7,.10,3.0,1.6,max_height=2.8)
for side in (-1,1):
    boundary('entry_rail_%s'%side,side*4.0,-24.7,side*28.8,-24.7)
    boundary('outer_rail_%s'%side,side*28.8,-24.7,side*28.8,24.7)
    boundary('rear_rail_%s'%side,side*11.1,24.7,side*28.8,24.7)
    inst('covered_walk_%s'%side,cloister,side*16.1,13.9,.08,7.4,3.4,max_height=4.1)
    inst('entry_plant_%s'%side,garden,side*11.5,-20.6,.035,8.2,5.0,max_height=1.9)
    inst('blossom_%s'%side,bloom,side*25.8,21.4,.035,5.7,5.7,max_height=6.3)
    inst('hall_silk_lantern_%s'%side,lantern,side*4.7,13.5,3.3,.55,.55,max_height=.65)
    inst('side_garden_rock_%s'%side,garden_rock,side*25.6,-22.3,.04,4.7,3.0,max_height=1.0)
    inst('front_groundcover_%s'%side,groundcover,side*19.4,-23.1,.025,6.0,2.6,max_height=.40)
    inst('front_blossom_%s'%side,bloom,side*12.6,-22.4,.035,4.8,4.8,max_height=5.1)
for i,(x,y,a,w) in enumerate([(-27,-16,bamboo,3.8),(-27,2,bamboo_lean,3.8),(-27,10,bamboo_young,3.1),(27,-12,bamboo,3.8),(27,10,bamboo_lean,3.8),(27,-23,bamboo_young,3.1),(-25,23,bamboo,3.3),(25,14,bamboo_lean,3.3)]):
    inst('bamboo_%d'%i,a,x,y,.035,w,w,max_height=5.2)
inst('maple_accent',maple,-25.3,11.6,.04,5.3,5.3,max_height=6)
for i,(x,y,w,h) in enumerate([(-26.5,-4,3,5),(-26.5,6,3,5),(-20,10,5,2), (26,-7,3,5),(-7.5,-21,3.2,4.5),(7.5,-21,3.2,4.5),(-16,22.5,5,3),(16,22.5,5,3)]):
    inst('grass_margin_%02d'%i,grass,x,y,.035,w,h,max_height=.35)
for i,(x,y) in enumerate([(-27,-8),(-27,7),(-8,-22),(8,-22),(27,-6),(27,9)]):
    inst('moss_rock_%02d'%i,mossrock,x,y,.045,1.0,1.0,max_height=.45)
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
    # Raised cloud-scroll belt on bronze, petal collar and octagonal base trim.
    # Original R01 candidate geometry remains the foundation for all nine.
    relief_before=set(bpy.data.objects)
    ns['M']['furnace_relief']=gild;ns['M']['furnace_dark']=dark
    paths=[]
    for i in range(12):
        mid=math.tau*(i+.5)/12
        for mirror in (-1,1):
            path=[]
            for j in range(25):
                t=j/24;ang=mid+mirror*(.015+.22*t)
                zz=1.28+.105*math.sin(math.tau*t)*(.45+.55*t)
                rr=1.094-.06*max(0,(1.40-zz)/.3)
                path.append((rr*math.cos(ang),-1+rr*math.sin(ang),zz))
            paths.append(path)
    tube('cast cloud scroll relief',paths,.021,'furnace_relief',8)
    lid_paths=[]
    for i in range(12):
        ang=math.tau*i/12
        for side in (-1,1):
            lid_paths.append([((.77-.51*t)*math.cos(ang+side*.12*math.sin(math.pi*t)),-1+(.77-.51*t)*math.sin(ang+side*.12*math.sin(math.pi*t)),2.16+.44*t) for t in [j/16 for j in range(17)]])
    tube('lotus petal lid relief',lid_paths,.025,'furnace_relief',8)
    lathe('plinth dark inset course',[(1.42,.12),(1.49,.12),(1.49,.16),(1.42,.16)],dark,8)
    lathe('plinth bronze perimeter',[(1.27,.255),(1.32,.255),(1.32,.285),(1.27,.285)],gild,8)
    lathe('upper vent crown',[(.14,2.75),(.26,2.75),(.29,2.83),(.18,2.90),(.10,2.92)],gild,32)
    for ob in set(bpy.data.objects)-relief_before:
        if c in ob.users_collection:continue
        for cc in list(ob.users_collection):cc.objects.unlink(ob)
        c.objects.link(ob)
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
 ('01_BEAUTY',camera('Beauty',(0,0.5,4.2),(.43,-1.0,.89),84)),
 ('02_TOP',camera('Top',(0,0,0),(0,0,1),76)),
 ('03_ALCHEMY_COURT',camera('Main court',(0,7.0,5.8),(.32,-1,.70),47)),
 ('04_HERB_GARDEN',camera('Herbs',(-20.5,-.8,1.0),(.45,-1,.85),31)),
 ('05_PREPARATION_STORAGE',camera('Service wing',(20.5,-1,1.6),(-.80,-1,.76),34)),
]
# R04 appearance only: the existing game has 2+floor(level/10)
# worker slots (2..12); 8 shown working furnaces are an illustrative
# production-stage layout, not an alteration to worker/job capacity.
station_xy=[(side*8.5,y) for side in (-1,1) for y in (-9.0,-3.5,2.0,7.5)]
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
        furnace_record['revision']='R06 raised cloud relief, lid petals and base trim; retains 1.90x hero and 8 linked 0.58x production furnaces'
        furnace_record['production_instances']=station_records
scene.camera=views[0][1]
bpy.ops.file.pack_all()
dest=out/'PILOT_DAN_VIEN_MASTER.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(dest),compress=True)
rec={'status':'BEAUTY_CANDIDATE_NOT_LOCKED','source_index_sha256':sha(index),'source_catalogue_count':len(catalog),'source_library_count':len(manifests),'used_libraries':sorted(verified),'layout':{'r05_footprint':[37,33],'r07_candidate_footprint':[60,52],'main_court':[24,24],'scope':'offline expanded design candidate; original game map remains unchanged','coordinate_system':'local centered, north +Y, entrance south','units':'planning units, not real metres'},'placements':placements,'holds':holds,'supplements':supplements,'master_sha256':sha(dest),'architecture_revision':'R07_EXPANSIVE_SECT_COURTYARD','parent_render_run':51488485192,'visual_production_stations':station_records,'gameplay_reference':{'file':'godot/src/simulation/building/building_system.gd','base_worker_slots':2,'worker_slot_every':10,'max_level':100,'note':'visual layout only; no worker, job, save or gameplay changes'},'images':{}}
def write(): (out/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
write()
for name,cam in views:
    scene.camera=cam
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
    rec['images'][name+'.png']=sha(out/(name+'.png'));write()
print('DAN_VIEN_REAL_RENDER',len(rec['images']),len(placements),len(holds),len(supplements),flush=True)
