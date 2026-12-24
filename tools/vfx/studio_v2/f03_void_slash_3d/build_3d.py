
from pathlib import Path
import math,json,bpy
from mathutils import Vector
R=Path(__file__).parent
sc=bpy.context.scene
D=json.loads((R/'geometry.json').read_text())
def env_keys(socket,vals):
    for frame,val in vals:
        socket.default_value=val;socket.keyframe_insert('default_value',frame=frame)
def curl(u):
    return .82*math.sin(math.pi*u)*math.sin(1.9*math.pi*u-.55)
depth={'body':.16,'core':.37,'inner_tear':-.36,'outer_tear':-.14,'lower_split':.10,'outer_seam':.46,'inner_seam':.42,'inner_split':-.52}
# Bend all original hero surfaces through a common non-planar spatial path.
# Keep their XY silhouettes and UV, alter actual vertex/shape-key coordinates.
for sp in D['strips']:
    name=sp['name'];ob=bpy.data.objects[name];nu=len(sp['centers'])-1;nv=24
    blocks=ob.data.shape_keys.key_blocks if ob.data.shape_keys else [ob.data]
    for block in blocks:
        for i,p in enumerate(block.data if hasattr(block,'data') else block.vertices):
            u=(i//(nv+1))/nu;v=(i%(nv+1))/nv
            taper=math.sin(math.pi*u)**.7
            z=curl(u)+depth[name]*taper+(.72 if name=='body' else .48)*math.sin(math.pi*v)*taper
            # Preserve previous shape-key displacement difference.
            p.co.z+=z
    ob.data.update()
# Actual sealed tube cross-section, not a flat camera-facing ribbon.
# The tube follows the same authored stroke; envelope is tapered and bent in XYZ.
def tube(name,sp,radius,thickness,zoff):
    verts=[];faces=[];uvs=[];n=len(sp['centers']);sides=20
    for i,(c,norm) in enumerate(zip(sp['centers'],sp['normals'])):
        u=i/(n-1);t=max(.008,math.sin(math.pi*u)**.64)
        width=radius*t*(.79+.21*math.sin(5*u+1)**2)
        for j in range(sides):
            a=2*math.pi*j/sides
            # Elliptical closed cross-section with asymmetric twist.
            off=width*math.cos(a+.42*math.sin(5*u))
            x=(c[0]+norm[0]*off*100-400)/100
            y=(400-c[1]-norm[1]*off*100)/100
            z=curl(u)+zoff*t+thickness*t*math.sin(a)
            verts.append((x,y,z));uvs.append((u,j/sides))
    for i in range(n-1):
        for j in range(sides):
            a=i*sides+j;b=i*sides+(j+1)%sides
            faces.append((a,b,b+sides,a+sides))
    faces.append(tuple(range(sides-1,-1,-1)))
    faces.append(tuple((n-1)*sides+j for j in range(sides)))
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update()
    uv=mesh.uv_layers.new(name='Arc / azimuth')
    for p in mesh.polygons:
        for li in p.loop_indices:uv.data[li].uv=uvs[mesh.loops[li].vertex_index]
    ob=bpy.data.objects.new(name,mesh);sc.collection.objects.link(ob)
    for p in mesh.polygons:p.use_smooth=True
    return ob
core=next(s for s in D['strips'] if s['name']=='core')
# Spatial shader controls: longitudinal reveal and advected 3D noise.
def spatial_mat(name,volume=False):
    m=bpy.data.materials.new(name);m.use_nodes=True
    n=m.node_tree.nodes;n.clear();l=m.node_tree.links
    out=n.new('ShaderNodeOutputMaterial')
    uv=n.new('ShaderNodeTexCoord')
    sep=n.new('ShaderNodeSeparateXYZ');l.new(uv.outputs['UV'],sep.inputs[0])
    head=n.new('ShaderNodeMapRange');tail=n.new('ShaderNodeMapRange')
    for a in (head,tail):
        a.clamp=True;a.interpolation_type='SMOOTHERSTEP';l.new(sep.outputs['X'],a.inputs['Value'])
    head.inputs['To Min'].default_value=1;head.inputs['To Max'].default_value=0
    tail.inputs['To Min'].default_value=0;tail.inputs['To Max'].default_value=1
    for fr,h,t in [(1,-.15,-.3),(8,.26,-.25),(15,1.16,-.22),(25,1.18,-.12),(36,1.18,.26),(49,1.2,.84),(60,1.2,1.22)]:
        for node,val in [(head,h),(tail,t)]:
            for k,d in [('From Min',-.14),('From Max',.065)]:
                node.inputs[k].default_value=val+d;node.inputs[k].keyframe_insert('default_value',frame=fr)
    gate=n.new('ShaderNodeMath');gate.operation='MULTIPLY';l.new(head.outputs['Result'],gate.inputs[0]);l.new(tail.outputs['Result'],gate.inputs[1])
    noise=n.new('ShaderNodeTexNoise');noise.noise_dimensions='4D';noise.inputs['Scale'].default_value=7.4;noise.inputs['Detail'].default_value=2.0
    l.new(uv.outputs['Generated'],noise.inputs['Vector'])
    env_keys(noise.inputs['W'],[(1,0),(60,2.8)])
    ramp=n.new('ShaderNodeValToRGB');l.new(noise.outputs['Fac'],ramp.inputs[0])
    ramp.color_ramp.elements[0].position=.28;ramp.color_ramp.elements[0].color=(.003,.025,.10,1)
    ramp.color_ramp.elements[1].position=.73;ramp.color_ramp.elements[1].color=(.22,1.05,1.65,1)
    power=n.new('ShaderNodeMath');power.operation='MULTIPLY';l.new(gate.outputs[0],power.inputs[0])
    env_keys(power.inputs[1],[(1,0),(12,.85),(23,1),(35,.55),(50,.12),(60,0)])
    if volume:
        # Volume emission and density use generated 3D coordinates, not surface UV.
        # Reveal gate for volume is approximated by a global envelope to avoid
        # undefined UV at interior shading points.
        v=n.new('ShaderNodeVolumePrincipled')
        l.new(ramp.outputs['Color'],v.inputs['Color'])
        l.new(ramp.outputs['Color'],v.inputs['Emission Color'])
        den=n.new('ShaderNodeMath');den.operation='MULTIPLY';l.new(noise.outputs['Fac'],den.inputs[0])
        env_keys(den.inputs[1],[(1,0),(8,0),(15,.28),(23,.34),(32,.20),(47,0),(60,0)])
        l.new(den.outputs[0],v.inputs['Density'])
        env_keys(v.inputs['Emission Strength'],[(1,0),(9,0),(16,.38),(23,.44),(33,.24),(48,0),(60,0)])
        l.new(v.outputs['Volume'],out.inputs['Volume'])
    else:
        trans=n.new('ShaderNodeBsdfTransparent')
        em=n.new('ShaderNodeEmission');l.new(ramp.outputs['Color'],em.inputs['Color']);em.inputs['Strength'].default_value=1.5
        fres=n.new('ShaderNodeLayerWeight');fres.inputs['Blend'].default_value=.45
        mul=n.new('ShaderNodeMath');mul.operation='MULTIPLY';l.new(fres.outputs['Fresnel'],mul.inputs[0]);l.new(power.outputs[0],mul.inputs[1])
        k=n.new('ShaderNodeMath');k.operation='MULTIPLY';k.inputs[1].default_value=.65;l.new(mul.outputs[0],k.inputs[0])
        mix=n.new('ShaderNodeMixShader');l.new(k.outputs[0],mix.inputs[0]);l.new(trans.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],out.inputs['Surface'])
    return m
