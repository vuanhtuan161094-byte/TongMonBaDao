"""PXT03 Classic Hybrid World: level training fields, original baked scenery and reusable UWL sprites. Art only."""
import argparse, hashlib, io, json, math, shutil, zipfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W,H=1536,1024
X0,Y0=-192,-320
STEP=16
NX,NY=121,133
K=math.sqrt(50**2-26**2)*math.sqrt(2)/2
FALL=[(410,70,.66),(421,124,.63),(437,171,.55),(445,221,.45),(451,260,.45)]
REG_SHA='c8b4f3fa8f79bcaf3476424756debbe7c58226a7cb49a4e419f8c7c4a4198aad'
BASE_SHA='c52a57ed1e5448dd97ec580664c77bc5cee075ebd72f1649635fc494a7287d26'
# Low relief is intentionally NOT terrain collision or a gameplay route. Both primary and
# secondary open fields remain unoccupied by tall scenery. All positions are art-study UV.
DESIGNS={
1:dict(path=[(-90,790,.68),(195,680,.68),(395,595,.68),(690,565,.68),(965,565,.68),(1200,475,.68),(1610,330,.68)],
 width=68,clear=(695,565,224,143,.68),extra=(1080,755,176,94,.68),
 branch=[(690,565,.68),(735,460,.68),(790,320,.68),(910,120,.68)],
 focus=(790,460),
 clusters=[(145,265,128,122,9,['bamboo_grove','bamboo_screen','fern_bank']),
 (510,245,160,115,11,['bamboo_grove','bamboo_screen','moss_rock','fern_bank']),
 (1070,200,180,95,10,['bamboo_grove','bamboo_screen','fern_bank']),
 (1340,320,120,140,10,['bamboo_grove','moss_rock','fern_bank']),
 (130,890,110,94,8,['bamboo_screen','fern_bank','moss_rock']),
 (510,925,170,90,11,['bamboo_grove','bamboo_screen','fern_bank']),
 (1375,865,110,138,9,['bamboo_grove','moss_rock','fern_bank']),
 (245,465,75,100,5,['bamboo_screen','fern_bank','moss_rock'])],
 fixed=[('ancient_stela',950,645,.85,0),('fern_bank',920,659,.72,0),('moss_rock',484,445,.91,0),('bamboo_screen',1125,335,.86,0)]),
2:dict(path=[(-80,810,.70),(240,670,.70),(450,590,.70),(760,550,.70),(1070,558,.70),(1300,450,.70),(1610,360,.70)],
 width=75,clear=(755,555,249,151,.70),extra=(360,798,158,97,.70),
 branch=[(1040,558,.70),(1045,455,.70),(1040,320,.70),(1170,200,.70)],
 focus=(880,477),
 clusters=[(140,250,133,120,9,['scholar_crag','cliff_face','mist_pine','mountain_fern']),
 (520,170,160,95,9,['mist_pine','cliff_face','mountain_fern']),
 (1350,230,120,110,9,['cliff_face','mist_pine','scholar_crag']),
 (140,485,110,125,7,['scholar_crag','mist_pine','mountain_fern']),
 (140,965,120,100,7,['mist_pine','cliff_face','mountain_fern']),
 (650,930,190,90,10,['mist_pine','mountain_fern','cliff_face']),
 (1325,780,135,145,10,['scholar_crag','mist_pine','cliff_face','mountain_fern'])],
 fixed=[('mist_pine',925,725,.90,0),('mountain_fern',876,735,.75,0),('broken_gate',1175,670,.83,1),('mountain_fern',1230,690,.82,0)]),
3:dict(path=[(-90,820,.68),(225,720,.68),(445,632,.68),(765,625,.68),(1030,585,.68),(1255,480,.68),(1610,440,.68)],
 width=69,clear=(780,625,225,143,.68),extra=(1110,805,170,93,.68),
 branch=[(1030,585,.68),(936,477,.68),(850,350,.68),(950,180,.68)],
 focus=(735,453),
 clusters=[(140,260,110,110,8,['reed_bed','wet_boulder','fallen_tree']),
 (1050,195,170,100,10,['reed_bed','wet_boulder']),
 (1350,290,125,145,9,['reed_bed','wet_boulder','fallen_tree']),
 (140,925,120,100,8,['reed_bed','wet_boulder','fallen_tree']),
 (620,925,175,105,10,['reed_bed','wet_boulder','fallen_tree']),
 (1350,900,120,110,8,['reed_bed','wet_boulder']),
 (210,520,90,73,6,['reed_bed','wet_boulder'])],
 fixed=[('waterside_stela',1000,728,.83,0),('wet_boulder',955,725,.75,0),('fallen_tree',1140,340,.89,0),('wet_boulder',657,440,.78,0)])}
