"""PXT04 original high-resolution ground material production and offline sprite shadows.

All drawing is UV pigment on existing art relief. No reference-game pixels, AI
images, gameplay geometry or navigation. A 3x source and near bake retain actual
brush detail at 240%; far chunks remain one pixel per art unit.
"""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

SCALE=3

def color(c,delta):
    return tuple(max(0,min(255,round(v+d))) for v,d in zip(c,delta))

def refine(r,base,bed,top,path,rows,design,scenic,lib,sample,grid):
    """Produce botanical/lithic/soil material, not a sharpened screenshot."""
    x0,y0,step,nx,ny=grid
    w,h=base.size
    out=base.resize((w*SCALE,h*SCALE),Image.Resampling.LANCZOS)
    rng=random.Random(18420+r)
    px=base.load()
    # Low-resolution ecological fields are for spatial masks only; all strokes
    # below are authored at the final UV working resolution.
    u,v=np.meshgrid(x0+np.arange(0,w,4),y0+np.arange(0,h,4))
    depth=sample(bed,u,v);route=sample(path,u,v)
    macro_rng=np.random.default_rng(35100+r)
    patches=np.asarray(Image.fromarray(macro_rng.integers(0,256,(24,25),dtype=np.uint8)).resize((u.shape[1],u.shape[0]),Image.Resampling.BICUBIC),dtype=np.float32)/255
    # Grass/soil breakup at different spatial frequencies, with asymmetric
    # sunlight and cool woodland shade. No global fog or image sharpening.
    low=np.zeros((u.shape[0],u.shape[1],3),dtype=np.float32)
    low[:]=np.array([7,6,1],dtype=np.float32)
    low+=(patches[...,None]-.5)*np.array([17,20,8],dtype=np.float32)
    for row in rows:
        if not any(k in row["asset_id"] for k in ("bamboo","pine","crag")):continue
        x,y=row["ground_uv"];s=row["scale"]
        rad=38*s
        mask=np.exp(-(((u-x-8*s)/(rad*1.6))**2+((v-y-4*s)/(rad*.85))**2)*1.8)
        low+=mask[...,None]*np.array([-12,-11,-5],dtype=np.float32)
    water=(depth<(.45 if r==3 else .57)) if r!=2 else np.zeros_like(depth,dtype=bool)
    low=np.where(water[...,None],0,low)
    low=np.clip(low,-24,25)
    # Reconstruct three modulation channels in bounded row bands, not a full
    # 36M-pixel float64 array. The final image is still original 3x raster art.
    mods=[Image.fromarray(np.uint8(np.clip(low[...,k]+128,0,255))).resize(out.size,Image.Resampling.BILINEAR) for k in range(3)]
    for y in range(0,out.height,192):
        box=(0,y,out.width,min(y+192,out.height))
        arr=np.asarray(out.crop(box),dtype=np.int16)
        for k in range(3):arr[...,k]+=np.asarray(mods[k].crop(box),dtype=np.int16)-128
        out.paste(Image.fromarray(np.uint8(np.clip(arr,0,255))),box)
    del mods,low
    draw=ImageDraw.Draw(out,"RGBA")
    counts={"grass_blades":0,"leaf_litter":0,"gravel":0,"stone_chips":0,"water_strokes":0}
    def mask(x,y):
        i=min(depth.shape[1]-1,x//4);j=min(depth.shape[0]-1,y//4)
        return float(depth[j,i]),float(route[j,i]),float(patches[j,i])
    def poly(x,y,points,c,alpha):
        draw.polygon([(round((x+a)*SCALE),round((y+b)*SCALE)) for a,b in points],fill=(*c,alpha))
    def line(x,y,points,c,alpha,width=.35):
        draw.line([(round((x+a)*SCALE),round((y+b)*SCALE)) for a,b in points],fill=(*c,alpha),width=max(1,round(width*SCALE)))
    def leaf(x,y,length,width,ang,c,alpha,vein=False):
        cs,sn=math.cos(ang),math.sin(ang)
        pts=[(-length*.48*cs,-length*.48*sn),(-width*sn,width*cs),
             (length*.53*cs,length*.53*sn),(width*.69*sn,-width*.69*cs)]
        poly(x+.25,y+.35,pts,color(c,(-40,-42,-26)),min(alpha,78))
        poly(x,y,pts,c,alpha)
        poly(x,y,[pts[0],pts[1],pts[2]],color(c,(15,17,6)),alpha)
        if vein:line(x,y,[pts[0],pts[2]],color(c,(29,28,8)),min(alpha,130))
    for i in range(143000):
        x=rng.randrange(6,w-6);y=rng.randrange(6,h-6)
        z,road,m=mask(x,y)
        if (r==1 and z<.57) or (r==3 and z<.47):continue
        c=px[x,y];q=rng.random()
        # Worn paths receive compacted-earth marks, individual pebbles and
        # occasional leaves. Grass appears at irregular edges, not in rows.
        if road>.50:
            if q>.28+.30*m:continue
            if r==2 and road>.64 and q<.32:
                l=rng.uniform(1.2,4.8);a=rng.uniform(0,math.tau)
                line(x,y,[(0,0),(l*.45*math.cos(a),l*.45*math.sin(a)),(l*.82*math.cos(a+.23),l*.82*math.sin(a+.23))],color(c,(-28,-31,-24)),93,.33)
                counts["stone_chips"]+=1
                continue
            l=rng.uniform(.55,2.5);a=rng.uniform(0,math.tau)
            if i%7==0:
                pts=[(-l,-.22*l),(-.4*l,-.62*l),(.57*l,-.49*l),(l,.10*l),(.2*l,.53*l),(-.65*l,.42*l)]
                poly(x+.25,y+.35,pts,color(c,(-32,-35,-28)),100)
                poly(x,y,pts,color(c,(12,11,6)),173)
                line(x,y,[pts[0],pts[1],pts[2]],color(c,(30,28,16)),140)
                counts["gravel"]+=1
            else:
                leaf(x,y,l,.25*l,a,color(c,(13,10,1) if i%3 else (-20,-23,-14)),rng.randint(48,105))
                counts["gravel"]+=1
            continue
        # Ecological mats have dense fine leaves, dry blades and low-profile
        # clover. Vary size, orientation, warm tips and cool contact shade.
        if q>.38+.57*m:continue
        angle=rng.uniform(0,math.tau)
        if (r==1 and i%7==0) or i%19==0:
            leaf(x,y,rng.uniform(2.8,8.5),rng.uniform(.43,1.2),angle,
                 color(c,(35,13,-18) if r==1 else (24,12,-7)),rng.randint(110,190),True)
            counts["leaf_litter"]+=1
            continue
        for j in range(2 if m<.40 else 4):
            a=angle+j*2.399+rng.uniform(-.5,.5);cs,sn=math.cos(a),math.sin(a)
            l=rng.uniform(1.3,4.6)*(1.20 if r==3 else 1)
            wd=rng.uniform(.22,.62);bx=x+rng.uniform(-1.8,1.8);by=y+rng.uniform(-1.5,1.5)
            pts=[(-wd*sn,wd*cs),(.42*l*cs-.53*wd*sn,.42*l*sn+.53*wd*cs),(l*cs,l*sn),(.35*l*cs+.55*wd*sn,.35*l*sn-.55*wd*cs),(wd*sn,-wd*cs)]
            cc=color(c,(rng.uniform(-10,19),rng.uniform(2,29),rng.uniform(-13,3)))
            poly(bx+.18,by+.28,pts,color(cc,(-30,-38,-18)),77)
            poly(bx,by,pts,cc,rng.randint(110,187))
            line(bx,by,[(0,0),(.65*l*cs,.65*l*sn)],color(cc,(19,22,6)),91,.24)
            counts["grass_blades"]+=1
        if i%67==0 and m>.52:
            for k in range(3):
                a=k*math.tau/3+angle;leaf(x,y,3.3,1.25,a,color(c,(15,32,1)),187,True)
    # Water's material detail is distinct from terrestrial brushwork. No
    # duplicate painted lotus sprites: physical lotus geometry is baked.
    if r in (1,3):
        for i in range(4300 if r==3 else 16000):
            x=rng.randrange(9,w-9);y=rng.randrange(9,h-9);z,_,m=mask(x,y)
            if not (z<(.39 if r==3 else .55)):continue
            c=px[x,y];l=rng.uniform(2.1,8.2 if r==3 else 4.3)
            if r==3:
                # Elongated, broken surface highlights; gentle lake caustics.
                pts=[(-l,0),(-l*.35,-.33*l),(l*.18,-.40*l),(l*.74,-.22*l)]
            else:
                pts=[(-l*.55,-l*.35),(-l*.14,-l*.20),(l*.25,-l*.35),(l*.55,-l*.15)]
            line(x,y,pts,color(c,(28,34,24)),rng.randint(25,83),rng.uniform(.20,.43))
            counts["water_strokes"]+=1
    # Verify native-resolution pigment, with deterministic nontrivial authored detail.
    assert out.size==(w*SCALE,h*SCALE) and counts["grass_blades"]>30000
    return out,counts

def sprite_shadow_bake(im,rec,assets,pages):
    """Directional shadows from real alpha masks, baked once into ground chunks.
    Existing depth objects remain individually drawn; no new texture allocation.
    """
    scale=im.width/rec["dimensions"][0];assert scale==SCALE
    mask=Image.new("L",im.size,0)
    from functools import lru_cache
    @lru_cache(maxsize=33)
    def stamp(aid):
        a=assets[aid];l=a["lod"]["0"];x,y,w,h=l["rect"]
        alpha=pages[l["page"]].crop((x,y,x+w,y+h)).getchannel("A")
        px,py=a["pivot"];shear=.56;flatten=.27
        pts=[(x-px+shear*(py-y),flatten*(py-y)) for x in (0,w) for y in (0,h)]
        x0=math.floor(min(x for x,y in pts))-3;y0=math.floor(min(y for x,y in pts))-3
        x1=math.ceil(max(x for x,y in pts))+3;y1=math.ceil(max(y for x,y in pts))+3
        a2=alpha.transform((x1-x0,y1-y0),Image.Transform.AFFINE,
           (1,-shear/flatten,x0+px-shear*y0/flatten,0,-1/flatten,py-y0/flatten),Image.Resampling.BICUBIC)
        strength=.37 if any(k in aid for k in ("bamboo","pine","crag")) else .26
        return a2.point(lambda v:round(v*strength)),(x0,y0)
    for row in rec["placements"]:
        if row["layer"]=="ground_detail":continue
        a,offset=stamp(row["asset_id"]);s=scale*row["scale"]*.5
        a=a.resize((max(1,round(a.width*s)),max(1,round(a.height*s))),Image.Resampling.BILINEAR)
        a=a.filter(ImageFilter.GaussianBlur(.65*scale))
        x,y=row["anchor"];left=round(x*scale+offset[0]*s);top=round(y*scale+offset[1]*s)
        box=(max(0,left),max(0,top),min(im.width,left+a.width),min(im.height,top+a.height))
        if box[0]>=box[2] or box[1]>=box[3]:continue
        m=a.crop((box[0]-left,box[1]-top,box[2]-left,box[3]-top))
        mask.paste(ImageChops.lighter(mask.crop(box),m),box)
    # Keep contact shadows attached, but do not cast a circular fake shadow
    # around every object. The alpha-derived canopy shape is the actual source.
    dark=im.point([round(i*.64) for i in range(256)]+[round(i*.73) for i in range(256)]+[round(i*.80) for i in range(256)])
    return Image.composite(dark,im,mask)
