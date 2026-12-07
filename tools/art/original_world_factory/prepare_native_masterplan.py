#!/usr/bin/env python3
"""Generate a Blender-ready mesh packet from the approved coordinate plan only.
No runtime mapping, no new layout, no resizing of original architecture.
Dependencies: numpy, shapely>=2.0. Run with system Python.
"""
import argparse, hashlib, json, math
from pathlib import Path
import numpy as np
import shapely as sh
from shapely.geometry import box, Polygon, LineString
from shapely.ops import unary_union, triangulate

PIN='429e081c5c063a598e5ee1121770092f92da2f30d5b9e97a93082e047ed9626f'

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--plan',type=Path,required=True);ap.add_argument('--out',type=Path,required=True);a=ap.parse_args()
    data=a.plan.read_bytes();assert hashlib.sha256(data).hexdigest()==PIN
    p=json.loads(data);a.out.mkdir(parents=True,exist_ok=True)
    assert p['grid']==[184,160] and len(p['plots'])==10 and len(p['function_refs'])==16
    B=lambda r:box(r[0],r[1],r[0]+r[2],r[1]+r[3])
    context=box(*p['context_bounds']);plots=unary_union([B(v['rect']) for v in p['plots'].values()]);roads=unary_union([B(v['rect']) for v in p['roads']]);bridges=unary_union([B(v['rect']) for v in p['bridges']]);padroad=plots.union(roads)
    water={w['id']:(Polygon(w['polygon']) if 'polygon' in w else LineString(w['line']).buffer(w['width']/2,cap_style=2,join_style=1)).intersection(context) for w in p['water']};wet=unary_union(list(water.values()));assert roads.intersection(plots).area<1e-8 and wet.intersection(plots).area<1e-8 and roads.intersection(wet).difference(bridges).area<1e-8
    profile=p['terrain']['profile_y_z'];ground=lambda y:np.interp(y,*zip(*profile));step=p['terrain']['sampling_step'];x0,y0,x1,y1=p['context_bounds'];xs=np.arange(x0,x1+.001,step);ys=np.arange(y0,y1+.001,step);X,Y=np.meshgrid(xs,ys);pts=sh.points(X.ravel(),Y.ravel());shape=X.shape
    D=sh.distance(pts,padroad).reshape(shape);blend=np.minimum(D/p['terrain']['blend_clearance'],1);blend=blend*blend*(3-2*blend);Z=ground(Y);add=np.zeros_like(Z)
    for h in p['terrain']['hills']:
        cx,cy=h['center'];sx,sy=h['sigma'];add+=h['rise']*np.exp(-.5*(((X-cx)/sx)**2+((Y-cy)/sy)**2))
    Z=Z+blend*add
    for w in p['water']:
        g=water[w['id']];dist=sh.distance(pts,g).reshape(shape);f=np.maximum(0,1-dist/p['terrain']['water_bank_blend']);f=f*f*(3-2*f);bed=np.interp(Y,*zip(*w['levels']))-p['terrain']['water_bed_depth'];f*=~sh.intersects(padroad,pts).reshape(shape)|sh.intersects(g,pts).reshape(shape);Z=Z*(1-f)+bed*f
    for k,v in p['plots'].items():
        assert v['scale']==1 and v['placement']['scale']==1
        assert np.max(np.abs(Z[sh.intersects(B(v['rect']),pts).reshape(shape)]-v['pad_z']))<1e-7,k
    rm=sh.intersects(roads,pts).reshape(shape)&~sh.intersects(wet,pts).reshape(shape);assert np.max(np.abs(Z[rm]-ground(Y)[rm]))<1e-7
    np.savez_compressed(a.out/'imperial_terrain_heightfield.npz',x=xs,y=ys,z=Z)
    # Nonoverlapping polygons, clipped at each profile breakpoint so road slopes and water levels are exact.
    def polys(g):
        if g.geom_type=='Polygon' and not g.is_empty:yield g
        elif hasattr(g,'geoms'):
            for s in g.geoms:yield from polys(s)
    def planar_packet(g,levels,lift):
        v=[];f=[];area=0.;cuts=sorted(set([y0,y1]+[t[0] for t in levels if y0<t[0]<y1]))
        for lo,hi in zip(cuts,cuts[1:]):
            band=g.intersection(box(x0,lo,x1,hi))
            for pg in polys(band):
                if pg.area<1e-9:continue
                for tri in triangulate(pg):
                    for piece in polys(tri.intersection(pg)):
                        if piece.area<1e-9:continue
                        assert not piece.interiors, 'unexpected hole in clipped triangle'
                        coords=list(sh.geometry.polygon.orient(piece,sign=-1).exterior.coords)[:-1]
                        if len(coords)<3:continue
                        o=len(v);v.extend((round(x,7),round(-y,7),round(float(np.interp(y,*zip(*levels)))+lift,7)) for x,y in coords);f.append(list(range(o,o+len(coords))));area+=piece.area
        assert abs(area-g.area)<1e-5,(area,g.area)
        return {'vertices':v,'faces':f,'area':round(area,7)}
    # Original compound ground and paving remain untouched; only connect the external gaps.
    main=unary_union([B(v['rect']) for v in p['roads'] if v['kind'] in ('main','plaza')]).difference(bridges)
    service=roads.difference(main.union(bridges));footprints=unary_union([B(v['source']['planned_bounds']) for v in p['plots'].values()]);entry=unary_union([LineString(v['path']).buffer(v['proposed_width']/2,cap_style=2,join_style=2) for v in p['approaches']]).difference(roads.union(bridges).union(footprints).union(wet)).intersection(context)
    surfaces={'main':planar_packet(main,profile,.08),'service':planar_packet(service,profile,.08),'external_entries':planar_packet(entry,profile,.08)}
    for b in p['bridges']:surfaces[b['id']]=planar_packet(B(b['rect']),profile,.08)
    covered=Polygon()
    for w in p['water']:
        g=water[w['id']].difference(covered);surfaces[w['id']]=planar_packet(g,w['levels'],.0);covered=covered.union(water[w['id']])
    assert abs(sum(surfaces[w['id']]['area'] for w in p['water'])-wet.area)<1e-5
    # No bridge decking or roads drawn into a neighboring compound. Source interiors remain unedited.
    packet={'approved_plan_sha256':PIN,'grid':p['grid'],'surfaces':surfaces,'terrain_shape':list(Z.shape),'terrain_range':[float(Z.min()),float(Z.max())],'validation':{'road_components':1,'road_plot_overlap_area':0,'water_plot_overlap_area':0,'uncovered_road_water_area':0,'bridge_count':len(p['bridges']),'water_area':round(wet.area,6),'external_entry_area':round(entry.area,6),'scenic_reservations':len(p['scenery']['placements'])}}
    (a.out/'native_masterplan_mesh_packet.json').write_text(json.dumps(packet,separators=(',',':'))+'\n');print(json.dumps({k:v for k,v in packet.items() if k!='surfaces'},indent=2))
if __name__=='__main__':main()
