#!/usr/bin/env python3
"""Native landscape placement and surface adapter for approved CI267 plan.
System Python: numpy, shapely>=2. No runtime files or architecture edits.
"""
import argparse, hashlib, json, math, random
from pathlib import Path
import numpy as np
import shapely as sh
from shapely.geometry import Point, Polygon, LineString, box
from shapely.ops import unary_union, triangulate
from shapely.geometry.polygon import orient

PIN='429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f'
ap=argparse.ArgumentParser();ap.add_argument('--plan',type=Path,required=True);ap.add_argument('--terrain',type=Path,required=True);ap.add_argument('--out',type=Path,required=True);a=ap.parse_args()
assert hashlib.sha256(a.plan.read_bytes()).hexdigest()==PIN
p=json.loads(a.plan.read_text());assert p['grid']==[184,160]
a.out.mkdir(parents=True,exist_ok=True)
B=lambda r:box(r[0],r[1],r[0]+r[2],r[1]+r[3]);ctx=box(*p['context_bounds'])
plots=unary_union([B(v['rect']) for v in p['plots'].values()]);roads=unary_union([B(r['rect']) for r in p['roads']]);bridges=unary_union([B(b['rect']) for b in p['bridges']]);approaches=unary_union([LineString(r['path']).buffer(r['proposed_width']/2,cap_style=2,join_style=2) for r in p['approaches']])
water={w['id']:(Polygon(w['polygon']) if 'polygon' in w else LineString(w['line']).buffer(w['width']/2,cap_style=2,join_style=1)).intersection(ctx) for w in p['water']};wet=unary_union(list(water.values()));hard=unary_union([plots,roads,bridges,approaches]);protected=hard.union(wet)
assert roads.intersection(plots).area<1e-8 and wet.intersection(plots).area<1e-8 and roads.intersection(wet).difference(bridges).area<1e-8
hf=np.load(a.terrain);xs,ys,Z=hf['x'],hf['y'],hf['z'];X,Y=np.meshgrid(xs,ys);pts=sh.points(X.ravel(),Y.ravel());shape=Z.shape
assert shape==(381,417);profile=p['terrain']['profile_y_z'];ground=lambda y:np.interp(y,*zip(*profile))
# Add angular mountain relief only in the exterior context. Never lift a protected pad, bank or road.
def smooth(x):x=np.clip(x,0,1);return x*x*(3-2*x)
dist=sh.distance(pts,protected).reshape(shape);outer=np.maximum.reduce([np.zeros(shape),-X,X-184,-Y,Y-160]);mask=smooth(dist/3)*smooth(outer/5)
relief=np.zeros(shape)
for cx,cy,h,sx,sy in [(18,-10,8,8,4),(34,-12,5,5,4),(88,-12,8,9,4),(104,-13,7,5,3.8),(158,-11,8,9,4),(173,-12,5,5,4),(-9,30,4,4,9),(-10,92,4,4,10),(191,23,5,4,8),(193,110,5,4,9)]:
    r=np.sqrt(((X-cx)/sx)**2+((Y-cy)/sy)**2);relief+=h*np.exp(-r*r*1.25)*(1+.16*np.sin(3.5*np.arctan2(Y-cy,X-cx)+r*5))
relief+=np.maximum(0,1.0+.48*np.sin(.7*X+.41*Y)+.32*np.cos(1.1*Y-.31*X))
newz=Z+mask*relief
safe=sh.intersects(protected,pts).reshape(shape);assert np.max(abs(newz[safe]-Z[safe]))<1e-9
assert np.max(abs(newz[(X>=0)&(X<=184)&(Y>=0)&(Y<=160)]-Z[(X>=0)&(X<=184)&(Y>=0)&(Y<=160)]))<1e-9
np.savez_compressed(a.out/'polished_terrain.npz',x=xs,y=ys,z=newz)
# Individual native-sized modules. No fit-to-small-reservation rescaling.
spec={'pine':2.5,'gold':2.35,'blossom':2.0,'white':2.0,'willow':2.25,'bamboo':1.5,'rock':1.3,'shrub':.85,'reed':.45,'lotus':.42,'lantern':.42}
rng=random.Random(261269184);placed=[];occupied=[]
slope_grid=np.hypot(*np.gradient(newz,ys,xs))
tall_species={'pine','gold','blossom','white','willow','bamboo'}
# Native tree roots cannot sit on exposed cliffs; leave those slopes for stone.
def slope_at(x,y):
    i=int(np.clip(np.searchsorted(xs,x),0,len(xs)-1));j=int(np.clip(np.searchsorted(ys,y),0,len(ys)-1))
    return float(slope_grid[j,i])
