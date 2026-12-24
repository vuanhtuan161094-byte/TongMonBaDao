import bpy,hashlib,json
from pathlib import Path
root=Path('/mnt/data/tmb_finalization');out=Path('/mnt/data/tmb_combat_r5')
def capture(p):
 bpy.ops.wm.open_mainfile(filepath=str(p))
 sc=bpy.context.scene
 ret={}
 for o in sc.objects:
  if o.type!='MESH' or o.hide_render or o.name.startswith('JX3_Authentic'):continue
  h=hashlib.sha256()
  for v in o.data.vertices:h.update(repr(tuple(v.co)).encode())
  for uv in o.data.uv_layers:
   for x in uv.data:h.update(repr(tuple(x.uv)).encode())
  mats={}
  for m in o.data.materials:
   if not m or not m.use_nodes:continue
   nt=m.node_tree
   # material links, socket values, original packed texture bytes
   nodes=[]
   for n in nt.nodes:
    ins=[]
    for s in n.inputs:
     try:
      a=s.default_value
      try:a=tuple(a)
      except TypeError:pass
      ins.append((s.name,repr(a)))
     except AttributeError:pass
    image=None
    if n.type=='TEX_IMAGE' and n.image:
     image=(n.image.name,hashlib.sha256(n.image.packed_file.data).hexdigest() if n.image.packed_file else None,n.image.colorspace_settings.name)
    nodes.append((n.name,n.type,ins,image))
   mats[m.name]=hashlib.sha256(repr((nodes,[(l.from_node.name,l.from_socket.name,l.to_node.name,l.to_socket.name) for l in nt.links])).encode()).hexdigest()
  ret[o.name]={'geometry_uv':h.hexdigest(),'materials':mats}
 return ret
r4=capture(Path('r4/jx/jx_finalization_candidate.blend').resolve())
r7=capture(Path('JX3-R8.blend').resolve())
print('MESH AUDIT',[(k,v==r7.get(k)) for k,v in r4.items()])
assert len(r4)==5 and r4==r7
