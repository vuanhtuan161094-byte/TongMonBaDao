import bpy, sys,json, pathlib, traceback, math
from pathlib import Path
from mathutils import Vector
args=sys.argv[sys.argv.index('--')+1:];gm,fn,output=args;out=Path(output);out.mkdir(parents=True,exist_ok=True);fn=Path(fn);bpy.ops.wm.read_factory_settings(use_empty=True)
try:
 if fn.suffix=='.blend': bpy.ops.wm.open_mainfile(filepath=str(fn))
 elif fn.suffix in ('.glb','.gltf'): bpy.ops.import_scene.gltf(filepath=str(fn))
 elif fn.suffix=='.fbx':bpy.ops.import_scene.fbx(filepath=str(fn))
 else:raise ValueError(fn)
 sc=bpy.context.scene;meshes=[o for o in sc.objects if o.type=='MESH'];arms=[o for o in sc.objects if o.type=='ARMATURE'];rows=[]
 for o in meshes:
  o.data.calc_loop_triangles();mod=next((m for m in o.modifiers if m.type=='ARMATURE' and m.object),None);names=set(b.name for b in mod.object.data.bones) if mod else set();gids={g.index for g in o.vertex_groups if g.name in names};counts=[sum(g.weight for g in v.groups if g.group in gids) for v in o.data.vertices] if mod else []
  rows.append(dict(name=o.name,vertices=len(o.data.vertices),triangles=len(o.data.loop_triangles),armature=mod.object.name if mod else None,unweighted=sum(x<1e-6 for x in counts) if counts else None,weight_max_error=max(abs(x-1) for x in counts) if counts else None,materials=[m.name if m else None for m in o.data.materials]))
 actions=[]
 for a in bpy.data.actions:actions.append(dict(name=a.name,frame_range=list(a.frame_range),slots=[s.identifier for s in a.slots] if hasattr(a,'slots') else [],users=a.users))
 arm_rows=[dict(name=o.name,bones=len(o.data.bones),deform_bones=sum(b.use_deform for b in o.data.bones),active_action=o.animation_data.action.name if o.animation_data and o.animation_data.action else None,nla_tracks=[dict(name=t.name,strips=[dict(name=s.name,action=s.action.name if s.action else None,range=[s.frame_start,s.frame_end]) for s in t.strips]) for t in o.animation_data.nla_tracks] if o.animation_data else []) for o in arms]
 imgs=[dict(name=i.name,size=list(i.size),packed=bool(i.packed_file),path=i.filepath) for i in bpy.data.images if i.source=='FILE']
 report=dict(gm=gm,file=fn.name,blender=bpy.app.version_string,meshes=rows,armatures=arm_rows,actions=actions,images=imgs,status='IMPORTED_AUDITED_NOT_VISUALLY_APPROVED');(out/(gm+'.json')).write_text(json.dumps(report,indent=2));print('MF_AUDIT',json.dumps({**report,'armatures':[dict(name=x['name'],bones=x['bones'],active_action=x['active_action']) for x in arm_rows]},ensure_ascii=False),flush=True)
except Exception as e:
 report=dict(gm=gm,file=fn.name,status='IMPORT_FAILED',error=str(e));(out/(gm+'.json')).write_text(json.dumps(report));print('MF_IMPORT_FAILED',report,flush=True)
