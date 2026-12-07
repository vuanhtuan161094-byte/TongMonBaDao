#!/usr/bin/env python3
"""TMB design-only technical masterplan. No Blender/render/runtime/Save edits.
Run: python build_imperial_technical_plan.py --base imperial_masterplan_proposal.json --out review
Optional --archives verifies the original CI261 ZIPs against the base manifest.
Dependencies: numpy, shapely>=2, matplotlib. Coordinates are design cells, not meters.
"""
import argparse, hashlib, json, math, random, zipfile
from pathlib import Path
import numpy as np
import shapely as sh
from shapely.geometry import Point, Polygon, LineString, box
from shapely.ops import unary_union
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as Patch, Rectangle, Circle, PathPatch
from matplotlib.path import Path as MPath
from shapely.geometry.polygon import orient
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.lines import Line2D
from matplotlib import patheffects

ap=argparse.ArgumentParser();ap.add_argument('--base',type=Path,default=Path(__file__).with_name('imperial_masterplan_proposal.json'));ap.add_argument('--out',type=Path,required=True);ap.add_argument('--archives',type=Path);a=ap.parse_args();a.out.mkdir(parents=True,exist_ok=True)
base=json.loads(a.base.read_text()); assert base['grid']==[184,160] and len(base['plots'])==10 and len(base['function_refs'])==16
assert hashlib.sha256(a.base.read_bytes()).hexdigest()=='7e82c3b792fce8d798e7952f3a122c6d347cb8fa1986dc3fcc404051b5fbdb49'
plots=base['plots']; core=box(0,0,184,160); context=box(-12,-14,196,176)
B=lambda r:box(r[0],r[1],r[0]+r[2],r[1]+r[3]); P=lambda x:Polygon(x); L=lambda x:LineString(x)
plot_shapes={k:B(v['rect']) for k,v in plots.items()}; allplots=unary_union(list(plot_shapes.values()))
for k,v in plots.items():
    assert v['scale']==1 and plot_shapes[k].covers(B(v['source']['planned_bounds']))
for k,p in plot_shapes.items():
    assert core.covers(p)
    assert all(p.intersection(q).area<1e-8 for n,q in plot_shapes.items() if n!=k)
archive_checks=[]
if a.archives:
    for k,v in plots.items():
        if k=='guidance':continue
        f=a.archives/f'imperial_{k}_CI261.zip'
        with zipfile.ZipFile(f) as z:
            m=json.loads(z.read('manifest.json'));assert z.testzip() is None
            for part in ('image','blend'):
                assert hashlib.sha256(z.read(m[part])).hexdigest()==m[part+'_sha256']==v['source'][part+'_sha256']
            assert m['mesh_objects']==v['source']['source_mesh_objects']
        archive_checks.append(k)
# Retain approved road rectangles. One short east connector to the medicine entrance.
roads=base['roads']+[{"id":"medicine_east_entry","kind":"entry","rect":[100,72,2,2]},{"id":"bridge_approach_south","kind":"main","rect":[102,160,8,14]}]
road_geoms={r['id']:B(r['rect']) for r in roads}; network=unary_union(list(road_geoms.values()));assert network.geom_type=='Polygon'
assert all(context.covers(g) and g.intersection(allplots).area<1e-8 for g in road_geoms.values())
# Relative Blender design elevation; 1 vertical unit per horizontal cell. All pads level.
profile=[[-14,1.44],[43,1.44],[51,.8],[97,.8],[103,.32],[150,.32],[160,0.],[176,0.]]
def ground_profile(y):return np.interp(y,[p[0] for p in profile],[p[1] for p in profile])
for k,v in plots.items():
    x,y,w,d=v['rect']; assert abs(float(ground_profile(y))-float(ground_profile(y+d)))<1e-8,k
    v['pad_z']=float(ground_profile(y)); v['placement']={'origin':[x+w/2,-(y+d/2),v['pad_z']], 'rotation_degrees':0,'scale':1,'preserve_compound':True,'guidance_center_note':'Verify original CI265 anchor when assembling' if k=='guidance' else None}
