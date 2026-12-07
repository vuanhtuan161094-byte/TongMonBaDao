"""Blender-only original candidate. Preserve tracked source. Run from repo root."""
import bpy, math, sys, json, hashlib, subprocess
from pathlib import Path
from mathutils import Vector, Matrix
from math import sin, cos, pi
# Git root, NOT the nearest folder named godot (tools/godot also exists).
ROOT=Path(subprocess.check_output(['git','-C',str(Path(__file__).resolve().parent),'rev-parse','--show-toplevel'],text=True).strip())
assert (ROOT/'godot/project.godot').is_file(), ROOT
OUT=Path(sys.argv[sys.argv.index('--')+1]).resolve()
OUT.mkdir(parents=True,exist_ok=True)
(OUT/'rgba').mkdir(exist_ok=True)
src=ROOT/'godot/labs/combat_lab/sword_batch6_20261124/source/sword_05_24f.png'
assert subprocess.check_output(['git','hash-object',str(src)],text=True).strip()=='dc2d24afe23b14cc3df4289a42d526b5ebaa3f68'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.engine='CYCLES'; sc.cycles.samples=12; sc.cycles.use_denoising=True
sc.render.resolution_x=960; sc.render.resolution_y=540; sc.render.resolution_percentage=100
sc.render.film_transparent=True; sc.render.fps=24
sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'
sc.render.image_settings.color_depth='8'
sc.frame_start=1;sc.frame_end=63
sc.world=bpy.data.worlds.new('Neutral cool studio');sc.world.use_nodes=True
sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.22,.29,.37,1)
sc.world.node_tree.nodes['Background'].inputs[1].default_value=.6
sc.view_settings.view_transform='Standard'
CAM_POS=Vector((0,-12.7,9.0))
CAM_TARGET=Vector((0,0,1.0))
def mesh(name,v,f,mat,parent=None):
    m=bpy.data.meshes.new(name);m.from_pydata(v,[],f);m.update()
    o=bpy.data.objects.new(name,m);sc.collection.objects.link(o)
    if mat:o.data.materials.append(mat)
    if parent:o.parent=parent
    return o
def material(name,col,metal=0.,rough=.38,emit=0.):
    m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value=(*col,1)
    p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
    e=p.inputs.get('Emission Color') or p.inputs.get('Emission')
    if e is not None:e.default_value=(*col,1)
    if p.inputs.get('Emission Strength'):p.inputs['Emission Strength'].default_value=emit
    return m
steel=material('Forged pale blue steel',(.43,.67,.79),.86,.19)
edge=material('Polished sharpened edge',(.77,.91,.97),.85,.15)
fuller=material('Dark blue fuller',(.055,.13,.19),.78,.26)
gold=material('Antique gold',(.62,.39,.13),.84,.24)
grip=material('Midnight silk leather',(.036,.07,.09),.15,.65)
jade=material('Cyan inlaid spirit',(.06,.52,.65),.34,.22,.65)
halo=material('Cyan sword flow',(.045,.51,.68),0,.32,.75)
core=material('Fine silver-blue core',(.55,.91,1),0,.24,1.65)
def tube(name,pts,mat,r,parent=None,radii=None):
    c=bpy.data.curves.new(name,'CURVE');c.dimensions='3D';c.resolution_u=12;c.bevel_depth=r;c.bevel_resolution=3
    sp=c.splines.new('POLY');sp.points.add(len(pts)-1)
    for i,(p,q) in enumerate(zip(pts,sp.points)):
        q.co=(*p,1);q.radius=radii[i] if radii is not None else 1.
    o=bpy.data.objects.new(name,c);sc.collection.objects.link(o);c.materials.append(mat)
    if parent:o.parent=parent
    return o
def turned(name,sections,mat,parent,sides=32,ell=.75):
    vs=[];fs=[]
    for z,r in sections:
        vs.extend([(r*cos(2*pi*k/sides),ell*r*sin(2*pi*k/sides),z) for k in range(sides)])
    for a in range(len(sections)-1):
        for k in range(sides):fs.append((a*sides+k,a*sides+(k+1)%sides,(a+1)*sides+(k+1)%sides,(a+1)*sides+k))
    fs.extend([tuple(reversed(range(sides))),tuple(range((len(sections)-1)*sides,len(sections)*sides))])
    o=mesh(name,vs,fs,mat,parent)
    for q in o.data.polygons:q.use_smooth=len(q.vertices)==4
    return o
