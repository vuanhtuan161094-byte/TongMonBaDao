"""TCR01: deform authentic fused Mint mesh, preserve topology/UV; no modular claim."""
import sys,struct,json,hashlib,io,copy
from pathlib import Path
import numpy as np
from PIL import Image
def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def digest(b):return hashlib.sha256(b).hexdigest()
def run(src,out):
 raw=Path(src).read_bytes();assert digest(raw)=='e25dde86b8f9f0821a8f4122c3f0e2b20610e2b8bc894856a96dc0d49ecc5ea4'
 length=struct.unpack_from('<I',raw,12)[0];doc=json.loads(raw[20:20+length]);buf=raw[28+length:];out=Path(out);out.mkdir(parents=True,exist_ok=True)
 def data(i):
  a=doc['accessors'][i];w=doc['bufferViews'][a['bufferView']];n={'VEC3':3,'VEC2':2,'SCALAR':1}[a['type']];return np.frombuffer(buf,dtype={5126:'<f4',5125:'<u4'}[a['componentType']],count=a['count']*n,offset=w.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,n).copy()
 v,n,uv,f=data(0),data(1),data(2),data(3).reshape(-1,3);assert len(v)==14298 and len(f)==19122
 w=doc['bufferViews'][doc['images'][0]['bufferView']];im=Image.open(io.BytesIO(buf[w['byteOffset']:w['byteOffset']+w['byteLength']])).convert('RGB');rgb=np.asarray(im,dtype=np.float32)/255
 x,y,z=v.T;top=smooth(.56,.75,y);lower=(1-smooth(-.25,.1,y))*smooth(-.94,-.65,y);arm=smooth(.18,.45,abs(x))*smooth(-.48,-.12,y)*(1-smooth(.34,.52,y));jaw=smooth(.54,.65,y)*(1-smooth(.69,.81,y))*smooth(.04,.14,z);crown=smooth(.76,.91,y);chest=np.exp(-((y-.30)/.25)**2);hem=np.exp(-((y+.63)/.24)**2)
 designs=[('A_moon_jade',-.13,-.12,.06,.10,-.06,.10,-.04,(.86,.94,.92),(.12,.49,.48)),('B_azure_guard',.14,.17,-.035,-.06,.07,-.035,.06,(.70,.78,.90),(.13,.26,.55)),('C_ink_wanderer',-.08,-.20,.09,.035,-.045,.16,-.105,(.39,.43,.49),(.55,.23,.19))]
 rows=[]
 for name,sw,sl,leg,head,jawx,hair,robe,white,blue in designs:
  p=v.copy();p[:,0]=x*(1+sw*chest+sl*arm+robe*hem+jawx*jaw+head*top*.45);p[:,1]=y+leg*lower*(y+.95)+head*top*(y-.55)+hair*crown*(y-.76)+robe*hem*.35;p[:,2]=z*(1+sw*.45*chest+head*.35*top)+.014*jaw*(1 if jawx>0 else -1)
  fn=np.cross(p[f[:,1]]-p[f[:,0]],p[f[:,2]]-p[f[:,0]]);assert np.isfinite(fn).all();old=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);valid=np.linalg.norm(old,axis=1)>1e-10;assert np.all(np.sum(fn[valid]*old[valid],axis=1)>0),'face inversion'
  newn=np.zeros_like(v);np.add.at(newn,f[:,0],fn);np.add.at(newn,f[:,1],fn);np.add.at(newn,f[:,2],fn);norm=np.linalg.norm(newn,axis=1);newn=np.where((norm>1e-10)[:,None],newn/np.maximum(norm[:,None],1e-10),n)
  R,G,B=rgb.transpose(2,0,1);lum=rgb@np.array([.2126,.7152,.0722]);skin=smooth(.035,.14,R-B);cool=smooth(.035,.19,B-R)*smooth(.16,.38,lum);pale=smooth(.48,.79,lum)*(1-skin)*(1-cool)
  wgt=np.clip(pale*.85+cool*.92,0,1);target=(pale[...,None]*np.array(white)+cool[...,None]*np.array(blue))/np.maximum((pale+cool)[...,None],1e-6);shade=np.clip(lum/np.maximum(.78*pale+.42*cool,.15),.42,1.12);target=np.clip(target*shade[...,None],0,1);recol=rgb*(1-wgt[...,None])+target*wgt[...,None]
  tex=io.BytesIO();Image.fromarray(np.uint8(np.clip(recol,0,1)*255+.5)).save(tex,format='JPEG',quality=96,subsampling=0);jpeg=tex.getvalue()
  d=copy.deepcopy(doc);binary=bytearray(buf)
  for aidx,arr in [(0,p),(1,newn)]:
   a=d['accessors'][aidx];w=d['bufferViews'][a['bufferView']];start=w.get('byteOffset',0)+a.get('byteOffset',0);blob=arr.astype('<f4').tobytes();binary[start:start+len(blob)]=blob
   if aidx==0:a['min']=p.min(0).tolist();a['max']=p.max(0).tolist()
  while len(binary)%4:binary.append(0)
  w=d['bufferViews'][d['images'][0]['bufferView']];w['byteOffset']=len(binary);w['byteLength']=len(jpeg);binary.extend(jpeg)
  while len(binary)%4:binary.append(0)
  d['buffers'][0]['byteLength']=len(binary);js=json.dumps(d,separators=(',',':')).encode();js+=b' '*((-len(js))%4);glb=struct.pack('<4sII',b'glTF',2,12+8+len(js)+8+len(binary))+struct.pack('<II',len(js),0x4e4f534a)+js+struct.pack('<II',len(binary),0x004e4942)+binary
  (out/(name+'.glb')).write_bytes(glb);rows.append({'id':name,'sha256':digest(glb),'bytes':len(glb),'max_vertex_displacement':float(np.linalg.norm(p-v,axis=1).max()),'changed_vertices':int((np.linalg.norm(p-v,axis=1)>1e-5).sum()),'vertices':len(v),'triangles':len(f),'fused':True,'master_approved':False})
 (out/'reconstruction_receipt.json').write_text(json.dumps({'source_sha256':digest(raw),'variants':rows,'modular':False,'rig':False,'status':'STATIC_CANDIDATE_PENDING_VISUAL'},indent=2))
if __name__=='__main__':run(*sys.argv[1:])