max_grade=max(abs((b[1]-c[1])/(b[0]-c[0])) for c,b in zip(profile,profile[1:]));assert max_grade<=.08000001
# Water polygons and designed water elevations. The upper pond discharges to the east pond through a buried culvert.
water_specs=[
 {'id':'north_stream','label':'Suối thượng nguồn','line':[[71,-14],[69,-8],[73,-2],[72,5],[74,11],[73,19]],'width':1.6,'levels':[[-14,3.2],[14,.60],[19,.60]]},
 {'id':'lotus_lake','label':'Hồ sen ngự uyển','polygon':[[65,17],[70,15],[77,15.6],[82,19],[84,24],[81.2,29.6],[76,32.8],[69,33.5],[63,30],[62,24],[63,20]],'levels':[[0,.60],[160,.60]]},
 {'id':'east_lake','label':'Hồ trúc lâm','polygon':[[117,53],[120.5,55],[122.5,61],[122.1,71],[123,78],[120.3,87],[117.4,93],[114.6,87.8],[113,80],[113.8,73],[112.8,65],[114.2,57]],'levels':[[0,.12],[160,.12]]},
 {'id':'east_connector','label':'Suối liên hồ','line':[[117.4,90],[118,96],[118.6,100],[119,106],[118,111]],'width':1.7,'levels':[[90,.12],[94,.12],[105,-.28],[111,-.28]]},
 {'id':'south_lake','label':'Hồ Sơn Môn','polygon':[[117,106],[121.3,108],[123,113],[121.7,120],[120.2,125],[116,126],[113.4,122],[113,114],[114.7,109]],'levels':[[0,-.28],[160,-.28]]},
 {'id':'south_outlet','label':'Suối thoát nước','line':[[119,123],[120.2,129],[120.8,137],[119.4,144],[120,151],[119.1,157],[120,166]],'width':1.5,'levels':[[123,-.28],[127,-.28],[160.5,-.70],[166,-.70]]},
 {'id':'south_river','label':'Sông tiền môn','line':[[x,165+1.0*math.sin(x*.065)+.35*math.cos(x*.21)] for x in range(-12,197,2)],'width':7.0,'levels':[[0,-.70],[176,-.70]]},
]
waters={w['id']: (P(w['polygon']) if 'polygon' in w else L(w['line']).buffer(w['width']/2,cap_style=2,join_style=1)).intersection(context) for w in water_specs}
water=unary_union(list(waters.values()));assert all(g.is_valid and g.intersection(allplots).area<1e-8 for g in waters.values())
assert waters['north_stream'].intersects(waters['lotus_lake']) and waters['east_lake'].intersects(waters['east_connector']) and waters['east_connector'].intersects(waters['south_lake']) and waters['south_lake'].intersects(waters['south_outlet']) and waters['south_outlet'].intersects(waters['south_river'])
culvert={'id':'C01','label':'Cống tràn ngầm (thiết kế)','path':[[82,29],[86,34],[86,39],[118,39],[118,53]],'diameter':.65,'invert_start':.30,'invert_end':-.12,'status':'Proposed buried drainage; hydraulic capacity and construction not simulated'}
# Bridge reservations cover every road-water overlap; decks follow road elevation profile.
bridges=[{'id':'B01','label':'Cầu tiền môn','rect':[102,159.5,8,14.5],'kind':'ceremonial bridge'}, {'id':'B02','label':'Cầu liên hồ','rect':[116,97,5,6],'kind':'service bridge'}, {'id':'B03','label':'Cầu vườn Sơn Môn','rect':[118.3,128,3.7,8],'kind':'integrated plaza bridge'}, {'id':'B04','label':'Cầu đường Nam','rect':[117.5,150,5,5],'kind':'service bridge'}]
bridge_shapes={b['id']:B(b['rect']) for b in bridges}; bridge_union=unary_union(list(bridge_shapes.values()))
crossing=network.intersection(water);uncovered=crossing.difference(bridge_union).area;assert uncovered<1e-8,('uncovered road-water',uncovered,crossing.difference(bridge_union).wkt)
for b in bridges:
    g=bridge_shapes[b['id']]; assert g.intersection(crossing).area>0 and g.intersection(allplots).area<1e-8
    x,y,w,d=b['rect'];b['deck_z_north']=float(ground_profile(y));b['deck_z_south']=float(ground_profile(y+d));b['crossing_area']=round(g.intersection(crossing).area,4)
