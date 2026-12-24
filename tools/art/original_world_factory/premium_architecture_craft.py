"""R08 AK01-AK06 craft expansion, derived from immutable R07 editable Blender artifact.
Offline only. New PBR candidate collections; no source library or Godot edits.
"""
import bpy, math, json, hashlib, sys, random
from pathlib import Path
from mathutils import Vector, Matrix
src,out=map(Path,sys.argv[sys.argv.index('--')+1:]);out.mkdir(parents=True,exist_ok=True)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
source_hash=sha(src)
bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False)
scene=bpy.context.scene;scene.name='DAN_VIEN_R09_MATERIAL_AND_COMPOSITION'
rng=random.Random(82026)
M={};masters={};modules={};instances=[];hidden=[]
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
for args in [
 ('lacquer',(.29,.042,.021),.39,0,7,.19,.018),('timber',(.30,.14,.055),.59,0,8,.27,.03),
 ('teal',(.032,.165,.135),.43,0,10,.22,.012),('ivory',(.64,.57,.43),.7,0,15,.14,.022),
 ('gold',(.58,.30,.067),.32,.76,13,.19,.018),('bronze',(.19,.115,.055),.39,.80,18,.30,.03),
 ('patina',(.038,.12,.085),.53,.52,14,.35,.03),('iron',(.037,.034,.028),.56,.63,15,.21,.022),
 ('stone',(.37,.39,.385),.75,0,16,.19,.035),('stone_edge',(.46,.46,.415),.73,0,15,.15,.025),
 ('recess',(.10,.12,.115),.78,0,14,.20,.018),('darkwood',(.105,.045,.021),.56,0,9,.2,.02),
 ('ceramic',(.28,.39,.30),.28,.04,10,.12,.009),('cream',(.68,.59,.40),.43,0,10,.15,.01),
 ('herb',(.19,.28,.07),.83,0,15,.28,.015),('herb_dry',(.34,.19,.06),.86,0,16,.3,.02),
 ('paper',(.63,.52,.31),.8,0,12,.15,.012)]:
    mat(*args)
for i,col in enumerate([(.33,.36,.36),(.39,.41,.40),(.35,.38,.38),(.43,.43,.40),(.30,.34,.35)]):
    mat('pave'+str(i),col,.78,0,19,.19,.035)
fire=mat('ember',(.38,.045,.007),.42,0,15,.3,.02)
p=fire.node_tree.nodes.get('Principled BSDF')
p.inputs['Emission Color'].default_value=(1,.12,.012,1);p.inputs['Emission Strength'].default_value=1.9
def family(id,label):
    c=bpy.data.collections.new(id+'_'+label);c.use_fake_user=True;masters[id]=c;return c
def module(id,name):
    c=bpy.data.collections.new(id+'_'+name);c.use_fake_user=True;masters[id].children.link(c);modules[c.name]=c;return c
def mesh(c,name,vs,fs,material,smooth=False):
    me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update()
    o=bpy.data.objects.new(name,me);c.objects.link(o);me.materials.append(M[material])
    if smooth:
        for p in me.polygons:p.use_smooth=True
    return o
def box(c,name,loc,size,m,bevel=.025):
    x,y,z=loc;dx,dy,dz=[q/2 for q in size]
    vs=[(x+i*dx,y+j*dy,z+k*dz) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
    o=mesh(c,name,vs,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)],m)
    if bevel:
        b=o.modifiers.new('Craft bevel','BEVEL');b.width=min(bevel,min(size)*.16);b.segments=2
    return o
def path(c,name,pts,r,m,res=3,cyclic=False):
    cu=bpy.data.curves.new(name,'CURVE');cu.dimensions='3D';cu.resolution_u=12;cu.bevel_depth=r;cu.bevel_resolution=res
    sp=cu.splines.new('POLY');sp.points.add(len(pts)-1)
    for a,b in zip(sp.points,pts):a.co=(*b,1)
    sp.use_cyclic_u=cyclic
    o=bpy.data.objects.new(name,cu);c.objects.link(o);cu.materials.append(M[m]);return o
def ring(c,name,center,r,t,m,vertical=False,n=64):
    x,y,z=center
    pts=[(x+r*math.cos(i*math.tau/n),y if vertical else y+r*math.sin(i*math.tau/n),z+r*math.sin(i*math.tau/n) if vertical else z) for i in range(n)]
    return path(c,name,pts,t,m,2,True)