BROOK=[(240,-200,.61),(221,50,.61),(249,166,.61),(233,260,.61),(260,342,.60),(275,410,.60),(307,462,.60),(320,510,.60),(345,595,.60),(335,662,.60),(306,735,.60),(302,825,.60),(275,907,.60),(230,1100,.60)]
SCENIC={
1:[("truc_teahouse",850,410,97),("mist_brook_bridge",345,595,86),("old_bamboo_shrine",1155,350,80)],
2:[("celestial_gate",1010,390,112),("cloudwatch_spire",1180,230,98),("sword_court",420,305,108)],
3:[("lotus_moon_gate",850,405,96),("blossom_islet",485,330,57),("jade_bank_shrine",245,535,82)]}
def sha(data):return hashlib.sha256(data).hexdigest()
def dump(path,obj):path.write_text(json.dumps(obj,indent=2,ensure_ascii=False),encoding='utf8')
def smooth(x):
    t=np.clip(x,0,1);return t*t*(3-2*t)
def path_field(u,v,points):
    shape=np.broadcast_shapes(u.shape,v.shape);d2=np.full(shape,1e20);grade=np.zeros(shape)
    for (ax,ay,az),(bx,by,bz) in zip(points,points[1:]):
        dx,dy=bx-ax,by-ay;t=np.clip(((u-ax)*dx+(v-ay)*dy)/(dx*dx+dy*dy),0,1)
        q=(u-ax-t*dx)**2+(v-ay-t*dy)**2;mask=q<d2;grade=np.where(mask,az+t*(bz-az),grade);d2=np.minimum(d2,q)
    return np.sqrt(d2),grade

def profile(r,u,v):
    d=DESIGNS[r]
    base=.70 if r==2 else .68
    # No ridge stacks, terrace grades, elevation steps, steep playable slopes or cliff mesh.
    grain=np.sin(u*.022+np.sin(v*.016))*np.cos(v*.019+np.cos(u*.014))
    border=np.maximum.reduce([np.broadcast_to(smooth((170-u)/170),np.broadcast_shapes(u.shape,v.shape)),
                               np.broadcast_to(smooth((u-(W-170))/170),np.broadcast_shapes(u.shape,v.shape)),
                               np.broadcast_to(smooth((155-v)/155),np.broadcast_shapes(u.shape,v.shape)),
                               np.broadcast_to(smooth((v-(H-115))/115),np.broadcast_shapes(u.shape,v.shape))])
    height=base+.028*grain+.18*border
    dist,_=path_field(u,v,d['path'])
    bd,_=path_field(u,v,d['branch'])
    route=np.maximum(smooth((d['width']*1.15-dist)/(d['width']*.68)),
                     smooth((d['width']*.60-bd)/(d['width']*.40))*.88)
    for cx,cy,rx,ry,z in (d['clear'],d['extra']):
        q=np.sqrt(((u-cx)/rx)**2+((v-cy)/ry)**2)
        clear=smooth((1.10-q)/.42)
        route=np.maximum(route,clear*.76)
        height=height*(1-clear)+z*clear
    height=height*(1-route)+base*route
    if r==1:
        bd,bg=path_field(u,v,BROOK)
        half_width=12+3.1*np.sin(v*.028)+1.7*np.sin(v*.067)
        carve=smooth((half_width+14-bd)/14)
        height=height*(1-carve)+(bg-.095)*carve
    if r==3:
        # One compact shallow pond at the upper side of the field; the open lower
        # shore stays essentially level. No large water body dividing the map.
        q1=np.sqrt(((u-390)/224)**2+((v-315)/135)**2)+.075*grain+.05*np.sin(u*.018+v*.014)
        q2=np.sqrt(((u-565)/133)**2+((v-280)/98)**2)+.06*grain
        basin=smooth((1.12-np.minimum(q1,q2))/.28)
        height=height*(1-basin)+(-.30+.045*grain)*basin
        island=smooth((1.12-np.sqrt(((u-485)/54)**2+((v-330)/34)**2))/.42)
        height=height*(1-island)+.72*island
        fd,fg=path_field(u,v,FALL)
        carve=smooth((24-fd)/14)
        height=height*(1-carve)+np.minimum(height,fg-.035)*carve
    return height,route,dist

def noise_field(width,height,cells,seed):
    rng=np.random.default_rng(seed);v=rng.integers(0,256,(max(3,round(cells*height/width)),cells),dtype=np.uint8)
    return np.asarray(Image.fromarray(v).resize((width,height),Image.Resampling.BICUBIC),dtype=np.float32)/255.0