# 16 source-referenced approach paths; endpoints are exterior thresholds / activity edge proposals, not validated navigation or interior doors.
# Court-hall front_steps(): local outer stair edge y-d/2-.475-1.05. x east / y south.
route_specs=[
 ('01','hall','hall',[[106,38],[106,33.65]],'Imperial Hall stair starts local y=-9.65; exterior threshold',2.8),
 ('02','gate','gate',[[106,149.5],[106,147.75],[106,136.25],[106,134.5]],'Front/rear 5.2-wide stairs; central column passage proposed 2.6 wide',2.6),
 ('03','guidance','guidance',[[71,130],[71,125],[71,124.5]],'CI265 Guidance stair envelope; center/anchor still needs Blender measurement',1.4),
 ('04','residence_1','residence',[[28.5,90],[28.5,85],[16.5,85],[16.5,79.525]],'South lodge (-12,-5), depth 7.0; front stair approach',1.2),
 ('05','residence_2','residence',[[28.5,90],[28.5,85],[40.5,85],[40.5,79.525]],'South lodge (+12,-5), depth 7.0; front stair approach',1.2),
 ('06','cultivation','cultivation',[[28.5,44.5],[28.5,33.9]],'Source central stair starts local y=-8.4',2.0),
 ('07','body_training','body_training',[[154,44.5],[154,37.775]],'Source martial platform front stair outer edge; not building interior',2.0),
 ('08','spirit_field','agroforestry',[[28.5,152],[28.5,146],[26.8,146]],'Southern cultivation-row service edge; do not cross crops',1.2),
 ('09','spirit_forest','agroforestry',[[28.5,152],[28.5,146],[31.5,146]],'Southern forest path edge; no new worker slot',1.2),
 ('10','forge','manufacturing',[[154,99],[154,94],[143,94],[143,90.825]],'Source hall (-11,-11.5), depth 7.6; furnace props retained',1.2),
 ('11','alchemy','manufacturing',[[154,99],[154,94],[165,94],[165,90.825]],'Source hall (+11,-11.5), depth 7.6',1.2),
 ('12','talisman','manufacturing',[[154,99],[154,67.8],[143,67.8],[143,67.325]],'Source hall (-11,+12), depth 7.6; approach before front steps',1.0),
 ('13','formation','manufacturing',[[154,99],[154,67.8],[165,67.8],[165,67.325]],'Source hall (+11,+12), depth 7.6',1.0),
 ('14','mine','mining',[[154,152],[154,132],[154,127.8]],'Approach to mine portal, which is visual solid proxy, not a walkable tunnel',2.0),
 ('15','warehouse','logistics',[[78.5,98],[78.5,64.925]],'Source main hall (0,+10), depth 7.8, exterior stair',1.6),
 ('16','medicine','logistics',[[106,73],[100,73],[95.5,73],[91.5,73],[91.5,72.925]],'Source east hall (+13,+1.5), depth 6.8; avoid cargo court via east entrance',1.0),
]
# Geometry checks cover route centerlines only at the masterplan level; existing internal prop collision requires actual Blender/Nav validation.
ref_by_id={f['id']:f for f in base['function_refs']};routes=[]; route_shapes={}
for n,k,compound,pts,basis,width in route_specs:
    ln=L(pts); region=network.union(plot_shapes[compound]); assert region.buffer(1e-7).covers(ln),(k,ln.difference(region).wkt)
    assert network.covers(Point(pts[0])),k
    assert (plot_shapes[compound].covers(Point(pts[-1])) or k=='gate'),k
    assert ln.intersection(water).length<1e-8,k
    assert all(ln.intersection(g).length<1e-8 for q,g in plot_shapes.items() if q!=compound),k
    assert ref_by_id[k]['compound']==compound
    # Endpoints at an exterior stair, activity edge, or the gate exit; never declare an interior slot reachable.
    routes.append({'number':n,'id':k,'compound':compound,'path':pts,'proposed_width':width,'length_cells':round(ln.length,3),'source_basis':basis,'status':'Exterior approach candidate; actual mesh clearance, door and runtime path pending'})
    route_shapes[k]=ln
assert len(routes)==16 and len({r['id'] for r in routes})==16
# Protected pads/roads stay at exact designed datum. Surrounding hill peaks are additive and blend over 5 cells.
hills=[{'center':[25,-8],'rise':7.5,'sigma':[15,7]},{'center':[98,-9],'rise':12.,'sigma':[19,9]},{'center':[164,-8],'rise':8.5,'sigma':[13,8]},{'center':[-8,42],'rise':6.5,'sigma':[6,15]},{'center':[-8,105],'rise':5.5,'sigma':[7,18]},{'center':[191,36],'rise':7.0,'sigma':[6,18]},{'center':[191,121],'rise':8.0,'sigma':[8,18]}]
# Organic clusters with conservative allocated radii. No scenery footprints are claimed as measured Blender assets.
clusters=[('north_woods','pine',[[5,-12],[178,-12],[182,5],[1,6]],54),('west_woods','pine',[[-11,0],[5,0],[5,157],[-11,160]],45),('east_woods','pine',[[177,0],[195,0],[195,157],[177,157]],45),('palace_garden','peach_blossom_grove',[[58,7],[92,7],[92,40],[58,40]],28),('bamboo_spine','bamboo_court',[[110,51],[126,51],[126,96],[110,96]],18),('guidance_garden','peach_blossom_grove',[[57,103],[101,103],[101,147],[57,147]],30),('south_garden','pine',[[0,155],[184,155],[184,160],[0,160]],24),('water_garden','cloud_rockery',[[110,104],[126,104],[126,149],[110,149]],10)]
protected=unary_union([allplots,network,water,bridge_union]);rng=random.Random(261184160);plants=[];occupied=[]
for cid,asset,poly,target in clusters:
    area=P(poly);minx,miny,maxx,maxy=area.bounds;made=0
    for i in range(5000):
        if made>=target:break
        x=rng.uniform(minx,maxx);y=rng.uniform(miny,maxy);r=rng.uniform(.65,1.25) if asset!='cloud_rockery' else rng.uniform(.75,1.4)
        p=Point(x,y)
        if not area.covers(p.buffer(r)) or protected.distance(p)<r+.22 or any(math.hypot(x-X,y-Y)<r+R+.35 for X,Y,R in occupied):continue
        occupied.append((x,y,r));plants.append({'id':f'{cid}_{made+1:03}','cluster':cid,'asset_family':asset,'xy':[round(x,4),round(y,4)],'clearance_radius':round(r,4)});made+=1
