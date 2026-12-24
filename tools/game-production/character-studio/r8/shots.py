import hashlib
from pathlib import Path
assert hashlib.sha256(Path('r6/components.json').read_bytes()).hexdigest()=='c14e3e3e15edb153150df90c971278157902297ee2051315e790e0232688e6a5'
import bpy, numpy as np,json,math
from mathutils import Vector as V,Matrix as M,Quaternion as Q
from pathlib import Path
s=bpy.context.scene
r=bpy.data.objects['JX3_R2_CP_Rig'];b=r.pose.bones
m=bpy.data.objects['DrawCall_0979'];c=json.load(open('r6/components.json'))[m.name]
w=next(o for o in s.objects if o.name.startswith('JX3_Auth'))
h=b['hand.R'].bone.matrix_local.copy()
s.frame_set(1)
def points(o):
 e=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
 return np.array([tuple(e.matrix_world@v.co) for v in e.data.vertices])

import sys
args=sys.argv[sys.argv.index('--')+1:]
folder=args[0];Path(folder).mkdir(exist_ok=True)
cam=s.camera
s.render.engine='CYCLES';s.cycles.samples=int(args[1]);s.cycles.use_denoising=False;s.cycles.max_bounces=3;s.render.threads_mode='AUTO';s.render.resolution_percentage=100;s.render.film_transparent=False;s.render.image_settings.file_format='PNG'
s.render.use_persistent_data=True;s.render.image_settings.compression=10
cam.rotation_mode='QUATERNION'
for mode in args[2].split(','):
 for f in map(int,args[3:]):
  s.frame_set(f)
  size=2.28;center=V((0,0,.94));direction=V((0,-1,.09));res=384
  if mode in ['front','back','left','right']:direction=V(dict(front=(0,-1,.055),back=(0,1,.055),left=(-1,0,.055),right=(1,0,.055))[mode])
  if mode=='base':size=2.3034443855285645
  if mode in ['palm','palm2','fist','blade']:
   mat=b['hand.R'].matrix
   center=mat@V((.02,.073,0));size=.29;res=384
   direction=mat.to_3x3()@V(dict(palm=(1,.25,.3),palm2=(.3,1,-.1),fist=(-1,.3,.2),blade=(.05,.1,-1))[mode])
  if mode=='head':
   center=b['head'].head+V((0,0,.065));size=.54;direction=V((.65,-1,.18))
  if mode=='leg':
   center=V((-.05,-.03,.44));size=1.24;direction=V((.65,-1,.16))
  if mode=='base':
   from mathutils import Euler
   cam.location=(3.7111,-9.9791,2.5483);cam.rotation_quaternion=Euler((1.4164,0,.3661)).to_quaternion();res=432
  else:
   cam.location=center+direction.normalized()*9;cam.rotation_quaternion=(-direction).to_track_quat('-Z','Y')
  cam.data.ortho_scale=size
  s.render.resolution_x=s.render.resolution_y=res
  s.render.filepath=str(Path.cwd()/folder/f'{mode}{f:03}.png');bpy.ops.render.render(write_still=True)