def grid(r):
    u=X0+np.arange(NX)*STEP;v=Y0+np.arange(NY)*STEP
    a,b=np.meshgrid(u,v);bed,path,dist=profile(r,a,b)
    top=np.maximum(bed,.45) if r==3 else bed
    # This is a deliberately bounded source, not a high-relief heightmap.
    assert float(top.max())<.95 and float(top.min())>.43
    return bed.astype('float32'),top.astype('float32'),path.astype('float32')

def sample(a,u,v):
    x=np.clip((u-X0)/STEP,0,NX-1.001);y=np.clip((v-Y0)/STEP,0,NY-1.001)
    ix=np.floor(x).astype(int);iy=np.floor(y).astype(int);fx=x-ix;fy=y-iy
    return a[iy,ix]*(1-fx)*(1-fy)+a[iy,ix+1]*fx*(1-fy)+a[iy+1,ix]*(1-fx)*fy+a[iy+1,ix+1]*fx*fy

class Library:
    def __init__(self,path):
        self.path=Path(path);self.z=zipfile.ZipFile(path) if self.path.is_file() else None
        if self.z:
            assert self.z.testzip() is None and sha(self.path.read_bytes())==BASE_SHA
        raw=self.read('registry.json');assert sha(raw)==REG_SHA,'wrong CI05 registry';self.reg=json.loads(raw)
        assert len(self.reg['assets'])==33 and len(self.reg['maps'])==30 and not any(m['physical_activation'] for m in self.reg['maps'])
        self.assets={a['id']:a for a in self.reg['assets']};self.pages={p['file']:p for p in self.reg['pages']}
    def read(self,name):return self.z.read(name) if self.z else (self.path/name).read_bytes()
    def image(self,name,digest):
        raw=self.read(name);assert sha(raw)==digest,name
        return Image.open(io.BytesIO(raw)).convert('RGBA')
    def chunk(self,r):
        a=self.reg['surfaces'][r-1];return self.image(a['chunk'],a['sha256'])

