
from pathlib import Path
import math,json,sys,bpy
from mathutils import Vector
R=Path(__file__).parent
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=16
sc.cycles.transparent_max_bounces=16
sc.cycles.max_bounces=6
sc.render.threads_mode='FIXED';sc.render.threads=4
sc.render.resolution_x=sc.render.resolution_y=640
sc.render.resolution_percentage=100
sc.render.fps=60;sc.frame_start=1;sc.frame_end=60
sc.render.film_transparent=True
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.render.image_settings.color_depth='16'
sc.view_settings.view_transform='Standard';sc.view_settings.look='None';sc.view_settings.exposure=0
data=json.loads((R/'geometry.json').read_text())
def material(name,delay):
    m=bpy.data.materials.new('Void / '+name);m.use_nodes=True
    ns=m.node_tree.nodes;ns.clear();l=m.node_tree.links
    out=ns.new('ShaderNodeOutputMaterial');out.location=(760,0)
    trans=ns.new('ShaderNodeBsdfTransparent');trans.location=(350,140)
    em=ns.new('ShaderNodeEmission');em.location=(350,-100)
    mix=ns.new('ShaderNodeMixShader');mix.location=(560,0)
    uv=ns.new('ShaderNodeTexCoord');uv.location=(-800,0)
    tex=ns.new('ShaderNodeTexImage');tex.location=(-560,-200)
    im=bpy.data.images.load(str(R/(name+'_uv.png')));im.colorspace_settings.name='Non-Color';im.alpha_mode='STRAIGHT';im.pack()
    tex.image=im;tex.extension='CLIP';l.new(uv.outputs['UV'],tex.inputs['Vector'])
    l.new(tex.outputs['Color'],em.inputs['Color'])
    em.inputs['Strength'].default_value=1.06 if name=='core' else 1.
    uvsep=ns.new('ShaderNodeSeparateXYZ');uvsep.location=(-550,100);l.new(uv.outputs['UV'],uvsep.inputs[0])
    head=ns.new('ShaderNodeMapRange');head.clamp=True;head.interpolation_type='SMOOTHERSTEP';head.location=(-320,260)
    tail=ns.new('ShaderNodeMapRange');tail.clamp=True;tail.interpolation_type='SMOOTHERSTEP';tail.location=(-320,40)
    for n in (head,tail):l.new(uvsep.outputs['X'],n.inputs['Value'])
    head.inputs['To Min'].default_value=1;head.inputs['To Max'].default_value=0
    tail.inputs['To Min'].default_value=0;tail.inputs['To Max'].default_value=1
    for fr,h,t in [(1,-.12,-.28),(7,.18,-.24),(15,1.14,-.2),(23,1.16,-.13),(34,1.18,.23),(46,1.18,.73),(60,1.2,1.15)]:
        for n,val in [(head,h),(tail,t)]:
            n.inputs['From Min'].default_value=val-.13;n.inputs['From Max'].default_value=val+.055
            n.inputs['From Min'].keyframe_insert('default_value',frame=fr+delay)
            n.inputs['From Max'].keyframe_insert('default_value',frame=fr+delay)
    mul=ns.new('ShaderNodeMath');mul.operation='MULTIPLY';l.new(head.outputs['Result'],mul.inputs[0]);l.new(tail.outputs['Result'],mul.inputs[1])
    a=ns.new('ShaderNodeMath');a.operation='MULTIPLY';l.new(mul.outputs[0],a.inputs[0]);l.new(tex.outputs['Alpha'],a.inputs[1])
    # Delay and erosion, not one uniform fade. Strength stays consistent at peak.
    fade=ns.new('ShaderNodeMath');fade.operation='MULTIPLY';l.new(a.outputs[0],fade.inputs[0])
    for fr,val in [(1,0),(10,1),(23,1),(38,.78),(53,.22),(60,0)]:
        fade.inputs[1].default_value=val;fade.inputs[1].keyframe_insert('default_value',frame=fr+delay)
    l.new(fade.outputs[0],mix.inputs[0]);l.new(trans.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],out.inputs['Surface'])
    return m
