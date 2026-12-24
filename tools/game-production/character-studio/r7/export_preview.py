import bpy, hashlib, json
from pathlib import Path
rig=bpy.data.objects['JX3_R2_CP_Rig']
bones=[(b.name,b.parent.name if b.parent else None,[list(row) for row in b.matrix_local]) for b in rig.data.bones]
print('rest sha256',hashlib.sha256(json.dumps(bones,sort_keys=True).encode()).hexdigest())
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.context.scene.objects:
 if not o.hide_render and o.type in ('ARMATURE','MESH'):o.select_set(True)
bpy.context.view_layer.objects.active=rig
p=Path('JX3-R7.glb').resolve()
assert not p.exists()
bpy.ops.export_scene.gltf(filepath=str(p),export_format='GLB',use_selection=True,export_animation_mode='SCENE',export_anim_scene_split_object=False,export_all_influences=True,export_frame_range=True,export_force_sampling=True)
