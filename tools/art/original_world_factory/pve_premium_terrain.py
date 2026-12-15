"""PXT01: independent art relief, UV material and Premium UWL composition. No gameplay coordinates."""
import argparse, hashlib, io, json, math, shutil, zipfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W,H=1536,1024
X0,Y0=-192,-320
STEP=8
NX,NY=241,265
K=math.sqrt(50**2-26**2)*math.sqrt(2)/2
FALL=[(1120,220,2.85),(1090,275,2.18),(1060,330,1.40),(1034,392,.46),(1025,470,.45)]
REG_SHA='c8b4f3fa8f79bcaf3476424756debbe7c58226a7cb49a4e419f8c7c4a4198aad'
BASE_SHA='c52a57ed1e5448dd97ec580664c77bc5cee075ebd72f1649635fc494a7287d26'
DESIGNS={
1:dict(path=[(20,1000,0.65),(270,819,.95),(470,740,1.3),(686,632,1.7),(890,632,1.85),(1100,545,2.30),(1310,440,2.85),(1610,380,3.0)],width=100,clear=(740,635,155,104,1.75),focus=(755,482),
  hills=[(200,380,260,245,3.4,.23),(695,225,400,215,2.65,.29),(1270,250,290,200,4.3,.23),(1350,930,340,245,2.5,.32),(140,1070,250,195,1.8,.35)],
  clusters=[(260,395,230,180,15,['bamboo_grove','bamboo_screen','moss_rock']),(680,305,230,160,13,['bamboo_grove','bamboo_screen','fern_bank']),(1130,330,250,145,12,['bamboo_grove','moss_rock','fern_bank']),(260,630,190,155,12,['bamboo_screen','bamboo_grove','fern_bank']),(470,905,200,140,10,['bamboo_screen','fern_bank','moss_rock']),(1140,812,240,150,14,['bamboo_grove','bamboo_screen','fern_bank','moss_rock']),(1430,660,120,180,9,['bamboo_grove','moss_rock'])],
  fixed=[('ancient_stela',790,532,1.15,0),('moss_rock',854,547,1.0,0),('fern_bank',748,557,.9,0),('bamboo_grove',590,489,1.05,0),('wooden_trail',453,749,.88,0),('wooden_trail',523,716,.88,0)]),
2:dict(path=[(10,1040,.8),(230,875,1.25),(420,826,1.8),(570,707,2.8),(720,655,3.4),(910,592,4.1),(1080,480,4.9),(1290,420,5.4),(1600,375,5.7)],width=91,clear=(920,596,145,94,4.15),focus=(883,435),
  hills=[(180,290,320,240,6.4,.16),(570,210,300,250,6.8,.14),(1135,210,380,240,7.2,.16),(1430,810,270,230,5.3,.18),(145,1000,280,160,2.3,.23),(675,1030,325,215,3.8,.20)],
  clusters=[(170,365,190,170,11,['scholar_crag','cliff_face','mist_pine']),(530,310,230,160,12,['mist_pine','scholar_crag','cliff_face','mountain_fern']),(1010,310,220,160,11,['mist_pine','scholar_crag','cliff_face']),(260,610,155,145,9,['scholar_crag','cliff_face','mountain_fern']),(540,950,210,130,10,['cliff_face','mist_pine','mountain_fern']),(1290,740,215,170,12,['scholar_crag','mist_pine','cliff_face','mountain_fern'])],
  fixed=[('broken_gate',930,525,1.18,0),('stone_steps',565,711,.8,0),('stone_steps',625,685,.8,0),('scholar_crag',1010,541,1.05,0),('mist_pine',805,499,.99,0),('mountain_fern',965,565,.84,0)]),
3:dict(path=[(5,900,1.3),(230,770,1.15),(430,712,1.16),(650,765,1.25),(860,806,1.35),(1070,731,1.5),(1290,660,1.45),(1580,630,1.5)],width=105,clear=(730,768,150,95,1.3),focus=(1040,405),
  hills=[(190,270,250,205,2.1,.30),(1170,200,350,210,2.8,.27),(1470,1030,280,220,2.0,.27),(250,1120,330,170,1.4,.35)],
  clusters=[(230,355,170,150,11,['reed_bed','wet_boulder','fallen_tree']),(1120,345,210,150,12,['reed_bed','wet_boulder']),(130,590,140,110,9,['reed_bed','wet_boulder']),(370,950,180,130,10,['reed_bed','wet_boulder','fallen_tree']),(1000,1010,210,155,12,['reed_bed','wet_boulder']),(1430,840,160,145,11,['reed_bed','wet_boulder'])],
  fixed=[('wet_boulder',1134,283,1.12,0),('wet_boulder',1048,261,.99,0),('wet_boulder',1098,372,.83,0),('waterside_stela',1105,680,1.04,0),('fallen_tree',451,598,1.08,0)])}

