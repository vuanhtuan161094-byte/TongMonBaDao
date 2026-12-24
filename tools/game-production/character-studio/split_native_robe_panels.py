"""Static R2 derivative: extract two visually identified source robe panels.
No skin generation, missing anatomy synthesis, texture edits, or master edits.
Preserve source vertex/accessor IDs for future exact-bind weight transfer.
"""
import argparse,hashlib,json,struct,copy
from pathlib import Path
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
PIN='3c598f9119044777570ce9cd18ed28a3b33f28fdfc45db55046bf37c1ba61d00'
def main():
 p=argparse.ArgumentParser();p.add_argument('source',type=Path);p.add_argument('out',type=Path);a=p.parse_args()
 raw=a.source.read_bytes();assert hashlib.sha256(raw).hexdigest()==PIN
 size=struct.unpack_from('<I',raw,12)[0];d=json.loads(raw[20:20+size]);bl,kind=struct.unpack_from('<II',raw,20+size);assert kind==0x004e4942;buf=bytearray(raw[28+size:28+size+bl]);assert len(buf)==bl and not d.get('skins') and not d.get('animations')
 def acc(i):
  x=d['accessors'][i];v=d['bufferViews'][x['bufferView']];dt=np.dtype({5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[x['componentType']]);k={'SCALAR':1,'VEC3':3}[x['type']];return np.ndarray((x['count'],k),dt,buffer=buf,offset=v.get('byteOffset',0)+x.get('byteOffset',0),strides=(v.get('byteStride',k*dt.itemsize),dt.itemsize)).copy()
 ni=next(i for i,x in enumerate(d['nodes']) if x['name']=='DrawCall_0979');mi=d['nodes'][ni]['mesh'];q=copy.deepcopy(d['meshes'][mi]['primitives'][0]);v=acc(q['attributes']['POSITION']);f=acc(q['indices']).reshape(-1,3);_,inv=np.unique(np.round(v,5),axis=0,return_inverse=True);ff=inv[f];edges=np.concatenate([ff[:,[0,1]],ff[:,[1,2]],ff[:,[2,0]]]);N,l=connected_components(coo_matrix((np.ones(len(edges)),(edges[:,0],edges[:,1])),shape=(int(inv.max())+1,)*2),directed=False);fl=l[inv][f[:,0]];assert N==86 and len(v)==3859 and len(f)==4119 and (sum(fl==11),sum(fl==75))==(143,166)
 groups={'body_clothing_core':~np.isin(fl,[11,75]),'robe_outer_panel_11':fl==11,'robe_outer_panel_75':fl==75};assert np.all(sum(m.astype(int) for m in groups.values())==1)
 original_buf=bytes(buf);scene=d['scenes'][d.get('scene',0)];assert ni in scene['nodes'];report={}
 for i,(name,mask) in enumerate(groups.items()):
  ix=f[mask].astype('<u4').ravel();off=len(buf);assert off%4==0;buf.extend(ix.tobytes());vi=len(d['bufferViews']);d['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':ix.nbytes,'target':34963});ai=len(d['accessors']);d['accessors'].append({'bufferView':vi,'componentType':5125,'count':len(ix),'type':'SCALAR','min':[int(ix.min())],'max':[int(ix.max())]});prim=copy.deepcopy(q);prim['indices']=ai
  if i==0:d['meshes'][mi]['primitives']=[prim];d['nodes'][ni]['name']=name
  else:
   m=len(d['meshes']);d['meshes'].append({'name':name,'primitives':[prim]});node=copy.deepcopy(d['nodes'][ni]);node['name']=name;node['mesh']=m;scene['nodes'].append(len(d['nodes']));d['nodes'].append(node)
  report[name]={'triangles':int(mask.sum()),'source_triangle_indices':np.flatnonzero(mask).tolist(),'vertex_accessor':q['attributes']['POSITION']}
 assert bytes(buf[:len(original_buf)])==original_buf;d['buffers'][0]['byteLength']=len(buf)
 a.out.mkdir(parents=True,exist_ok=False)
 def write(doc,name):
  js=json.dumps(doc,separators=(',',':')).encode();js+=b' '*(-len(js)%4);out=struct.pack('<4sII',b'glTF',2,28+len(js)+len(buf))+struct.pack('<II',len(js),0x4e4f534a)+js+struct.pack('<II',len(buf),0x004e4942)+buf;(a.out/name).write_bytes(out);return hashlib.sha256(out).hexdigest()
 hashes={'assembled':write(d,'assembled.glb')};off=copy.deepcopy(d);s=off['scenes'][off.get('scene',0)];s['nodes']=[i for i in s['nodes'] if not off['nodes'][i]['name'].startswith('robe_outer_panel_')];hashes['panels_off']=write(off,'panels_off.glb')
 (a.out/'receipt.json').write_text(json.dumps({'source_sha256':PIN,'source':'R2 static derivative','source_binary_prefix_unchanged':True,'groups':report,'output_sha256':hashes,'status':'PARTIAL_STATIC_ONLY','limits':'Core still mixes body and clothing. No rig, skin, new wardrobe, or motion proof.'},indent=2));print({k:v['triangles'] for k,v in report.items()},hashes)
if __name__=='__main__':main()