def root(name):
    o=bpy.data.objects.new(name,None);sc.collection.objects.link(o);o.rotation_mode='QUATERNION';return o
def build_jian():
    r=root('Hero Jian — original editable geometry')
    # Eight vertices per cross-section: thin edges, sloped shoulders, central ridge.
    sec=[(-.48,.115,.036),(-.44,.13,.038),(-.30,.127,.039),(-.02,.12,.038),(.44,.112,.034),(.85,.10,.030),(1.20,.083,.025),(1.48,.057,.018),(1.67,.021,.008),(1.76,.001,.001)]
    vs=[];fs=[]
    for z,w,h in sec:
        vs.extend([(w,0,z),(.68*w,.58*h,z),(0,h,z),(-.68*w,.58*h,z),(-w,0,z),(-.68*w,-.58*h,z),(0,-h,z),(.68*w,-.58*h,z)])
    for j in range(len(sec)-1):
        for k in range(8):fs.append((8*j+k,8*j+(k+1)%8,8*(j+1)+(k+1)%8,8*(j+1)+k))
    fs.extend([tuple(reversed(range(8))),tuple(range(len(vs)-8,len(vs)))])
    b=mesh('Continuous ridged double edge',vs,fs,steel,r);b.data.materials.append(edge)
    for i,p in enumerate(b.data.polygons):p.material_index=1 if i<(len(sec)-1)*8 and i%8 in (0,3,4,7) else 0
    # Fine inlaid spine details on both broad faces, constrained to blade.
    for sign in [-1,1]:
        for side in [-1,1]:
            pts=[(side*.022,sign*(.039-.011*u+.004),-.28+1.58*u) for u in [i/32 for i in range(33)]]
            tube('Fine etched fuller boundary',pts,fuller,.006,r)
        for z in [-.25,-.11,.03,.17]:
            y=sign*.043
            tube('Engraved diamond sigil',[(0,y,z+.045),(.022,y,z), (0,y,z-.045),(-.022,y,z),(0,y,z+.045)],jade,.004,r)
    # Curved guard, restrained leaf relief; no cuboids.
    for s in [-1,1]:
        pts=[(s*(.015+.32*u),.012*sin(pi*u),-.49+.15*sin(pi*u*.78)-.025*u) for u in [i/40 for i in range(41)]]
        tube('Swept antique-gold guard',pts,gold,.045,r,[.9+.30*sin(pi*i/40)-.58*(i/40)**4 for i in range(41)])
        tube('Guard cyan engraving',[(x,y-.028,z+.013) for x,y,z in pts[4:-3]],jade,.009,r)
    turned('Guard collar',[(-.59,.067),(-.55,.09),(-.48,.11),(-.43,.08)],gold,r)
    turned('Tapered grip',[(-1.03,.046),(-.96,.06),(-.74,.055),(-.59,.07)],grip,r)
    tube('Spiral wrapped grip',[(.061*cos(2*pi*8*u),.046*sin(2*pi*8*u),-1.01+.42*u) for u in [i/192 for i in range(193)]],gold,.007,r)
    turned('Pommel',[(-1.17,.028),(-1.14,.05),(-1.10,.074),(-1.05,.078),(-1.01,.048)],gold,r)
    return r
