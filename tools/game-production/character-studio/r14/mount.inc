# Preserve the native quadruped rig and pin its 9-source-frame action to a 12-frame loop.
s.frame_set(1)
s.render.fps=24
bpy.ops.import_scene.gltf(filepath=os.path.abspath('deer.glb'))
stag=next(x for x in s.objects if x.type=='ARMATURE' and x!=r)
deer=next(x for x in s.objects if x.type=='MESH' and x!=o)
stag.location.z+=.017
s.render.fps=30
stag.animation_data_clear()
ad=stag.animation_data_create()
run=next(a for a in bpy.data.actions if a.name.lower().startswith('run_'))
start=1+sum(map(int,d['lengths'][:14]));stop=start+int(d['lengths'][14])
strip=ad.nla_tracks.new().strips.new('Gallop',start,run)
strip.scale=12/(run.frame_range[1]-run.frame_range[0]);strip.repeat=10
for k,state in [(1,True),(start,False),(stop,True)]:
 deer.hide_viewport=deer.hide_render=state
 for prop in ['hide_viewport','hide_render']:deer.keyframe_insert(prop,frame=k)
for ob in s.objects:ob.select_set(False)
bpy.context.view_layer.objects.active=r
s.frame_set(start+2)
