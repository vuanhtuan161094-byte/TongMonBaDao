from pathlib import Path
import numpy as np, cv2
R=Path(__file__).parent
rng=np.random.default_rng(1281)
n=256
def noise(sz):
    v=rng.random((sz,sz)).astype("float32")
    v=np.pad(v,((0,1),(0,1)),mode="wrap")
    return cv2.resize(v,(n+n//sz,n+n//sz),interpolation=cv2.INTER_CUBIC)[:n,:n]
maps=[]
for k in range(3):
    a=sum(a*noise(sz) for sz,a in [(5,.51),(10,.27),(20,.14),(40,.06),(80,.02)])
    a=(a-a.min())/(a.max()-a.min())
    maps.append(a)
tex=np.stack(maps,axis=-1)
cv2.imwrite(str(R/"qi_density_flow.png"),np.uint16(tex[:,:,::-1]*65535))
