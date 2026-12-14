"""UWL composition study: exact raster sources, screen-space only. No physical map."""
import argparse, hashlib, io, json, math, random, zipfile
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance, ImageChops

W,H=1280,720
NAMES={1:'Thanh Truc Lam',2:'Linh Vu Son',3:'Bich Thuy Dam'}
# Art-only paths and clearings. These are not walkability, spawn or gameplay coordinates.
DESIGNS={
1:dict(path=[(-60,680),(190,585),(388,475),(615,403),(825,286),(1080,225),(1350,130)],width=84,focus=(730,375),clear=(590,432,135,78),
 clusters=[(80,170,195,150,12,['bamboo_grove','bamboo_screen','fern_bank']),(355,130,190,110,13,['bamboo_grove','bamboo_screen','moss_rock']),(675,120,175,100,10,['bamboo_grove','fern_bank','bamboo_screen']),(1000,110,240,125,12,['bamboo_screen','bamboo_grove','moss_rock']),(120,460,155,130,9,['bamboo_grove','moss_rock','fern_bank']),(420,685,220,120,12,['bamboo_screen','bamboo_grove','fern_bank']),(960,570,260,145,14,['bamboo_grove','bamboo_screen','moss_rock','fern_bank']),(1230,350,155,150,10,['bamboo_grove','fern_bank','moss_rock'])],
 fixed=[('ancient_stela',747,322,1.12,0),('moss_rock',824,327,.94,0),('fern_bank',716,344,.84,0),('wooden_trail',407,466,1.0,0),('wooden_trail',474,432,1.0,0),('moss_rock',476,540,.95,0),('bamboo_grove',1120,710,1.12,0),('bamboo_screen',30,730,1.05,0)]),
2:dict(path=[(-45,675),(180,610),(389,550),(531,429),(662,319),(866,271),(1024,184),(1340,105)],width=77,focus=(798,333),clear=(750,355,122,78),
 clusters=[(100,100,210,120,14,['cliff_face','scholar_crag','mist_pine']),(386,165,155,135,11,['cliff_face','scholar_crag','mist_pine','mountain_fern']),(565,92,145,100,9,['cliff_face','mist_pine']),(923,72,220,100,11,['cliff_face','mist_pine','scholar_crag']),(1260,280,170,170,12,['cliff_face','scholar_crag','mist_pine']),(150,400,160,125,10,['scholar_crag','mist_pine','mountain_fern']),(425,710,220,115,11,['cliff_face','mist_pine','mountain_fern']),(960,600,260,145,14,['scholar_crag','cliff_face','mist_pine','mountain_fern'])],
 fixed=[('broken_gate',748,318,1.12,0),('stone_steps',504,455,.91,0),('stone_steps',550,409,.91,0),('stone_steps',596,363,.91,0),('scholar_crag',850,355,.91,0),('mountain_fern',800,357,.8,0),('cliff_face',570,498,.73,0),('cliff_face',463,388,.73,0),('mist_pine',55,710,1.14,0),('cliff_face',1190,755,1.18,0)]),
3:dict(path=[(-50,660),(196,580),(385,525),(605,498),(825,530),(1040,440),(1330,366)],width=94,focus=(802,356),clear=(603,510,136,76),
 clusters=[(80,155,180,125,11,['reed_bed','wet_boulder','fallen_tree']),(360,110,150,110,10,['reed_bed','wet_boulder']),(1200,180,150,130,11,['reed_bed','wet_boulder','fallen_tree']),(130,410,160,125,10,['reed_bed','wet_boulder','fallen_tree']),(335,710,200,95,9,['reed_bed','fallen_tree','wet_boulder']),(925,700,250,95,12,['reed_bed','wet_boulder','fallen_tree']),(1220,600,125,125,9,['reed_bed','wet_boulder'])],
 fixed=[('lotus_pool',840,327,1.72,0),('lotus_pool',362,272,1.28,0),('waterfall_rock',835,246,1.26,0),('wet_boulder',738,290,.92,0),('wet_boulder',953,327,.96,0),('reed_bed',720,347,.83,0),('reed_bed',898,386,.80,0),('wet_boulder',799,389,.83,0),('reed_bed',979,362,.79,0),('wet_boulder',287,292,.82,0),('reed_bed',430,314,.76,0),('reed_bed',310,329,.77,0),('waterside_stela',1039,339,1.05,0),('fallen_tree',544,380,1.03,0),('wet_boulder',1032,390,.92,0),('reed_bed',1094,369,.79,0),('wet_boulder',685,412,.75,0)])}

