
import bpy,math,json
from pathlib import Path
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view
R=Path(__file__).parent
sc=bpy.context.scene
a=next(o for o in bpy.data.objects if o.type=='ARMATURE')
actor=next(o for o in bpy.data.objects if o.type=='MESH')
act=bpy.data.actions['male_sword_combo'];a.animation_data_clear();a.animation_data_create();a.animation_data.action=act;a.animation_data.action_slot=act.slots[0]
sc.render.engine='BLENDER_WORKBENCH'
sc.display.shading.light='STUDIO';sc.display.shading.studiolight_rotate_z=.4
sc.display.shading.color_type='TEXTURE';sc.display.shading.show_shadows=True
sc.display.shading.show_cavity=True;sc.display.shading.cavity_type='BOTH'
sc.display.shading.show_specular_highlight=True
sc.display.shading.show_object_outline=False
sc.display.render_aa='8'
sc.render.resolution_x=1280;sc.render.resolution_y=720;sc.render.resolution_percentage=100
sc.render.film_transparent=True
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
sc.render.fps=60
sc.view_settings.view_transform='Standard'
# Missing original texture is not replaced with purported production artwork.
albedo=bpy.data.images.load(str(R/'actor_albedo.png'));albedo.pack()
for m in actor.data.materials:
    m.use_nodes=True
    nodes=m.node_tree.nodes
    tex=next((n for n in nodes if n.type=='TEX_IMAGE'),None)
    if tex is None:tex=nodes.new('ShaderNodeTexImage')
    tex.image=albedo;nodes.active=tex
    bs=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
    m.node_tree.links.new(tex.outputs['Color'],bs.inputs['Base Color'])

bpy.ops.import_scene.gltf(filepath=str(R/'silver_sword.glb'))
weapon=next(o for o in bpy.context.selected_objects if o.type=='EMPTY' and o.name=='Kiem')
for o in weapon.children:
    if o.type=='MESH':
        for m in o.data.materials:
            m.diffuse_color=(.70,.80,.86,1) if 'Luoi' in o.name else (.24,.30,.35,1)
# Local blade +Z -> socket +X, offset to actual hilt grip. 
rot=Matrix.Rotation(math.pi/2,4,'Y')
def pose(f):
    sc.frame_set(int(f),subframe=f-int(f));bpy.context.view_layer.update()
    weapon.matrix_world=a.matrix_world@a.pose.bones['socket_tay_phai'].matrix@rot@Matrix.Translation((0,0,-.10))
    bpy.context.view_layer.update()
    return weapon.matrix_world@Vector((0,0,.87)),weapon.matrix_world@Vector((0,0,.28))
# Physical visual target from a frozen pose of same available mannequin.
pose(18)
hit,_=pose(18)
idle=bpy.data.actions['male_combat_idle_sword'];a.animation_data.action=idle;a.animation_data.action_slot=idle.slots[0]
pose(1)
dg=bpy.context.evaluated_depsgraph_get();e=actor.evaluated_get(dg)
mesh=bpy.data.meshes.new_from_object(e,depsgraph=dg)
target=bpy.data.objects.new('Review target proxy',mesh);sc.collection.objects.link(target)
target.matrix_world=actor.matrix_world.copy()
target.location+=Vector((hit.x,hit.y,0))
target.rotation_euler.z+=math.pi/2
mat=bpy.data.materials.new('Review target grey');mat.diffuse_color=(.48,.37,.32,1)
target.data.materials.clear();target.data.materials.append(actor.data.materials[0])
a.animation_data.action=act;a.animation_data.action_slot=act.slots[0]
# Isometric-like fixed camera, same ground scale family (not exact TEC01).
bpy.ops.object.camera_add(location=(7,-9,7.2))
cam=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=15.9
focus=Vector((-.2,-.1,.10))
cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler();sc.camera=cam
def px(v):
    q=world_to_camera_view(sc,cam,v);return [q.x*1280,(1-q.y)*720,q.z]
data=[]
(R/'textured_frames').mkdir(exist_ok=True)
# Actual subframe sampling at 60 Hz of a 30 Hz authored action.
for i in range(29):
    f=8+i*.5
    # keep only the first descending lateral sweep; end pose holds (no second cast).
    f=min(f,22.0)
    tip,base=pose(f)
    data.append({'frame':i,'source_frame':f,'tip':px(tip),'base':px(base),'grip':px(weapon.matrix_world@Vector((0,0,.10))), 'contact':px(hit)})
    sc.render.filepath=str(R/'textured_frames'/f'{i:04d}.png')
    bpy.ops.render.render(write_still=True)
(R/'anchors_textured.json').write_text(json.dumps(data))
