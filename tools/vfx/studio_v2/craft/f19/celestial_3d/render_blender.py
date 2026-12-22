"""Blender author/render candidate, using identical original geometry as local GLB.
Run blender -b -t 4 --python-exit-code 1 --python render_blender.py -- OUTPUT
"""
import bpy, math, sys, json
from pathlib import Path
from mathutils import Vector
sys.path.insert(0,str(Path(__file__).resolve().parent))
from celestial_geometry import build,MATERIALS
out=Path(sys.argv[sys.argv.index('--')+1]).resolve();out.mkdir(parents=True,exist_ok=True)

def setup():
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=48;sc.cycles.use_denoising=False
    sc.render.resolution_x=800;sc.render.resolution_y=1000;sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.film_transparent=False
    sc.world.use_nodes=True; bg=sc.world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.065,.085,.12,1);bg.inputs[1].default_value=.35
    sc.view_settings.view_transform='AgX'
    mats={}
    for name,(rgba,metal,rough) in MATERIALS.items():
        m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=rgba;n=m.node_tree.nodes;p=n.get('Principled BSDF')
        p.inputs['Base Color'].default_value=(*rgba[:3],1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
        if name=='glass':p.inputs['Transmission Weight'].default_value=.84;p.inputs['IOR'].default_value=1.38;p.inputs['Alpha'].default_value=.68
        if name=='core':p.inputs['Transmission Weight'].default_value=.25;p.inputs['Emission Color'].default_value=(.22,.62,.94,1);p.inputs['Emission Strength'].default_value=.40
        if name=='silk':p.inputs['Alpha'].default_value=.78
        mats[name]=m
    return sc,mats

def light(name,loc,power,color,size):
    d=bpy.data.lights.new(name,'AREA');d.energy=power;d.color=color;d.shape='DISK';d.size=size;o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector((0,0,2.3))-o.location).to_track_quat('-Z','Y').to_euler()

def camera(sc,loc,center,scale):
    d=bpy.data.cameras.new('MasterReview');d.type='ORTHO';d.ortho_scale=scale;o=bpy.data.objects.new('MasterReview',d);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(center)-o.location).to_track_quat('-Z','Y').to_euler();sc.camera=o;return o

receipt={}
for kind in ('sword','case'):
    sc,mats=setup();obs=[]
    for p in build(kind):
        me=bpy.data.meshes.new(p['name']);me.from_pydata(p['vertices'],[],p['faces']);me.update();o=bpy.data.objects.new(p['name'],me);sc.collection.objects.link(o);o.data.materials.append(mats[p['material']]);obs.append(o)
        if any(x in p['name'] for x in ('scroll','curl','wrap','rim','chain','inlay','Edge','halo')):
            for poly in me.polygons:poly.use_smooth=True
    light('Cool key',(-4,-5,6),750,(.83,.91,1),4);light('Gold rim',(4,3,4),1000,(1,.83,.56),3);light('Soft fill',(3,-3,1),420,(.65,.80,1),3)
    cam=camera(sc,(0,-10,2.4),(0,0,2.35),5.5)
    sc.render.filepath=str(out/(kind+'_front.png'));bpy.ops.render.render(write_still=True)
    cam.location=(4,-9,3.5);cam.rotation_euler=(Vector((0,0,2.35))-cam.location).to_track_quat('-Z','Y').to_euler();sc.render.filepath=str(out/(kind+'_threequarter.png'));bpy.ops.render.render(write_still=True)
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs:o.select_set(True)
    bpy.context.view_layer.objects.active=obs[0]
    bpy.ops.export_scene.gltf(filepath=str(out/(kind+'_blender.glb')),export_format='GLB',use_selection=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(kind+'_master.blend')))
    receipt[kind]={'mesh_objects':len(obs),'vertices':sum(len(o.data.vertices) for o in obs),'faces':sum(len(o.data.polygons) for o in obs)}
(out/'receipt.json').write_text(json.dumps({'status':'RENDERED_PENDING_OWNER_VISUAL','blender':bpy.app.version_string,'master_approved':False,'geometry':receipt,'reference':'owner approved concept, independently authored mesh','scope':'isolated candidate only; no gameplay'},indent=2))
