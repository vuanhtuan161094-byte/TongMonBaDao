"""Static review compositor, no gameplay authority. Run with artifact ZIPs in input dir."""
import argparse, hashlib, io, json, math, random, zipfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

IDS=[15927054094,15927702855,15928066261,15927508282,15929702842,15930001748,15930606261,15930706326,15930775092,15930284025,15929948063,15936754978,15936978835,15928680522]
# World positions in logical tiles. Ground positions only, not runtime navigation.
LAYOUT=[('palace',0,15,9),('scripture_library',0,25,5),('cloudwatch_pagoda',0,5,8),('star_observatory',0,33,3),('sword_court_t4',0,39,15),('celestial_gate',0,15,17),('spirit_spring',0,15,24),('jade_moon_gate',0,15,30),('gate_tower',0,15,44),('sword_trial_court',0,29,16),('house',0,23,30),('mint_house',0,24,40),('herbal_gallery',0,25,23),('teahouse',0,3,26),('water_house',0,5,39),('lotus_pavilion',0,5,21),('moon_lotus_pond',0,5,14),('rain_bridge',0,9,34),('stilt_house',0,2,40),('drum_tower',0,45,3),('mint_pavilion',0,32,27),('pavilion',0,2,5),('archway',0,24,35),('moon_gate',0,30,35),('bamboo_court',0,32,45),('peach_blossom_grove',0,9,4),('peach_blossom_grove',1,22,15),('cloud_rockery',0,1,11),('cloud_rockery',1,42,4),('cloud_rockery',2,44,26),('cloud_rockery',3,1,36),('cloud_rockery',0,44,43),('cherry',0,12,5),('cherry',1,19,5),('cherry',2,9,25),('cherry',3,18,38),('cherry',0,30,42),('bamboo',0,3,17),('bamboo',1,6,26),('bamboo',2,11,40),('bamboo',3,29,28),('bamboo',0,46,36),('crystal',0,45,24),('herb',0,28,23),('logpile',0,24,34),('anvil',0,27,32),('dan_cauldron',0,28,26),('handcart',0,21,35),('log_stack',0,27,34),('ore_crystal',0,41,26),('cloud_rockery',1,0,4),('cloud_rockery',2,17,1),('cloud_rockery',3,33,0),('cloud_rockery',0,47,11),('cloud_rockery',2,48,31),('cloud_rockery',1,47,46),('cloud_rockery',3,36,48),('cloud_rockery',0,21,48),('cloud_rockery',2,5,48),('cloud_rockery',1,-1,30),('peach_blossom_grove',2,38,41),('peach_blossom_grove',3,3,46),('bamboo_court',1,44,33),('bamboo_court',2,26,0),('bamboo_court',3,-1,19),('bamboo',1,11,2),('bamboo',2,41,47),('bamboo',3,3,2),('cherry',2,34,46),('cherry',1,46,17)]
ROADS=[[(15,46),(15,33),(15,27)],[(15,21),(15,17)],[(15,33),(20,33),(20,25),(23,25)],[(20,33),(20,36),(30,36),(30,32),(32,32)],[(15,21),(21,21),(21,18),(26,18)],[(21,18),(21,10),(25,10)],[(26,18),(30,18)],[(15,33),(10,33),(9,34),(7,36)],[(15,21),(10,21),(10,15),(8,15)],[(10,21),(8,21)],[(32,27),(32,24),(39,24)],[(32,32),(32,40),(35,40)]]