def pigment(r,bed,top,path,lib):
    # UV material derives from exact CI05 ground, terrain slope, soil and wetness.
    width,height=(NX-1)*STEP,(NY-1)*STEP
    u=X0+np.arange(width);v=Y0+np.arange(height);a,b=np.meshgrid(u,v)
    z=sample(top,a,b);h=sample(bed,a,b);route=sample(path,a,b)
    du=np.gradient(top,STEP,axis=1);dv=np.gradient(top,STEP,axis=0)
    slope=np.hypot(25*(sample(du,a,b)+0*route),13*sample(dv,a,b))*math.sqrt(2)
    rock=smooth((slope-.14)/.46)*(1-route*.93)
    if r==2:rock=np.maximum(rock,smooth((.55-noise_field(width,height,12,982))/ .36)*.33*(1-route))
    n1=noise_field(width,height,32,2420+r);n2=noise_field(width,height,92,2650+r);n3=noise_field(width,height,250,2780+r)
    # Weathered discontinuous rock faces rather than uniform contour stripes.
    # Discontinuous mineral seams and weathered chipped stone, driven by independent fields.
    strata=np.sin(z*3.8+(n1-.5)*11+(n2-.5)*6)
    veins=smooth((strata-.81)/.15)*smooth((n2-.43)/.25)*smooth((n3-.28)/.25)
    tile=np.asarray(lib.chunk(r).convert('RGB'),dtype=np.float32)
    detail=tile[(np.arange(height)*2)%1024][:,(np.arange(width)*2)%1024,:]
    detail=(detail-detail.mean(axis=(0,1)))*1.08
    detail+=((n2-.5)*15+(n3-.5)*9)[...,None]
    palettes=[((94,126,59),(132,136,102),(170,144,97)),((91,119,83),(139,150,137),(164,154,126)),((81,119,75),(120,138,114),(159,133,91))]
    grass,stone,soil=[np.array(c,dtype='float32') for c in palettes[r-1]]
    macro=.5+.5*np.sin(a*.011+np.sin(b*.014))*np.cos(b*.009+np.sin(a*.013))
    moss=smooth((.63-n1)/.39)*smooth((n2-.24)/.44)
    col=grass+((macro-.5)*24+(n2-.5)*11)[...,None]+detail
    col=col*(1-moss[...,None]*.35)+(np.array([62,91,34])+detail*.6)*moss[...,None]*.35
    stone_rgb=stone+detail*.94+((n1-.5)*54+(n2-.5)*39-veins*40)[...,None]
    col=col*(1-rock[...,None])+stone_rgb*rock[...,None]
    # Narrow gravel shoulders, moss islands and a less uniform worn centre.
    trail=np.clip(route*(.83+.17*n2),0,1)
    soil_color=soil+detail*.82+((n1-.5)*22+(n3-.5)*11)[...,None]
    col=col*(1-trail[...,None])+soil_color*trail[...,None]
    if r==2:
        # Weathered staggered slate paving, on the ground plane. Vary each
        # slab's hue and edges; no raised terrain geometry or repetitive stripe.
        cx,cy,rx,ry,_=DESIGNS[2]["clear"]
        q=np.sqrt(((a-cx)/rx)**2+((b-cy)/ry)**2)
        court=smooth((1.12-q)/.23)
        wx=(a-cx)/50+(b-cy)/26;wy=(a-cx)/50-(b-cy)/26
        iy=np.floor(wy/1.06);ix=np.floor(wx/1.21+.5*(iy%2))
        fu=wx/1.21+.5*(iy%2)-ix;fv=wy/1.06-iy
        edge=np.minimum(np.minimum(fu,1-fu),np.minimum(fv,1-fv))
        joints=1-smooth((edge-.018)/.045)
        variation=np.sin(ix*39.73+iy*19.41)*.5+np.cos(ix*13.17-iy*81.26)*.5
        slate=np.array([148,157,140])+detail*.85+((variation*10+(n2-.5)*10)-joints*35)[...,None]
        worn=court*(.88+.12*n1)
        col=col*(1-worn[...,None])+slate*worn[...,None]
    if r==1:
        bd,bg=path_field(a,b,BROOK)
        half_width=12+3.1*np.sin(b*.028)+1.7*np.sin(b*.067)
        # Material baked onto the actual shallow cut: no floating ribbon mesh.
        bank=bd+(n2-.5)*4.0
        wet=smooth((half_width+13-bank)/12)
        gravel=smooth((half_width+7-bank)/5)*(1-smooth((half_width-1-bank)/4))
        col=col*(1-wet[...,None]*.60)+(np.array([78,94,53])+detail*.78)*wet[...,None]*.60
        col=col*(1-gravel[...,None]*.55)+(np.array([125,121,82])+detail*.83)*gravel[...,None]*.55
        water=smooth((half_width+1-bank)/3.7)
        deep=smooth((half_width-bank)/np.maximum(half_width,1))
        ripple=np.sin(b*.37+np.sin(a*.16+b*.04)*1.7)
        streak=smooth((ripple-.71)/.25)*smooth((n2-.38)/.27)
        rgb=np.array([87,143,111])*(1-deep[...,None])+np.array([37,107,101])*deep[...,None]
        rgb+=(streak*26+(n2-.5)*15)[...,None]
        col=col*(1-water[...,None])+rgb*water[...,None]
    if r==3:
        wet=smooth((.90-h)/.42)*smooth((h-.30)/.16)
        col=col*(1-wet[...,None]*.65)+(np.array([81,91,64])+detail*.3)*wet[...,None]*.65
        deep=smooth((.45-h)/.89)
        ripple=np.sin(a*.051+b*.016+np.sin(b*.037)*1.8)*np.sin(b*.078+np.sin(a*.026))
        caustic=np.exp(-np.abs(np.sin(a*.107+np.sin(b*.080)*1.8)+.52*np.sin(b*.119+np.sin(a*.058)))*5.3)
        shallow=1-deep
        water=np.array([89,151,125])[None,None,:]*shallow[...,None]+np.array([27,92,90])*deep[...,None]+(ripple*5.5+(n1-.5)*13+caustic*shallow*12)[...,None]
        mix=smooth((.47-h)/.055)
        col=col*(1-mix[...,None])+water*mix[...,None]
        fd,fg=path_field(a,b,FALL);flow=smooth((12-fd)/5)*smooth((b-60)/18)*smooth((280-b)/24)
        runnels=.5+.5*np.sin((a+.54*b)*.43+(n2-.5)*3.6)
        foam=smooth((runnels-.67)/.26)*(.32+.68*n1)
        flow_rgb=np.array([57,114,106])+foam[...,None]*np.array([46,60,51])+(n3-.5)[...,None]*9
        col=col*(1-flow[...,None])+flow_rgb*flow[...,None]
    im=Image.fromarray(np.uint8(np.clip(col,0,255)),'RGB').convert('RGBA')
    # Actual UV pigment detail: weathered gravel, leaf litter, shoreline vegetation.
    rng=np.random.default_rng(6540+r);over=Image.new('RGBA',im.size);dr=ImageDraw.Draw(over)
    for i in range(48000):
        x=int(rng.integers(3,width-3));y=int(rng.integers(3,height-3));m=float(route[y,x]);rr=float(rock[y,x]);level=float(h[y,x])
        if r==3 and level<.47:continue
        if r==1 and level<.57:continue
        if rng.random()>.29+.53*n2[y,x]:continue
        l=float(rng.uniform(1.4,5.7));a1=float(rng.uniform(0,math.tau));cs,sn=math.cos(a1),math.sin(a1);w=float(rng.uniform(.52,1.75))
        pts=[(x-l*.4*cs,y-l*.4*sn),(x-w*sn,y+w*cs),(x+l*.6*cs,y+l*.6*sn),(x+w*.5*sn,y-w*.5*cs)]
        if m>.5:color=(174,156,111,65) if i%3 else (90,78,53,64)
        elif rr>.55:color=(155,159,140,70) if i%3 else (60,74,58,74)
        else:color=(142,144,75,65) if i%4 else (34,62,27,75)
        dr.polygon(pts,fill=color)
        if m>.47 and i%13==0:
            dr.line((pts[0],pts[1]),fill=(80,72,49,96),width=1)
        elif rr<.4 and m<.5 and i%31==0:
            dr.ellipse((x-1.2,y-1.2,x+1.2,y+1.2),fill=(190,183,112,100))
    if r==3:
        # Small clustered notched lily leaves and ripple strokes painted on the actual water plane.
        for cx,cy in [(270,290),(360,390),(525,270),(620,320)]:
            for j in range(23):
                x=int(cx-X0+rng.normal(0,32));y=int(cy-Y0+rng.normal(0,28))
                if not(10<x<width-10 and 10<y<height-10) or not(-.48<h[y,x]<.39):continue
                rad=float(rng.uniform(3.4,7.2));a=float(rng.uniform(0,math.tau));pts=[(x,y)]+[(x+rad*math.cos(a+k*math.tau/24),y+rad*math.sin(a+k*math.tau/24)) for k in range(2,23)]
                dr.polygon(pts,fill=(58,105,52,220),outline=(96,139,66,170));dr.line((x,y,x+rad*math.cos(a+2.4),y+rad*math.sin(a+2.4)),fill=(133,160,83,110),width=1)
                if j%6==0:
                    for k in range(5):
                        t=k*math.tau/5;qx=x+2*math.cos(t);qy=y+2*math.sin(t);dr.ellipse((qx-1.5,qy-1.5,qx+1.5,qy+1.5),fill=(197,151,154,218))
        for i in range(180):
            x=int(rng.integers(10,width-10));y=int(rng.integers(10,height-10))
            if h[y,x]<.25:
                l=float(rng.uniform(3,13));dr.arc((x-l,y-l*.5,x+l,y+l*.5),15,125,fill=(142,183,155,32),width=1)
    return Image.alpha_composite(im,over).convert('RGB')