# PXT02 scenic compositions. Reserved scenery is visual only, not a blocked or walkable map.
BROOK=[(245,310,3.18),(272,371,2.55),(292,425,1.48),(320,485,.90),(356,552,.58),(382,618,.53)]
SCENIC={
1:[("truc_teahouse",797,534,105),("mist_brook_bridge",320,485,70),("old_bamboo_shrine",1130,445,90)],
2:[("celestial_gate",930,525,115),("cloudwatch_spire",1070,253,95),("ancient_stair",565,711,75)],
3:[("lotus_moon_gate",1105,680,105),("blossom_islet",745,548,67),("jade_falls",1090,300,70)]}
# Retain exactly the same 33 original library IDs. Large scenic landmarks are baked into
# relief instead of being piled on as repeated sprites. Keep depth objects separately.
DESIGNS[1]["fixed"]=[q for q in DESIGNS[1]["fixed"] if q[0] not in ("ancient_stela","wooden_trail")]
DESIGNS[2]["fixed"]=[q for q in DESIGNS[2]["fixed"] if q[0] not in ("broken_gate","stone_steps")]
DESIGNS[3]["fixed"]=[q for q in DESIGNS[3]["fixed"] if q[0]!="waterside_stela"]
DESIGNS[1]["focus"]=(790,438)
DESIGNS[2]["focus"]=(925,384)
DESIGNS[3]["focus"]=(1025,452)
for r in (1,2,3):
    DESIGNS[r]["clusters"]=[(x,y,rx,ry,round(n*1.22),k) for x,y,rx,ry,n,k in DESIGNS[r]["clusters"]]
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
    d=DESIGNS[r];height=np.zeros(np.broadcast_shapes(u.shape,v.shape))+(.62 if r<3 else 1.15)
    grain=np.sin(u*.034+np.sin(v*.022))*np.cos(v*.027+np.cos(u*.018))
    hill_sum=np.zeros_like(height);hill_max=np.zeros_like(height)
    for i,(cx,cy,rx,ry,h,edge) in enumerate(d['hills']):
        q=np.sqrt(((u-cx)/rx)**2+((v-cy)/ry)**2)+.045*grain+.045*np.sin(u*.021+v*.013+i)
        shelf=smooth((1.15-q)/edge);shoulder=smooth((1.48-q)/.75)
        ridge=h*(.64*shelf+.36*shoulder);hill_sum+=ridge;hill_max=np.maximum(hill_max,ridge)
    height+=hill_max+.22*(hill_sum-hill_max)
    height+=(.12 if r==1 else .17 if r==2 else .08)*grain+.07*np.sin(u*.013-v*.014)
    dist,grade=path_field(u,v,d['path']);cx,cy,rx,ry,z=d['clear'];c=np.sqrt(((u-cx)/rx)**2+((v-cy)/ry)**2)
    if r==3:
        # Water cut from the actual relief, not an ellipse sprite. Connected irregular basins.
        q1=np.sqrt(((u-535)/265)**2+((v-484)/155)**2)+.11*grain+.09*np.sin(u*.018+v*.014)
        q2=np.sqrt(((u-1025)/238)**2+((v-524)/176)**2)+.09*grain+.08*np.sin(u*.025-v*.012)
        channel,_=path_field(u,v,[(510,480,0),(710,545,0),(845,491,0),(1040,520,0)])
        q=np.minimum(np.minimum(q1,q2),channel/66)
        bed=smooth((1.13-q)/.32)
        height=height*(1-bed)+(-.60+.10*grain)*bed
        island=np.exp(-(((u-745)/76)**2+((v-548)/44)**2)*1.75)
        height+=1.52*island
        # Sculpt an actual continuous descending watercourse into the relief.
        fd,fg=path_field(u,v,FALL);carve=smooth((42-fd)/31)
        height=height*(1-carve)+fg*carve
    if r==1:
        bd,bg=path_field(u,v,BROOK)
        carve=smooth((39-bd)/26)
        height=height*(1-carve)+(bg-.09)*carve
    route=smooth((d['width']*1.12-dist)/(d['width']*.73))
    if r==2:
        stair=smooth((u-435)/40)*smooth((755-u)/40)
        grade=grade*(1-stair)+np.round(grade/.18)*.18*stair
    clear=smooth((1.18-c)/.43)
    height=height*(1-route)+grade*route
    height=height*(1-clear)+z*clear
    return height, np.maximum(route,clear*.86), dist

