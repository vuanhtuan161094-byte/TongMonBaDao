"""Offline audition only: source GLB bone-local geometry, native motion, embedded textures.
No game/rig edits, no retarget, no source binaries in Git or artifact.
"""
import hashlib, io, json, math, os, struct, subprocess, sys, urllib.request
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from numba import njit
import imageio_ffmpeg

PIN="39bced3e44f2c1232501c71abf0b18d318d390ad"
BASE="https://raw.githubusercontent.com/Ignies/OpenMu-Client-Babylon/"+PIN+"/public/game-assets/"
HASHES={
"Item/Sword19.glb":"5c33adc7881c81c8d87d2c2315865cb691c403cc",
"Player/player.glb":"31e051fd76f0e43e61df08dddc1b7ff5dee42399",
"Player/ArmorMale47.glb":"7d658f82e5f9a0b791af6656c0efc41cf9fcc371",
"Player/ArmorMale52.glb":"409b2f0decc673dc251a9881e4371e597eb4b78e",
"Player/ArmorMale54.glb":"e7cce2351d071b58956a9507266edbaf07e5f70e",
"Player/BootMale47.glb":"e0a2434b49023c9e71ea64b578739663d9f095a8",
"Player/BootMale52.glb":"6ae7c8f1259c2ac1127db98ae735367bd4cd58c0",
"Player/BootMale54.glb":"c3a0062fe463aaf5beb8e6aab88918d742f1046b",
"Player/GloveMale47.glb":"4d313b01879d750a2d87a216c5a1d0f746f3d3f6",
"Player/GloveMale52.glb":"c98fabe85ced956173ade683c0a2976612818acc",
"Player/GloveMale54.glb":"20a63091fb58dab7538765bae8e065aa4b571510",
"Player/HelmMale47.glb":"11ad07b3b668f056684a8764c29eb3f436b1d76b",
"Player/HelmMale52.glb":"fca32113ee0eede652a7e0a1de17d495eccf9211",
"Player/HelmMale54.glb":"82b18ceab3dcc668dc46903d62905a6767c8afc8",
"Player/PantMale47.glb":"a526f16c1f951f8bb9b128b1dbb4c44f1f691730",
"Player/PantMale52.glb":"f92499517b2491d669dcd5a86f1d71c034ba2cd9",
"Player/PantMale54.glb":"30ede68bee51a55bca477ca4700652a658df0adb"}
W,H=1280,720
OUT=Path(sys.argv[1]); OUT.mkdir(parents=True,exist_ok=True)
META={"source_commit":PIN,"source":"OpenMu-Client-Babylon","files":{},"sets":{},"clips":{},"method":"CPU raster; source bone-local rigid weights, original texture UV, linear light approximation; no PBR/glow/VFX"}
class GLB:
 def __init__(self,path):
  with urllib.request.urlopen(BASE+path,timeout=60) as f: raw=f.read()
  assert hashlib.sha1(f"blob {len(raw)}\0".encode()+raw).hexdigest()==HASHES[path],path
  assert raw[:4]==b'glTF'
  n=struct.unpack_from("<I",raw,12)[0]; self.j=json.loads(raw[20:20+n]); self.b=raw[28+n:]; self.path=path
  self.nodes=self.j["nodes"]; self.names={n.get("name",""):i for i,n in enumerate(self.nodes)}
  self.parent={}
  for i,node in enumerate(self.nodes):
   for c in node.get("children",[]): self.parent[c]=i
  self.baseT=np.array([n.get("translation",[0,0,0]) for n in self.nodes],float)
  self.baseQ=np.array([n.get("rotation",[0,0,0,1]) for n in self.nodes],float)
  self.baseS=np.array([n.get("scale",[1,1,1]) for n in self.nodes],float)
  self.cache={};self.animcache={};self.textures={}
  META["files"][path]={"sha256":hashlib.sha256(raw).hexdigest(),"git_blob":HASHES[path],"bytes":len(raw),"textures":{}}
 def acc(self,i):
  if i in self.cache:return self.cache[i]
  a=self.j["accessors"][i]; v=self.j["bufferViews"][a["bufferView"]]
  dt=np.dtype({5120:"i1",5121:"u1",5122:"<i2",5123:"<u2",5125:"<u4",5126:"<f4"}[a["componentType"]])
  k={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4,"MAT4":16}[a["type"]]
  ar=np.ndarray((a["count"],k),dtype=dt,buffer=self.b,offset=v.get("byteOffset",0)+a.get("byteOffset",0),strides=(v.get("byteStride",k*dt.itemsize),dt.itemsize)).copy()
  if a.get("normalized"):
   inf=np.iinfo(dt); ar=np.maximum(-1,ar.astype(np.float32)/inf.max)
  self.cache[i]=ar
  return ar
 def tex(self,mat):
  if mat in self.textures:return self.textures[mat]
  m=self.j["materials"][mat]; p=m.get("pbrMetallicRoughness",{}); t=self.j["textures"][p["baseColorTexture"]["index"]]
  img=self.j["images"][t.get("source",t.get("extensions",{}).get("EXT_texture_webp",{}).get("source"))]
  v=self.j["bufferViews"][img["bufferView"]]; o=v.get("byteOffset",0)
  im=Image.open(io.BytesIO(self.b[o:o+v["byteLength"]])).convert("RGBA")
  META["files"][self.path]["textures"][img.get("name",str(mat))]=list(im.size)
  a=np.asarray(im).copy();self.textures[mat]=a
  return a
 def action(self,idx):
  if idx in self.animcache:return self.animcache[idx]
  a=next(a for a in self.j.get("animations",[]) if a["name"].endswith("_action_"+str(idx)))
  chans=[]
  for ch in a["channels"]:
   s=a["samplers"][ch["sampler"]]; times=self.acc(s["input"]).ravel(); values=self.acc(s["output"]).astype(float)
   chans.append((ch["target"]["node"],ch["target"]["path"],times,values,s.get("interpolation","LINEAR")))
  dur=max(float(t[-1]) for _,_,t,_,_ in chans)
  self.animcache[idx]=(dur,chans)
  return dur,chans
 def pose(self,idx=None,t=0):
  T,Q,S=self.baseT.copy(),self.baseQ.copy(),self.baseS.copy()
  if idx is not None:
   dur,chs=self.action(idx)
   for i,p,ts,vs,ip in chs:
    lo=max(0,min(len(ts)-1,np.searchsorted(ts,t,side="right")-1)); hi=min(lo+1,len(ts)-1)
    f=np.clip((t-ts[lo])/max(float(ts[hi]-ts[lo]),1e-9),0,1) if ip!="STEP" else 0
    a,b=vs[lo],vs[hi]
    if p=="rotation": Q[i]=slerp(a,b,f)
    elif p=="translation":T[i]=a+(b-a)*f
    elif p=="scale":S[i]=a+(b-a)*f
  mats={}
  def world(i):
   if i in mats:return mats[i]
   m=np.eye(4);m[:3,:3]=qmat(Q[i])*S[i][None,:];m[:3,3]=T[i]
   if i in self.parent:m=world(self.parent[i])@m
   mats[i]=m;return m
  return np.array([world(i) for i in range(len(self.nodes))])
