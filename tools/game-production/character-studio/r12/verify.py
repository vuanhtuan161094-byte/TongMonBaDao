"""Check exported poses, timing, grip rigidity and decoded frames."""
from motion import *
import subprocess,hashlib
V=np.load('0979.npz')['V']
ids=np.array(json.load(open('../regions.json'))['R_arm'])
ids=ids[V[ids,2]<.84]
ref=None
minimum=1
drift=0
for n,L in enumerate(lengths):
 c=np.loadtxt('takes/%02d.csv'%n,delimiter=',')
 p=np.load('takes/%02d.npy'%n,mmap_mode='r')
 assert p.shape==(L,12697,3) and np.isfinite(p).all()
 assert c.shape==(L,5) and c[:,1:4].min()>0
 minimum=min(minimum,c[:,1:3].min())
 assert np.max(abs(c[:,4]-.55154094734))<1.e-6
 for idx in [10556,10646,10711]:
  d=np.linalg.norm(p[:,ids,:]-p[:,idx:idx+1,:],axis=-1)
  if ref is None:ref={}
  ref.setdefault(idx,d[0])
  drift=max(drift,np.max(np.abs(d-ref[idx])))
print('grasp samples',len(ids),'maximum distance variation mm',drift*1000,'minimum viewport margin px',minimum*720)
assert drift<.000002
movie=Path('JX3-R12.mp4')
info=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_name,width,height,r_frame_rate,nb_frames,avg_frame_rate,duration:frame=best_effort_timestamp_time','-of','json',str(movie)]))
video,=info['streams']
print(video)
assert video['width']==1280 and video['height']==720 and video['codec_name']=='h264'
ts=np.array([float(f['best_effort_timestamp_time']) for f in info['frames']])
assert len(ts)==sum(lengths)+108 and np.max(np.abs(ts-np.arange(len(ts))/60))<.000002
subprocess.run(['ffmpeg','-xerror','-v','error','-i',str(movie),'-f','null','-'],check=True)
print(hashlib.sha256(movie.read_bytes()).hexdigest())