tube('3D | condensed qi spine',core,.115,.44,.29).data.materials.append(spatial_mat('3D | optical spine'))
tube('3D | genuine emissive volume',core,.30,.63,.15).data.materials.append(spatial_mat('3D | turbulent inner volume',True))
# Additional rear spatial crest (same accepted pigment, reverse depth, independently curled).
src=bpy.data.objects['outer_tear'];rear=src.copy();rear.data=src.data.copy();sc.collection.objects.link(rear);rear.name='3D | rear torn membrane'
for block in rear.data.shape_keys.key_blocks:
    for i,p in enumerate(block.data):
        u=(i//25)/160;v=(i%25)/24
        p.co.z=curl(u)-.64*math.sin(math.pi*u)-.48*math.sin(math.pi*v)*math.sin(math.pi*u)+.18*p.co.z
        p.co.x+=.12*math.sin(math.pi*u)*math.sin(6*u)
# Move original detached pieces into a genuine spatial cloud, preserve timing.
for i,ob in enumerate([o for o in bpy.data.objects if o.name.startswith('Detached rift shard')]):
    act=ob.animation_data.action if ob.animation_data else None
    for frame in (1,19,36,60):
        sc.frame_set(frame);ob.location.z+=(-1 if i%2 else 1)*(.45+i*.09)*(1+.014*frame)
        ob.rotation_euler.x=.38*math.sin(i*1.6)+frame*.012
        ob.rotation_euler.y=.55*math.cos(i*.8)+frame*.008
        ob.keyframe_insert('location',frame=frame);ob.keyframe_insert('rotation_euler',frame=frame)
# Actual stage and local light, not composited backdrop. Camera can orbit the XYZ model.
sc.world=bpy.data.worlds.new('3D stage');sc.world.use_nodes=True
sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.022,.034,.060,1)
sc.world.node_tree.nodes['Background'].inputs[1].default_value=.35
floor=bpy.data.materials.new('Stage / charcoal stone');floor.use_nodes=True
bs=floor.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(.035,.049,.072,1);bs.inputs['Roughness'].default_value=.78
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,-3.52,0),rotation=(math.pi/2,0,0))
ob=bpy.context.object;ob.name='3D stage floor';ob.data.materials.append(floor)
def light(name,pos,color,power,size):
    bpy.ops.object.light_add(type='AREA',location=pos);o=bpy.context.object;o.name=name
    o.data.color=color;o.data.energy=power;o.data.shape='DISK';o.data.size=size
    o.rotation_euler=(Vector((0,-2.2,0))-o.location).to_track_quat('-Z','Y').to_euler()