def lathe(c,name,profile,m,n=64,center=(0,0,0)):
    x,y,z=center;v=[(x+r*math.cos(i*math.tau/n),y+r*math.sin(i*math.tau/n),z+h) for r,h in profile for i in range(n)]
    f=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(len(profile)-1) for i in range(n)]
    return mesh(c,name,v,f,m,True)
def place(c,name,x,y,z,scale=1,rot=0):
    ob=bpy.data.objects.new(name,None);scene.collection.objects.link(ob);ob.instance_type='COLLECTION';ob.instance_collection=c
    ob.location=(x,y,z);ob.scale=(scale,scale,scale) if isinstance(scale,(int,float)) else scale
    ob.rotation_euler.z=math.radians(rot);instances.append(dict(name=name,module=c.name,position=list(ob.location),scale=list(ob.scale),rotation=rot))
    return ob
def hide(o,reason):
    o.hide_render=True;o.hide_set(True);hidden.append({'object':o.name,'reason':reason})
# AK01: deep, stepped painted timber dougong with sculpted arm ends.
family('AK01','TIMBER_BRACKETS');c=module('AK01','FIVE_ARM_DOUGONG')
box(c,'bearing stone',(0,0,.085),(.50,.48,.17),'ivory')
for i in range(4):
    z=.20+i*.19;w=.66+i*.29
    box(c,'bearing block',(0,0,z),(.39,.40,.18),'teal')
    box(c,'cross arm',(0,0,z+.05),(w,.23,.18),'lacquer')
    box(c,'cantilever arm',(0,0,z+.085),(.23,w*.76,.15),'teal')
    for s in (-1,1):
        box(c,'carved arm terminal',(s*w*.44,0,z+.13),(.25,.32,.22),'timber')
        box(c,'gilt arm terminal',(s*w*.44,-.168,z+.13),(.19,.035,.13),'gold',.012)
        box(c,'end shoulder',(0,s*w*.32,z+.15),(.31,.22,.17),'lacquer')
    box(c,'gold seam',(0,-.14,z+.08),(w*.78,.026,.035),'gold',.008)
box(c,'upper beam seat',(0,0,1.02),(1.75,.58,.18),'timber')
for s in (-1,1):
    path(c,'scroll terminal',[(s*(.60+.15*math.cos(t)), -.18,.82+.15*math.sin(t)) for t in [i*math.tau/30 for i in range(31)]],.035,'gold')
for i in range(8):
    x=-9.25+18.5*i/7
    place(c,'AK01_main_column_%02d'%i,x,13.88,3.72,.82)
for i in range(6):
    x=-6.4+12.8*i/5
    place(c,'AK01_second_tier_%02d'%i,x,15.12,8.28,.58)
for i in range(4):
    x=-4.2+8.4*i/3
    place(c,'AK01_third_tier_%02d'%i,x,16.13,12.35,.54)
# AK02: cast ornamental ridge terminals; stylized cloud-beast rather than generic fin.
family('AK02','ROOF_CREST');c=module('AK02','CLOUD_BEAST_RIDGE')
box(c,'ridge saddle',(0,0,.10),(1.65,.48,.20),'teal',.05)
pts=[(-.76,0,.25),(-.49,0,.31),(-.24,0,.52),(.02,0,.72),(.30,0,.70),(.50,0,.90),(.55,0,1.16),(.78,0,1.34)]
path(c,'cast curved beast spine',pts,.13,'bronze',4)
for side in (-1,1):
    path(c,'wing scroll',[(.15+.38*math.cos(t),side*.13,.63+.24*math.sin(t)) for t in [i*math.tau/40 for i in range(40)]],.047,'gold',3,True)
    path(c,'upturned horn',[(.58,side*.06,1.10),(.54,side*.12,1.33),(.38,side*.17,1.45)],.055,'gold')
    path(c,'flowing tail', [(-.72,side*.08,.25),(-.98,side*.12,.48),(-1.09,side*.14,.78),(-.95,side*.10,.94)],.068,'gold')
    ring(c,'eye',(.69,side*.135,1.17),.055,.017,'gold',True,24)
for i in range(8):
    t=i/7
    box(c,'spine scale',(-.65+1.15*t,0,.35+.55*t),(.14,.29,.10),'gold',.018)
for side in (-1,1):
    place(c,'AK02_top_ridge_%s'%side,side*2.78,18.1,15.20,.76,0 if side>0 else 180)
    for tier,(xx,yy,z,sc) in enumerate([(10.28,4.86,4.78,.55),(7.42,3.65,9.13,.46)]):
        for sy in (-1,1):
            place(c,'AK02_corner_%s_%s_%s'%(tier,side,sy),side*xx,18.1+sy*yy,z,sc,0 if side>0 else 180)
