from PIL import Image,ImageDraw,ImageFont,ImageFilter
import numpy as np, pathlib, sys
from scipy.ndimage import distance_transform_edt, gaussian_filter
p=pathlib.Path(sys.argv[1]);out=pathlib.Path(sys.argv[2]);out.mkdir(exist_ok=True,parents=True);m=out/'master';m.mkdir(exist_ok=True)
im=Image.open(p).convert('RGB').resize((1408,1056),Image.Resampling.LANCZOS)
# The approved concept is a painted reference sheet. Explicitly crop/matte individual art, never the entire fan/scene.
def matte(box,mask=None,solid=1):
 a=np.asarray(im.crop(box)).astype(float)/255; h,w=a.shape[:2]
 # Estimate local dark slate backdrop from horizontal low quantile, preserve source pigments.
 bg=np.percentile(a,15,axis=1)[:,None,:];bg=gaussian_filter(bg,(5,0,0));bg=np.minimum(bg,.24)
 delta=np.maximum(a-bg,0); signal=np.max(delta,axis=2)
 alpha=np.clip((signal-.045)/.36,0,1)**.80
 if mask is not None:alpha*=mask
 # strong core, translucent low-value source pixels; approximate unmatting against the slate backdrop.
 alpha=np.clip(alpha*solid,0,1);rgb=np.clip((a-bg*(1-alpha[...,None]))/np.maximum(alpha[...,None],.04),0,1)
 rgb=np.where(alpha[...,None]>.015,rgb,0)
 return Image.fromarray(np.uint8(np.dstack([rgb,alpha])*255),'RGBA')