def author_placements(r,bed,top,lib):
    d=DESIGNS[r];rng=np.random.default_rng(8510+r);rows=[]
    def point(name,u,v,s,rot=0,fixed=False):
        aid=f'r{r:02d}_{name}_r{rot}';assert aid in lib.assets
        z=float(sample(top,u,v));ground=float(sample(bed,u,v));py=v-K*z
        if r==3:
            fd,_=path_field(np.array(u),np.array(v),FALL)
            if ground<.51 or fd<24:return False
        if any(math.hypot(u-a,(v-b)*1.1)<radius for _,a,b,radius in SCENIC[r]):return False
        if r==1:
            bd,_=path_field(np.array(u),np.array(v),BROOK)
            if bd<24:return False
        if not (50<u<W-50 and 45<py<H+110):return False
        # Exclude hidden bases: the ray toward camera must not hit intervening relief.
        zz=np.arange(z+.10,float(top.max())+.08,.10)
        if len(zz) and np.any(sample(top,u+0*zz,py+K*zz)>zz+.055):return False
        if not fixed:
            pd,_=path_field(np.array(u),np.array(v),d['path']);cx,cy,rx,ry,_=d['clear']
            if pd<d['width']*1.02:return False
            bd,_=path_field(np.array(u),np.array(v),d['branch'])
            if bd<d['width']*.60:return False
            for cx,cy,rx,ry,_ in (d["clear"],d["extra"]):
                if ((u-cx)/(rx+35))**2+((v-cy)/(ry+25))**2<1.0:return False
            if any(math.hypot(u-o['ground_uv'][0],(v-o['ground_uv'][1])*1.2)<38 for o in rows):return False
            if name=='fallen_tree' and sum('fallen_tree' in q['asset_id'] for q in rows)>=3:return False
        rows.append(dict(asset_id=aid,ground_uv=[round(u,3),round(v,3)],height=round(z,5),anchor=[round(u,3),round(py,3)],scale=round(s,3),layer='ground_detail' if name in ('stone_steps','wooden_trail') else 'depth_object',depth=round(v/26+z*(.52/math.sqrt(1-.52**2)),5)))
        return True
    for name,u,v,s,rot in d['fixed']:point(name,u,v,s,rot,True)
    for cx,cy,rx,ry,n,kinds in d['clusters']:
        count=0
        for _ in range(n*65):
            if count==n:break
            a=rng.random()*math.tau;rad=math.sqrt(rng.random());u=cx+rx*rad*math.cos(a);v=cy+ry*rad*math.sin(a)
            name=str(rng.choice(kinds));count+=point(name,u,v,float(rng.uniform(.68,1.29)))
    if r==3:
        # Shore ecology follows the geometry's waterline instead of repeated pond sprites.
        for _ in range(1100):
            if sum(q.get('shore',False) for q in rows)>=22:break
            u=float(rng.uniform(125,730));v=float(rng.uniform(150,520));h=float(sample(bed,u,v))
            if .56<h<.91 and point(str(rng.choice(['reed_bed','wet_boulder'])),u,v,float(rng.uniform(.57,.83))):rows[-1]['shore']=True
    return sorted(rows,key=lambda o:(0 if o['layer']=='ground_detail' else 1,o['depth']))

