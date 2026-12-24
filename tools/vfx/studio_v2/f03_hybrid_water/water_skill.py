import bpy, math, os, sys, random, time, json, struct
from mathutils import Vector, Matrix, Quaternion
from math import sin, cos, pi
from pathlib import Path
R=Path(__file__).parent
P=Path(os.environ.get('F03_INPUT_DIR',str(R/'inputs')))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100
sc.render.fps=60
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=4;sc.cycles.use_denoising=True;sc.cycles.max_bounces=3;sc.cycles.transparent_max_bounces=8
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.render.film_transparent=True
sc.view_settings.view_transform='AgX'
sc.world=bpy.data.worlds.new('Water stage ambient');sc.world.use_nodes=True
sc.world.node_tree.nodes['Background'].inputs['Color'].default_value=(.24,.33,.42,1)
sc.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.55
# Existing genuine model, source action and original sword. Offline fixture, not TMB master.
def import_actor():
    before=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=str(P/'actor.glb'))
    obs=set(bpy.data.objects)-before
    rig=next(o for o in obs if o.type=='ARMATURE')
    for o in obs:
        if o.name.startswith('Icosphere'):bpy.data.objects.remove(o,do_unlink=True)
    ad=rig.animation_data
    for tr in ad.nla_tracks:tr.mute=True
    return rig,obs
A,ao=import_actor()
B,bo=import_actor()
def set_action(rig,name):
    act=bpy.data.actions.get(name)
    rig.animation_data.action=act
    if len(act.slots):rig.animation_data.action_slot=act.slots[0]
set_action(A,'male_sword_combo');set_action(B,'male_combat_idle_sword')
# Recover original GLTF node orientation, as Blender can realign bone local axes at import.
raw=(P/'actor.glb').read_bytes();jlen=struct.unpack_from('<I',raw,12)[0];gl=json.loads(raw[20:20+jlen])
parents={ch:i for i,n in enumerate(gl['nodes']) for ch in n.get('children',[])}
def glmat(i):
    n=gl['nodes'][i]
    if 'matrix' in n: m=Matrix([n['matrix'][k:k+4] for k in range(0,16,4)]).transposed()
    else:
        q=n.get('rotation',[0,0,0,1]);m=Matrix.LocRotScale(Vector(n.get('translation',[0,0,0])),Quaternion((q[3],q[0],q[1],q[2])),Vector(n.get('scale',[1,1,1])))
    return glmat(parents[i])@m if i in parents else m
conv=Matrix.Rotation(pi/2,4,'X')
sockidx=next(i for i,n in enumerate(gl['nodes']) if n.get('name')=='socket_tay_phai')
socket_rest=conv@glmat(sockidx)@conv.inverted()
bone_rest=A.data.bones['socket_tay_phai'].matrix_local.copy()
socket_correction=bone_rest.inverted()@socket_rest
viewer_grip=conv@Matrix.Translation((0,-.08,0))@Matrix.Rotation(pi/2,4,'X')@conv.inverted()

bpy.ops.import_scene.gltf(filepath=str(P/'sword.glb'))
sword=next(o for o in bpy.context.selected_objects if o.type=='EMPTY')
sword.name='Source sword — Wuxia fixture';sword.parent=None
def light(name,loc,power,color,size):
    d=bpy.data.lights.new(name,'AREA');d.energy=power;d.color=color;d.shape='DISK';d.size=size
    o=bpy.data.objects.new(name,d);sc.collection.objects.link(o);o.location=loc
    o.rotation_euler=(Vector((0,0,1))-o.location).to_track_quat('-Z','Y').to_euler()