# Field for map and future Blender terrain adapter; resolution 0.5 cell in design context.
xs=np.arange(-12,196.001,.5);ys=np.arange(-14,176.001,.5);X,Y=np.meshgrid(xs,ys);pts=sh.points(X.ravel(),Y.ravel());n=X.shape
padroad=unary_union([allplots,network]);D=sh.distance(pts,padroad).reshape(n);blend=np.minimum(D/5,1);blend=blend*blend*(3-2*blend)
Z=ground_profile(Y);add=np.zeros_like(Z)
for hill in hills:
    cx,cy=hill['center'];sx,sy=hill['sigma'];add+=hill['rise']*np.exp(-.5*(((X-cx)/sx)**2+((Y-cy)/sy)**2))
Z=Z+blend*add
for w in water_specs:
    g=waters[w['id']];d=sh.distance(pts,g).reshape(n);f=np.maximum(0,1-d/1.3);f=f*f*(3-2*f)
    lev=np.interp(Y,[p[0] for p in w['levels']],[p[1] for p in w['levels']]);bed=lev-.45
    # Preserve pad/road surface except explicit bridge spans. Carve water and bank only outside footprints.
    mask=~sh.intersects(padroad,pts).reshape(n) | sh.intersects(g,pts).reshape(n)
    f=f*mask;Z=Z*(1-f)+bed*f
# Independently verify sampled elevations on all architecture pads, and roads away from water.
pad_deviation=0.
for k,g in plot_shapes.items():
    mask=sh.intersects(g,pts).reshape(n);pad_deviation=max(pad_deviation,float(np.max(np.abs(Z[mask]-plots[k]['pad_z']))))
assert pad_deviation<1e-7,pad_deviation
rm=sh.intersects(network,pts).reshape(n)&~sh.intersects(water,pts).reshape(n);road_deviation=float(np.max(np.abs(Z[rm]-ground_profile(Y)[rm])));assert road_deviation<1e-7,road_deviation
# Waterbed lies below water surface at all samples covered by each water polygon; overlapping channels use downstream lower surface where needed.
wetmask=sh.intersects(water,pts).reshape(n);max_exposure=0.
for w in water_specs:
    m=sh.intersects(waters[w['id']],pts).reshape(n);lev=np.interp(Y,[p[0] for p in w['levels']],[p[1] for p in w['levels']]);max_exposure=max(max_exposure,float(np.max(Z[m]-lev[m])))
assert max_exposure<1e-7,max_exposure
# Joined water levels match where polygons overlap, and each road bridge deck clears the water surface.
max_join_error=0.;min_bridge_clearance=float('inf')
for i,w in enumerate(water_specs):
    wmask=sh.intersects(waters[w['id']],pts).reshape(n)
    wl=np.interp(Y,[p[0] for p in w['levels']],[p[1] for p in w['levels']])
    for v in water_specs[i+1:]:
        vm=wmask & sh.intersects(waters[v['id']],pts).reshape(n)
        if vm.any():
            vl=np.interp(Y,[p[0] for p in v['levels']],[p[1] for p in v['levels']]);max_join_error=max(max_join_error,float(np.max(np.abs(wl[vm]-vl[vm]))))
    for b in bridges:
        bm=wmask & sh.intersects(bridge_shapes[b['id']],pts).reshape(n)
        if bm.any():min_bridge_clearance=min(min_bridge_clearance,float(np.min((ground_profile(Y)-wl)[bm])))
assert max_join_error<1e-7,max_join_error
assert min_bridge_clearance>=.4,min_bridge_clearance
for p in plants:
    assert protected.distance(Point(p['xy']))>=p['clearance_radius']+.219