def main(root,out):
 out.mkdir(parents=True,exist_ok=True); bank={}; archives={}
 for i in IDS:
  p=root/f'github-actions-artifact-{i}.zip'
  with zipfile.ZipFile(p) as z:
   d=json.loads(z.read('manifest.json')); records=d.get('records',d.get('sprites',[])); archives[str(i)]=hashlib.sha256(p.read_bytes()).hexdigest()
   for r in records:
    name=r.get('asset',r.get('id')); rot=r.get('rotation',r.get('angle',0)//90); fn=r.get('sprite'); anchor=r.get('anchor_2x'); sha=r.get('sha256',r.get('sprite_sha256'))
    if not fn or not anchor or fn not in z.namelist():continue
    raw=z.read(fn); digest=hashlib.sha256(raw).hexdigest(); assert digest==sha,(i,fn)
    im=Image.open(io.BytesIO(raw)).convert('RGBA'); assert im.getchannel('A').getextrema()[0]==0
    bank[name,rot]=(im,anchor,i,fn,digest)
 W,H=2600,1550; ox,oy=1300,130
 def xy(x,y):return (ox+25*(x-y),oy+13*(x+y))
 rng=np.random.default_rng(512); xx,yy=np.meshgrid(np.arange(W,dtype=np.float32),np.arange(H,dtype=np.float32)); u=(xx-ox)/50+(yy-oy)/26;v=(yy-oy)/26-(xx-ox)/50
 def noise(w,h):
  a=rng.integers(0,256,(h,w),dtype=np.uint8);return np.asarray(Image.fromarray(a).resize((W,H),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5
 n=0.60*noise(28,18)+0.26*noise(80,48)+0.1*noise(180,100)+0.04*noise(700,400)
 # Ground color is a diagnostic procedural underlay, not accepted painted terrain.
 base=np.empty((H,W,3),dtype=np.uint8); edge=np.clip((np.maximum(abs(u-23),abs(v-23))-20)/12,0,1); glow=np.exp(-((u-18)**2+(v-18)**2)/700)
 for c,(b,m,e) in enumerate([(155,65,-30),(177,57,-20),(128,65,9)]):base[:,:,c]=np.clip(b+n*m+edge*e+glow*9,0,255)
 im=Image.fromarray(base).convert('RGBA'); draw=ImageDraw.Draw(im,'RGBA'); rnd=random.Random(12)
 # Terrain patches and clusters follow world plane rather than screenshot perspective.
 for _ in range(2300):
  x,y=rnd.uniform(-4,50),rnd.uniform(-4,50); px,py=xy(x,y); l=rnd.uniform(2,11); col=rnd.choice([(130,160,111,255),(171,186,129,255),(139,169,121,255),(186,191,144,255)]);draw.line([(px-l,py+2),(px,py),(px+l,py-2)],fill=col,width=1)
 # Pond and meandering water channel: background only, not a water or bridge navigation claim.
 def shape(points):return [xy(*p) for p in points]
 river=[(-8,26),(-4,29),(0,31),(5,32),(9,34),(11,37),(10,40),(9,44),(8,49),(6,56)]
 
 for width,color in [(112,(103,129,105,255)),(101,(180,186,145,255)),(88,(78,139,141,255)),(63,(100,164,155,255))]:
  pts=shape(river);draw.line(pts,fill=color,width=width,joint='curve')
  for px,py in pts:draw.ellipse((px-width/2,py-width/2,px+width/2,py+width/2),fill=color)
 # Path underlay and pavers: linked world-axis runs, with slab boundaries.
 for path in ROADS:
  for a,b in zip(path,path[1:]):
   x,y=a; X,Y=b; dx,dy=X-x,Y-y; length=math.hypot(dx,dy); nx,ny=-dy/length,dx/length; w=.82
   draw.polygon(shape([(x+nx*w,y+ny*w),(X+nx*w,Y+ny*w),(X-nx*w,Y-ny*w),(x-nx*w,y-ny*w)]),fill=(124,131,108,255))
   for j in range(math.ceil(length*2)):
    t=j*.5/length; t1=min(1,(j+1)*.5/length); sx,sy=x+dx*t,y+dy*t; ex,ey=x+dx*t1,y+dy*t1; c=rnd.randint(0,12); poly=[(sx+nx*.74,sy+ny*.74),(ex+nx*.74,ey+ny*.74),(ex-nx*.74,ey-ny*.74),(sx-nx*.74,sy-ny*.74)];draw.polygon(shape(poly),fill=(190+c,190+c,167+c,255),outline=(161,164,141,255))
 # Main open courtyard.
 for a in range(11,20):
  for b in range(18,21):
   c=rnd.randint(0,12);draw.polygon(shape([(a,b),(a+1,b),(a+1,b+1),(a,b+1)]),fill=(194+c,193+c,171+c,255),outline=(164,169,148,255))
 # Draw real sprites at exact 1x (source is 2x); use their measured anchors.
 records=[]
 for name,rot,x,y in sorted(LAYOUT,key=lambda q:q[2]+q[3]):
  src,anchor,i,fn,digest=bank[name,rot];px,py=xy(x,y); size=(round(src.width/2),round(src.height/2)); sprite=src.resize(size,Image.Resampling.LANCZOS); alpha=sprite.getchannel('A');rgb=ImageEnhance.Color(sprite.convert('RGB')).enhance(.93);rgb=ImageEnhance.Contrast(rgb).enhance(1.035);sprite=rgb.convert('RGBA');sprite.putalpha(alpha); left,top=round(px-anchor[0]/2),round(py-anchor[1]/2);im.alpha_composite(sprite,(left,top));records.append(dict(asset=name,rotation=rot,tile=[x,y],artifact=i,sprite=fn,sha256=digest,anchor_2x=anchor,native_size=list(size)))
 # Subtle final color grade; source sprite geometry is not warped.
 full=im.convert('RGB'); full.save(out/'map_full.jpg',quality=93,subsampling=0)
 def viewport(z,center,file):
  cx,cy=center; w,h=1280/z,720/z; crop=full.crop((round(cx-w/2),round(cy-h/2),round(cx+w/2),round(cy+h/2)));crop.resize((1280,720),Image.Resampling.LANCZOS).save(out/file,quality=95,subsampling=0)
 viewport(.50,(1300,775),'map_overview.jpg');viewport(1,xy(23,19),'map_100.jpg');viewport(1.8,xy(17,14),'map_180.jpg')
 (out/'manifest.json').write_text(json.dumps(dict(status='STATIC COMPOSITION CANDIDATE; no runtime or navigation acceptance',projection=[[25,13],[-25,13]],source_scale=2,archives=archives,placements=records,zooms=[.50,1,1.8],terrain='procedural diagnostic underlay; no new painted or Blender mesh source',color_grade='saturation .93, contrast 1.035, source alpha unchanged',omissions='alternative evolution tiers, rotations, standalone roof parts and weapon library not placed as independent buildings'),indent=2))
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--input',type=Path,default=Path('/mnt/data'));p.add_argument('--output',type=Path,default=Path('/mnt/data/guofeng_composition'));a=p.parse_args();main(a.input,a.output)