# AK03: carved lattice, fretwork border and medallion, not a repeated flat window.
family('AK03','CARVED_FACADE');c=module('AK03','CLOUD_MEDALLION_LATTICE')
box(c,'door dark backing',(0,.06,1.30),(1.66,.12,2.60),'darkwood')
for x in (-.79,.79):box(c,'lacquer stile',(x,-.04,1.30),(.12,.18,2.60),'lacquer')
for z in (.06,.57,2.12,2.54):box(c,'lacquer rail',(0,-.04,z),(1.64,.18,.11),'lacquer')
for x in (-.64,.64):
    box(c,'gold inner border',(x,-.145,1.35),(.036,.026,2.25),'gold',.005)
for z in (.22,2.44):box(c,'gold horizontal border',(0,-.145,z),(1.30,.026,.035),'gold',.005)
for x in (-.45,-.225,0,.225,.45):
    for z in (.80,1.13,1.46,1.79):
        # Interlocked diamond lattice modules with a raised central knot.
        path(c,'diamond fret',[(x,-.11,z+.15),(x+.12,-.11,z),(x,-.11,z-.15),(x-.12,-.11,z)],.023,'timber',2,True)
ring(c,'central gilded medallion',(0,-.17,1.46),.35,.031,'gold',True)
for s in (-1,1):
    path(c,'carved cloud relief',[(s*(.17+.15*math.cos(t)),-.18,.36+.085*math.sin(t)) for t in [i*math.tau/36 for i in range(36)]],.022,'gold',2,True)
for i in range(7):
    if i==3:continue
    x=-18.5*.81/2+(i+.5)*18.5*.81/7
    place(c,'AK03_ground_panel_%02d'%i,x,15.09,1.38,.96)
# Upper tiers receive the same ornamental vocabulary, fitted to their bays.
for li,w,bays,cy,z,d,sc in [(2,12.8,5,18.1,6.36,5.8,.79),(3,8.4,3,18.1,10.68,3.9,.72)]:
    for i in range(bays):
        x=-w*.81/2+(i+.5)*w*.81/bays
        place(c,'AK03_tier_%d_panel_%02d'%(li,i),x,cy-d*.68/2-.19,z,sc)
pnl=module('AK03','CEREMONIAL_PLAQUE')
box(pnl,'plaque bronze surround',(0,0,.36),(3.65,.21,.76),'gold',.09)
box(pnl,'plaque lacquer field',(0,-.14,.36),(3.34,.10,.57),'darkwood',.06)
for x in (-1.30,1.30):
    path(pnl,'plaque scroll',[(x+.19*math.cos(t),-.21,.36+.20*math.sin(t)) for t in [i*math.tau/36 for i in range(36)]],.034,'gold',3,True)
# Emblem is an original furnace seal, not an invented Chinese inscription.
ring(pnl,'alchemy seal',(0,-.21,.36),.24,.026,'gold',True)
path(pnl,'seal tripod',[(-.14,-.22,.45),(-.17,-.22,.30),(0,-.22,.23),(.17,-.22,.30),(.14,-.22,.45)],.027,'gold')
place(pnl,'AK03_main_plaque',0,13.45,3.38,.9)
# AK04: stone components and genuinely continuous jointed paving.
family('AK04','STONEWORK');c=module('AK04','RELIEF_BALUSTRADE')
for x in (-.78,.78):
    box(c,'carved pedestal',(x,0,.12),(.39,.44,.24),'stone_edge',.05)
    box(c,'stone pier',(x,0,.48),(.24,.27,.72),'stone',.035)
    box(c,'pier cap',(x,0,.89),(.39,.40,.15),'stone_edge',.05)
    lathe(c,'lotus finial',[(.01,.96),(.12,.96),(.15,1.03),(.09,1.13),(.01,1.17)],'stone_edge',32,(x,0,0))
for z in (.24,.77):box(c,'panel lintel',(0,0,z),(1.37,.22,.13),'stone_edge')
box(c,'recessed carved panel',(0,0,.50),(1.26,.13,.39),'stone',.02)
for x in (-.42,0,.42):
    ring(c,'stone relief rosette',(x,-.083,.50),.13,.027,'stone_edge',True,32)
for i,x in enumerate((-9.1,-7.45,-5.80,5.80,7.45,9.1)):
    place(c,'AK04_palace_rail_%02d'%i,x,13.33,.94,.91)