def qmat(q):
 x,y,z,w=q/max(np.linalg.norm(q),1e-12)
 return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def slerp(a,b,t):
 a=a/max(np.linalg.norm(a),1e-12);b=b/max(np.linalg.norm(b),1e-12); dot=float(np.dot(a,b))
 if dot<0:b=-b;dot=-dot
 if dot>.9995:
  q=a+(b-a)*t;return q/max(np.linalg.norm(q),1e-12)
 th=math.acos(np.clip(dot,-1,1));return (math.sin((1-t)*th)*a+math.sin(t*th)*b)/math.sin(th)
def parts(g,master=None):
 out=[]
 for i,n in enumerate(g.nodes):
  if "mesh" not in n:continue
  for p in g.j["meshes"][n["mesh"]]["primitives"]:
   a=p["attributes"];pos=g.acc(a["POSITION"]).astype(float);uv=g.acc(a["TEXCOORD_0"]).astype(float)
   norm=g.acc(a["NORMAL"]).astype(float);ix=g.acc(p["indices"]).ravel() if "indices" in p else np.arange(len(pos))
   if "skin" in n:
    skin=g.j["skins"][n["skin"]]; assert "inverseBindMatrices" not in skin,"unexpected inverse bind semantics"
    js=g.acc(a["JOINTS_0"]).astype(int);ws=g.acc(a["WEIGHTS_0"]).astype(float)
    assert np.allclose(ws.sum(1),1,atol=.02) and np.allclose(ws.max(1),1,atol=.02),"not native rigid weights"
    ids=js[np.arange(len(js)),ws.argmax(1)]
    names=[g.nodes[skin["joints"][int(j)]]["name"] for j in ids]
    target=master if master is not None else g
    joint=np.array([target.names[name] for name in names])
   else: joint=np.full(len(pos),i)
   mat=p.get("material",0);tex=g.tex(mat);alpha=g.j["materials"][mat].get("alphaMode","OPAQUE")
   out.append((pos,norm,uv,ix.reshape(-1,3).astype(np.int32),joint,tex,alpha))
 return out
