from pathlib import Path
import numpy as np, json, hashlib, re, shutil, math
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import distance_transform_edt, map_coordinates
from scipy.fft import fft2, ifft2
ROOT=Path(__file__).resolve().parent
SRC=ROOT/'source'; OUT=ROOT/'atlas'; SPR=ROOT/'sprites'; TIL=ROOT/'tiles'; REV=ROOT/'review'
for p in (OUT,SPR,TIL,REV):p.mkdir(exist_ok=True)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def writej(p,x):p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n')
def cropcell(im,n,i):
 x,y=i%n,i//n; w,h=im.size; box=(round(x*w/n),round(y*h/n),round((x+1)*w/n),round((y+1)*h/n));return im.crop(box),box
names={
 'CAV-G01':'compact_slate fractured_slate fine_basalt_scree dark_basalt_slab matte_obsidian damp_cave_stone worn_mineral_trail dark_silt mineral_veined_stone'.split(),
 'CAV-P01':'flat_slate_chip paired_slate_chips stacked_flakes angular_rubble dark_pebble_scatter fractured_slab small_basalt_boulder twin_boulders low_rock_pile weathered_rock rock_foot_wedge rounded_basalt_chunk single_violet_crystal double_crystal small_crystal_fan dark_obsidian_shard crystal_on_rock broken_crystal_cluster single_stalagmite paired_stalagmites short_stalagmite_group hanging_stalactite paired_hanging_tips low_cave_shelf cave_mushroom_single mushroom_cluster pale_lichen_patch dry_root_knot short_root_bundle tiny_cave_moss stone_crack_decal scree_decal damp_stain_decal mineral_vein_decal scattered_chips_decal worn_stone_seam_decal'.split(),
 'R04-A01':'stone_lintel short_cave_pillar tall_carved_pillar broken_cave_pillar shrine_doorway low_stone_altar ancient_stone_arch collapsed_arch stair_ne_sw stair_nw_se low_wall_ne_sw low_wall_nw_se cave_lantern_pedestal broken_temple_corner gate_fragment offering_platform'.split(),
 'R04-H01':'secondary_cave_entrance collapsed_chamber_arch crystal_cavern_altar deep_cavern_recess'.split(),
 'R04-W01':'wall_ne_high_a wall_ne_high_b wall_ne_slope wall_nw_high corner_outer wall_step_end alcove_inner wall_end_slope pillar_group_high wall_low_long wall_terrace overhang_stalactite wall_foot_slope ledge_broad_a stalagmite_group ledge_broad_b'.split()}
rows={}; images={}; metrics=[]
# Moisan periodic plus smooth component: remove boundary-induced low-frequency ramp, then exact edge equality with narrow taper.
def edge_mae(a):
 a=a.astype(float); return [round(float(np.mean(abs(a[0]-a[-1]))),4),round(float(np.mean(abs(a[:,0]-a[:,-1]))),4)]
def periodic(im):
 a=np.asarray(im.convert('RGB'),dtype=np.float64); h,w=a.shape[:2]; v=np.zeros_like(a)
 v[0]+=a[-1]-a[0]; v[-1]+=a[0]-a[-1]; v[:,0]+=a[:,-1]-a[:,0];v[:,-1]+=a[:,0]-a[:,-1]
 den=2*np.cos(2*np.pi*np.arange(h)/h)[:,None]+2*np.cos(2*np.pi*np.arange(w)/w)[None,:]-4;den[0,0]=1
 f=fft2(v,axes=(0,1))/den[:,:,None];f[0,0]=0
 b=a-ifft2(f,axes=(0,1)).real
 # exact opposing border pixels; smoothly taper only the local residual over 12px.
 for axis in [0,1]:
  c=np.moveaxis(b,axis,0);d=(c[-1]-c[0])/2
  for k in range(12):
   weight=(1-k/11)**2;c[k]+=d*weight;c[-1-k]-=d*weight
 b=np.uint8(np.clip(np.rint(b),0,255));return Image.fromarray(b),edge_mae(a),edge_mae(b)