validation={'architecture_compounds':10,'architecture_ci261_preserved':9,'source_archive_checks':archive_checks,'all_source_scales':1,'functions_with_approach':16,'road_components':1,'road_rectangles':len(roads),'road_plot_overlap_area':round(network.intersection(allplots).area,8),'water_plot_overlap_area':round(water.intersection(allplots).area,8),'uncovered_road_water_area':round(uncovered,8),'bridge_reservations':4,'sampled_water_join_max_z_error':max_join_error,'sampled_min_bridge_deck_clearance':round(min_bridge_clearance,3),'max_road_design_grade_pct':round(max_grade*100,3),'sampled_pad_max_z_error':pad_deviation,'sampled_road_max_z_error':road_deviation,'scenic_reservations':len(plants),'terrain_sample_shape':list(Z.shape),'terrain_step':.5,'terrain_z_range':[round(float(Z.min()),3),round(float(Z.max()),3)],'navigation_verified':False,'blender_rendered':False}
plan={'status':'TECHNICAL_DESIGN_CANDIDATE_OWNER_REVIEW','base_sha256':hashlib.sha256(a.base.read_bytes()).hexdigest(),'base_git_commit':'7bf6c5cf0dc77475d7642822580901eab149481d','grid':[184,160],'context_bounds':[-12,-14,196,176],'world_target_unchanged':[512,512],'coordinate_system':'x east, y south; Blender (x,-y,z); relative design units, not meters; no runtime mapping','plots':plots,'function_refs':base['function_refs'],'roads':roads,'terrain':{'profile_y_z':profile,'hills':hills,'blend_clearance':5,'water_bank_blend':1.3,'water_bed_depth':.45,'sampling_step':.5,'formula':'Build with this exact script; plot pads and roads retain the analytic profile; water bed cut beneath bridge decks; hill gaussian additive smoothstep distance blend'},'water':water_specs,'culvert':culvert,'bridges':bridges,'approaches':routes,'scenery':{'seed':261184160,'placement_status':'Scenic reservation; check actual asset dimensions before placement','clusters':[{'id':k,'asset_family':f,'polygon':p,'requested':n} for k,f,p,n in clusters],'placements':plants},'validation':validation,'limitations':['Concept heights, drainage, bridge and scenery reservations, not engineering construction survey','Routes are external design centerlines; actual doors, stair clearance, indoor walkability, roof-off activity anchors, runtime nav and worker ownership not verified','Guidance anchor must be checked from CI265 source before placement','No gameplay change, no fixed lots imposed, no new 3D render or perspective']}
# Keep each scenic coordinate record on one line for readable version control.
placement_records=plan['scenery']['placements'];plan['scenery']['placements']='__PLACEMENTS__'
encoded=json.dumps(plan,ensure_ascii=False,indent=2)+'\n'
encoded=encoded.replace('"__PLACEMENTS__"','[\n'+',\n'.join('      '+json.dumps(v,ensure_ascii=False,separators=(',',':')) for v in placement_records)+'\n    ]')
plan['scenery']['placements']=placement_records
assert json.loads(encoded)==plan
(a.out/'imperial_technical_plan.json').write_text(encoded);(a.out/'imperial_technical_validation.json').write_text(json.dumps(validation,indent=2)+'\n')
np.savez_compressed(a.out/'imperial_terrain_heightfield.npz',x=xs,y=ys,z=Z)
# Map styling. Actual terrain contours from the numeric height field, not decorative fabricated lines.
plt.rcParams.update({'font.family':'DejaVu Sans','svg.fonttype':'none','font.size':10});paper='#f4f2e8';ink='#183c35';muted='#65756b'
colors={'cultivation':'#3c7779','hall':'#315a80','body_training':'#766780','residence':'#497c69','logistics':'#775e80','manufacturing':'#a67b43','agroforestry':'#698a51','gate':'#315a80','mining':'#717b72','guidance':'#367d70'}
cm=LinearSegmentedColormap.from_list('land',['#b0c5a1','#dce6c8','#c5d6ae','#a8be90','#7d9d76','#5b8164','#3a6656'])

def geom(ax,g,fc,ec='none',lw=.7,z=2,alpha=1):
    if g.geom_type=='Polygon':
        # Preserve holes in a road union; never paint over enclosed terrain/water.
        g=orient(g,sign=1.0);paths=[]
        for ring in [g.exterior,*g.interiors]:
            v=np.asarray(ring.coords);codes=np.full(len(v),MPath.LINETO,dtype=np.uint8);codes[0]=MPath.MOVETO;codes[-1]=MPath.CLOSEPOLY;paths.append(MPath(v,codes))
        ax.add_patch(PathPatch(MPath.make_compound_path(*paths),facecolor=fc,edgecolor=ec,lw=lw,zorder=z,alpha=alpha))
    elif hasattr(g,'geoms'):
        for part in g.geoms:geom(ax,part,fc,ec,lw,z,alpha)
def rect(ax,r,fc,ec='none',lw=.7,z=5,ls='-'):
    ax.add_patch(Rectangle(r[:2],r[2],r[3],facecolor=fc,edgecolor=ec,lw=lw,zorder=z,linestyle=ls))
def circ(ax,x,y,r,fc,ec='none',lw=.7,z=6):ax.add_patch(Circle((x,y),r,facecolor=fc,edgecolor=ec,lw=lw,zorder=z))
def textmap(ax,x,y,s,size=7.5,color=ink,weight='normal',z=15,ha='center',outline=True):
    t=ax.text(x,y,s,fontsize=size,color=color,weight=weight,ha=ha,va='center',zorder=z)
    if outline:t.set_path_effects([patheffects.withStroke(linewidth=2.4,foreground=paper)])
    return t
def roof(ax,x,y,w,d,c):
    rect(ax,[x-w/2-.35,y-d/2-.35,w+.7,d+.7],'#c9bda6','#918b77',.45,6)
    rect(ax,[x-w/2,y-d/2,w,d],c,'#354b45',.7,7)
    ax.plot([x-w*.36,x+w*.36],[y,y],color='#f1e1b5',lw=.7,zorder=8)
    for sign in [-1,1]:ax.plot([x+sign*w/2,x+sign*w*.36,x+sign*w/2],[y-d/2,y,y+d/2],color='#c7d3bf',lw=.5,zorder=8)
