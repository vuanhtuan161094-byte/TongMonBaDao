import bpy,os
o=bpy.data.objects['R13.JX3-04']
o.modifiers[0].filepath='//R13.mdd'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath,relative_remap=False,compress=True)