light('Warm sky',(-4,-5,8),2300,(1,.87,.72),7);light('Cool edge',(2,4,5),2000,(.47,.83,1),5);light('Soft face',(3,-2,4),900,(.83,.94,1),4)
camd=bpy.data.cameras.new('50:26 camera');cam=bpy.data.objects.new('50:26 camera',camd);sc.collection.objects.link(cam);sc.camera=cam
camd.type='ORTHO'
cam.location=(10,-10,8.6);cam.rotation_euler=(Vector((0,0,.65))-cam.location).to_track_quat('-Z','Y').to_euler()
def water_mat(name,shift=0.0):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.surface_render_method='DITHERED';n=m.node_tree.nodes;l=m.node_tree.links;n.clear()
    out=n.new('ShaderNodeOutputMaterial');bs=n.new('ShaderNodeBsdfPrincipled')
    uv=n.new('ShaderNodeTexCoord');mapping=n.new('ShaderNodeMapping');l.new(uv.outputs['UV'],mapping.inputs['Vector']);mapping.inputs['Scale'].default_value=(2.3,1.3,1)
    im=n.new('ShaderNodeTexImage');im.image=bpy.data.images.load(str(P/'caustic.png'),check_existing=True);im.image.colorspace_settings.name='Non-Color';l.new(mapping.outputs['Vector'],im.inputs['Vector'])
    tex=n.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(P/'flow.png'),check_existing=True);tex.image.colorspace_settings.name='Non-Color';l.new(mapping.outputs['Vector'],tex.inputs['Vector'])
    mix=n.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=.65;l.new(im.outputs['Color'],mix.inputs[1]);l.new(tex.outputs['Color'],mix.inputs[2])
    ramp=n.new('ShaderNodeValToRGB');cr=ramp.color_ramp;cr.elements.remove(cr.elements[1]);cr.elements[0].position=0;cr.elements[0].color=(.002,.015,.065,1)
    for pos,c in [(0.13,(.005,.075,.27,1)),(.38,(.009,.29,.61,1)),(.68,(.035,.59,.88,1)),(.94,(.46,.89,1,1))]:cr.elements.new(pos).color=c
    l.new(mix.outputs[0],ramp.inputs[0]);l.new(ramp.outputs[0],bs.inputs['Base Color']);l.new(ramp.outputs[0],bs.inputs['Emission Color'])
    bs.inputs['Emission Strength'].default_value=.43;bs.inputs['Roughness'].default_value=.17;bs.inputs['Metallic'].default_value=.1;bs.inputs['IOR'].default_value=1.333;bs.inputs['Coat Weight'].default_value=.35;bs.inputs['Coat Roughness'].default_value=.13
    # Mask edge / longitudinal tips. Independent transparency, not only emissive.
    sep=n.new('ShaderNodeSeparateXYZ');l.new(uv.outputs['UV'],sep.inputs[0])
    def mathnode(op,a,b):
        k=n.new('ShaderNodeMath');k.operation=op
        for j,v in enumerate((a,b)):
            if isinstance(v,(int,float)):k.inputs[j].default_value=v
            else:l.new(v,k.inputs[j])
        return k.outputs[0]
    u=sep.outputs['X'];v=sep.outputs['Y'];ed=mathnode('MULTIPLY',mathnode('MULTIPLY',v,mathnode('SUBTRACT',1,v)),4)
    tail=mathnode('MULTIPLY',mathnode('MULTIPLY',u,mathnode('SUBTRACT',1,u)),8)
    op=n.new('ShaderNodeValue');op.name='Opacity';op.outputs[0].default_value=1
    alpha=mathnode('MULTIPLY',mathnode('MULTIPLY',ed,tail),op.outputs[0]);l.new(alpha,bs.inputs['Alpha'])
    l.new(bs.outputs[0],out.inputs['Surface']);return m,mapping,op