def key(im):
 a=np.asarray(im.convert('RGB'),dtype=float);r,g,b=np.moveaxis(a,-1,0);ex=g-np.maximum(r,b)
 alpha=np.clip((165-ex)/145,0,1);alpha[ex<=20]=1;alpha[ex>=165]=0
 # suppress residual chroma in edge pixels, preserving opaque purple/gray art
 g=np.minimum(g,np.maximum(r,b)+5)
 rgba=np.dstack([r,g,b,alpha*255]).round().clip(0,255).astype('uint8');rgba[rgba[:,:,3]==0,:3]=0
 return Image.fromarray(rgba,'RGBA')
def register(id,name,im,source,cell,kind,box=None):
 alpha=im.getchannel('A');bb=alpha.getbbox();assert bb,id
 im=im.crop(bb);a=np.asarray(im.getchannel('A'));h,w=a.shape
 # Contact anchor estimated from lowest 10% visible silhouette, separate from attachment/decals.
 if kind=='hanging': pivot=[.5,0.04]
 elif kind=='decal':pivot=[.5,.5]
 else:
  ys,xs=np.where((a>=128)&(np.indices(a.shape)[0]>=h*.89));pivot=[round(float(np.median(xs)/(max(1,w-1))),5) if len(xs) else .5, .99]
 p=SPR/(id+'.png');im.save(p);images[id]=im
 rows[id]={'id':id,'name':name,'kind':kind,'source':source,'source_sha256':sha(SRC/source),'cell':cell,'source_cell_rect':box,'alpha_bbox':list(bb),'size':[w,h],'anchor':pivot,'anchor_status':'silhouette_candidate','visible_height':h,'sha256':sha(p),'socket_status':'not_applicable'}
 if 'wall' in name or 'stair' in name or 'arch' in name or 'lintel' in name or 'ledge' in name:
  rows[id]['socket_status']='candidate_requires_native_fit'
  yy,xx=np.where(a>=128);lo,hi=np.quantile(xx,[.12,.88]);pts=[]
  for mask in (xx<=lo,xx>=hi):
   xx1,yy1=xx[mask],yy[mask];bot=yy1>=np.quantile(yy1,.85);pts.append([round(float(np.median(xx1[bot])/max(1,w-1)),5),round(float(np.median(yy1[bot])/max(1,h-1)),5)])
  rows[id]['socket_candidates']={'left':pts[0],'right':pts[1],'basis':'opaque silhouette bottom contacts of left/right 12% bands; native fit unverified; not navigation'}