# Preserve the procedural model for an honest side-by-side portrait, not the live candidate.
procedural_hero=build_jian()
for ob in procedural_hero.children:ob.hide_render=True;ob.hide_set(True)
jian_path=ROOT/'godot/assets/p3/baked_candidates/aschar48/AS48_KIEMTU_JIAN_CANDIDATE.png'
jian_hash=hashlib.sha256(jian_path.read_bytes()).hexdigest()
assert jian_hash=='8c9869ba06e39799c5eb3b6b2e3060284c04197abc034993b1831f1572c60285'
jian_img=bpy.data.images.load(str(jian_path),check_existing=True);jian_img.pack()
assert tuple(jian_img.size)==(887,1774)
def jian_material():
    m=bpy.data.materials.new('Preserved illustrated Jian | source color and alpha');m.use_nodes=True
    nd=m.node_tree.nodes;nd.clear();lk=m.node_tree.links
    tex=nd.new('ShaderNodeTexImage');tex.image=jian_img;tex.interpolation='Linear';tex.extension='CLIP'
    em=nd.new('ShaderNodeEmission');em.inputs[1].default_value=1.0
    trans=nd.new('ShaderNodeBsdfTransparent');mix=nd.new('ShaderNodeMixShader')
    fade=nd.new('ShaderNodeMath');fade.operation='MULTIPLY';fade.label='Dissolve solid blade before convergence'
    fade.inputs[1].default_value=1
    out=nd.new('ShaderNodeOutputMaterial')
    lk.new(tex.outputs['Color'],em.inputs[0]);lk.new(tex.outputs['Alpha'],fade.inputs[0])
    lk.new(fade.outputs[0],mix.inputs[0]);lk.new(trans.outputs[0],mix.inputs[1]);lk.new(em.outputs[0],mix.inputs[2]);lk.new(mix.outputs[0],out.inputs[0])
    return m,fade
jian_mat,jian_fade=jian_material()
hero=root('Hero Jian | preserved illustration, 3D transform')
# Original tip points down in the PNG. A 180-degree UV rotation places tip along local +Z.
zlo,zhi=-1.17,1.76;half=(zhi-zlo)*887/1774/2
blade=mesh('Textured Jian | 2.5D card, not a sculpted mesh',
           [(-half,0,zlo),(-half,0,zhi),(half,0,zhi),(half,0,zlo)],[(0,1,2,3)],jian_mat,hero)
uv=blade.data.uv_layers.new()
for loop,xy in zip(uv.data,[(1,1),(1,0),(0,0),(0,1)]):loop.uv=xy
def duplicate(parent,i):
    r=root('Formation sword %02d'%i)
    for child in parent.children:
        o=child.copy();o.data=child.data;sc.collection.objects.link(o);o.parent=r
        o.matrix_local=child.matrix_local.copy()
        o.hide_render=False;o.hide_set(False)
    return r
swords=[duplicate(hero,i+1) for i in range(8)]
def clamp(x):return max(0.,min(1.,x))
def smooth(x):
    x=clamp(x);return x*x*(3-2*x)
def ease(t,a,b):return smooth((t-a)/(b-a))
def bez(a,b,c,d,u):return (1-u)**3*a+3*(1-u)**2*u*b+3*(1-u)*u*u*c+u**3*d
C=Vector((-2.30,0,1.15));T=Vector((2.30,0,.56))
def radial(i,ang=0):
    a=i*pi/4+ang
    return Vector((cos(a),sin(a),.24*sin(a)))
def orbit(i,t):
    return C+radial(i,.25+.65*ease(t,.45,1.05))*1.26+Vector((0,0,.26))
def lane(i,u):
    # Opposed, deterministic continuous paths. No random flight.
    d=radial(i,.90);a=orbit(i,1.10)
    # One continuous cubic: no derivative discontinuity or target overshoot.
    # Separate lanes in depth/height, not randomly in attack heading.
    b=Vector((a.x+(T.x-a.x)*.32,a.y*1.12,2.25+.42*d.y))
    c=Vector((T.x-(T.x-a.x)*.27,.66*d.y,1.50+.43*d.x))
    return bez(a,b,c,T,u)
def main_lane(u):
    return bez(C+Vector((0,0,.38)),C+Vector((1.3,0,1.05)),T+Vector((-1.45,0,1.30)),T,u)
def progress(t,delay=0.):
    # Ease-in through launch, accelerating on approach, then hold at receipt review contact.
    q=clamp((t-1.1-delay)/(.90-delay))
    return q*q*(2-q)
def face_camera(axis):
    # Local Z is tip direction. Local Y is the blade broad face, not the edge.
    z=axis.normalized() if axis.length>1e-5 else Vector((0,0,1))
    y=(CAM_POS-CAM_TARGET).normalized()
    y=y-z*y.dot(z)
    if y.length<1e-4:
        y=Vector((0,1,0))-z*z.y
    y.normalize()
    x=y.cross(z).normalized()
    y=z.cross(x).normalized()
    return Matrix((x,y,z)).transposed().to_quaternion()
