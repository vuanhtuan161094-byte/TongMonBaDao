"""MMR01: preserve original exterior; rebuild synthetic concealed boot interfaces."""
import sys,json,struct,hashlib,copy
from pathlib import Path
from collections import defaultdict
import numpy as np
src,out=map(Path,sys.argv[1:]);out.mkdir(parents=True,exist_ok=True)
raw=src.read_bytes();sha=lambda b:hashlib.sha256(b).hexdigest()
assert sha(raw)=='c9d68d2fb214f7b844eef2f1380f7163146b80f0933e664fba21aa00fcef30b6'
l=struct.unpack_from('<I',raw,12)[0];d=json.loads(raw[20:20+l]);buf=bytearray(raw[28+l:])
def arr(i):
 a=d['accessors'][i];w=d['bufferViews'][a['bufferView']];n={'VEC3':3,'VEC2':2,'SCALAR':1}[a['type']]
 return np.frombuffer(buf,dtype={5126:'<f4',5125:'<u4'}[a['componentType']],count=a['count']*n,offset=w.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,n).copy()
v,n,uv,f=arr(0),arr(1),arr(2),arr(3).reshape(-1,3);assert len(f)==19122
y0=-.72;a=np.concatenate((v,n,uv),axis=1).astype(np.float64)
body='body_robe_hair_sword_fused';parts={k:[] for k in [body,'boot_L','boot_R']};segments=defaultdict(list)
def clip(poly,above):
 result=[]
 for i,p in enumerate(poly):
  q=poly[(i+1)%len(poly)];s=p[1]-y0;t=q[1]-y0;pin=s>=0 if above else s<=0;qin=t>=0 if above else t<=0
  if pin:result.append(p.copy())
  if pin!=qin:
   lo,hi=(p,q) if p[1]<q[1] else (q,p);c=lo+(hi-lo)*((y0-lo[1])/(hi[1]-lo[1]));c[1]=y0;result.append(c)
 return result
def triadd(k,p):
 for i in range(1,len(p)-1):parts[k].append(np.stack([p[0],p[i],p[i+1]]))
for ids in f:
 poly=a[ids];upper=clip(poly,True);lower=clip(poly,False)
 if len(upper)>=3:triadd(body,upper)
 if len(lower)>=3:
  xs=np.array(lower)[:,0];assert np.all(xs>0) or np.all(xs<0)
  k='boot_L' if xs.mean()>0 else 'boot_R';triadd(k,lower)
  pts=[p[:3] for p in lower if abs(p[1]-y0)<1e-9]
  if len(pts)==2:segments[k].append(pts)
def key(p):return tuple(np.round(p,6))
def loop(segs):
 adj=defaultdict(set);coords={}
 for p,q in segs:
  i,j=key(p),key(q);coords[i]=p;coords[j]=q
  if i!=j:adj[i].add(j);adj[j].add(i)
 assert all(len(x)==2 for x in adj.values())
 first=next(iter(adj));walk=[first];prev=None;cur=first
 while True:
  nxt=next(x for x in sorted(adj[cur]) if x!=prev)
  if nxt==first:break
  assert nxt not in walk;walk.append(nxt);prev,cur=cur,nxt
 assert len(walk)==len(adj);return np.array([coords[k] for k in walk])
caps=defaultdict(list);interfaces={}
for k in ['boot_L','boot_R']:
 p=loop(segments[k]);center=p.mean(0);cross=np.cross(p-center,np.roll(p,-1,axis=0)-center)[:,1]
 assert np.all(cross>1e-12) or np.all(cross<-1e-12)
 if cross.mean()<0:p=p[::-1]
 for i in range(len(p)):
  for name,pts,normal in [(k,[center,p[i],p[(i+1)%len(p)]],[0,1,0]),(body,[center,p[(i+1)%len(p)],p[i]],[0,-1,0])]:
   caps[name].append(np.array([list(x)+normal+[.5,.5] for x in pts]))
 interfaces[k]={'loop_vertices':len(p),'center':center.tolist(),'size_xz':np.ptp(p[:,[0,2]],axis=0).tolist()}
def audit(ts):
 p=np.array(ts)[:,:,:3].reshape(-1,3);_,idx=np.unique(np.round(p,6),axis=0,return_inverse=True);ff=idx.reshape(-1,3)
 edges=np.sort(np.concatenate([ff[:,[0,1]],ff[:,[1,2]],ff[:,[2,0]]]),axis=1);_,counts=np.unique(edges,axis=0,return_counts=True)
 return {'triangles':len(ff),'boundary_edges':int((counts==1).sum()),'nonmanifold_edges':int((counts>2).sum())}
d['materials'].append({'name':'synthetic concealed boot interface','pbrMetallicRoughness':{'baseColorFactor':[.035,.035,.035,1],'metallicFactor':0,'roughnessFactor':.95}})
d['meshes']=[];d['nodes']=[];d['scenes']=[{'nodes':[]}];d['scene']=0
def accessor(array,typ,component,target):
 ar=np.ascontiguousarray(array,dtype='<f4' if component==5126 else '<u4');b=ar.tobytes()
 while len(buf)%4:buf.append(0)
 vi=len(d['bufferViews']);d['bufferViews'].append({'buffer':0,'byteOffset':len(buf),'byteLength':len(b),'target':target});buf.extend(b)
 ai=len(d['accessors']);a={'bufferView':vi,'componentType':component,'count':len(ar),'type':typ}
 if typ=='VEC3' and component==5126:a.update(min=ar.min(0).tolist(),max=ar.max(0).tolist())
 d['accessors'].append(a);return ai
def primitive(ts,mat):
 a=np.array(ts).reshape(-1,8)
 return {'attributes':{'POSITION':accessor(a[:,:3],'VEC3',5126,34962),'NORMAL':accessor(a[:,3:6],'VEC3',5126,34962),'TEXCOORD_0':accessor(a[:,6:],'VEC2',5126,34962)},'indices':accessor(np.arange(len(a)),'SCALAR',5125,34963),'mode':4,'material':mat}
report={}
for name,ts in parts.items():
 before=audit(ts);after=audit(ts+caps[name]);report[name]={'exterior':before,'closed':after,'cap_triangles':len(caps[name])}
 assert after['boundary_edges']==0 and after['nonmanifold_edges']==0
 m=len(d['meshes']);d['meshes'].append({'name':name,'primitives':[primitive(ts,0),primitive(caps[name],1)]});d['nodes'].append({'name':name,'mesh':m});d['scenes'][0]['nodes'].append(m)
def write(name,doc):
 doc['buffers'][0]['byteLength']=len(buf);js=json.dumps(doc,separators=(',',':')).encode();js+=b' '*((-len(js))%4)
 b=struct.pack('<4sII',b'glTF',2,28+len(js)+len(buf))+struct.pack('<II',len(js),0x4e4f534a)+js+struct.pack('<II',len(buf),0x004e4942)+buf
 (out/name).write_bytes(b);return sha(b)
full=write('MMR01_assembled.glb',d)
for i,name in enumerate(parts):
 dd=copy.deepcopy(d);dd['scenes']=[{'nodes':[i]}];write(name+'.glb',dd)
(out/'modular_receipt.json').write_text(json.dumps({'source_sha256':sha(raw),'assembled_sha256':full,'plane_y':y0,'parts':report,'interfaces':interfaces,'status':'CLOSED_BOOT_INTERFACE_ONLY','source_exterior_preserved':'triangle clipping + interpolated original UV; synthetic caps only','hair_head_robe_weapon':'fused; blocked','master_approved':False,'runtime_activation':False},indent=2))
