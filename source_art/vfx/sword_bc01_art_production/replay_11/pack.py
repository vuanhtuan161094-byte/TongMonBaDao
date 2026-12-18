"""Rebuild the material library from the owner's source packs. Run inside this folder."""
from PIL import Image,ImageDraw,ImageFont
import numpy as np,json,os,hashlib,glob
from scipy.ndimage import gaussian_filter
from pathlib import Path
T=Path('tex');T.mkdir(exist_ok=True);meta={}
def put(k,im,src,m=0,piv=[.5,.5]):
 im=im.convert("RGBA"); im.save(T/(k+'.png'))
 meta[k]=dict(id=k,category=src.split('/')[0],source=src,version=1,size=im.size,alpha="straight",pivot=piv,orientation="tip down" if k.startswith('blade') else "xy",blend="add" if m else "mix",dependencies=[str(T/(k+'.png'))],provenance='Project input / review use' if not src.startswith('math') else 'Original procedural',usage=k,quality="candidate",sha256=hashlib.sha256((T/(k+'.png')).read_bytes()).hexdigest())
def raw(a):
 return Image.fromarray(np.uint8(np.clip(a,0,1)*255+.5))
def mask(x):
 return raw(np.dstack([np.ones_like(x)]*3+[x]))
def emit(im,k,gain=1,white=True):
 a=np.array(im.convert("RGB"),dtype=float)/255; z=a.max(2)
 if white: a=np.ones_like(a)
 else: a=a/np.maximum(z[:,:,None],.001)
 return raw(np.dstack([a,np.maximum(0,z-.014)**.86*gain]))
def cell(name,i):
 im=Image.open('../ref/'+name+'.png'); d=im.width//4;x=i%4*d;y=i//4*d
 return im.crop((x,y,x+d,y+d))
for key,n,i,power in [('mist','AT15',10,1.35),('spray','AT14',15,2),('coil','AT11',9,2),('wave','AT06',10,1.85),('sig','AT07',11,3),('dust','AT13',10,1.9),('burst','AT16',2,2),('spark','AT16',12,1.5),('silk','AT05',5,2.3),('rosette','F10-Masks',1,2.3),('ash','F10-Masks',10,1.5),('glyph','F10-Masks',2,2.8)]:
 put(key,emit(cell(n,i),key,power).resize((384,384),Image.Resampling.LANCZOS),'KiemTu/'+n+'#'+str(i),1)
put('seal',emit(Image.open('../ref/Seal.png'),'seal',1.38).resize((896,896),Image.Resampling.LANCZOS),'F10/Seal',1)
s=Image.open('../ref/NguSac.png')
for n,(x,y) in enumerate([(0,315),(624,920),(923,1213),(1222,1536)]):
 a=s.crop((x,0,y,1024));put('blade'+str(n),emit(a,n,1.33,False),'F10/NguSac#'+str(n))
for j,i in enumerate([0,6,13,15]):
 a=cell('AT01',i).crop((30,0,290,320));put('blade'+str(j+4),emit(a,j,2.55,False),'KiemTu/AT01#'+str(i))
y,x=np.mgrid[-1:1:256j,-1:1:256j];d=x*x+y*y
put('halo',mask(np.exp(-4*d)*(1-d).clip(0,1)**2),'math/point',1)
put('lance',mask((1-abs(x))**1.4*np.exp(-50*y*y/(1.001-x*x))),'math/lance',1)
put('chip',mask(np.minimum(1,np.maximum(0,1-abs(x)-abs(y))*24)),'math/chip',1)
put('white',Image.new('RGBA',(4,4),'white'),'math/solid')
rng=np.random.default_rng(42)
y,x=np.mgrid[-1:1:128j,0:1:512j]
z=sum(gaussian_filter(rng.normal(size=x.shape),(k,k*5),mode='wrap')*k*4 for k in [1,2,4,9])
for key,layer in [('flow',np.clip(.44+.15*z,0,1)*np.exp(-3*y*y)*(1-y*y)),('thread',np.exp(-88*y*y)),('rim',np.exp(-6*y*y)*(1-y*y))]:
 put(key,mask(layer),'math/'+key,1)
for f in ['idle','attack','cast','walk']:
 for facing in ['right','left','back','front']:
  for i in range(6):
   name='%s_%s_%02d'%(f,facing,i);put(name,Image.open('../act/frames/'+name+'.png'),'AS48/'+name,0,[.5,244/280])
for n in ['hac_lang_vuong','huyet_lang_dau_dan','nham_giap_thu','thanh_lang','u_hon']:
 for a in ['idle','hit']:
  for i in range(1 if a=='hit' else 3):
   name='%s/se/%s/%02d'%(n,a,i)
   put(n+a+str(i),Image.open('../mob/'+name+'.png'),'TMB7/'+name,0,[.5,.88])
for k,p in [('ground','../ref/terrace.png'),('light',glob.glob('../ref/ground_macro/*08*')[0])]:
 put(k,Image.open(p).convert('RGB').resize((1280,720),Image.Resampling.LANCZOS),'TMB/'+os.path.basename(p))
y,x=np.mgrid[-1:1:360j,-1:1:640j]
put('edge',raw(np.dstack([x*0+.015,x*0+.04,x*0+.088,.04+.42*(x*x*.38+y*y*.62)**1.7+.37*np.exp(-((y+1)/.24)**2)])),'math/vignette')
names={'F01':'Liên Kiếm Phá Giới','F03':'Yến Hồi Kiếm Bộ','F05':'Hoành Kiếm Hộ Thể','F08':'Phi Kiếm Hồi Quang','F10':'Vạn Kiếm Ngự Lệnh','F06':'Trảm Pháp Kiếm','F07':'Hỏa Kiếm Nhập Thân','P02':'Kiếm Huyệt','P04':'Kiếm Tâm Thông Minh','P07':'Hỏa Tâm Tàng Kiếm','P09':'Lưu Ảnh Kiếm Bộ','mix':'Quần chiến'}
def title(k,s,sz,font,c):
 f=ImageFont.truetype('/usr/share/fonts/truetype/noto/Noto'+font+'.ttf',sz*2)
 im=Image.new('RGBA',(round(f.getlength(s))+14,sz*4))
 ImageDraw.Draw(im).text((6,sz*2),s,font=f,fill=c,anchor='lm')
 put(k,im,'math/type Noto SIL OFL')
for k,v in names.items():title('name'+k,v,30,'Serif-Bold','#fff7dc')
for j,v in enumerate(['NHÂN GIỚI','TIÊN GIỚI','THẦN GIỚI']):title('stage'+str(j),v,18,'Sans-Bold','#ffe1a2')
for k in names:title('id'+k,('KIẾM TU    /    '+k.upper()),15,'Sans-Bold','#e6bf72')
for k,s in [('ok','TRÚNG'),('skip','TRƯỢT'),('many','ĐA MỤC TIÊU'),('crowd','30 ĐỆ TỬ'),('proof','GODOT  4.8    /    CPU REPLAY')]:title(k,s,14,'Sans-Bold','#d4e6ee')
for j in [6,12,30]:title("n"+str(j),str(j)+" ĐỆ TỬ",14,"Sans-Bold","#d4e6ee")
for i in [100,180,240]:title('z'+str(i),str(i)+'%',14,'Sans-Bold','#d4e6ee')
json.dump(meta,open('assets.json','w'),indent=1,ensure_ascii=False)