light('Soft cool key',(1,5,6),(.55,.76,1),480,7)
light('Neutral separation',(-5,1,-3),(.78,.88,1),350,5)
# True light from effect, timed to release.
bpy.ops.object.light_add(type='POINT',location=(2,-1.8,1))
o=bpy.context.object;o.name='Qi spill light';o.data.color=(.09,.5,1);o.data.shadow_soft_size=1.4
env_keys(o.data,[]) if False else None
for f,e in [(1,0),(9,8),(18,85),(25,110),(36,50),(52,0),(60,0)]:
    o.data.energy=e;o.data.keyframe_insert('energy',frame=f)
cam=sc.camera
cam.data.type='PERSP';cam.data.lens=48
def cam_pose(angle):
    a=math.radians(angle);cam.location=(12.8*math.sin(a),1.8,12.8*math.cos(a))
    cam.rotation_euler=(Vector((.15,-.10,0))-cam.location).to_track_quat('-Z','Y').to_euler()
# Keep stage behind the silhouette and preserve original front art as baseline.
sc.render.film_transparent=False
sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGB';sc.render.image_settings.color_depth='8'
sc.cycles.samples=10;sc.cycles.use_denoising=True;sc.cycles.volume_step_rate=1.8;sc.cycles.volume_preview_step_rate=2
sc.cycles.max_bounces=5;sc.cycles.volume_bounces=0;sc.cycles.transparent_max_bounces=16
sc.render.threads_mode='FIXED';sc.render.threads=4
# 3D camera motion actually keyed in the editable scene.
for fr,a in [(1,3),(15,12),(25,32),(38,53),(60,65)]:
    cam_pose(a);cam.keyframe_insert('location',frame=fr);cam.keyframe_insert('rotation_euler',frame=fr)
sc.frame_set(21)
bpy.ops.wm.save_as_mainfile(filepath=str(R/'VoidSlash_3D.blend'))
# Render two stills from real different cameras, holding exactly the same energy pose.
for name,a in [('front',4),('quarter',52),('side',78)]:
    sc.frame_set(21);cam_pose(a);sc.render.filepath=str(R/(name+'.png'));bpy.ops.render.render(write_still=True)