# New contiguous flagstone floor: remove visibility of old irregular EM01
# assembly instances only in the derived scene. Source collections remain intact.
prefix=('main_court_','arrival_axis_','hall_forecourt_','west_cross_walk_','east_cross_walk_','west_hall_walk_','east_hall_walk_','herb_central_walk_','service_court_')
for ob in list(scene.objects):
    if ob.instance_type=='COLLECTION' and ob.name.startswith(prefix):hide(ob,'R07 irregular source module gaps; continuous AK04 floor candidate')
regions=[(0,-1,24,24),(0,-19.4,9,13.2),(0,13.1,26,4.5),(-20,-13.7,16,3.2),(20,-13.7,16,3.2),(-20,12.4,16,3.2),(20,12.4,16,3.2),(-20.7,-.8,2.3,24),(20.4,-1,14.6,24)]
floor=module('AK04','FLAGSTONE_TILE_SET')
for i in range(5):
    box(floor,'palette sample flagstone %d'%i,(i*.84,0,.045),(.80,.80,.09),'pave'+str(i),.012)
# Batch actual beveled stones into five material meshes, retaining narrow joints.
ground=bpy.data.collections.new('AK04_R08_CONTINUOUS_SITE_PAVING');scene.collection.children.link(ground)
batches={i:([],[]) for i in range(5)}
step=.80
for ix in range(-38,38):
    for iy in range(-33,33):
        x=(ix+.5)*step;y=(iy+.5)*step
        if not any(abs(x-a)<=w/2 and abs(y-b)<=d/2 for a,b,w,d in regions):continue
        k=rng.choices(range(5),[3,3,4,2,1])[0];v,f=batches[k];off=len(v)
        r=.392;top=.045+rng.uniform(-.009,.009);bottom=-.035;bev=rng.uniform(.012,.027)
        # Closed slab, bevelled top edge, proper physical joints, no image plane.
        for zz,rr in [(bottom,r),(top-bev,r),(top,r-bev)]:
            v.extend([(x-rr,y-rr,zz),(x+rr,y-rr,zz),(x+rr,y+rr,zz),(x-rr,y+rr,zz)])
        f.append((off+3,off+2,off+1,off))
        for h in (0,1):
            for j in range(4):f.append((off+h*4+j,off+h*4+(j+1)%4,off+(h+1)*4+(j+1)%4,off+(h+1)*4+j))
        f.append((off+8,off+9,off+10,off+11))
for k,(v,f) in batches.items():
    if v:mesh(ground,'continuous flagstone palette %d'%k,v,f,'pave'+str(k))
# R09 stone finish: real world-space multi-scale mineral variation rather
# than each batch stretching one Generated-coordinate noise over 60 units.
def stone_finish(m,base):
    nt=m.node_tree;n=nt.nodes;links=nt.links;p=n.get('Principled BSDF')
    coord=n.new('ShaderNodeTexCoord')
    macro=n.new('ShaderNodeTexNoise');macro.inputs['Scale'].default_value=2.7;macro.inputs['Detail'].default_value=5;macro.inputs['Roughness'].default_value=.72
    fine=n.new('ShaderNodeTexNoise');fine.inputs['Scale'].default_value=34;fine.inputs['Detail'].default_value=3.5
    for t in (macro,fine):links.new(coord.outputs['Object'],t.inputs['Vector'])
    mix=n.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=.53
    links.new(macro.outputs['Fac'],mix.inputs[1]);links.new(fine.outputs['Fac'],mix.inputs[2])
    ramp=n.new('ShaderNodeValToRGB')
    for i,(pos,factor) in enumerate(((.05,.51),(.80,1.25))):
        e=ramp.color_ramp.elements[i];e.position=pos;e.color=(*(min(1,v*factor) for v in base),1)
    e=ramp.color_ramp.elements.new(.38);e.color=(*(v*.91 for v in base),1)
    links.new(mix.outputs[0],ramp.inputs[0]);links.new(ramp.outputs[0],p.inputs['Base Color'])
    bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.46;bump.inputs['Distance'].default_value=.027
    links.new(fine.outputs['Fac'],bump.inputs['Height']);links.new(bump.outputs[0],p.inputs['Normal'])
    rough=n.new('ShaderNodeMapRange');rough.inputs['To Min'].default_value=.68;rough.inputs['To Max'].default_value=.94
    links.new(macro.outputs['Fac'],rough.inputs['Value']);links.new(rough.outputs[0],p.inputs['Roughness'])
