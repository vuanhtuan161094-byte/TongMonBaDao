import bpy,math,sys
from mathutils import Vector as V
from pathlib import Path
s=bpy.context.scene;cam=s.camera;r=bpy.data.objects['R11.Anatomy'];b=r.pose.bones;body=bpy.data.objects['R11.Body']
def camera(deg,center=(-.057,-.065,.802),scale=1.78,w=600,h=660,tilt=.035):
    a=math.radians(deg);u=V((math.sin(a),-math.cos(a),tilt)).normalized()
    cam.location=V(center)+u*8;cam.rotation_euler=(-u).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=scale
    s.render.resolution_x=w;s.render.resolution_y=h;return u
def draw(name):
    s.render.filepath=str(Path('frames',name+'.png').resolve());bpy.ops.render.render(write_still=True)
mode=sys.argv[-1]
if mode=='preview':
    for f,ang in [(1,0),(25,0),(54,34),(89,82),(190,0),(1,90),(1,180)]:
        s.frame_set(f);camera(ang);draw('p%d_%d'%(f,ang))
if mode=='film':
    for f in range(1,174):
        s.frame_set(f)
        for name,ang in [('a',0),('b',63)]:
            camera(ang,(-.057,-.086,.803),1.76,540,594)
            draw(name+str(f))
def emission(name,col):
    m=bpy.data.materials.new(name);m.use_nodes=True
    sh=m.node_tree.nodes.new('ShaderNodeEmission');sh.inputs[0].default_value=(*col,1);sh.inputs[1].default_value=2.5
    m.node_tree.links.new(sh.outputs[0],m.node_tree.nodes.get('Material Output').inputs[0]);return m
def overlay(u):
    line=emission('Axis',(.009,.075,.11));joint=emission('Centre',(1,.29,.017))
    for p in b:
        n=p.name
        if not p.bone.use_deform or n.endswith('Roll'):continue
        a=p.head+u*.8;d=p.tail-p.head
        small=any(c.isdigit() for c in n) and 'Hand' in n
        bpy.ops.mesh.primitive_cylinder_add(vertices=10,radius=.00145 if small else .0035,depth=d.length,location=a+d*.5)
        o=bpy.context.object;o.rotation_euler=d.to_track_quat('Z','Y').to_euler();o.data.materials.append(line)
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.003 if small else .010,location=a+u*.28)
        bpy.context.object.data.materials.append(joint)
if mode=='board':
    s.cycles.samples=7
    for name,angle in [('front',0),('left',90),('back',180),('right',-90)]:
        s.frame_set(1);camera(angle,scale=1.77,w=470,h=780,tilt=0);draw(name)
    for f in [1,25,54,89,119,146,190]:
        s.frame_set(f);camera(12 if f==54 else 0,scale=1.78,w=700,h=780);draw('key'+str(f))
    s.frame_set(1);u=camera(0,scale=1.77,w=534,h=860,tilt=0);overlay(u);draw('joints')
if mode=='compare':
    s.frame_set(190);body.hide_render=True;s.cycles.samples=12
    with bpy.data.libraries.load(str(Path('../R8-Fit.blend').resolve()),link=False) as (src,dst):
        dst.objects=['DrawCall_0979','DrawCall_0993','DrawCall_0908','DrawCall_0914']
    for o in dst.objects:
        o.modifiers.clear();o.parent=None;o.animation_data_clear();s.collection.objects.link(o)
    bpy.context.view_layer.update()
    def dots(u):
        cr=emission('Previous',(1,.021,.015))
        for pos in [(-.18,-.041,1.242),(.079,-.055,1.241)]:
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.008,location=V(pos)+u*1.14)
            bpy.context.object.data.materials.append(cr)
    for i,ang in enumerate([0,-59]):
        before=set(s.objects)
        u=camera(ang,center=(-.057,-.058,1.226),scale=.77,w=608,h=558,tilt=0)
        overlay(u);dots(u);draw('align'+str(i))
        for o in set(s.objects)-before:bpy.data.objects.remove(o,do_unlink=True)
    u=camera(0,scale=1.78,w=534,h=860,tilt=0);overlay(u);draw('r4')
if mode=='limbs':
    for name in ['R4.R_arm','R4.L_arm','R4.R_leg','R4.L_leg']:
        o=bpy.data.objects[name];o.hide_render=False;o.hide_set(False)
    body.hide_render=True
    for f in [190,25,54,89]:
        s.frame_set(f);u=camera(20 if f==54 else 0,scale=1.73,w=600,h=640,tilt=0)
        before=set(s.objects);overlay(u);draw('limbs'+str(f))
        for o in set(s.objects)-before:bpy.data.objects.remove(o,do_unlink=True)
if mode=='detail':
    s.cycles.samples=4
    for f in range(1,74):
        s.frame_set(f)
        if f<=36:
            camera(-24,(-.057,-.074,1.246),.84,842,500,tilt=.09)
        else:
            camera(-29,(-.057,-.195,1.066),.99,842,500,tilt=.32)
        draw('joint'+str(f))
    for f in range(74,134):
        s.frame_set(f)
        camera(53,(-.057,-.14,.48),1.63,842,500,tilt=.07)
        draw('joint'+str(f))