# Tangent-locked motion. Animation is saved as editable keyframes, no frame handlers.
def animate_obj(o,fn):
    prev=None
    for frame in range(1,64):
        t=(frame-1)/24
        pos,axis,size=fn(t)
        o.location=pos
        q=face_camera(axis)
        if prev and q.dot(prev)<0:q.negate()
        prev=q.copy()
        o.rotation_quaternion=q;o.scale=(max(.0001,size),)*3
        for k in ('location','rotation_quaternion','scale'):o.keyframe_insert(data_path=k,frame=frame)
def hero_pose(t):
    if t<1.1:
        axis=Vector((0,0,1)).lerp((main_lane(.002)-main_lane(0)).normalized(),ease(t,.93,1.1))
        return C+Vector((0,0,.38)),axis,.76*ease(t,.02,.39)
    u=progress(t);p=main_lane(u);d=main_lane(min(1,u+.001))-main_lane(max(0,u-.001))
    return p,d,.76
animate_obj(hero,hero_pose)
for i,o in enumerate(swords):
    def pose(t,i=i):
        # 4 paired entrances; opposite members share the same phase offset.
        appear=.43+.065*(i%4)
        if t<1.1:
            a=radial(i,.25+.65*ease(t,.45,1.05))
            p=orbit(i,t)
            axis=Vector((0,0,1))-.28*a
            final_axis=lane(i,.002)-lane(i,0)
            axis=axis.lerp(final_axis.normalized(),ease(t,1.02,1.10))
            return p,axis,.48*ease(t,appear,appear+.22)
        delay=.018*(i%4);u=progress(t,delay);p=lane(i,u)
        d=lane(i,min(1,u+.001))-lane(i,max(0,u-.001))
        return p,d,.48
    animate_obj(o,pose)
# The solid illustrations dissolve into energy before overlapping at the focal center.
for f in range(1,64):
    t=(f-1)/24
    jian_fade.inputs[1].default_value=1-ease(t,1.72,1.96)
    jian_fade.inputs[1].keyframe_insert(data_path='default_value',frame=f)
# Soft, tapered energy ribbons: actual mesh in 3D, UV-controlled transparent emissive body.
# Each ribbon follows its sword's same cubic and launch clock. No independently randomized travel.
def ribbon_material():
    m=bpy.data.materials.new('Sword energy | layered blue-white ribbon');m.use_nodes=True
    nd=m.node_tree.nodes;nd.clear();lk=m.node_tree.links
    uv=nd.new('ShaderNodeTexCoord');sep=nd.new('ShaderNodeSeparateXYZ');lk.new(uv.outputs['UV'],sep.inputs[0])
    def op(kind,socket,other=None):
        n=nd.new('ShaderNodeMath');n.operation=kind;lk.new(socket,n.inputs[0])
        if other is not None:
            if isinstance(other,(int,float)):n.inputs[1].default_value=other
            else:lk.new(other,n.inputs[1])
        return n.outputs[0]
    # Cross section: colored body, narrower bright center, zero alpha at either edge.
    sym=op('ABSOLUTE',op('SUBTRACT',op('MULTIPLY',sep.outputs['Y'],2),1))
    # 1-abs() using a Math node with constant first operand.
    inv=nd.new('ShaderNodeMath');inv.operation='SUBTRACT';inv.inputs[0].default_value=1;lk.new(sym,inv.inputs[1])
    body=op('POWER',inv.outputs[0],1.7);tail=op('POWER',sep.outputs['X'],.6)
    opacity=op('MULTIPLY',body,tail)
    fade=nd.new('ShaderNodeMath');fade.operation='MULTIPLY';lk.new(opacity,fade.inputs[0]);fade.inputs[1].default_value=.82
    ramp=nd.new('ShaderNodeValToRGB');lk.new(inv.outputs[0],ramp.inputs[0])
    ramp.color_ramp.elements[0].position=0;ramp.color_ramp.elements[0].color=(.015,.16,.62,1)
    ramp.color_ramp.elements[1].position=1;ramp.color_ramp.elements[1].color=(.85,.98,1,1)
    e=ramp.color_ramp.elements.new(.62);e.color=(.06,.68,1,1)
    em=nd.new('ShaderNodeEmission');lk.new(ramp.outputs[0],em.inputs[0]);em.inputs[1].default_value=1.4
    tr=nd.new('ShaderNodeBsdfTransparent');mix=nd.new('ShaderNodeMixShader');out=nd.new('ShaderNodeOutputMaterial')
    lk.new(fade.outputs[0],mix.inputs[0]);lk.new(tr.outputs[0],mix.inputs[1]);lk.new(em.outputs[0],mix.inputs[2]);lk.new(mix.outputs[0],out.inputs[0])
    for f in range(1,64):
        t=(f-1)/24;fade.inputs[1].default_value=.86*ease(t,1.10,1.22)*(1-ease(t,2.0,2.13))
        fade.inputs[1].keyframe_insert(data_path='default_value',frame=f)
    return m
