
import bpy
from pathlib import Path
R=Path(bpy.data.filepath).parent
sc=bpy.context.scene
sc.cycles.samples=2;sc.cycles.use_denoising=True
sc.render.resolution_percentage=50
sc.render.filepath=str(R/'frames'/'r_')
bpy.ops.render.render(animation=True)