def sha(b):return hashlib.sha256(b).hexdigest()
def segdist(x,y,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1];t=max(0,min(1,((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy)))
    return math.hypot(x-a[0]-t*dx,y-a[1]-t*dy)
def pathdist(x,y,path):return min(segdist(x,y,a,b) for a,b in zip(path,path[1:]))
def placements(r,d,assets):
    rng=random.Random(7200+r); rows=[]
    def add(name,x,y,s,rot=0):
        asset=f'r{r:02d}_{name}_r{rot}';assert asset in assets,asset
        layer='surface_feature' if name=='lotus_pool' else ('ground_detail' if name in ('wooden_trail','stone_steps') else 'depth_object')
        rows.append(dict(asset_id=asset,anchor=[round(x,2),round(y,2)],scale=round(s,3),layer=layer))
    for v in d['fixed']:add(*v)
    for cx,cy,rx,ry,count,kinds in d['clusters']:
        accepted=0
        for attempt in range(count*40):
            if accepted>=count:break
            a=rng.random()*math.tau;rad=math.sqrt(rng.random());x=cx+math.cos(a)*rad*rx;y=cy+math.sin(a)*rad*ry
            if not (-110<=x<=W+110 and -40<=y<=H+150):continue
            if pathdist(x,y,d['path'])<d['width']*.69:continue
            qx,qy,qw,qh=d['clear']
            if ((x-qx)/qw)**2+((y-qy)/qh)**2<1:continue
            name=rng.choice(kinds);s=rng.uniform(.77,1.18)
            if name=='fallen_tree' and sum('fallen_tree' in o['asset_id'] for o in rows)>=4:name='reed_bed'
            # Preserve readable silhouette groups while maintaining irregular density.
            if any(math.hypot(x-o['anchor'][0],(y-o['anchor'][1])*1.25)<(44 if name in ('bamboo_grove','mist_pine','cliff_face','scholar_crag') else 30) for o in rows):continue
            add(name,x,y,s);accepted+=1
    return sorted(rows,key=lambda o:({'surface_feature':0,'ground_detail':1,'depth_object':2}[o['layer']],o['anchor'][1]))

def ground_for(r,d,chunk):
    # Use exact Premium terrain raster. Soil-path tint is derived from that same texture,
    # a disposable composition layer, not a replacement source or collision map.
    bg=Image.new('RGB',(W*2,H*2))
    for y in range(0,H*2,chunk.height):
        for x in range(0,W*2,chunk.width):bg.paste(chunk,(x,y))
    soft=Image.new('L',bg.size);dr=ImageDraw.Draw(soft)
    pts=[(int(x*2),int(y*2)) for x,y in d['path']]
    dr.line(pts,fill=222,width=d['width']*2,joint='curve')
    x,y,rx,ry=d['clear'];dr.ellipse((int((x-rx)*2),int((y-ry)*2),int((x+rx)*2),int((y+ry)*2)),fill=196)
    soft=soft.filter(ImageFilter.GaussianBlur(19))
    desat=ImageEnhance.Color(bg).enhance(.27 if r==2 else .48)
    tint=Image.new('RGB',bg.size,[(147,116,70),(142,138,117),(132,106,76)][r-1])
    soil=Image.blend(desat,tint,.48);return Image.composite(soil,bg,soft).convert('RGBA')

def shore_blend(sprite):
    # Composition-only edge treatment. Original PNG and atlas bytes remain unchanged.
    red,green,blue,alpha=sprite.split()
    lo=ImageChops.darker(ImageChops.darker(red,green),blue)
    hi=ImageChops.lighter(ImageChops.lighter(red,green),blue)
    bright=lo.point(lambda v: max(0,min(255,(v-112)*5)))
    neutral=ImageChops.subtract(hi,lo).point(lambda v: max(0,255-v*5))
    edge=ImageChops.invert(alpha.filter(ImageFilter.MinFilter(61))).filter(ImageFilter.GaussianBlur(3))
    mask=ImageChops.multiply(ImageChops.multiply(bright,neutral),edge)
    water_edge=Image.new('RGBA',sprite.size,(96,119,94,255))
    tinted=Image.composite(water_edge,sprite,mask.point(lambda v: round(v*.86)))
    tinted.putalpha(ImageChops.multiply(alpha,mask.point(lambda v:255-round(v*.40))))
    return tinted

def composite(r,d,rows,assets,bg,zoom,focus):
    fx,fy=focus;vx=fx-W/(2*zoom);vy=fy-H/(2*zoom)
    def screen(x,y):return ((x-vx)*zoom,(y-vy)*zoom)
    crop=(round(vx*2),round(vy*2),round((vx+W/zoom)*2),round((vy+H/zoom)*2))
    im=bg.crop(crop).resize((W,H),Image.Resampling.LANCZOS)
    # Ground shadows as one independent pass; no new asset IDs or depth/collision authority.
    shadows=Image.new('RGBA',im.size);sd=ImageDraw.Draw(shadows)
    for o in rows:
        if o['layer']!='depth_object':continue
        a,sprite=assets[o['asset_id']];x,y=screen(*o['anchor']);s=o['scale']*zoom
        w=min(46,max(14,sprite.width*.18))*s;h=w*.34
        sd.ellipse((x-w,y-h,x+w,y+h),fill=(12,25,16,62))
    im=Image.alpha_composite(im,shadows.filter(ImageFilter.GaussianBlur(max(1,round(3*zoom)))))
    visible=0
    for o in rows:
        a,sprite=assets[o['asset_id']];x,y=screen(*o['anchor']);s=o['scale']*zoom*.5
        if o['layer']=='surface_feature':sprite=shore_blend(sprite)
        w,h=max(1,round(sprite.width*s)),max(1,round(sprite.height*s));left=round(x-a['pivot'][0]*s);top=round(y-a['pivot'][1]*s)
        if left>=W or top>=H or left+w<=0 or top+h<=0:continue
        im.alpha_composite(sprite.resize((w,h),Image.Resampling.LANCZOS),(left,top));visible+=1
    return im.convert('RGB'),visible

def main():
    p=argparse.ArgumentParser();p.add_argument('--review',required=True);p.add_argument('--out',required=True);p.add_argument('--source-zips',nargs='*',default=[]);a=p.parse_args()
    out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
    z=zipfile.ZipFile(a.review);assert z.testzip() is None;reg=json.loads(z.read('registry.json'));assert len(reg['maps'])==30 and not any(m['physical_activation'] for m in reg['maps'])
    pages={}
    for page in reg['pages']:
        if page['lod']!=0:continue
        data=z.read(page['file']);assert sha(data)==page['sha256'];pages[page['file']]=Image.open(io.BytesIO(data)).convert('RGBA')
    assets={}
    for row in reg['assets']:
        lod=row['lod']['0'];x,y,w,h=lod['rect'];assets[row['id']]=(row,pages[lod['page']].crop((x,y,x+w,y+h)))
    overrides=[]
    for fn in a.source_zips:
        with zipfile.ZipFile(fn) as src:
            assert src.testzip() is None;raw=next(n for n in src.namelist() if n.endswith('/raw.json'));prefix=raw.rsplit('/',1)[0]+'/'
            for row in json.loads(src.read(raw)):
                rawbytes=src.read(prefix+row['raw']);assert sha(rawbytes)==row['sha256'];old=assets[row['id']][0]
                if old['sha256']==row['sha256']:continue
                img=Image.open(io.BytesIO(rawbytes)).convert('RGBA');box=img.getchannel('A').getbbox();assert box
                row['pivot']=[row['anchor'][0]-box[0],row['anchor'][1]-box[1]];assets[row['id']]=(row,img.crop(box));overrides.append(row['id'])
    receipt={'authority':'art_composition_study_only','physical_activation':False,'registry_sha256':sha(z.read('registry.json')),'review_zip_sha256':sha(Path(a.review).read_bytes()),'source_overrides':overrides,'composition_only_shore_blend':True,'viewports':[],'compositions':[]}
    for r,d in DESIGNS.items():
        rows=placements(r,d,assets);surface=reg['surfaces'][r-1];raw=z.read(surface['chunk']);assert sha(raw)==surface['sha256'];chunk=Image.open(io.BytesIO(raw)).convert('RGB');bg=ground_for(r,d,chunk)
        receipt['compositions'].append({'map_id':f'hunt_r{r:02d}','art_only':True,'placements':rows,'study_path':d['path'],'ground_source_sha256':surface['sha256']})
        for zoom in (1.0,1.8,2.4):
            focus=(W/2,H/2) if zoom==1 else d['focus'];im,visible=composite(r,d,rows,assets,bg,zoom,focus);fn=f'r{r:02d}_{round(zoom*100):03d}_composition.jpg';im.save(out/fn,quality=95,subsampling=0)
            receipt['viewports'].append({'file':fn,'realm':r,'zoom':zoom,'visible':visible,'sha256':sha((out/fn).read_bytes())})
        print('COMPOSITION',r,len(rows),'source_ids',len({o['asset_id'] for o in rows}))
    (out/'composition_receipt.json').write_text(json.dumps(receipt,indent=2))
    print('SOURCE_OVERRIDES',overrides)
if __name__=='__main__':main()
