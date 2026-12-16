import bpy, math, json, sys
from pathlib import Path
root=Path(__file__).resolve().parent
source=Path(sys.argv[sys.argv.index('--')+1]) if '--' in sys.argv else root/'source'
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=6;s.cycles.use_denoising=False;s.cycles.transparent_max_bounces=16
s.render.resolution_x=1200;s.render.resolution_y=720;s.render.resolution_percentage=100;s.render.fps=24;s.frame_start=1;s.frame_end=48
s.view_settings.view_transform='Standard';s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.012,.023,.045,1)
names=json.loads((source/'manifest.json').read_text())['layers']
def anim(socket,values):
 for f,v in values:socket.default_value=v;socket.keyframe_insert(data_path='default_value',frame=f)
def module(i,info):
 name=info['id'];x=(i%3-1)*4;y=(.5-i//3)*3.6
 verts=[];faces=[]
 for k in range(33):
  u=k/32;verts.extend([((u-.5)*3.75,-1.25,0),((u-.5)*3.75,1.25,0)])
 for k in range(32):faces.append((k*2,(k+1)*2,(k+1)*2+1,k*2+1))
 me=bpy.data.meshes.new(name+'_ribbon');me.from_pydata(verts,[],faces);me.update();uv=me.uv_layers.new()
 for p in me.polygons:
  for li in p.loop_indices:
   v=me.loops[li].vertex_index;uv.data[li].uv=(v//2/32,v%2)
 ob=bpy.data.objects.new(name+' '+info['name'],me);s.collection.objects.link(ob);ob.location=(x,y,1)
 mat=bpy.data.materials.new(name+' dynamic material');mat.use_nodes=True;me.materials.append(mat);n=mat.node_tree.nodes;n.clear();l=mat.node_tree.links
 coord=n.new('ShaderNodeTexCoord').outputs['UV']
 def node(op,a,b):
  k=n.new('ShaderNodeVectorMath');k.operation=op
  for j,v in enumerate((a,b)):
   if isinstance(v,bpy.types.NodeSocket):l.new(v,k.inputs[j])
   else:k.inputs[j].default_value=v
  return k.outputs['Vector']
 def tex(file,vector,repeat=False):
  t=n.new('ShaderNodeTexImage');t.image=bpy.data.images.load(str(source/name/'Texture'/file));t.image.pack();t.extension='REPEAT' if repeat else 'CLIP';l.new(vector,t.inputs['Vector']);return t
 def pan(speed):
  m=n.new('ShaderNodeMapping');l.new(coord,m.inputs['Vector']);anim(m.inputs['Location'],[(1,(0,0,0)),(48,(speed[0]*1.3,speed[1]*1.3,0))]);return m.outputs[0]
 current=tex('Current.png',pan(info['panner1']),True)
 delta=node('MULTIPLY',node('SUBTRACT',current.outputs['Color'],(.5,.5,.5)),(*info['distortion'],0))
 warped=node('ADD',coord,delta)
 base=tex('Jade.png',warped)
 silk=tex('Silk.png',pan(info['panner2']),True)
 veil=tex('Veil.png',warped)
 def calc(op,a,b):
  k=n.new('ShaderNodeMath');k.operation=op
  for j,v in enumerate((a,b)):
   if isinstance(v,bpy.types.NodeSocket):l.new(v,k.inputs[j])
   else:k.inputs[j].default_value=v
  return k.outputs[0]
 flow=calc('ADD',.65,calc('MULTIPLY',silk.outputs['Color'],.7))
 alpha=calc('MULTIPLY',base.outputs['Alpha'],calc('ADD',.55,calc('MULTIPLY',veil.outputs['Color'],.45)))
 fade=n.new('ShaderNodeValue');anim(fade.outputs[0],[(1,0),(6,.8),(15,1),(30,.92),(40,.55),(48,0)])
 alpha=calc('MULTIPLY',alpha,fade.outputs[0])
 em=n.new('ShaderNodeEmission');l.new(base.outputs['Color'],em.inputs[0]);l.new(flow,em.inputs[1]);tr=n.new('ShaderNodeBsdfTransparent');mix=n.new('ShaderNodeMixShader');l.new(alpha,mix.inputs[0]);l.new(tr.outputs[0],mix.inputs[1]);l.new(em.outputs[0],mix.inputs[2]);out=n.new('ShaderNodeOutputMaterial');l.new(mix.outputs[0],out.inputs[0])
 ob.shape_key_add(name='Basis')
 for j in range(4):
  key=ob.shape_key_add(name='Flow '+str(j));amplitude=[.025,.035,.085,.12,.11,.06][i]
  for v in key.data:v.co.y+=math.sin(v.co.x*2+j*math.pi/2)*amplitude*max(0,1-abs(v.co.x)/1.9)
  for f in range(1,49,2):key.value=max(0,math.cos((f-1)/48*math.tau-j*math.pi/2));key.keyframe_insert(data_path='value',frame=f)
for i,n in enumerate(names):module(i,n)
camdat=bpy.data.cameras.new('ReviewCamera');cam=bpy.data.objects.new('ReviewCamera',camdat);s.collection.objects.link(cam);cam.location=(0,0,25);camdat.type='ORTHO';camdat.ortho_scale=12;s.camera=cam
s.frame_set(15);bpy.ops.wm.save_as_mainfile(filepath=str(root/'E01_R2_Module_Master.blend'))
(root/'frames').mkdir(exist_ok=True);s.render.filepath=str(root/'frames'/'frame_');bpy.ops.render.render(animation=True)