for i,base in enumerate([(.30,.30,.27),(.36,.35,.31),(.32,.33,.30),(.40,.38,.33),(.28,.29,.27)]):
    stone_finish(M['pave'+str(i)],base)
# No square gap between production wing and main court: transverse bridges
# over the planted drainage verge, rather than covering the entire garden.
for k,yy in enumerate((-8.8,0,8.8)):
    for ix in range(3):
        for iy in range(4):
            box(ground,'service crossing %d'%k,(12.0+(ix+.5)*.8,yy+(iy-1.5)*.8,.005),(.786,.786,.09),'pave'+str((ix+iy+k)%5),.012)
# AK05: real functional bronze stove with firebox, flanged chamber, vent,
# raised cloud bands and sculpted lotus crown. Shared across all nine.
family('AK05','ALCHEMY_VESSELS');c=module('AK05','LOTUS_CLOUD_FURNACE')
lathe(c,'octagonal stepped dais',[(.01,0),(1.45,0),(1.45,.14),(1.33,.22),(1.27,.22),(1.27,.31),(.01,.31)],'stone_edge',8)
lathe(c,'firebox chamber',[(.01,.31),(.88,.31),(.98,.42),(.98,.79),(.88,.88),(.01,.88)],'iron')
box(c,'firebox door recess',(0,-.95,.59),(.69,.12,.42),'bronze',.05)
box(c,'heated grate',(0,-1.021,.59),(.48,.025,.29),'ember',.02)
for x in (-.18,-.09,0,.09,.18):box(c,'firebox grille',(x,-1.055,.59),(.034,.06,.30),'iron',.008)
for z in (.47,.71):box(c,'grille band',(0,-1.055,z),(.50,.06,.035),'gold',.006)
lathe(c,'bronze cauldron body',[(.01,.87),(.60,.87),(.86,1.00),(1.07,1.27),(1.14,1.56),(1.12,1.76),(.94,2.02),(.84,2.12),(.92,2.17),(.92,2.27),(.79,2.27),(.77,2.10),(.01,2.10)],'bronze',96)
for radius,z in [(1.05,1.22),(1.14,1.58),(.93,2.20),(.97,.83)]:
    ring(c,'cast gold collar',(0,0,z),radius,.047,'gold',False,96)
for i in range(12):
    a=i*math.tau/12
    pts=[]
    for k in range(40):
        t=k*math.tau/39;ang=a+.13*math.cos(t);z=1.55+.115*math.sin(t)
        pts.append((1.147*math.cos(ang),1.147*math.sin(ang),z))
    path(c,'raised cloud relief',pts,.027,'gold',2,True)
    path(c,'cast vertical rib',[(1.00*math.cos(a),1.00*math.sin(a),1.17),(1.12*math.cos(a),1.12*math.sin(a),1.37)],.025,'patina')
lathe(c,'lotus dome lid',[(.80,2.28),(.89,2.33),(.75,2.46),(.58,2.61),(.38,2.70),(.20,2.77),(.18,2.88),(.32,2.94),(.26,3.04),(.01,3.08)],'bronze',96)
for i in range(10):
    a=i*math.tau/10
    pts=[]
    for j in range(29):
        t=j*math.tau/28;rad=.47+.26*math.cos(t);ang=a+.14*math.sin(t)
        z=2.66-.36*max(0,rad-.40)
        pts.append((rad*math.cos(ang),rad*math.sin(ang),z))
    path(c,'raised lid petal',pts,.024,'gold',2,True)
ring(c,'lid rim',(0,0,2.34),.88,.033,'gold')
for s in (-1,1):
    path(c,'beast scroll handle',[(s*(1.02+.28*math.cos(t)),0,1.91+.26*math.sin(t)) for t in [i*math.tau/48 for i in range(48)]],.085,'gold',4,True)
for i in range(3):
    a=i*math.tau/3+math.pi/2
    path(c,'cast support claw',[(r*math.cos(a),r*math.sin(a),z) for r,z in [(.93,1.25),(.90,.97),(1.12,.68),(1.19,.35)]],.11,'bronze',4)
# Hide older unaccepted furnace candidates in this derivative only.
old_furnace=bpy.data.collections.get('SUPPLEMENT_ALCHEMY_FURNACE_CANDIDATE')
if old_furnace:
    for ob in old_furnace.objects:hide(ob,'replace unapproved R07 hero in R08 candidate')
for ob in list(scene.objects):
    if ob.name.startswith('production_furnace_') or ob.name=='hero_furnace':hide(ob,'replace with AK05 shared master')