# Schematic source-call positions at 1:1; individual roof outlines symbolic (not mesh extraction).
def architecture(ax,k):
    v=plots[k];x,y,w,d=v['rect'];cx,cy=x+w/2,y+d/2;c=colors[k]
    rr=lambda xx,yy,ww,dd,fc:rect(ax,[cx+xx-ww/2,cy-yy-dd/2,ww,dd],fc,'#b0a78f',.3,5)
    rf=lambda xx,yy,ww,dd:roof(ax,cx+xx,cy-yy,ww,dd,c)
    cc=lambda xx,yy,r,fc:circ(ax,cx+xx,cy-yy,r,fc,'#9c967e',.5,6)
    if k=='hall':
        rr(0,.5,21.2,16.2,'#cfc6af');rf(0,1.65,12.8,7.6);rf(-8.35,2.55,4.2,7.2);rf(8.35,2.55,4.2,7.2);rr(0,-6.865,6.4,5.57,'#d9cdb0')
    elif k=='gate':
        rr(0,0,14.75,8.25,'#cfc6af');rf(0,0,10.15,5.3);rf(-5.45,0,3.22,4.85);rf(5.45,0,3.22,4.85)
    elif k=='guidance':
        cc(0,0,6.8,'#cfc6af');cc(0,0,5.5,'#dfe4ca');cc(0,0,1.35,'#60a792');rf(-5.25,5,3.6,3.6);rf(5.25,5,3.6,3.6)
        for t in range(8):cc(4.3*math.cos(t*math.pi/4),4.3*math.sin(t*math.pi/4),.4,'#c3a65e')
    elif k=='cultivation':
        rr(0,-5,7,22,'#d4c9b0');cc(0,3.8,8.8,'#d5ccb4');cc(0,3.8,5,c)
        for s in [-1,1]:
            for yy in [-7.8,8.5]:cc(s*13,yy,3,c)
    elif k=='body_training':
        rr(0,-4,21,20,'#d5ccb4');rr(0,-3,17.5,15.5,'#c7bea6');cc(0,-3,6,'#e7ddc5');rf(0,11,14.8,5.4)
        for s in [-1,1]:rf(s*15,4.5,7,5);rr(s*14.5,-11.5,3.8,1.5,'#9d7850')
    elif k=='residence':
        rr(0,-2,7,25,'#d4c9b0');rr(0,-2,30,9,'#d4c9b0');rf(0,9,13.8,7.5);cc(0,-4,2.45,'#6faeab')
        for s in [-1,1]:rf(s*12,-5,9,7);rf(s*12,7,8,6.3);cc(s*15.3,-13,2,c)
    elif k=='logistics':
        rr(0,-3,8,27,'#d4c9b0');rr(0,-3,31,8,'#d4c9b0');rf(0,10,15.2,7.8)
        for s in [-1,1]:
            rf(s*13,1.5,9.2,6.8);rf(s*13,-10.8,8,5.4)
            for j in range(3):
                for i in range(3):rr(s*(6.3+i*1.42),-5.2+j*1.25,1.15,.92,'#b28e5a')
    elif k=='manufacturing':
        rr(0,0,7,38,'#d4c9b0');rr(0,0,34,7,'#d4c9b0')
        for s in [-1,1]:rf(s*11,12,12,7.6);rf(s*11,-11.5,12,7.6)
        for xx in [-17,-12]:cc(xx,-6,1.1,'#ad7250')
        for xx in [8,13,18]:cc(xx,-6.3,.8,'#b49a56')
    elif k=='agroforestry':
        rr(0,0,4,39,'#e5d6b0');rf(-10,15.2,10,5.3);rf(10,15.2,10,5.3)
        for yy in [-13,-3,7]:
            rr(-10,yy,15.6,8.5,'#a2b879');rr(-18,yy,.72,8,'#6ba6b0')
            for j in range(5):rr(-10,yy-3.1+j*1.55,13.5,.8,'#65894c')
        for row in range(4):
            for col in range(4):cc(5.5+col*4.05,-17.5+row*7,1.35,'#789867')
    elif k=='mining':
        rr(0,-7,7,20,'#d4c9b0');rr(0,10,23,12,'#a2a69b');rr(0,10.8,19,9,'#91978e');rr(0,11.6,15,6,'#808d82');rf(0,3.7,7.5,3.1);rf(-14,-8.8,8,5.2);rf(14,-8.8,8,5.2)
        for s in [-1,1]:rf(s*13.6,4,4.2,3.8)