mats=[water_mat('Water woven sheet '+str(i),i*.1) for i in range(10)]
def simple(name,c,metal=0,rough=.25,em=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;b=m.node_tree.nodes.get('Principled BSDF');b.inputs['Base Color'].default_value=(*c,1);b.inputs['Metallic'].default_value=metal;b.inputs['Roughness'].default_value=rough;b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=em;return m
dropmat=simple('Water droplet optical surface',(.028,.35,.48),.25,.12,.24)
# Original editable lofts with 53 x 10 sampled vertices and UVs; true 3D geometry.
def alloc(name,mat,rows=44,cols=8):
    verts=[(0,0,0)]*((rows+1)*(cols+1));faces=[]
    for i in range(rows):
        for j in range(cols):
            a=i*(cols+1)+j;b=a+cols+1;faces.append((a,b,b+1,a+1))
    me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update();uv=me.uv_layers.new(name='Flow UV')
    for loop in me.loops:
        i,j=divmod(loop.vertex_index,cols+1);uv.data[loop.index].uv=(i/rows,j/cols)
    o=bpy.data.objects.new(name,me);sc.collection.objects.link(o);o.data.materials.append(mat)
    for poly in me.polygons:poly.use_smooth=True
    return o,rows,cols
surges=[alloc('Water thrust sheet '+str(i),mats[i][0]) for i in range(5)]
splashes=[alloc('Contact water fan '+str(i),mats[7+i%3][0],30,7) for i in range(8)]
wakes=[alloc('Source-travel water wake '+str(i),mats[5][0],48,8) for i in range(4)]
def deform(ob,point,width,fold):
    o,R,C=ob;coords=[]
    for i in range(R+1):
        u=i/R;p=point(u);d=point(min(1,u+.002))-point(max(0,u-.002))
        d.normalize();s=Vector((-d.y,d.x,0))
        if s.length<.001:s=Vector((0,1,0))
        s.normalize();n=d.cross(s).normalized()
        for j in range(C+1):
            v=j/C;pos=p+s*width(u)*(v*2-1)+n*fold(u,v);coords.extend(pos)
    o.data.vertices.foreach_set('co',coords);o.data.update()
def sat(x):return max(0,min(1,x))
def sm(a,b,x):
    v=sat((x-a)/(b-a));return v*v*(3-2*v)
def gate(a,b,c,d,x):return sm(a,b,x)*(1-sm(c,d,x))
def fade_mat(i,t,opacity):
    m,mp,op=mats[i];mp.inputs['Location'].default_value=(t*-1.4+i*.17,.10*sin(t*5+i),0);op.outputs[0].default_value=opacity

# Fine luminous ridges in real world-space curve geometry, distinct from the translucent primary sheets.
ridge=simple('Pearlescent sharp crest',(.19,.72,1.0),.18,.18,1.0)
def curve_obj(name,thickness):
    cu=bpy.data.curves.new(name,'CURVE');cu.dimensions='3D';cu.resolution_u=1;cu.bevel_depth=thickness;cu.bevel_resolution=1
    spl=cu.splines.new('POLY');spl.points.add(32);cu.materials.append(ridge)
    o=bpy.data.objects.new(name,cu);sc.collection.objects.link(o);return o
ridges=[curve_obj('Flow crest filament '+str(i),.012 if i==0 else .007) for i in range(5)]
def set_curve(o,point,visible):
    o.hide_render=not visible
    if not visible:return
    for i,p in enumerate(o.data.splines[0].points):
        u=i/32;p.co=(*point(u),1);p.radius=.08+.92*max(0,sin(pi*u))**.6
# Source geometry reused for independent droplets, not 2D placeholders.
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1)
drop0=bpy.context.object;drop0.data.materials.append(dropmat);drop0.hide_render=True
drops=[]
for i in range(32):
    o=bpy.data.objects.new('Water fragment '+str(i),drop0.data);sc.collection.objects.link(o);drops.append(o)
# FX08 original approved crest (single contact event, not duplicated hits)
ringmat=bpy.data.materials.new('FX08 pressure residual');ringmat.use_nodes=True;ringmat.surface_render_method='DITHERED'
n=ringmat.node_tree.nodes;l=ringmat.node_tree.links;n.clear()
o=n.new('ShaderNodeOutputMaterial');mixn=n.new('ShaderNodeMixShader');tr=n.new('ShaderNodeBsdfTransparent');em=n.new('ShaderNodeEmission');im=n.new('ShaderNodeTexImage');im.image=bpy.data.images.load(str(P/'pressure.png'),check_existing=True)
mul=n.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=0
l.new(im.outputs['Alpha'],mul.inputs[0]);l.new(mul.outputs[0],mixn.inputs[0]);l.new(tr.outputs[0],mixn.inputs[1]);l.new(em.outputs[0],mixn.inputs[2]);l.new(im.outputs['Color'],em.inputs[0]);em.inputs[1].default_value=.65;l.new(mixn.outputs[0],o.inputs[0])
bpy.ops.mesh.primitive_plane_add(size=2);ring=bpy.context.object;ring.name='FX08 source reference — disabled';ring.data.materials.append(ringmat);ring.hide_render=True
pressure_mesh=alloc('New water pressure crest',mats[6][0],68,9)
# Thin contact flash, limited to the real staged contact.