def evalparts(ps,M):
 result=[]
 for pos,norm,uv,idx,joint,tex,alpha in ps:
  mat=M[joint]; v=np.einsum("nij,nj->ni",mat[:,:3,:3],pos)+mat[:,:3,3]
  n=np.einsum("nij,nj->ni",mat[:,:3,:3],norm)
  result.append((v,n,uv,idx,tex,alpha))
 return result
@njit(cache=True)
def raster(canvas,zbuf,xy,z,light,uv,indices,tex,alpha_mode):
 h,w=canvas.shape[:2]; th,tw=tex.shape[:2]
 for i in range(indices.shape[0]):
  a,b,c=indices[i]
  ax,ay=xy[a]; bx,by=xy[b];cx,cy=xy[c]
  den=(by-cy)*(ax-cx)+(cx-bx)*(ay-cy)
  if abs(den)<1e-9:continue
  x0=max(0,int(math.floor(min(ax,bx,cx))));x1=min(w-1,int(math.ceil(max(ax,bx,cx))))
  y0=max(0,int(math.floor(min(ay,by,cy))));y1=min(h-1,int(math.ceil(max(ay,by,cy))))
  for y in range(y0,y1+1):
   for x in range(x0,x1+1):
    l=((by-cy)*(x+.5-cx)+(cx-bx)*(y+.5-cy))/den
    m=((cy-ay)*(x+.5-cx)+(ax-cx)*(y+.5-cy))/den
    n=1-l-m
    if min(l,m,n)<-1e-5:continue
    depth=l*z[a]+m*z[b]+n*z[c]
    if depth<=zbuf[y,x]:continue
    u=l*uv[a,0]+m*uv[b,0]+n*uv[c,0];v=l*uv[a,1]+m*uv[b,1]+n*uv[c,1]
    u=(u-math.floor(u))*(tw-1);v=(v-math.floor(v))*(th-1)
    tx=int(u);ty=int(v);fx=u-tx;fy=v-ty
    tx1=min(tx+1,tw-1);ty1=min(ty+1,th-1)
    A=(tex[ty,tx,3]*(1-fx)+tex[ty,tx1,3]*fx)*(1-fy)+(tex[ty1,tx,3]*(1-fx)+tex[ty1,tx1,3]*fx)*fy
    if alpha_mode and A<100:continue
    sh=l*light[a]+m*light[b]+n*light[c]
    for k in range(3):
     v0=(tex[ty,tx,k]*(1-fx)+tex[ty,tx1,k]*fx)*(1-fy)+(tex[ty1,tx,k]*(1-fx)+tex[ty1,tx1,k]*fx)*fy
     canvas[y,x,k]=min(255,max(0,v0*sh))
    zbuf[y,x]=depth
font_path="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
def font(n):return ImageFont.truetype(font_path,n)
def scene(master,ps,sword,sword_parts,idx,t,angle,scale,center=(640,625),size=(W,H)):
 M=master.pose(idx,t)
 P=evalparts(ps,M)
 # Exact upstream native right-hand bone 33, no extra invented angle.
 hand=master.names["bone_33_knife_gdf"]
 SM=sword.pose(); SM=np.einsum("ij,njk->nik",M[hand],SM)
 P+=evalparts(sword_parts,SM)
 theta=math.radians(angle); el=math.radians(12)
 cam=np.array([math.sin(theta)*math.cos(el),-math.cos(theta)*math.cos(el),math.sin(el)])
 right=np.array([math.cos(theta),math.sin(theta),0]); up=np.cross(right,cam)
 # Positive world Z projects upward.
 if up[2]<0:up=-up
 light=np.array([-0.4,-0.65,0.85]);light/=np.linalg.norm(light)
 w,h=size
 im=np.empty((h,w,3),np.uint8)
 yy,xx=np.mgrid[:h,:w];g=np.clip(1-((xx-w*.5)/(w*.85))**2-((yy-h*.38)/(h*.85))**2,0,1)
 for k,(lo,hi) in enumerate([(13,30),(18,40),(26,53)]):im[:,:,k]=(lo+(hi-lo)*g).astype(np.uint8)
 zbuf=np.full((h,w),-1e9,np.float32)
 for v,n,uv,tri,tex,alpha in P:
  # BMD converter emits coordinates in source Z-up basis, weights 1 in bone local space.
  xy=np.column_stack((center[0]+v@right*scale,center[1]-v@up*scale))
  z=v@cam
  n=n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
  sh=.68+.44*np.maximum(0,n@light)+.11*np.maximum(0,n@cam)
  raster(im,zbuf,xy,z,sh,uv,tri,tex,alpha!="OPAQUE")
 return Image.fromarray(im)