def draw_map(ax,access=False):
    ax.set_aspect('equal');ax.set_xlim(-12,196);ax.set_ylim(176,-14);ax.set_xticks(range(0,185,16));ax.set_yticks(range(0,161,16));ax.tick_params(labelsize=7,length=0,colors=muted);ax.set_xlabel('x / ô thiết kế',fontsize=8,color=muted);ax.set_ylabel('y / ô thiết kế',fontsize=8,color=muted)
    ax.contourf(X,Y,Z,levels=[-2,-.7,0,.32,.8,1.44,2.5,4,6,8,10,12,16],cmap=cm,extend='both',zorder=0)
    ax.contour(X,Y,Z,levels=[2,4,6,8,10,12],colors='#3d6a51',linewidths=.45,alpha=.75,zorder=1)
    for i in range(0,185,16):ax.axvline(i,color='#819378',alpha=.18,lw=.4,zorder=1)
    for j in range(0,161,16):ax.axhline(j,color='#819378',alpha=.18,lw=.4,zorder=1)
    geom(ax,water,'#79b2b7','#4c8591',.8,2)
    geom(ax,network,'#e7dec5','#a69c83',.6,3)
    for r in roads:
        if r['kind'] in ('main','plaza'):rect(ax,r['rect'],'#dac79d','none',z=3.2)
    for b in bridges:rect(ax,b['rect'],'#bd9c67','#79694c',.8,4)
    for k,v in plots.items():
        rect(ax,v['rect'],'#e9e6d4' if k!='agroforestry' else '#d1dfbd','#5c7962',.8,4.5,ls='--')
        architecture(ax,k)
        x,y,w,d=v['rect'];textmap(ax,x+1,y+1.7,f"{v['district_number']} {v['label'].upper()}",7.1,ink,'bold',ha='left')
        textmap(ax,x+w-1,y+d-1.5,f"+{v['pad_z']:.2f}",6.5,'#435e4b','bold',ha='right')
    for p in plants:
        x,y=p['xy'];r=p['clearance_radius'];f=p['asset_family'];col='#628c62' if f=='pine' else '#9d9e72' if f=='bamboo_court' else '#bc9095' if f=='peach_blossom_grove' else '#87958c';circ(ax,x,y,r,col,'#557961',.25,4)
        if f!='cloud_rockery':circ(ax,x-r*.2,y-r*.24,r*.45,'#d9dbb0' if f!='peach_blossom_grove' else '#e5c2bf','none',z=4.1)
    # Actual water bodies, explicit bridge labels and buried drainage.
    if not access:
        for x,y,s in [(73,25,'Hồ sen'),(118,74,'Hồ trúc'),(118,116,'Hồ Sơn Môn'),(60,165,'Sông tiền môn')]:textmap(ax,x,y,s,7,'#215b66','bold')
        for h in hills:
            cx,cy=h['center'];z=float(Z[np.argmin(abs(ys-cy)),np.argmin(abs(xs-cx))]);textmap(ax,cx,cy,f'▲ +{z:.1f}',7,'#214f3d','bold')
    else:
        x,y=zip(*culvert['path']);ax.plot(x,y,ls=':',lw=1.6,color='#39677b',zorder=9);textmap(ax,91,39,'C01',7,'#315f72','bold')
    for b in bridges:
        x,y,w,d=b['rect'];textmap(ax,x+w/2,y+d/2,b['id'],6.6,'#573f23','bold',z=17)
    for r in routes:
        x,y=zip(*r['path']);ax.plot(x,y,color='#eaa34e' if not access else '#ad5333',lw=1.2 if not access else 1.8,ls='--',alpha=.75 if not access else 1,zorder=10,solid_capstyle='round')
        if access:
            circ(ax,x[-1],y[-1],.85,'#fff4e3','#a15333',.9,11);textmap(ax,x[-1],y[-1],r['number'],6.2,'#863d28','bold',z=12,outline=False)
    if not access:
        for f in base['function_refs']:
            x,y=f['indicative_anchor'];circ(ax,x,y,1.0,'#f9f5e6','#35574b',.7,11);textmap(ax,x,y,f['number'],6.1,ink,'bold',z=12,outline=False)
    rect(ax,[0,0,184,160],'none','#305a48',1.1,14)
    textmap(ax,106,103.5,'ĐẠI LỘ 8 Ô',7.2,'#836637','bold')
    ax.annotate('BẮC',xy=(189,-11),xytext=(189,0),ha='center',va='center',fontsize=8,weight='bold',color=ink,arrowprops={'arrowstyle':'-|>','color':ink,'lw':1.1},zorder=16)
    ax.plot([0,16],[172.5,172.5],color=ink,lw=2,zorder=20);ax.plot([0,0],[171.7,173.3],color=ink,lw=1);ax.plot([16,16],[171.7,173.3],color=ink,lw=1);textmap(ax,8,175,'16 ô',7,ink,'bold')
    for s in ax.spines.values():s.set_visible(False)