ribbon_mat=ribbon_material()
def build_ribbon(i,path,delay):
    n=28;cross=5
    # One editable mesh with time-sampled shape keys, not per-frame generated sprite art.
    verts=[(0,0,0)]*(n*cross);faces=[(j*cross+k,(j+1)*cross+k,(j+1)*cross+k+1,j*cross+k+1) for j in range(n-1) for k in range(cross-1)]
    o=mesh('Sword energy ribbon %02d'%i,verts,faces,ribbon_mat);uv=o.data.uv_layers.new()
    for poly in o.data.polygons:
        for li in poly.loop_indices:
            j,k=divmod(o.data.loops[li].vertex_index,cross)
            uv.data[li].uv=(j/(n-1),k/(cross-1))
    o.shape_key_add(name='Basis')
    view=(CAM_POS-CAM_TARGET).normalized()
    for f in range(27,53):
        t=(f-1)/24;u1=progress(t,delay);u0=progress(t-.27,delay)
        key=o.shape_key_add(name='Flight %03d'%f)
        for j in range(n):
            v=j/(n-1);u=u0+(u1-u0)*v
            p=path(u);tan=path(min(1,u+.003))-path(max(0,u-.003))
            tan=tan.normalized() if tan.length>1e-6 else Vector((1,0,0))
            side=tan.cross(view)
            side=side.normalized() if side.length>1e-6 else Vector((0,0,1))
            # Slightly behind the grip; never a wire extending through the blade tip.
            p=p-tan*(.30 if i==8 else .23)*(1-ease(t,1.72,1.96))
            width=(.125 if i==8 else .083)*max(.001,sin(pi*v)**.6)*ease(u1-u0,0,.06)
            width*=1-ease(t,2.0,2.14)
            for k in range(cross):
                key.data[j*cross+k].co=p+side*width*(2*k/(cross-1)-1)
        for q,value in [(f-1,0),(f,1),(f+1,0)]:
            key.value=value;key.keyframe_insert(data_path='value',frame=q)
    return o
for i in range(9):
    path=main_lane if i==8 else lambda u,i=i:lane(i,u)
    build_ribbon(i,path,0 if i==8 else .018*(i%4))
