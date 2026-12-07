"""UNTESTED in Blender here: imports editable hero source into one Blender scene for manual G3 review.
Run after build_hero_meshes.py: blender -b -P blender_import.py
No runtime integration or auto-acceptance. This creates a source gallery, not six Blender movies.
"""
import bpy
from pathlib import Path
from mathutils import Vector
root=Path(__file__).resolve().parent
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
for i,p in enumerate(sorted((root/'meshes').glob('*.obj'))):
 before=set(bpy.data.objects)
 bpy.ops.wm.obj_import(filepath=str(p),forward_axis='NEGATIVE_Y',up_axis='Z')
 for ob in set(bpy.data.objects)-before:
  ob.location.x+=(i%3-1)*3.2;ob.location.y+=(i//3-.5)*3.2
  ob.name=p.stem+'_'+ob.name
  for mat in ob.data.materials:
   if not mat:continue
   mat.use_nodes=True;pr=mat.node_tree.nodes.get('Principled BSDF')
   if pr:
    pr.inputs['Metallic'].default_value=.65 if 'gold' in mat.name or 'steel' in mat.name else .15
    pr.inputs['Roughness'].default_value=.28 if 'ice' in mat.name or 'jade' in mat.name else .45
    if 'ice' in mat.name or 'jade' in mat.name or 'violet' in mat.name:
     pr.inputs['Emission Color'].default_value=pr.inputs['Base Color'].default_value;pr.inputs['Emission Strength'].default_value=.35
bpy.ops.object.camera_add(location=(9,-12,11));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.75))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=12.5;bpy.context.scene.camera=cam
for loc,power,size in [((3,-5,9),1400,7),((-6,3,5),1100,6)]:
 bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.rotation_euler=(Vector((0,0,0))-o.location).to_track_quat('-Z','Y').to_euler()
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=32;s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100;s.render.film_transparent=True;s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA'
bpy.ops.wm.save_as_mainfile(filepath=str(root/'imperial_hero_source.blend'))