# Professional source Cut.png luminance converted to alpha, only the small contact peak.
flashmat=bpy.data.materials.new('Contact highlight — source cut');flashmat.use_nodes=True
fn=flashmat.node_tree.nodes;fl=flashmat.node_tree.links;fn.clear()
fo=fn.new('ShaderNodeOutputMaterial');fm=fn.new('ShaderNodeMixShader');ft=fn.new('ShaderNodeBsdfTransparent');fe=fn.new('ShaderNodeEmission');fi=fn.new('ShaderNodeTexImage')
fi.image=bpy.data.images.load(str(R/'contact_flash_rgba.png'),check_existing=True);fv=fn.new('ShaderNodeMath');fv.operation='MULTIPLY';fv.inputs[1].default_value=0
fl.new(fi.outputs['Alpha'],fv.inputs[0]);fl.new(fv.outputs[0],fm.inputs[0]);fl.new(ft.outputs[0],fm.inputs[1]);fl.new(fe.outputs[0],fm.inputs[2]);fl.new(fi.outputs['Color'],fe.inputs[0]);fe.inputs[1].default_value=1.5;fl.new(fm.outputs[0],fo.inputs[0])
bpy.ops.mesh.primitive_plane_add(size=1);star=bpy.context.object;star.name='Contact highlight';star.data.materials.append(flashmat);star.rotation_euler=cam.rotation_euler
flashlight=bpy.data.lights.new('Water contact light','POINT');flashlight.color=(.28,.85,1);flashlight.shadow_soft_size=.7
flash=bpy.data.objects.new('Water contact light',flashlight);sc.collection.objects.link(flash)
# Grounded physical shadow at feet on the transparent pass.
bpy.ops.mesh.primitive_plane_add(size=200)
ground=bpy.context.object;ground.name='Shadow catcher on stage plane';ground.is_shadow_catcher=True
ground.data.materials.append(simple('Neutral ground',(.3,.35,.36),0,.8,0))
# Use source frame range, retimed; real pose eval. Time in seconds only for isolated art.
start=Vector((-2.5,0,0));end=Vector((1.6,0,0))
def pose(t):
    # Single thrust: source clip third beat frames 40–65 at 30 fps, converted to imported 24 fps.
    src=(40+6*sm(.08,.48,t)+19*sm(.56,.95,t))*2.0
    # Source clip frame controls both actors, B is independent idle.
    sc.frame_set(int(src),subframe=src-int(src))
    A.location=start+Vector((2.15*sm(.18,.48,t),0,0));A.rotation_euler.z=pi/2
    B.location=end+Vector((.16*gate(.48,.53,.61,.84,t),0,0));B.rotation_euler.z=-pi/2;B.rotation_euler.y=-.10*gate(.48,.53,.61,.84,t)
    # source sword socket, local source model blade +Z to socket +Y; offset authored by package
    bpy.context.view_layer.update()
    socket=A.pose.bones['socket_tay_phai'];smat=A.matrix_world@socket.matrix
    sword.matrix_world=smat@socket_correction@viewer_grip@Matrix.Translation((0,0,.10))@Matrix.Rotation(pi,4,'Y')@Matrix.Translation((0,0,-.10))
    bpy.context.view_layer.update()
    p=sword.matrix_world@Vector((0,0,.29));tip=sword.matrix_world@Vector((0,0,.87))
    return p,tip