# Camera and soft product lighting. Fixed framing, transparent background.
bpy.ops.object.camera_add(location=CAM_POS)
cam=bpy.context.object;cam.rotation_euler=(CAM_TARGET-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=9.65;sc.camera=cam
for name,loc,power,size,col in [('Key',(1,-6,7),1200,5,(.79,.89,1)),('Warm rim',(-4,4,5),1050,4,(1,.80,.52)),('Cool fill',(5,3,2.8),850,4,(.35,.71,1))]:
    bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=name
    o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=col
    o.rotation_euler=(Vector((0,0,1))-o.location).to_track_quat('-Z','Y').to_euler()
# Original authored RGBA atlas, sampled in its real grid. No source alteration.
img=bpy.data.images.load(str(src),check_existing=True)
assert tuple(img.size)==(2048,3072),tuple(img.size)
img.pack()
def source_card(name,loc,size,kind):
    v=[(-size/2,-size/2,0),(size/2,-size/2,0),(size/2,size/2,0),(-size/2,size/2,0)]
    o=mesh(name,v,[(0,1,2,3)],None)
    o.location=loc;o.rotation_euler=cam.rotation_euler
    uv=o.data.uv_layers.new()
    for l,xy in zip(uv.data,[(0,0),(1,0),(1,1),(0,1)]):l.uv=xy
    m=bpy.data.materials.new(name+' original source RGBA');m.use_nodes=True
    nd=m.node_tree.nodes;nd.clear();lk=m.node_tree.links
    out=nd.new('ShaderNodeOutputMaterial');mix=nd.new('ShaderNodeMixShader')
    transparent=nd.new('ShaderNodeBsdfTransparent');em=nd.new('ShaderNodeEmission')
    tex=nd.new('ShaderNodeTexImage');tex.image=img;tex.extension='CLIP';tex.interpolation='Linear'
    coord=nd.new('ShaderNodeTexCoord');mul=nd.new('ShaderNodeVectorMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=(.25,1/6,1)
    off=nd.new('ShaderNodeVectorMath');off.operation='ADD'
    alpha=nd.new('ShaderNodeMath');alpha.operation='MULTIPLY'
    lk.new(coord.outputs['UV'],mul.inputs[0]);lk.new(mul.outputs[0],off.inputs[0]);lk.new(off.outputs[0],tex.inputs['Vector'])
    lk.new(tex.outputs['Color'],em.inputs[0]);em.inputs[1].default_value=.95
    lk.new(tex.outputs['Alpha'],alpha.inputs[0]);lk.new(alpha.outputs[0],mix.inputs[0])
    lk.new(transparent.outputs[0],mix.inputs[1]);lk.new(em.outputs[0],mix.inputs[2]);lk.new(mix.outputs[0],out.inputs[0])
    o.data.materials.append(m)
    for f in range(1,64):
        t=(f-1)/24
        if kind=='charge':
            k=min(4,int(ease(t,0,.45)*4.999));a=ease(t,0,.12)*(1-ease(t,.90,1.10))
        elif kind=='convergence':
            k=min(17,12+int(clamp((t-1.73)/.27)*5.999))
            a=.80*ease(t,1.73,1.82)*(1-ease(t,1.97,2.04))
        else:
            k=min(23,18+int(clamp((t-2)/.58)*5.999));a=1. if 2.0<=t<2.58 else 0.
            a*=1-ease(t,2.45,2.58)
        off.inputs[1].default_value=(k%4/4,(5-k//4)/6,0)
        off.inputs[1].keyframe_insert(data_path='default_value',frame=f)
        alpha.inputs[1].default_value=a;alpha.inputs[1].keyframe_insert(data_path='default_value',frame=f)
    return o
source_card('Approved source charge cels 0–4',C+Vector((0,.16,-.35)),3.65,'charge')
source_card('Approved source diamond convergence cels 12–17',T+Vector((0,.05,.20)),3.40,'convergence')
source_card('Approved source contact and decay cels 18–23',T+Vector((0,.05,.16)),3.85,'impact')
# Geometry Nodes instancing: sparse symmetric glints, subordinate to impact.
points=[(r*cos(i*pi/8),r*sin(i*pi/8),.10+.32*(i%3)) for r in (.46,.82) for i in range(16)]
glints=mesh('32 symmetric impact glints',points,[],None);glints.location=T
ng=bpy.data.node_groups.new('Imperial glints | deterministic point instances','GeometryNodeTree')
if hasattr(ng,'interface'):
    ng.interface.new_socket(name='Geometry',in_out='INPUT',socket_type='NodeSocketGeometry')
    ng.interface.new_socket(name='Geometry',in_out='OUTPUT',socket_type='NodeSocketGeometry')
else:
    ng.inputs.new('NodeSocketGeometry','Geometry');ng.outputs.new('NodeSocketGeometry','Geometry')
nd=ng.nodes;lk=ng.links
gi=nd.new('NodeGroupInput');go=nd.new('NodeGroupOutput')
ico=nd.new('GeometryNodeMeshIcoSphere');ico.inputs['Radius'].default_value=.019;ico.inputs['Subdivisions'].default_value=1
sm=nd.new('GeometryNodeSetMaterial');sm.inputs['Material'].default_value=core
inst=nd.new('GeometryNodeInstanceOnPoints')
lk.new(ico.outputs['Mesh'],sm.inputs['Geometry']);lk.new(sm.outputs['Geometry'],inst.inputs['Instance'])
lk.new(gi.outputs['Geometry'],inst.inputs['Points']);lk.new(inst.outputs['Instances'],go.inputs['Geometry'])
mod=glints.modifiers.new('Structured glints','NODES');mod.node_group=ng
for f in range(1,64):
    t=(f-1)/24;s=.0001 if t<2 or t>2.35 else max(.0001,ease(t,2,2.08)*(1-ease(t,2.18,2.35)))
    glints.scale=(s,s,s);glints.keyframe_insert(data_path='scale',frame=f)
# No compositor white-out; transparent RGBA source, glows can be reviewed separately.
sc.frame_set(25);sc.render.filepath=str(OUT/'rgba'/'frame_')
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'van_kiem_quy_tong.blend'))
# Independent unanimated portrait copies: no moving hero transform can be overwritten
# by frame evaluation. Both portraits use the same camera, scale, and inspection background.
sc.frame_set(20)
hide={ob.name:ob.hide_render for ob in sc.objects if ob.type in {'MESH','CURVE'}}
for name in hide:bpy.data.objects[name].hide_render=True
bpy.ops.object.camera_add(location=(0,-8,.295))
portrait_cam=bpy.context.object;portrait_cam.name='Temporary independent portrait camera'
portrait_cam.rotation_euler=(Vector((0,0,.295))-portrait_cam.location).to_track_quat('-Z','Y').to_euler()
portrait_cam.data.type='ORTHO';portrait_cam.data.ortho_scale=3.5
sc.camera=portrait_cam
sc.render.resolution_x=720;sc.render.resolution_y=1200
for source,name in [(procedural_hero,'hero_procedural_review.png'),(hero,'hero_review.png')]:
    portrait=duplicate(source,99);portrait.name='Independent portrait'
    portrait.animation_data_clear();portrait.location=(0,0,0);portrait.scale=(1,1,1)
    portrait.rotation_quaternion=face_camera(Vector((0,0,1)))
    for ob in portrait.children:
        ob.animation_data_clear();ob.hide_render=False;ob.hide_set(False)
    bpy.context.view_layer.update()
    sc.render.filepath=str(OUT/name)
    bpy.ops.render.render(write_still=True)
    for ob in list(portrait.children):bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.objects.remove(portrait,do_unlink=True)
sc.camera=cam;bpy.data.objects.remove(portrait_cam,do_unlink=True)
sc.render.resolution_x=960;sc.render.resolution_y=540
for name,value in hide.items():bpy.data.objects[name].hide_render=value
# Readability checkpoints BEFORE full animation; artifact upload retains them if a later step fails.
for n,f in [('charge',10),('formation',25),('flight',36),('convergence',45),('contact',49),('fade',59)]:
    sc.frame_set(f);sc.render.filepath=str(OUT/(n+'.png'))
    bpy.ops.render.render(write_still=True)

sc.frame_set(1);sc.render.filepath=str(OUT/'rgba'/'frame_')
bpy.ops.render.render(animation=True)
(OUT/'render.json').write_text(json.dumps({
    'renderer':'Blender Cycles CPU','blender_version':bpy.app.version_string,
    'source_git_blob':'dc2d24afe23b14cc3df4289a42d526b5ebaa3f68',
    'source_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),
    'geometry_nodes':'deterministic glint instancing','texture_animation':'original RGBA UV cels',
    'jian_source_sha256':jian_hash,'jian_source_path':str(jian_path.relative_to(ROOT)),
    'hero_route':'preserved illustrated Jian texture on 2.5D cards with real Blender 3D transforms',
    'trail_route':'animated transparent emissive mesh ribbons with shape keys',
    'glsl_integrated':False,'frame_count':63,'fps':24,'owner_art_approved':False,'runtime_hold':True
},indent=2))