for j,sp in enumerate(data['strips']):
    name=sp['name'];nu=len(sp['centers'])-1;nv=24
    verts=[];uv=[];faces=[]
    for i,(c,n,wi,wo) in enumerate(zip(sp['centers'],sp['normals'],sp['inner'],sp['outer'])):
        u=i/nu
        for k in range(nv+1):
            v=2*k/nv-1;off=v*(wi if v<0 else wo)
            x=c[0]+n[0]*off;y=c[1]+n[1]*off
            zz=sp['z']+(.10 if name=='core' else .24)*math.sin(math.pi*k/nv)*math.sin(math.pi*u)+.07*math.sin(7*u+j)*v
            verts.append(((x-400)/100,(400-y)/100,zz));uv.append((u,k/nv))
    for i in range(nu):
        for k in range(nv):
            a=i*(nv+1)+k;faces.append((a,a+1,a+nv+2,a+nv+1))
    me=bpy.data.meshes.new('Rift topology / '+name);me.from_pydata(verts,[],faces);me.update()
    uvmap=me.uv_layers.new(name='Separate source UV')
    for po in me.polygons:
        for li in po.loop_indices:uvmap.data[li].uv=uv[me.loops[li].vertex_index]
    ob=bpy.data.objects.new(name,me);sc.collection.objects.link(ob)
    delay=0 if name=='core' else (1 if name=='body' else 3+(j%2))
    ob.data.materials.append(material(name,delay))
    ob.shape_key_add(name='Basis');sk=ob.shape_key_add(name='Spatial tear tension')
    for i,p in enumerate(sk.data):
        u=(i//(nv+1))/nu;v=(i%(nv+1))/nv
        x,y,z=p.co
        # At peak art exactly matches its authored geometry. Secondary sheets
        # independently recoil and shear along the path.
        a=.12*math.sin(math.pi*u)*math.sin(2.6*u+j)
        p.co=(x+a*(1 if name!='core' else .3),y-.17*math.sin(math.pi*u)*(v-.25),z+.26*math.sin(math.pi*u)*math.sin(math.pi*v))
    for fr,k in [(1,-1),(10,-.55),(20,0),(27,.23),(42,1),(60,1.4)]:
        sk.value=k;sk.keyframe_insert('value',frame=fr+delay)
# Fractured slivers and glints, independent geometry and ballistic decay.
for i,s in enumerate(data['shards']):
    points=list(zip(s[::2],s[1::2]));cx=sum(p[0] for p in points)/3;cy=sum(p[1] for p in points)/3
    verts=[((x-cx)/100,(cy-y)/100,0) for x,y in points]
    me=bpy.data.meshes.new('Rift shard');me.from_pydata(verts,[],[(0,1,2)]);me.update()
    ob=bpy.data.objects.new('Detached rift shard %02d'%i,me);sc.collection.objects.link(ob)
    m=bpy.data.materials.new('Shard emission %02d'%i);m.use_nodes=True
    ns=m.node_tree.nodes;ns.clear();l=m.node_tree.links
    out=ns.new('ShaderNodeOutputMaterial');tr=ns.new('ShaderNodeBsdfTransparent');em=ns.new('ShaderNodeEmission');mix=ns.new('ShaderNodeMixShader')
    em.inputs['Color'].default_value=(.09,.41,1,1);em.inputs['Strength'].default_value=.9
    l.new(tr.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],out.inputs[0])
    ob.data.materials.append(m)
    off=i%5
    for fr,a in [(1,0),(12+off,0),(18+off,.64),(27+off,.45),(49+off,0)]:
        mix.inputs[0].default_value=a;mix.inputs[0].keyframe_insert('default_value',frame=fr)
    x=(cx-400)/100;y=(400-cy)/100
    for fr,k in [(1,0),(19,0),(36,.16),(60,.43)]:
        ob.location=(x*(1+k),y*(1+k),.4+k*.4)
        ob.rotation_euler.z=k*.4*(1 if i%2 else -1)
        ob.keyframe_insert('location',frame=fr);ob.keyframe_insert('rotation_euler',frame=fr)
bpy.ops.object.camera_add(location=(0,0,12))
cam=bpy.context.object;cam.rotation_euler=(0,0,0);cam.data.type='ORTHO';cam.data.ortho_scale=8
sc.camera=cam
sc.frame_set(21)
sc.render.filepath=str(R/'peak.png')
bpy.ops.wm.save_as_mainfile(filepath=str(R/'VoidSlash_Master.blend'))
bpy.ops.render.render(write_still=True)
