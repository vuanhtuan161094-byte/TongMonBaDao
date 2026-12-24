"""R9.2 rest-surface measurements, in metres. Only limb labels, no costume edits."""
import bpy, numpy as np, hashlib,json
from pathlib import Path
assert hashlib.sha256(Path(bpy.data.filepath).read_bytes()).hexdigest()=='8f77e7c19de694dbedf09f5a1e774fd43589d55fd1763df15a934f9268f18d0d'
assert hashlib.sha256(Path('../regions.json').read_bytes()).hexdigest()=='2ec0f70e169a925299d5c316fa686d84b335fa52f25aa5ade86d5724c7930844'
m=bpy.data.objects['DrawCall_0979']
v=np.array([p.co[:] for p in m.data.vertices]);labels=json.load(open('../regions.json'))
edges=np.array([e.vertices[:] for e in m.data.edges])
def cut(key,z):
    sample=[]
    for height in [z-.008,z,z+.008]:
        e=edges[np.isin(edges,labels[key]).all(1)]
        a,b=v[e[:,0]],v[e[:,1]]
        ok=(a[:,2]-height)*(b[:,2]-height)<0
        p=a[ok]+(b-a)[ok]*((height-a[ok,2])/(b[ok,2]-a[ok,2]))[:,None]
        assert len(p)>=5
        sample.append((p.min(0)+p.max(0))*.5)
    return np.median(sample,axis=0).tolist()
D={}
for side,s,x,y,z,h in [('Right','R',-.186,-.039,1.286,[-.116,-.071,.837]),('Left','L',.075,-.058,1.292,[.003,-.118,.837])]:
    D[side+'Arm']=[x,y,z]
    D[side+'UpLeg']=h
    for n,q in [('ForeArm',1.055),('Hand',.887 if s=='R' else .904),('Leg',.432 if s=='R' else .430),('Foot',.096 if s=='R' else .093)]:
        D[side+n]=cut(s+('_arm' if n in ['ForeArm','Hand'] else '_leg'),q)
    D[side+'ToeBase']=[-.115,-.139,.042] if s=='R' else [-.007,-.218,.045]
print(D)
Path('marks.json').write_text(json.dumps(D,indent=2))
# Retain the labelled body faces for the isolated skin-transfer test. Exclude trim and garments.
parts={}
for k in ['R_arm','L_arm','R_leg','L_leg']:
    ids=labels[k]
    faces=[[ids.index(i) for i in f.vertices] for f in m.data.polygons if set(f.vertices)<=set(ids)]
    parts[k]=[v[ids].tolist(),faces]
Path('parts.json').write_text(json.dumps(parts))
