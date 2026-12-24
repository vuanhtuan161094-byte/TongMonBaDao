import bpy,sys
from pathlib import Path
s=bpy.context.scene
a=sys.argv[sys.argv.index('--')+1:]
s.render.engine='CYCLES';s.cycles.samples=8;s.cycles.use_denoising=False;s.cycles.max_bounces=3;s.render.threads_mode='AUTO';s.render.resolution_x=s.render.resolution_y=432;s.render.resolution_percentage=100;s.render.film_transparent=False;s.render.image_settings.file_format='PNG'
for i in map(int,a[1:]):
 s.frame_set(i);s.render.filepath=str(Path.cwd()/a[0]/f'{i:03}.png');bpy.ops.render.render(write_still=True)
