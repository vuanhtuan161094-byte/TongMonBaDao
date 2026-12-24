import bpy,json,hashlib,zipfile,numpy as np,collections
from pathlib import Path
from io_scene_fbx import parse_fbx
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
assert sha('../orig9.zip')=='81556a07540d34e3a79b267c28135f6f65eabc6ac3b77d23ec7b59c9840d71fa'
assert sha('../gl9.zip')=='01a601a38bde90fcb750f8b867750664d8cd78cdce3eebcd928e778e7730cca2'
for path in ['../orig9.zip','../gl9.zip']:
 with zipfile.ZipFile(path) as z:assert z.testzip()==None
f=next(Path('.').glob('*.FBX'))
assert f.read_bytes()==zipfile.ZipFile('../orig9.zip').read(f.name)
root,ver=parse_fbx.parse(str(f))
obj=next(n for n in root.elems if n.id==b'Objects').elems
def nodes(root):
 yield root
 for e in root.elems:yield from nodes(e)
g=zipfile.ZipFile('../gl9.zip');doc=json.loads(g.read(next(k for k in g.namelist() if k.endswith('.gltf'))))
times=[list(t.props[0]) for t in nodes(root) if t.id==b'KeyTime']
gt=[doc['accessors'][s['input']] for a in doc.get('animations',[]) for s in a['samplers']]
report=dict(version=ver,fbx_sha=sha(f),objects=collections.Counter(n.id.decode() for n in obj),models=collections.Counter(n.props[2].decode() for n in obj if n.id==b'Model'),markers={tag:sum(t.id==tag.encode() for t in nodes(root)) for tag in ['Pose','Deformer','TransformLink','NodeAttribute','Skin','Cluster','BindPose','LimbNode','Cloth','Physics']},curves=len(times),all_keys_zero=all(t==[0] for t in times),gltf=dict(meshes=len(doc['meshes']),skins=len(doc.get('skins',[])),joints=sum('JOINTS_0' in p['attributes'] for m in doc['meshes'] for p in m['primitives']),weights=sum('WEIGHTS_0' in p['attributes'] for m in doc['meshes'] for p in m['primitives']),samplers=len(gt),zero=all(a.get('min')==a.get('max')==[0] for a in gt)))
print(report,flush=True);Path('source.json').write_text(json.dumps(report,indent=2))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(f.resolve()),use_image_search=False,automatic_bone_orientation=False,use_anim=False)
print(collections.Counter(o.type for o in bpy.context.scene.objects))
raw={}
for o in bpy.context.scene.objects:
 if o.type=='MESH':
  if '0979' in o.name or len(o.data.vertices)==3859:print(o.name,len(o.data.vertices),o.matrix_world)
  raw[o.name]=np.array([o.matrix_world@v.co for v in o.data.vertices])
np.savez('raw.npz',**raw)