def add(kind,x,y,cluster,mode='land'):
    r=spec[kind];pt=Point(x,y);disk=pt.buffer(r)
    if not ctx.covers(disk):return False
    if mode=='land' and protected.distance(pt)<r+.16:return False
    if mode=='land' and kind in tall_species and slope_at(x,y)>.65:return False
    if mode=='bank' and (hard.distance(pt)<r+.18 or wet.covers(pt) or wet.distance(pt)>r*.9):return False
    if mode=='water' and (not wet.covers(disk) or hard.distance(pt)<r+.3):return False
    if any(math.hypot(x-X,y-Y)<r+R+.10 for X,Y,R in occupied):return False
    occupied.append((x,y,r));placed.append({'id':f'art_{len(placed)+1:04d}','kind':kind,'xy':[round(x,5),round(y,5)],'radius':r,'cluster':cluster,'mode':mode,'angle':round(rng.uniform(0,2*math.pi),6),'variant':rng.randrange(3)})
    return True
# Formal paired lanterns mark the central axis without narrowing the road.
for y in range(38,130,8):
    for x in (100.95,111.05):add('lantern',x,y,'ceremonial_axis')
# Designed regional groves and ornamental gardens. Retain the eight approved scenic regions.
choices={'north_woods':['pine','pine','pine','rock'],'west_woods':['pine','pine','gold','rock'],'east_woods':['pine','pine','pine','rock'],'palace_garden':['blossom','white','willow','gold','willow'],'bamboo_spine':['bamboo','willow','rock'],'guidance_garden':['blossom','blossom','white','gold','pine'],'south_garden':['pine','gold','white','rock'],'water_garden':['willow','bamboo','rock']}
# Composition, not uniform random scatter. Preserve existing region envelopes;
# leave natural glades between conifer groups and concentrate gold foliage.
groves={
 'north_woods':[(17,-2),(43,-5),(84,0),(119,-4),(154,-3),(174,1)],
 'west_woods':[(-5,15),(-3,47),(-5,79),(-4,111),(-2,143)],
 'east_woods':[(185,17),(187,48),(185,80),(188,112),(184,144)],
}
def regional_sample(cid,lo,ly,hi,hy):
    if cid not in groves or rng.random()<.18:
        return rng.uniform(lo,hi),rng.uniform(ly,hy),rng.choice(choices[cid])
    group=rng.randrange(len(groves[cid]));cx,cy=groves[cid][group]
    sx,sy=(7.5,3.1) if cid=='north_woods' else (3.0,8.0)
    kind=rng.choice(['gold','gold','pine','rock'] if group%4==1 else ['pine','pine','pine','rock'])
    return rng.gauss(cx,sx),rng.gauss(cy,sy),kind
targets={'north_woods':56,'west_woods':56,'east_woods':56,'palace_garden':35,'bamboo_spine':29,'guidance_garden':48,'south_garden':22,'water_garden':28}
for c in p['scenery']['clusters']:
    area=Polygon(c['polygon']);lo,ly,hi,hy=area.bounds;n=0
    for i in range(6500):
        if n>=targets[c['id']]:break
        x,y,kind=regional_sample(c['id'],lo,ly,hi,hy);pt=Point(x,y)
        if area.covers(pt) and add(kind,x,y,c['id']):n+=1
# Visible banks instead of perfectly flat polygon water borders. Bank points on dry side only.
for name,g in water.items():
    boundaries=[g.exterior] if g.geom_type=='Polygon' else [v.exterior for v in g.geoms if v.geom_type=='Polygon']
    for boundary in boundaries:
        count=max(1,int(boundary.length/1.4))
        for i in range(count):
            t=(i+.35)*boundary.length/count;point=boundary.interpolate(t);near=boundary.interpolate(min(boundary.length,t+.12));dx,dy=near.x-point.x,near.y-point.y;L=math.hypot(dx,dy)
            if L<1e-6:continue
            kind=rng.choices(['rock','reed','shrub'],[.32,.45,.23])[0];r=spec[kind]
            for sign in (1,-1):
                x=point.x-sign*dy/L*r*.63;y=point.y+sign*dx/L*r*.63
                if add(kind,x,y,'shore_'+name,'bank'):break
# Lotus only inside quiet lakes; no fake bridge or obstructed channel.
for name in ['lotus_lake','east_lake','south_lake']:
    lo,ly,hi,hy=water[name].bounds;n=0
    for i in range(450):
        if n>=16:break
        x,y=rng.uniform(lo,hi),rng.uniform(ly,hy)
        if water[name].covers(Point(x,y).buffer(spec['lotus']+.15)) and add('lotus',x,y,'lotus_'+name,'water'):n+=1
