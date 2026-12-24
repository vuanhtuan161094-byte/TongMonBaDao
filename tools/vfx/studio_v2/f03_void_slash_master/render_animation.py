
import bpy
from pathlib import Path
sc=bpy.context.scene
sc.cycles.samples=12
sc.render.threads_mode='FIXED';sc.render.threads=4
sc.render.filepath=str(Path(bpy.data.filepath).parent/'frames'/'rift_')
bpy.ops.render.render(animation=True)