def fit(a,size,height,cy):
 scale=height/a.height;a=a.resize((round(a.width*scale),height),Image.Resampling.LANCZOS);r=Image.new('RGBA',size);r.paste(a,((size[0]-a.width)//2,round(cy-height/2)));return r
# source rows: Mộc, Hỏa, Thổ, Kim (purple-silver art), Thủy. Four individual cropped blades in each.
xs=[[371,416,464,512],[917,971,1018,1065],[646,696,744,793],[1197,1247,1295,1340],[89,140,190,240]]
for g,row in enumerate(xs):
 for j,x in enumerate(row):
  box=(x-25,762,x+26,1021);yy,xx=np.mgrid[0:259,0:51];
  # keep ornamental head/streamer, remove lower scene-wide wisps; the lower blade is central.
  width=np.interp(yy,[0,40,100,160,242,250,258],[23,24,19,10,5,3.4,0.1]);mask=np.clip((width-abs(xx-25))/3,0,1);mask*=np.clip((258-yy)/2,0,1)
  a=matte(box,mask,1.18).rotate(180);r=fit(a,(320,1152),1099,587.5);i=g*4+j;r.save(m/f'sword_{i:02d}.png');(out/f'sword_{i:02d}.rgba').write_bytes(r.tobytes());aa=np.asarray(r)[:,:,3]/255.;edge=np.exp(-distance_transform_edt(aa>.18)/3.7)*aa;(out/f'sword_{i:02d}.rim').write_bytes(np.uint8(edge*255).tobytes())
# closed source is the specifically designed closed hap, not JX mesh 12.
closed=matte((1194,15,1353,555),None,1.12);closed=fit(closed,(512,768),650,363);closed.save(m/'closed.png');(out/'master_0.rgba').write_bytes(closed.tobytes())
# clean detail panel contains the central open case with its ornamental wings. Extract independent wings and hub from this art.

# Lower arc of the actual opened concept: polygon excludes overhead sword stems and floor.
maskim=Image.new('L',(868,166));md=ImageDraw.Draw(maskim);md.polygon([(0,0),(80,4),(150,11),(230,70),(310,62),(360,17),(405,0),(460,0),(505,17),(558,62),(638,70),(718,11),(788,4),(867,0),(867,145),(650,145),(550,148),(485,163),(378,163),(320,148),(220,145),(0,145)],fill=255);mask=np.array(maskim)/255.
openart=matte((270,389,1138,555),mask,1.15).resize((339,143),Image.Resampling.LANCZOS)
# crop the gold frame at edges and use only the shaped wing art, center distinct.
a=np.asarray(openart).copy();a[:2,:,3]=0;a[-2:,:,3]=0;a[:,:2,3]=0;a[:,-2:,3]=0
openart=Image.fromarray(a);openart.save(m/'open_detail.png')
for i,side in [(1,-1),(2,1)]:
 r=Image.new('RGBA',(512,768));wing=openart.crop((0,0,169,143) if side<0 else (169,0,339,143)).resize((245,207),Image.Resampling.LANCZOS);r.paste(wing,(256-245 if side<0 else 256,628-130));r.save(m/f'wing_{i}.png');(out/f'master_{i}.rgba').write_bytes(r.tobytes())
hub=openart.crop((111,0,228,143)).resize((172,210),Image.Resampling.LANCZOS);r=Image.new('RGBA',(512,768));r.paste(hub,(170,628-165));r.save(m/'hub.png');(out/'master_3.rgba').write_bytes(r.tobytes())
# New formation artwork: five ornamental petal-shaped sectors derived from the approved open-hap motif.
# Source texture, engraved double bands, and Chinese element seal characters. Not the old F10 Seal.png.
S=1024; c=512; ritual=Image.new('RGBA',(S,S));d=ImageDraw.Draw(ritual)
for rad,w,col in [(467,9,(193,153,90,210)),(448,5,(235,212,149,230)),(385,6,(186,145,83,210)),(301,6,(186,145,83,200)),(125,5,(225,191,113,240))]:d.ellipse((c-rad,c-rad,c+rad,c+rad),outline=col,width=w)
for i in range(5):
 import math
 a=i*2*math.pi/5-math.pi/2;px=c+int(332*math.cos(a));py=c+int(332*math.sin(a));
 # real source ornament, fanned radially, with underlying seal medallion
 d.ellipse((px-70,py-70,px+70,py+70),fill=(25,44,58,242),outline=(221,185,112,250),width=7)
 d.ellipse((px-59,py-59,px+59,py+59),outline=(120,165,174,215),width=2)
 f=ImageFont.truetype('/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc',62,index=2)
 d.text((px,py),['木','火','土','金','水'][i],font=f,anchor='mm',fill=(239,215,158,255),stroke_width=1,stroke_fill=(71,49,30,255))
 for j in range(2):
  a2=a+(j*2-1)*.31; x=c+int(413*math.cos(a2));y=c+int(413*math.sin(a2));orn=openart.crop((0,0,110,108)).resize((124,100),Image.Resampling.LANCZOS).rotate(-math.degrees(a2)-90,expand=True,resample=Image.Resampling.BICUBIC);ritual.alpha_composite(orn,(x-orn.width//2,y-orn.height//2))
 # fine engraved paths between center and elemental node, not damage geometry
 d.line([(c+int(137*math.cos(a)),c+int(137*math.sin(a))),(px,py)],fill=(177,142,79,180),width=3)
for i in range(40):
 a=i*2*math.pi/40;u=(c+int(449*math.cos(a)),c+int(449*math.sin(a)));v=(c+int(465*math.cos(a)),c+int(465*math.sin(a)));d.line([u,v],fill=(225,190,117,235),width=3)
centerart=openart.crop((112,0,227,141)).resize((196,196),Image.Resampling.LANCZOS);ritual.alpha_composite(centerart,(414,414))
ritual.save(m/'formation.png');(out/'formation.rgba').write_bytes(ritual.tobytes())
# compact master proof on two backgrounds, actual extracted pixels
sheet=Image.new('RGB',(1280,720),(25,31,39));draw=ImageDraw.Draw(sheet);font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
for g in range(5):
 for j in range(4):
  i=g*4+j;src=Image.open(m/f'sword_{i:02d}.png');src=src.resize((65,234));sheet.paste(src,(g*251+j*59,20),src)
 draw.text((g*251+85,258),['WOOD','FIRE','EARTH','METAL','WATER'][g],font=font,fill=(225,225,225))
for name,x,w,h in [('closed.png',30,200,360),('open_detail.png',245,480,200),('formation.png',780,380,380)]:
 a=Image.open(m/name);a.thumbnail((w,h));sheet.paste(a,(x,310),a)
sheet.save(out/'master_review.jpg',quality=93)