# Main board with map and actual elevation profile, readable sidebar.
fig=plt.figure(figsize=(17.5,14),facecolor=paper);fig.text(.045,.955,'TÔNG MÔN BÁ ĐẠO  /  QUY HOẠCH KỸ THUẬT',fontsize=27,weight='bold',color=ink);fig.text(.046,.926,'184 × 160 ô  •  9 khu / 16 chức năng  •  Mô hình CI261 nguyên tỷ lệ 1:1  •  Mặt bằng duyệt, không phải phối cảnh',fontsize=12,color=muted)
ax=fig.add_axes([.04,.155,.73,.750]);draw_map(ax)
side=fig.add_axes([.79,.13,.19,.77]);side.axis('off')
def st(y,s,size=11,weight='normal',color=ink):side.text(0,y,s,transform=side.transAxes,va='top',fontsize=size,weight=weight,color=color,linespacing=1.42)
st(.99,'01  /  CAO ĐỘ',14,'bold');st(.947,'Bắc       +1,44\nTrung     +0,80\nNam       +0,32\nCầu Nam    0,00',11);st(.818,'Dốc đường ≤ 8%\nCốt tương đối, không phải mét.',10,color=muted)
st(.75,'02  /  THỦY HỆ',14,'bold');st(.707,'Hồ sen       +0,60\nHồ trúc      +0,12\nHồ Sơn Môn  −0,28\nSông Nam    −0,70',10.5);st(.574,'4 cầu B01–B04\nC01: cống tràn ngầm dự kiến',10,color=muted)
st(.507,'03  /  MẶT BẰNG',14,'bold');st(.464,'10 vùng quần thể\n16 tuyến tiếp cận\n20 hình đường\n8 cụm cảnh quan',10.5);st(.333,f'{len(plants)} vị trí cảnh quan đề xuất\nKhông đặt cây lên đường,\nhồ hoặc footprint kiến trúc.',10,color=muted)
st(.25,'04  /  KÝ HIỆU',14,'bold');
for i,(co,label) in enumerate([('#d7c49a','Đại lộ / quảng trường'),('#e7dec5','Đường phụ'),('#79b2b7','Thủy cảnh'),('#628c62','Cảnh quan'),('#ad5333','Tuyến tiếp cận đề xuất')]):
    yy=.201-i*.043;side.add_patch(Rectangle((0,yy-.021),.08,.022,transform=side.transAxes,facecolor=co,edgecolor='#879081',lw=.5));st(yy,label,9.5,color=muted) if False else side.text(.11,yy-.001,label,transform=side.transAxes,va='top',fontsize=9.4,color=muted)
# separate thin profile along bottom
prof=fig.add_axes([.08,.045,.65,.062]);py=np.linspace(0,174,350);prof.plot(py,ground_profile(py),color='#577c59',lw=2);prof.fill_between(py,0,ground_profile(py),color='#c7d7b4');prof.set_xlim(0,174);prof.set_ylim(-.05,1.65);prof.set_yticks([0,.8,1.44]);prof.set_xticks([0,43,51,97,103,150,160]);prof.tick_params(labelsize=7,colors=muted,length=0);prof.set_title('Trắc dọc cao độ nền theo Bắc → Nam (chưa gồm bậc công trình)',fontsize=9,color=ink,loc='left');prof.spines[['top','right']].set_visible(False)
fig.text(.79,.076,'CHỜ DUYỆT QUY HOẠCH\nKhông phải nghiệm thu navigation.\nKhông thay đổi gameplay / Save.',fontsize=10,color=muted,weight='bold',linespacing=1.5)
fig.savefig(a.out/'TMB_IMPERIAL_TECHNICAL_MASTERPLAN.png',dpi=175,facecolor=paper);fig.savefig(a.out/'TMB_IMPERIAL_TECHNICAL_MASTERPLAN.svg',facecolor=paper);plt.close(fig)
fig=plt.figure(figsize=(17.5,13.4),facecolor=paper);fig.text(.04,.95,'TMB  /  MẠNG TIẾP CẬN 16 CHỨC NĂNG',fontsize=26,weight='bold',color=ink);fig.text(.041,.918,'Đường nét đứt là tuyến đề xuất đến ngưỡng ngoài; vòng số là điểm kết thúc. Cầu xử lý mọi giao cắt đường – nước.',fontsize=11,color=muted)
ax=fig.add_axes([.035,.065,.73,.83]);draw_map(ax,True);side=fig.add_axes([.782,.095,.20,.785]);side.axis('off');side.text(0,1,'DANH MỤC TUYẾN',fontsize=15,weight='bold',color=ink,va='top');
for i,r in enumerate(routes):
    yy=.95-i*.052;label=ref_by_id[r['id']]['label'];side.text(0,yy,r['number'],fontsize=10,weight='bold',color='#ad5333',va='top');side.text(.14,yy,label,fontsize=10.3,color=ink,va='top');side.text(.97,yy,f"{r['length_cells']:.1f} ô",fontsize=9,color=muted,ha='right',va='top')
side.text(0,.08,'✓ 16/16 tuyến liên tục ở cấp mặt bằng\n✓ Không cắt vùng kiến trúc khác hoặc nước\n✓ 4 vị trí cầu bao phủ giao cắt đường–nước\n! Cửa thật / nội thất / vật cản chưa đo trong Blender',fontsize=9.2,color=muted,va='top',linespacing=1.55)
fig.savefig(a.out/'TMB_IMPERIAL_ACCESS_PLAN.png',dpi=175,facecolor=paper);plt.close(fig)
print(json.dumps(validation,ensure_ascii=False,indent=2))
