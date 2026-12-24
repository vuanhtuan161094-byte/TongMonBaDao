import json,subprocess,numpy as np,hashlib
from pathlib import Path
p=Path('JX3-R12-R13.mp4')
data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_name,width,height,r_frame_rate,nb_frames,avg_frame_rate,duration:frame=best_effort_timestamp_time','-of','json',str(p)]))
print(data['streams'])
ts=np.array([float(v['best_effort_timestamp_time']) for v in data['frames']])
assert np.max(abs(ts-np.arange(len(ts))/60))<2e-6
assert len(ts)==1464+2*(96+51+92+63)
print(hashlib.sha256(p.read_bytes()).hexdigest())