def author(r,out,lib):
    out.mkdir(parents=True,exist_ok=True);bed,top,path=grid(r);img=pigment(r,bed,top,path,lib);img.save(out/'pigment.png')
    np.savez_compressed(out/'relief.npz',bed=bed,top=top,path=path)
    # Portable editable geometry from the same grid consumed by Blender CI.
    with (out/'terrain.obj').open('w') as f:
        f.write('mtllib terrain.mtl\no PXT_terrain_art_only\n')
        for j in range(NY):
            for i in range(NX):
                u=X0+i*STEP;v=Y0+j*STEP;x=(u-W/2)/50+(v-H/2)/26;y=(u-W/2)/50-(v-H/2)/26
                f.write(f'v {x:.6f} {y:.6f} {float(top[j,i]):.6f}\n')
        for j in range(NY):
            for i in range(NX):f.write(f'vt {i/(NX-1):.8f} {1-j/(NY-1):.8f}\n')
        f.write('usemtl PXT_pigment\ns 1\n')
        for j in range(NY-1):
            for i in range(NX-1):
                a=j*NX+i+1;b=a+1;c=a+NX;d=c+1
                f.write(f'f {a}/{a} {c}/{c} {b}/{b}\nf {b}/{b} {c}/{c} {d}/{d}\n')
    (out/'terrain.mtl').write_text('newmtl PXT_pigment\nKa 0.20 0.20 0.20\nKd 1.0 1.0 1.0\nKs 0.02 0.02 0.02\nmap_Kd pigment.png\n')
    rows=author_placements(r,bed,top,lib)
    rec=dict(id=f'pxt_hunt_r{r:02d}_study01',map_id=f'hunt_r{r:02d}',authority='art_study_only',physical_activation=False,source_registry_sha256=REG_SHA,projection=[25,13,K],dimensions=[W,H],grid=[X0,Y0,STEP,NX,NY],height_min=float(top.min()),height_max=float(top.max()),water_vertices=int((bed<.45).sum()) if r==3 else 0,focus=list(DESIGNS[r]['focus']),placements=rows,relief_sha256=sha((out/'relief.npz').read_bytes()),pigment_sha256=sha((out/'pigment.png').read_bytes()),mesh_sha256=sha((out/'terrain.obj').read_bytes()))
    rec["art_revision"]="PXT03_CLASSIC_HYBRID_WORLD_R1_R3_FIX" if r in (1,3) else "PXT03_CLASSIC_HYBRID_WORLD"
    rec["scenic_reservations"]=[dict(id=name,ground_uv=[u,v],radius=rad) for name,u,v,rad in SCENIC[r]]
    # Visual footprint proxy only: not navigation, collision or actual walkability.
    a,b=np.meshgrid(np.arange(4,W,8),np.arange(4,H,8))
    occ=sample(bed,a,b)<(.49 if r==3 else .57)
    for _,u,v,rad in SCENIC[r]:
        occ|=((a-u)/(rad*.75))**2+((b-v)/(rad*.55))**2<1
    for row in rows:
        asset=lib.assets[row["asset_id"]];u,v=row["ground_uv"]
        rx=max(13,min(55,asset["size"][0]*row["scale"]*.21));ry=max(10,rx*.60)
        occ|=((a-u)/rx)**2+((b-v)/ry)**2<1
    rec["open_ground_footprint_proxy"]=round(float((~occ).mean()),4)
    rec["land_top_relief"]=round(float(top.max()-top.min()),5)
    rec["layout_kind"]="classic_open_training_field"
    assert rec["open_ground_footprint_proxy"]>=.70 and rec["land_top_relief"]<=.5
    assert len(rows)>30;dump(out/'placement.json',rec)
    print('PXT_AUTHOR',r,len(rows),'z',rec['height_min'],rec['height_max'],'water',rec['water_vertices'],flush=True)