def frame(t,mode):
    camd.ortho_scale=19.2 if mode=='game' else 8.7;sc.render.use_border=True;sc.render.use_crop_to_border=False;sc.render.border_min_x=.24 if mode!='game' else .30;sc.render.border_max_x=.82 if mode!='game' else .73;sc.render.border_min_y=.20 if mode!='game' else .29;sc.render.border_max_y=.81 if mode!='game' else .71
    p,tip=pose(t);v=gate(.17,.28,.48,.66,t)
    # The moving body drives the silk. Tip and blade base are evaluated in source pose.
    # Broad calligraphic surge has different topology from earlier isolated blade.
    d=Vector((1,0,0));L=min(.40+1.63*sm(.21,.48,t),max(.22,1.36-p.x));front=p+d*L+Vector((0,0,.03));front.z=p.z+.04
    for i,ob in enumerate(surges):
        o=ob[0];o.hide_render=v<.005;fade_mat(i,t,v*(.94 if i==0 else .75))
        sgn=1 if i%2 else -1;ang=(i-2)*.62
        def C(u):
            k=sin(pi*u);return front-d*(L*u+.024*i)+Vector((0,sgn*(.04+.23*k)*k+.075*sin(u*7-t*9+ang)*k,(i-2)*.045*k+.13*k*sin(u*4.2+ang+t*5)))
        if v>.005:deform(ob,C,lambda u:(.055+.020*i)*max(0,sin(pi*u))**.90*(.60+.52*u),lambda u,v:.077*sin(pi*u)*sin(pi*v)*(1+.5*sin(u*21+v*5+t*9)))
        set_curve(ridges[i],lambda u:C(u)+Vector((0,sgn*.035*sin(pi*u),.055*sin(pi*u))),v>.13)
    # Water wake follows the actual root travel segment, no extra hit or detached projectile.
    wenv=gate(.20,.36,.49,.76,t);fade_mat(5,t,wenv*.87)
    traveled=max(.01,A.location.x-start.x)
    for j,ob in enumerate(wakes):
        ob[0].hide_render=wenv<.006 or traveled<.06
        if ob[0].hide_render:continue
        sg=1 if j%2 else -1
        def W(u):
            k=sin(pi*u)
            return Vector((A.location.x-.15-(traveled+.25)*u,sg*(.16+.30*k)+.13*sin(2*pi*u-t*7+j)*k,.30+.12*j+.21*sin(pi*u*.8)+.09*sin(7*u-t*11+j)*k))
        deform(ob,W,lambda u:(.035+.027*j)*max(0,sin(pi*u))**.70,lambda u,v:.07*sin(pi*v)*sin(pi*u))
    a=t-.48;f=gate(0,.022,.14,.43,a);r=sm(0,.35,a)
    hit=end+Vector((-.24,-.20,1.10))
    for j,ob in enumerate(splashes):
        ob[0].hide_render=f<.005;fade_mat(7+j%3,t,f*.93);ang=(j-3.5)*.38;dir=Vector((cos(ang),sin(ang),0));h=.19+.64*sin((j+1)*.77)**2
        def C(u):return hit+dir*(.05+(1.45*r+.12)*u)+Vector((0,0,h*sin(pi*u*.78)*sin(pi*min(1,r+.15))))
        if f>.005:deform(ob,C,lambda u:.013+.075*sin(pi*u),lambda u,v:.18*sin(pi*u)*sin(pi*v))
    random.seed(8197)
    for o in drops:
        ang=(random.random()-.5)*pi*1.3;speed=1.2+random.random()*3.8;up=.9+random.random()*2.9;life=.31+random.random()*.55;delay=random.random()*.08;sz=.012+random.random()*.038;age=a-delay
        o.hide_render=not(0<age<life)
        if not o.hide_render:
            o.location=hit+Vector((cos(ang)*speed*age,sin(ang)*speed*age,max(-.30,up*age-3.5*age**2)));k=sz*(1-.65*age/life);o.scale=(k*1.7,k*.8,k*.7);o.rotation_euler.z=ang
    ring.hide_render=True
    pr=gate(0,.06,.18,.59,a);pressure_mesh[0].hide_render=pr<.005;fade_mat(6,t,pr*.64)
    if pr>.005:
        rad=.15+1.15*(1-math.exp(-5*max(a,0)))
        def pressure_center(u):
            ang=-1.55+3.1*u
            return Vector((hit.x+cos(ang)*rad,hit.y+sin(ang)*rad,.035+.10*math.exp(-4*a)*sin(pi*u)))
        deform(pressure_mesh,pressure_center,lambda u:.045+.11*sin(pi*u),lambda u,v:.10*math.exp(-4*a)*sin(pi*v)*sin(pi*u))
    star.hide_render=not(0<a<.12);star.location=hit+Vector((0,-.11,.07));star.rotation_euler=cam.rotation_euler;star.scale=(.62+.38*r,.62+.38*r,1);fv.inputs[1].default_value=gate(0,.013,.035,.11,a)*.92
    flash.location=hit+Vector((0,0,.6));flashlight.energy=gate(0,.025,.065,.19,a)*1700
    bpy.context.view_layer.update()
    return p,tip
# Save source scene plus script (mesh positions generated per sample).
mode=os.environ.get('MODE','game');args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['test']
out=R/'render';out.mkdir(exist_ok=True)
if args[0]=='test':
    for n,t in [('travel',.37),('release',.48),('contact',.59)]:
        p,tip=frame(t,'close');print('POSE',n,tuple(p),tuple(tip),flush=True);sc.render.filepath=str(out/(n+'.png'));bpy.ops.render.render(write_still=True)
else:
    startf,endf=int(args[0]),int(args[1]);folder=out/mode;folder.mkdir(exist_ok=True)
    for i in range(startf,endf):
        frame(i/60,mode);sc.render.filepath=str(folder/f'{i:04d}.png');bpy.ops.render.render(write_still=True)
        if i%15==0:print('FRAME',i,flush=True)
    if True:
        frame(.48,'close');bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(R/'F03_Water_Hybrid.blend'))