# Fill gaps with smaller understory, not a uniform random scattering over work courts.
for c in p['scenery']['clusters']:
    area=Polygon(c['polygon']);lo,ly,hi,hy=area.bounds;n=0
    for i in range(1600):
        if n>=24:break
        x,y=rng.uniform(lo,hi),rng.uniform(ly,hy);kind=rng.choice(['shrub','shrub','rock'])
        if area.covers(Point(x,y)) and add(kind,x,y,c['id']+'_understory'):n+=1
# Exact flush road inlays inside road union; never change road footprint or bridge grade.
main=unary_union([B(r['rect']) for r in p['roads'] if r['kind'] in ('main','plaza')]).difference(bridges.union(wet))
service=roads.difference(main.union(bridges).union(wet))
medal=Point(106,39).buffer(3.0,quad_segs=48).difference(Point(106,39).buffer(2.78,quad_segs=48))
for i in range(8):
    ang=i*math.pi/4;v=(math.cos(ang),math.sin(ang));u=(-v[1],v[0]);medal=medal.union(Polygon([(106+.45*u[0],39+.45*u[1]),(106+2.55*v[0],39+2.55*v[1]),(106-.45*u[0],39-.45*u[1]),(106-.32*v[0],39-.32*v[1])]))
medal=medal.intersection(main)
main_edge=main.difference(main.buffer(-.45)).difference(medal)
service_edge=service.difference(service.buffer(-.30))
def polys(g):
    if g.geom_type=='Polygon' and not g.is_empty:yield g
    elif hasattr(g,'geoms'):
        for v in g.geoms:yield from polys(v)
def packet(g):
    vv=[];ff=[];area=0
    for lo,hi in zip(sorted({p['context_bounds'][1],p['context_bounds'][3],*[t[0] for t in profile]}),sorted({p['context_bounds'][1],p['context_bounds'][3],*[t[0] for t in profile]})[1:]):
        for pg in polys(g.intersection(box(-12,lo,196,hi))):
            for tri in triangulate(pg):
                for sub in polys(tri.intersection(pg)):
                    if sub.area<1e-9:continue
                    assert not sub.interiors
                    xy=list(orient(sub,sign=-1).exterior.coords)[:-1];i=len(vv);vv.extend([x,-y,float(ground(y))+.095] for x,y in xy);ff.append(list(range(i,i+len(xy))));area+=sub.area
    assert abs(area-g.area)<1e-5,(area,g.area)
    return {'vertices':vv,'faces':ff,'area':area}
inlays={'main_edge':main_edge,'service_edge':service_edge,'imperial_medallion':medal};assert all(g.difference(roads).area<1e-8 and g.intersection(plots.union(wet).union(bridges)).area<1e-8 for g in inlays.values());assert sum(g.area for g in inlays.values())-unary_union(list(inlays.values())).area<1e-7
# Recheck rounded output coordinates, pair spacing, and actual planned envelope exclusions.
for i,v in enumerate(placed):
    x,y=v['xy'];r=v['radius'];pt=Point(x,y);assert hard.distance(pt)>=r+.09
    if v['mode']=='land':
        assert wet.distance(pt)>=r+.15
        if v['kind'] in tall_species:assert slope_at(x,y)<=.65
    if v['mode']=='water':assert wet.buffer(1e-5).covers(pt.buffer(r))
    for z in placed[:i]:assert math.dist(v['xy'],z['xy'])>=r+z['radius']+.09998
from collections import Counter
stats={'placements':len(placed),'species':dict(Counter(v['kind'] for v in placed)),'clusters':dict(Counter(v['cluster'] for v in placed)),'mode':dict(Counter(v['mode'] for v in placed)),'all_native_scale':True,'architecture_and_road_water_envelope_overlap':0,'core_height_max_difference':float(np.max(abs((newz-Z)[(X>=0)&(X<=184)&(Y>=0)&(Y<=160)]))),'protected_height_max_difference':float(np.max(abs((newz-Z)[safe]))),'terrain_max_before':float(Z.max()),'terrain_max_after':float(newz.max()),'inlay_area':{k:round(g.area,3) for k,g in inlays.items()}}
(a.out/'imperial_art_packet.json').write_text(json.dumps({'plan_sha256':PIN,'spec':spec,'placements':placed,'surfaces':{k:packet(v) for k,v in inlays.items()},'validation':stats},separators=(',',':'))+'\n')
print(json.dumps(stats,indent=2))
