import bpy, math, json, sys
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
R=Path(__file__).parent
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=4;s.cycles.use_denoising=False
s.cycles.transparent_max_bounces=24;s.render.resolution_x=1200;s.render.resolution_y=900;s.render.resolution_percentage=100
s.render.fps=24;s.frame_start=1;s.frame_end=48;s.render.image_settings.file_format='PNG'
s.view_settings.view_transform='Standard';s.render.film_transparent=False;s.world.color=(.015,.018,.026)
img=bpy.data.images.load(str(R/'assets'/'reuse_atlas.png'));img.pack()
rects={a['id']:a['rect'] for a in json.loads((R/'reuse_manifest.json').read_text())}
W,H=img.size
centers=[(-4.5,3),(-1.5,3),(1.5,3),(4.5,3),(-4.5,0),(-1.5,0),(1.5,0),(4.5,0),(-4.5,-3),(-1.5,-3),(1.5,-3),(4.5,-3)]
names=['ribbon','core','mote','outer','inner','contact','fracture','water','fire','slash','water_hit','fire_hit']
def material(name):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;n.clear();l=m.node_tree.links
 tex=n.new('ShaderNodeTexImage');tex.image=img;tex.extension='CLIP'
 uv=n.new('ShaderNodeTexCoord');mapping=n.new('ShaderNodeMapping');l.new(uv.outputs['UV'],mapping.inputs[0]);l.new(mapping.outputs[0],tex.inputs['Vector'])
 em=n.new('ShaderNodeEmission');l.new(tex.outputs['Color'],em.inputs[0]);em.inputs[1].default_value=1.12
 tr=n.new('ShaderNodeBsdfTransparent');mix=n.new('ShaderNodeMixShader');mult=n.new('ShaderNodeMath');mult.operation='MULTIPLY';mult.inputs[1].default_value=1
 l.new(tex.outputs['Alpha'],mult.inputs[0]);l.new(mult.outputs[0],mix.inputs[0]);l.new(tr.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2]);o=n.new('ShaderNodeOutputMaterial');l.new(mix.outputs[0],o.inputs[0])
 return m,mult.inputs[1]
def mesh_obj(name,cell,center,width,height,segments=1):
 x,y,w,h=rects[cell];u0=x/W;u1=(x+w)/W;v0=1-(y+h)/H;v1=1-y/H
 verts=[];faces=[]
 for i in range(segments+1):
  u=i/segments;verts.extend([((u-.5)*width,-height/2,0),((u-.5)*width,height/2,0)])
 for i in range(segments):faces.append((i*2,(i+1)*2,(i+1)*2+1,i*2+1))
 me=bpy.data.meshes.new(name+'_mesh');me.from_pydata(verts,[],faces);me.update();uv=me.uv_layers.new(name='AtlasUV')
 for p in me.polygons:
  for li in p.loop_indices:
   vi=me.loops[li].vertex_index;uv.data[li].uv=(u0+(u1-u0)*(vi//2/segments),v0+(v1-v0)*(vi%2))
 ob=bpy.data.objects.new(name,me);s.collection.objects.link(ob);ob.location=(*center,1.0);m,alpha=material(name+'_mat');me.materials.append(m)
 ob['atlas_cell']=cell;return ob,alpha
def alpha_anim(a,frames):
 for f,v in frames:a.default_value=v;a.keyframe_insert(data_path='default_value',frame=f)
def pulse(ob,a,frames):
 for f,k in frames:ob.scale=(k,k,k);ob.keyframe_insert(data_path='scale',frame=f)
 alpha_anim(a,[(f,min(1,k*2)) for f,k in frames])
def deform(ob,phase_amp):
 base=ob.shape_key_add(name='Basis')
 for j in range(4):
  k=ob.shape_key_add(name=f'Wave_{j}')
  for v in k.data:
   x=v.co.x;v.co.y+=sin(x*3+j*pi/2)*phase_amp*(1-min(abs(x)/1.35,.98))
  for f in range(1,49):
   k.value=max(0.,cos((f-1)/48*2*pi-j*pi/2));k.keyframe_insert(data_path='value',frame=f)
# independent modules, mesh ribbon deformation, emitter-like particle instances, ring rotation, impact scale and fade.
for i,n in enumerate(names):
 c=centers[i];x,y,w,h=rects[n];aspect=w/h
 if n=='mote':
  for j in range(18):
   ob,a=mesh_obj(f'Mote_{j:02d}',n,c,.16,.16)
   for f in range(1,49,3):
    u=((f-1)/48+j/18)%1;theta=u*2*pi+j*.65;rad=1.07*(1-u)+.10
    ob.location=(c[0]+rad*cos(theta),c[1]+rad*sin(theta),1+j*.002);ob.scale=(.65+.6*sin(pi*u),)*3
    ob.keyframe_insert(data_path='location',frame=f);ob.keyframe_insert(data_path='scale',frame=f)
    a.default_value=sin(pi*u);a.keyframe_insert(data_path='default_value',frame=f)
 elif n in ['ribbon','water','fire','slash']:
  ww=2.65;hh=min(2.3,ww/aspect)
  ob,a=mesh_obj(n,n,c,ww,hh,24);deform(ob,.22 if n!='slash' else .11)
  alpha_anim(a,[(1,.1),(9,.95),(36,.85),(48,.04)])
  for f,r in [(1,-.25),(13,.08),(29,-.09),(48,.18)]:ob.rotation_euler.z=r;ob.keyframe_insert(data_path='rotation_euler',frame=f)
 elif n=='core':
  for j in range(3):
   ob,a=mesh_obj(f'core_{j}',n,c,1.45,max(.045,1.45/aspect))
   start=2+j*14
   for f,l,k in [(1,-1.2,0),(start,-1.1,0),(start+3,-.6,1),(start+7,.7,1),(start+10,1.18,0),(48,1.18,0)]:ob.location=(c[0]+l,c[1],1+j*.01);ob.keyframe_insert(data_path='location',frame=f);a.default_value=k;a.keyframe_insert(data_path='default_value',frame=f)
 elif n in ['outer','inner']:
  ww=min(2.48,2.48*aspect);ob,a=mesh_obj(n,n,c,ww,ww/aspect)
  pulse(ob,a,[(1,.01),(12,.93),(35,1),(48,.05)])
  for f,r in [(1,0),(48,1.2 if n=='outer' else -2.0)]:ob.rotation_euler.z=r;ob.keyframe_insert(data_path='rotation_euler',frame=f)
 else:
  ww=min(2.45,2.45*aspect);ob,a=mesh_obj(n,n,c,ww,ww/aspect)
  pulse(ob,a,[(1,.01),(9,.30),(13,1),(25,1.08),(48,.01)])
  alpha_anim(a,[(1,0),(8,0),(12,1),(20,.75),(37,0),(48,0)])
camdat=bpy.data.cameras.new('ReviewCamera');cam=bpy.data.objects.new('ReviewCamera',camdat);s.collection.objects.link(cam);cam.location=(0,0,25);camdat.type='ORTHO';camdat.ortho_scale=12;s.camera=cam
s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.025,.04,.07,1)
s.world.node_tree.nodes['Background'].inputs[1].default_value=1.0
s.frame_set(16);bpy.ops.wm.save_as_mainfile(filepath=str(R/'Module_Review.blend'))
s.render.filepath=str(R/'frames'/'frame_');(R/'frames').mkdir(exist_ok=True)
bpy.ops.render.render(animation=True)