def label(im,title,sub):
 d=ImageDraw.Draw(im);d.text((40,24),title,font=font(28),fill=(231,237,241));d.text((40,62),sub,font=font(16),fill=(151,172,190));return im
def main():
 master=GLB("Player/player.glb"); sword=GLB("Item/Sword19.glb"); sw=parts(sword)
 ps=[]
 for p in ("Helm","Armor","Pant","Glove","Boot"):
  ps+=parts(GLB(f"Player/{p}Male52.glb"),master)
 META["sets"]["52"]={"body_triangles":sum(len(a[3]) for a in ps),"weapon_triangles":sum(len(a[3]) for a in sw),"components":5}
 # Baseline client rates (zero attack-speed stat, no debuff).
 # OpenMU modelObject.speedRatioFor = PlaySpeed * 25 * bakedKeyDt.
 CLIPS=[(4,"Sword idle",.26,2),(17,"Sword walk",.33,2),(26,"Sword run",.34,2),(39,"Sword attack 1",.25,1),(40,"Sword attack 2",.25,1)]
 theta=math.radians(30);el=math.radians(12)
 cam=np.array([math.sin(theta)*math.cos(el),-math.cos(theta)*math.cos(el),math.sin(el)])
 right=np.array([math.cos(theta),math.sin(theta),0]);up=np.cross(right,cam)
 if up[2]<0:up=-up
 samples=[]
 for act,name,speed,rep in CLIPS:
  dur,chs=master.action(act)
  dt=min(float(t[1]-t[0]) for _,_,t,_,_ in chs if len(t)>1)
  ratio=speed*25*dt
  META["clips"][str(act)]={"name":name,"source_duration_s":dur,"baked_key_dt":dt,"client_play_speed":speed,"speed_ratio":ratio,"playback_seconds":dur/ratio,"fps":30,"repeat":rep}
  for t in np.linspace(0,dur,25):
   M=master.pose(act,float(t))
   P=evalparts(ps,M)
   SM=np.einsum("ij,njk->nik",M[master.names["bone_33_knife_gdf"]],sword.pose())
   P+=evalparts(sw,SM)
   vs=np.concatenate([x[0] for x in P])
   samples.append(np.column_stack((vs@right,vs@up)))
 b=np.concatenate(samples);lo=b.min(0);hi=b.max(0)
 scale=min(1080/(hi[0]-lo[0]),560/(hi[1]-lo[1]))
 center=(640-(lo[0]+hi[0])*.5*scale,388+(lo[1]+hi[1])*.5*scale)
 META["camera"]={"scale":scale,"origin":list(center),"fit_all_native_poses":True}
 print("Fixed camera fit",lo,hi,scale,center,flush=True)
 path=OUT/"MU_set_52_native_game_speed.mp4"
 exe=imageio_ffmpeg.get_ffmpeg_exe()
 proc=subprocess.Popen([exe,"-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r","30","-i","-","-an","-c:v","libx264","-preset","fast","-crf","16","-pix_fmt","yuv420p","-movflags","+faststart",str(path)],stdin=subprocess.PIPE)
 try:
  for act,name,speed,rep in CLIPS:
   info=META["clips"][str(act)];dur=info["source_duration_s"];ratio=info["speed_ratio"]
   frames=math.ceil(dur/ratio*30*rep)
   print(name,frames,flush=True)
   for k in range(frames):
    t=(k*ratio/30)%dur
    im=scene(master,ps,sword,sw,act,t,30,scale,center)
    label(im,f"MU / Set 52 | {name}",f"Native action {act:02d}  |  original base playback rate  |  30 fps")
    proc.stdin.write(np.asarray(im).tobytes())
 finally:proc.stdin.close()
 assert proc.wait()==0
 subprocess.run([exe,"-v","error","-i",str(path),"-f","null","-"],check=True)
 (OUT/"source_receipt.json").write_text(json.dumps(META,indent=2))
if __name__=="__main__":main()