def noise_field(width,height,cells,seed):
    rng=np.random.default_rng(seed);v=rng.integers(0,256,(max(3,round(cells*height/width)),cells),dtype=np.uint8)
    return np.asarray(Image.fromarray(v).resize((width,height),Image.Resampling.BICUBIC),dtype=np.float32)/255.0

def grid(r):
    u=X0+np.arange(NX)*STEP;v=Y0+np.arange(NY)*STEP
    a,b=np.meshgrid(u,v);bed,path,dist=profile(r,a,b)
    du=np.gradient(bed,STEP,axis=1);dv=np.gradient(bed,STEP,axis=0)
    slope=np.hypot(25*du,13*dv)*math.sqrt(2)
    # Several independent erosion wavelengths with broken ledges, not periodic stripe ridges.
    n0=noise_field(NX,NY,24,810+r);n1=noise_field(NX,NY,61,910+r);n2=noise_field(NX,NY,111,1210+r)
    fracture=(n0-.5)*(.92 if r==2 else .62)+(n1-.5)*.43+(n2-.5)*.18
    edge=smooth((slope-.20)/.83)*(1-path*.97)
    ledge=np.floor((bed+(n0-.5)*.62)/.34)*.34-bed
    bed+=(fracture+ledge*.32)*edge
    top=np.maximum(bed,.45) if r==3 else bed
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
    rock=smooth((slope-(.43 if r==1 else .27 if r==2 else .47))/(1.05 if r<3 else .87))*(1-route*.93)
    n1=noise_field(width,height,32,2420+r);n2=noise_field(width,height,92,2650+r);n3=noise_field(width,height,250,2780+r)
    # Weathered discontinuous rock faces rather than uniform contour stripes.
    # Discontinuous mineral seams and weathered chipped stone, driven by independent fields.
    strata=np.sin(z*3.8+(n1-.5)*11+(n2-.5)*6)
    veins=smooth((strata-.81)/.15)*smooth((n2-.43)/.25)*smooth((n3-.28)/.25)
    tile=np.asarray(lib.chunk(r).convert('RGB'),dtype=np.float32)
    detail=tile[(np.arange(height)*2)%1024][:,(np.arange(width)*2)%1024,:]
    detail=(detail-detail.mean(axis=(0,1)))*1.08
    detail+=((n2-.5)*15+(n3-.5)*9)[...,None]
    palettes=[((87,119,54),(121,124,99),(164,139,89)),((73,103,77),(124,132,126),(153,145,116)),((71,108,68),(111,124,105),(143,121,83))]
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
    if r==1:
        bd,bg=path_field(a,b,BROOK);wet=smooth((39-bd)/16)
        col=col*(1-wet[...,None]*.56)+(np.array([71,88,48])+detail*.62)*wet[...,None]*.56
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
        fd,fg=path_field(a,b,FALL);flow=smooth((16-fd)/7)*smooth((b-203)/22)*smooth((484-b)/34)
        runnels=.5+.5*np.sin((a+.54*b)*.43+(n2-.5)*3.6)
        foam=smooth((runnels-.67)/.26)*(.32+.68*n1)
        flow_rgb=np.array([57,114,106])+foam[...,None]*np.array([46,60,51])+(n3-.5)[...,None]*9
        col=col*(1-flow[...,None])+flow_rgb*flow[...,None]
    im=Image.fromarray(np.uint8(np.clip(col,0,255)),'RGB').convert('RGBA')
    # Actual UV pigment detail: weathered gravel, leaf litter, shoreline vegetation.
    rng=np.random.default_rng(6540+r);over=Image.new('RGBA',im.size);dr=ImageDraw.Draw(over)
    for i in range(68000):
        x=int(rng.integers(3,width-3));y=int(rng.integers(3,height-3));m=float(route[y,x]);rr=float(rock[y,x]);level=float(h[y,x])
        if r==3 and level<.47:continue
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
        for cx,cy in [(365,450),(570,605),(920,440),(1150,575)]:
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
            if pd<d['width']*.68 or ((u-cx)/rx)**2+((v-cy)/ry)**2<1.24:return False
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
            u=float(rng.uniform(200,1320));v=float(rng.uniform(285,745));h=float(sample(bed,u,v))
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
    rec["art_revision"]="PXT02_TOTAL_PREMIUM_LANDSCAPE"
    rec["scenic_reservations"]=[dict(id=name,ground_uv=[u,v],radius=rad) for name,u,v,rad in SCENIC[r]]
    assert len(rows)>35;dump(out/'placement.json',rec)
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
        if backend=="blender" and rec.get("art_revision","").startswith("PXT02"):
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
        # Raster preview from actual baked terrain and the unchanged CI05 sprite atlas.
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