place(c,'AK05_GRAND_DING',0,-1,.06,1.95)
for n,(x,y) in enumerate([(s*8.5,y) for s in (-1,1) for y in (-9,-3.5,2,7.5)],1):
    place(c,'AK05_production_furnace_%02d'%n,x,y,.055,.72)
# AK06: working props with separate true storage, preparation and drying modules.
family('AK06','PHARMACY_PROPS')
cab=module('AK06','MEDICINE_CABINET')
box(cab,'cabinet carcase',(0,0,1.37),(2.65,.73,2.65),'darkwood',.04)
box(cab,'cabinet lower plinth',(0,0,.14),(2.78,.84,.22),'timber',.045)
box(cab,'cabinet crown',(0,0,2.70),(2.80,.85,.18),'lacquer',.04)
for i in range(5):
    for j in range(5):
        x=(i-2)*.48;z=.48+j*.42
        box(cab,'individual herb drawer',(x,-.40,z),(.45,.15,.37),'timber',.018)
        box(cab,'paper label',(x,-.49,z+.075),(.23,.018,.085),'paper',.007)
        ring(cab,'brass drawer pull',(x,-.505,z-.065),.069,.021,'gold',True,24)
rack=module('AK06','HERB_DRYING_RACK')
for x in (-1.19,1.19):
    for y in (-.43,.43):box(rack,'rack timber upright',(x,y,1.13),(.11,.11,2.26),'timber')
for z in (.52,1.12,1.72):
    box(rack,'slatted tray base',(0,0,z),(2.50,.95,.075),'timber')
    for y in (-.45,.45):box(rack,'tray raised edge',(0,y,z+.08),(2.50,.08,.14),'darkwood')
    for x in (-1.22,1.22):box(rack,'tray end rail',(x,0,z+.08),(.07,.90,.14),'darkwood')
    # Batched leaf-like strips rather than hundreds of separate objects.
    v=[];f=[]
    for k in range(160):
        x=rng.uniform(-1.1,1.1);y=rng.uniform(-.36,.36);a=rng.uniform(0,math.tau);ln=rng.uniform(.09,.21);w=rng.uniform(.018,.045);off=len(v)
        dx=math.cos(a);dy=math.sin(a);zz=z+.052+rng.uniform(0,.024)
        v.extend([(x-ln*dx/2,y-ln*dy/2,zz),(x-w*dy,y+w*dx,zz+.022),(x+ln*dx/2,y+ln*dy/2,zz),(x+w*dy,y-w*dx,zz+.022)])
        f.append((off,off+1,off+2,off+3))
    mesh(rack,'drying herb leaves',v,f,'herb_dry' if z<1 else 'herb')
table=module('AK06','PREPARATION_TABLE')
box(table,'worktop',(0,0,.99),(2.65,1.02,.14),'timber',.045)
for x in (-1.05,1.05):
    for y in (-.38,.38):box(table,'workbench legs',(x,y,.48),(.14,.14,.96),'darkwood')
box(table,'lower storage shelf',(0,0,.27),(2.33,.82,.10),'timber')
lathe(table,'stone mortar',[(.01,1.06),(.30,1.06),(.32,1.14),(.38,1.37),(.36,1.40),(.28,1.40),(.20,1.16),(.01,1.16)],'stone_edge',48,(-.65,0,0))
path(table,'mortar pestle',[(-.65,0,1.18),(-.42,.12,1.55)],.067,'timber',4)
for n,x in enumerate((.18,.52,.88)):
    lathe(table,'glazed medicine jar',[(.01,1.06),(.15,1.06),(.20,1.18),(.18,1.37),(.105,1.43),(.11,1.51),(.01,1.51)],'ceramic' if n%2==0 else 'cream',40,(x,.18,0))
    ring(table,'jar neck',(x,.18,1.46),.113,.016,'gold')
box(table,'herb sorting tray',(.55,-.26,1.09),(1.10,.38,.065),'darkwood')
for k in range(9):
    x=.11+k*.106
    path(table,'root bundle',[(x,-.37,1.13),(x+.06,-.25,1.17),(x+.025,-.16,1.14)],.035,'herb_dry',2)