def software(r,out):
    # Independent CPU projection of the actual authored heightfield, not Blender/Godot evidence.
    # Fixed-u vertical segments are projected in camera-depth order; nearest intersections win.
    import cv2
    data=np.load(out/'relief.npz');top=data['top'];bed=data['bed'];pig=np.asarray(Image.open(out/'pigment.png').convert('RGB'))
    du=np.gradient(top,STEP,axis=1);dv=np.gradient(top,STEP,axis=0);gx=25*du+13*dv;gy=25*du-13*dv
    norm=np.sqrt(1+gx*gx+gy*gy);light=(gx*.61+gy*.31+.733)/norm
    sh=np.zeros_like(top);U,V=np.meshgrid(X0+np.arange(NX)*STEP,Y0+np.arange(NY)*STEP)
    for t in np.linspace(.24,8,31):sh=np.maximum(sh,sample(top,U-23*t,V-3.9*t)-top-.76*t)
    shade=np.clip(.67+.43*np.maximum(0,light)-.22*smooth(sh/.72),.49,1.13).astype('float32')
    u=(np.arange(W*2,dtype='float32')+.5)*.5;xx=np.arange(W*2)[None,:]
    gridx=np.clip((u-X0)/STEP,0,NX-1.001);ix=np.floor(gridx).astype(int);fx=gridx-ix
    zs=top[:,ix]*(1-fx[None,:])+top[:,ix+1]*fx[None,:]
    mapv=np.zeros((H*2,W*2),np.float32);filled=np.zeros_like(mapv,dtype=bool)
    for j in range(NY-1):
        va=Y0+j*STEP;vb=va+STEP;ya=(va-K*zs[j])*2;yb=(vb-K*zs[j+1])*2
        low=np.ceil(np.minimum(ya,yb)-.5).astype(int);high=np.floor(np.maximum(ya,yb)-.5).astype(int)
        if high.max()<0 or low.min()>=H*2:continue
        low=np.maximum(low,0);high=np.minimum(high,H*2-1);count=int(max(0,(high-low+1).max()))
        if not count:continue
        yy=low[None,:]+np.arange(count)[:,None];valid=(yy<=high[None,:])&(yy>=0)&(yy<H*2)&(np.abs(yb-ya)[None,:]>1e-6)
        iy,ixx=np.nonzero(valid);ys=yy[iy,ixx];t=np.clip((ys+.5-ya[ixx])/(yb[ixx]-ya[ixx]),0,1)
        mapv[ys,ixx]=va+t*STEP;filled[ys,ixx]=True
    assert filled.all(), 'terrain coverage incomplete'
    mapu=np.broadcast_to(u[None,:],mapv.shape).copy().astype('float32');gu=(mapu-X0)/STEP;gv=(mapv-Y0)/STEP
    col=cv2.remap(pig,mapu-X0,mapv-Y0,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE).astype('float32')
    def lookup(a):return cv2.remap(a.astype('float32'),gu,gv,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
    factor=lookup(shade);z=lookup(top);slope=np.hypot(25*lookup(du),13*lookup(dv))*math.sqrt(2)
    blend=np.clip((slope-.55)/.8,0,1);grain=np.sin(mapu*.22+z*9+np.sin(mapv*.06)*1.7)*np.cos(mapv*.18-z*6.4+np.sin(mapu*.045)*1.6)
    factor*=1+.075*blend*grain
    if r==3:factor=np.where(lookup(bed)<.42,.98,factor)
    Image.fromarray(np.uint8(np.clip(col*factor[...,None],0,255)),'RGB').save(out/'software_terrain.png');print('PXT_SOFTWARE',r,flush=True)

def pack(lib,root,out,backend):
    out.mkdir(parents=True,exist_ok=True);reg=json.loads(json.dumps(lib.reg));reg['terrain_studies']=[]
    for page in reg['pages']:
        b=lib.read(page['file']);assert sha(b)==page['sha256'];(out/page['file']).write_bytes(b)
    for s in reg['surfaces']:
        for key,digest in [('chunk','sha256'),('tile','tile_sha256')]:
            b=lib.read(s[key]);assert sha(b)==s[digest];(out/s[key]).write_bytes(b)
    for r in (1,2,3):
        src=root/f'r{r:02d}';rec=json.loads((src/'placement.json').read_text());fn='terrain.png' if backend=='blender' else 'software_terrain.png'
        im=Image.open(src/fn).convert('RGB');assert im.size==(W*2,H*2)
        rec['renderer']=backend;rec['terrain_sha256']=sha((src/fn).read_bytes());rec['chunks']=[]
        if backend=="blender" and rec.get("art_revision","").startswith(("PXT02","PXT03")):
            receipt=json.loads((src/"landmark_receipt.json").read_text())
            assert receipt["physical_activation"] is False and receipt["realm"]==r and receipt["mesh_objects"]>20
            assert receipt["terrain_sha256"]==rec["terrain_sha256"] and receipt["blend_sha256"]==sha((src/"terrain.blend").read_bytes())
            rec["baked_landscapes"]=receipt
        for y in range(4):
            for x in range(6):
                tile=im.crop((x*512,y*512,(x+1)*512,(y+1)*512))
                for lod in (0,1):
                    im2=tile if lod==0 else tile.resize((256,256),Image.Resampling.LANCZOS);name=f'pxt_r{r:02d}_{x}_{y}_l{lod}.webp';im2.save(out/name,lossless=True,method=0)
                    rec['chunks'].append(dict(file=name,lod=lod,rect=[x*256,y*256,256,256],rgba8_bytes=im2.width*im2.height*4,sha256=sha((out/name).read_bytes())))
        reg['terrain_studies'].append(rec)
        # Native Godot is the only review output for Classic Hybrid. Skip redundant composites.
        if rec.get("art_revision","").startswith("PXT03"):continue
        pages={p['file']:lib.image(p['file'],p['sha256']) for p in lib.reg['pages'] if p['realm']==r and p['lod']==0}
        for zoom in (1,1.8,2.4):
            center=(W/2,H/2) if zoom==1 else rec['focus'];left=center[0]-640/zoom;top=center[1]-360/zoom
            bg=im.crop(tuple(round(v*2) for v in (left,top,left+1280/zoom,top+720/zoom))).resize((1280,720),Image.Resampling.LANCZOS).convert('RGBA')
            def anchor(row):return ((row['anchor'][0]-left)*zoom,(row['anchor'][1]-top)*zoom)
            shadows=Image.new('RGBA',bg.size);d=ImageDraw.Draw(shadows)
            for row in rec['placements']:
                if row['layer']=='ground_detail':continue
                a=lib.assets[row['asset_id']];x,y=anchor(row);w=min(46,a['size'][0]*.13)*zoom*row['scale'];h=w*.34
                d.ellipse((x-w,y-h,x+w,y+h),fill=(10,23,15,76))
            bg=Image.alpha_composite(bg,shadows.filter(ImageFilter.GaussianBlur(max(1,round(2.7*zoom)))))
            for row in rec['placements']:
                a=lib.assets[row['asset_id']];l=a['lod']['0'];x,y,w,h=l['rect'];sprite=pages[l['page']].crop((x,y,x+w,y+h));x,y=anchor(row);s=.5*row['scale']*zoom
                px,py=round(x-a['pivot'][0]*s),round(y-a['pivot'][1]*s);size=(max(1,round(w*s)),max(1,round(h*s)))
                if px>=1280 or py>=720 or px+size[0]<=0 or py+size[1]<=0:continue
                bg.alpha_composite(sprite.resize(size,Image.Resampling.LANCZOS),(px,py))
            bg.convert('RGB').save(out/f'pxt_r{r:02d}_{round(zoom*100):03d}_composition.jpg',quality=95,subsampling=0)
    assert len(reg['assets'])==33 and len(reg['terrain_studies'])==3 and not any(m['physical_activation'] for m in reg['maps'])
    dump(out/'registry.json',reg);print('PXT_PACK',backend,sum(len(r['placements']) for r in reg['terrain_studies']),144,flush=True)

def main():
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['author','software','pack']);p.add_argument('--library',required=True);p.add_argument('--root',required=True);p.add_argument('--out');p.add_argument('--realm',type=int,choices=(1,2,3));p.add_argument('--backend',choices=['blender','software'],default='blender');a=p.parse_args();root=Path(a.root);lib=Library(a.library)
    if a.mode=='pack':pack(lib,root,Path(a.out),a.backend)
    else:
        for r in [a.realm] if a.realm else [1,2,3]:
            out=root/f'r{r:02d}'
            if a.mode=='author':author(r,out,lib)
            else:software(r,out)
if __name__=='__main__':main()