for i,name in enumerate(names['CAV-G01']):
 im,box=cropcell(Image.open(SRC/'CAV-G01.png'),3,i);im,before,after=periodic(im);id=f'CAV_G_{i+1:02}'
 p=TIL/(id+'.png');im.save(p);rows[id]={'id':id,'name':name,'kind':'tile','source':'CAV-G01.png','source_sha256':sha(SRC/'CAV-G01.png'),'cell':[i//3,i%3],'source_cell_rect':box,'size':list(im.size),'anchor':[.5,.5],'sha256':sha(p),'seam_mae_before':before,'seam_mae_after':after};metrics.append([id,before,after])
for sheet,n,pre in [('CAV-P01',6,'CAV_P'),('R04-A01',4,'R04_A'),('R04-H01',2,'R04_H'),('R04-W01',4,'R04_W')]:
 f='R04_WALL01_master.png' if sheet=='R04-W01' else sheet+'.png'; master=Image.open(SRC/f)
 for i,name in enumerate(names[sheet]):
  cell,box=cropcell(master,n,i);kind='decal' if name.endswith('decal') or name in ('pale_lichen_patch','tiny_cave_moss') else ('hanging' if 'hanging' in name or 'overhang' in name or name=='low_cave_shelf' else 'prop')
  register(f'{pre}_{i+1:02}',name,key(cell),f,[i//n,i%n],kind,box)
register('R04_H_05','main_cave_entrance',Image.open(SRC/'R04_cave_entrance_master.png').convert('RGBA'),'R04_cave_entrance_master.png',None,'prop')
assert len(rows)==82 and len(images)==73
# Separate source atlas pages by family, 4px transparent gutter and edge extrusion into alpha-zero RGB.
# Runtime max 2048 per page. Shelf packing with natural dimensions; only hero 05 scaled to <=1024.
reg={'schema':1,'scope':'R04 only additive atlas, no changes to original 126 regions','pages':{},'entries':{}}
for family,ids in [('r04_small',[k for k in images if k.startswith('CAV_P')]),('r04_wall',[k for k in images if k.startswith('R04_W')]),('r04_arch',[k for k in images if k.startswith('R04_A')]),('r04_hero',[k for k in images if k.startswith('R04_H')])]:
 page=Image.new('RGBA',(2048,2048)); x=y=4; lineh=0; pn=0; ent=[]
 def flush():
  global page,x,y,lineh,pn,ent
  if not ent:return
  pid=f'{family}_{pn:02}'; used=(max(v[1][0]+v[1][2]+4 for v in ent),max(v[1][1]+v[1][3]+4 for v in ent));page=page.crop((0,0,*used));p=OUT/(pid+'.webp');page.save(p,'WEBP',lossless=True,method=4)
  reg['pages'][pid]={'file':p.name,'size':list(page.size),'sha256':sha(p),'count':len(ent)}
  check=Image.open(p).convert('RGBA');assert np.array_equal(np.asarray(page)[:,:,3],np.asarray(check)[:,:,3]);
  for id,rect,sz in ent:
   q=rows[id]; reg['entries'][id]={'source':q['source'],'cell':q['cell'],'kind':q['kind'],'anchor':q['anchor'],'visible_height':sz[1],'page':pid,'rect':rect}
  pn+=1;page=Image.new('RGBA',(2048,2048));x=y=4;lineh=0;ent=[]
 for id in ids:
  im=images[id].copy();im.thumbnail((1024,1024),Image.Resampling.LANCZOS);w,h=im.size
  if x+w+4>2048:x=4;y+=lineh+8;lineh=0
  if y+h+4>2048:flush()
  page.paste(im,(x,y));ent.append((id,[x,y,w,h],[w,h]));x+=w+8;lineh=max(lineh,h)
 flush()
writej(OUT/'r04_premium_atlas.json',reg)
# Contact sheet on dark neutral background for alpha review, preserve true aspect.
for pre, n in [('CAV_P',6),('R04_A',4),('R04_W',4),('R04_H',3)]:
 ids=[k for k in images if k.startswith(pre)];side=240;canvas=Image.new('RGB',(n*side,math.ceil(len(ids)/n)*side),'#24252d');d=ImageDraw.Draw(canvas)
 for i,id in enumerate(ids):
  im=images[id].copy();im.thumbnail((side-24,side-32));xx=(i%n)*side+(side-im.width)//2;yy=(i//n)*side+(side-26-im.height)//2;canvas.paste(im,(xx,yy),im);d.text(((i%n)*side+9,(i//n)*side+side-20),id,fill='white')
 canvas.save(REV/(pre+'_contact.png'))
# Show 3x3 repeats in a compact overview, each tile independent.
canvas=Image.new('RGB',(990,990))
for i in range(9):
 im=Image.open(TIL/f'CAV_G_{i+1:02}.png').resize((110,110));p=Image.new('RGB',(330,330))
 for y in range(3):
  for x in range(3):p.paste(im,(110*x,110*y))
 canvas.paste(p,((i%3)*330,(i//3)*330))
canvas.save(REV/'ground_repeat_3x3.png')
writej(ROOT/'asset_manifest.json',{'count':len(rows),'tiles':9,'props_and_decals':73,'status':'processed_candidate_not_native','sources':{p.name:sha(p) for p in SRC.glob('*.png')},'assets':list(rows.values()),'runtime_registry':'atlas/r04_premium_atlas.json','socket_warning':'Candidate endpoints are not verified sockets; no physical collision/navigation semantics.'})
print('ASSETS',len(rows),'PAGES',len(reg['pages']),'REGIONS',len(reg['entries']),'seams',metrics)