place(cab,'AK06_cabinet_A',18.15,8.7,.055,1,-90)
place(cab,'AK06_cabinet_B',18.15,5.5,.055,1,-90)
for n,(x,y) in enumerate([(17.2,-8.2),(20.7,-8.2),(24.2,-8.2)],1):place(rack,'AK06_drying_rack_%02d'%n,x,y,.06,1)
for n,(x,y) in enumerate([(16.3,-2.2),(16.3,1.2)],1):place(table,'AK06_prep_table_%02d'%n,x,y,.055,1,90)
# R09 grain aligned along timber length; physically based weathered lacquer and wood.
for key in ('timber','darkwood','lacquer'):
    m=M[key];nt=m.node_tree;n=nt.nodes;l=nt.links;p=n.get('Principled BSDF')
    coord=n.new('ShaderNodeTexCoord');scale=n.new('ShaderNodeVectorMath');scale.operation='MULTIPLY';scale.inputs[1].default_value=(5.0,42.0,3.0)
    l.new(coord.outputs['Object'],scale.inputs[0])
    noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=1.8;noise.inputs['Detail'].default_value=4
    l.new(scale.outputs[0],noise.inputs['Vector'])
    ramp=next(q for q in n if q.bl_idname=='ShaderNodeValToRGB')
    l.new(noise.outputs['Fac'],ramp.inputs[0])
    bump=next(q for q in n if q.bl_idname=='ShaderNodeBump');bump.inputs['Strength'].default_value=.33;bump.inputs['Distance'].default_value=.018
    l.new(noise.outputs['Fac'],bump.inputs['Height'])
# Tie the existing rural production wing to the hall with a real covered
# preparation gallery, leaving its actual source building unchanged.
gallery=module('AK06','COVERED_PREPARATION_GALLERY')
box(gallery,'gallery stone threshold',(0,0,.09),(8.5,3.5,.18),'stone')
for x in (-3.9,-1.3,1.3,3.9):
    for y in (-1.34,1.34):
        box(gallery,'stone foot',(x,y,.22),(.37,.37,.26),'stone_edge')
        path(gallery,'lacquered gallery column',[(x,y,.34),(x,y,3.05)],.13,'lacquer',4)
for y in (-1.34,1.34):
    box(gallery,'gallery beam',(0,y,3.02),(8.3,.23,.25),'teal')
    box(gallery,'gold beam fillet',(0,y,2.92),(8.3,.25,.035),'gold',.008)
# Four hip roof panels with curved tile runs; no copied building or proxy cube.
def gallery_pt(side,u,t):
    w=4.65*(1-t)+2.45*t;d=2.05*(1-t)
    x,y=(u*w,(1 if side==0 else -1)*d) if side<2 else ((1 if side==2 else -1)*w,u*d)
    return (x,y,3.17+1.05*(.25*t+.75*t*t)+.19*abs(u)**6*(1-t)**2)
for side in range(4):
    nu=48 if side<2 else 24;nt=12
    vv=[gallery_pt(side,-1+2*i/nu,j/nt) for j in range(nt+1) for i in range(nu+1)]
    ff=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nt) for i in range(nu)]
    if side in (0,3):ff=[tuple(reversed(f)) for f in ff]
    roofob=mesh(gallery,'curved gallery roof deck',vv,ff,'teal',True)
    solid=roofob.modifiers.new('roof thickness','SOLIDIFY');solid.thickness=.10;solid.offset=-1
    for i in range(nu):
        path(gallery,'glazed tile roll',[tuple(Vector(gallery_pt(side,-1+2*(i+.5)/nu,j/16))+Vector((0,0,.04))) for j in range(17)],.047,'teal',2)
    path(gallery,'eave trim',[gallery_pt(side,-1+2*i/40,0) for i in range(41)],.065,'gold',2)
path(gallery,'roof ridge',[(-2.45,0,4.27),(0,0,4.25),(2.45,0,4.27)],.10,'teal',3)
# Shelter medicine cabinets and preparation tables along west edge of service
# court. Preserve clear access from main courtyard.
place(gallery,'AK06_working_gallery',17.0,3.1,.055,1,90)
# Reposition cabinets to the gallery rear, faces looking west into aisle.
for name,y in [('AK06_cabinet_A',5.3),('AK06_cabinet_B',2.1)]:
    ob=bpy.data.objects.get(name);ob.location=(18.02,y,.24)
    next(r for r in instances if r['name']==name)['position']=list(ob.location)
for name,y in [('AK06_prep_table_01',-2.6),('AK06_prep_table_02',.0)]:
    ob=bpy.data.objects.get(name);ob.location=(15.5,y,.055)
    next(r for r in instances if r['name']==name)['position']=list(ob.location)
# Refine the existing furnace silhouette, not a new unrelated design.
c=modules['AK05_LOTUS_CLOUD_FURNACE']
for sgn in (-1,1):
    # Cast beast-head cheek plates and brow, supporting scroll handles.
    lathe(c,'handle boss',[(.01,0),(.18,0),(.20,.05),(.13,.10),(.01,.12)],'bronze',32,(sgn*.99,0,1.82))
    path(c,'beast brow',[(sgn*(1.00+.16*math.cos(t)),-.16,1.94+.12*math.sin(t)) for t in [i*math.pi/24 for i in range(25)]],.031,'gold',3)
for i in range(12):
    a=i*math.tau/12
    pts=[]
    for j in range(42):
        t=j*math.tau/41
        ang=a+.12*math.sin(t)+.026*math.sin(3*t)
        z=1.78+.083*math.cos(t)
        rad=1.115+.015*math.cos(t)
        pts.append((rad*math.cos(ang),rad*math.sin(ang),z))
    path(c,'upper cast scroll band',pts,.018,'patina',2,True)
# Use separate master asset collections, not modified locked sources.
# Mark each module as an asset, save its local-origin master separately.
for c in modules.values():
    c.asset_mark();c.asset_data.description='R08 offline architectural craft candidate; origin-local reusable collection; independent PBR materials'
for id,c in masters.items():c.asset_mark();c.asset_data.description='Candidate craft family; source R07 retained; not owner approved'
# Main scene camera set inherited from R07; update details for larger craft.
def cam(name,target,direction,scale):
    d=bpy.data.cameras.new(name);d.type='ORTHO';d.ortho_scale=scale;d.clip_end=500
    o=bpy.data.objects.new(name,d);scene.collection.objects.link(o)
    o.location=Vector(target)+Vector(direction).normalized()*80
    o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
    return o
views=[('01_BEAUTY',cam('R08 Beauty',(0,0.5,4.2),(.43,-1,.89),84)),
       ('02_TOP',cam('R08 Top',(0,0,0),(0,0,1),76)),
       ('03_ALCHEMY_COURT',cam('R08 Court',(0,7,5.8),(.32,-1,.70),47)),
       ('04_HERB_GARDEN',cam('R08 Herb',(-20.5,-.8,1),(.45,-1,.85),31)),
       ('05_PREPARATION_STORAGE',cam('R08 Work',(20.0,-2,1.7),(-.80,-1,.76),31)),
       ('06_ARCHITECTURE_DETAIL',cam('R08 Architecture',(0,16,7.4),(.38,-1,.36),27)),
       ('07_FURNACE_DETAIL',cam('R08 Furnace',(0,-1,2.6),(.5,-1,.53),10)),
       ('08_PHARMACY_DETAIL',cam('R08 Pharmacy',(19,-4.3,1.1),(-.50,-1,.65),18))]
scene.render.engine='CYCLES';scene.cycles.samples=40;scene.cycles.use_denoising=True
scene.render.resolution_x=1440;scene.render.resolution_y=1080;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.film_transparent=False
scene.camera=views[0][1]
bpy.ops.file.pack_all()
# Collection libraries are separate from site master; never overwrite originals.
library=out/'AK01_AK06_CRAFT_MASTER.blend'
bpy.data.libraries.write(str(library),set(masters.values()),fake_user=True,compress=True)
dest=out/'DAN_VIEN_R09_MASTER.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(dest),compress=True)
rec={'status':'CANDIDATE_NOT_BEAUTY_LOCKED','source_r07_sha256':source_hash,'site':[60,52],'court':[24,24],
     'family_collections':{k:{'collection':v.name,'modules':[c.name for c in v.children]} for k,v in masters.items()},
     'instances':instances,'hidden_R07_candidate_objects':hidden,'new_paving_slabs':sum(len(v)//12 for v,f in batches.values()),
     'materials':list(M),'master_sha256':sha(dest),'library_sha256':sha(library),'images':{},
     'revision':'R09_MATERIAL_AND_COMPOSITION','parent_beauty_run':51491852720,'notes':['Independent Blender procedural craft informed by previous ACA/JX3D work; not native ACA addon output','R07 original file not modified','No gameplay or Godot changes','Visual quality pending owner review']}
def write(): (out/'receipt.json').write_text(json.dumps(rec,ensure_ascii=False,indent=2))
write()
for name,camera in views:
    scene.camera=camera;scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
    rec['images'][name+'.png']=sha(out/(name+'.png'));write()
assert sha(src)==source_hash
print('R09_CRAFT_RENDER',len(rec['images']),len(masters),len(modules),len(instances),flush=True)
