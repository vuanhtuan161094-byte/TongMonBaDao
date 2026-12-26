#!/usr/bin/env python3
"""Stage measured TSM05 binding candidates from immutable CI artifacts.

No Blender invocation, source art changes, Save mutation, or invented slots.
Bounds are not collision meshes. Contact and house candidates must not grant
canonical work capacity or create BuildingState rows.
"""
import argparse, hashlib, json, math
from pathlib import Path
from collections import Counter

MASTER='4fdf90f717686f1dc69b181955f12c4b4f622ed1740be68c1f21f8aab345a334'
RIVER='172354aa6ed6b689fec6f46a45fc5f5e625fb71cc28613135940925a016a34fb'
GEOMETRY_SHA='d43d757419e2f701f276467493243dcd72a301743ef5a4248acc457c10bb268a'
def read(p):return json.loads(p.read_bytes())
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def finite(values):return all(isinstance(v,(int,float)) and math.isfinite(v) for v in values)
p=argparse.ArgumentParser()
p.add_argument('--native',type=Path,required=True)
p.add_argument('--geometry',type=Path,required=True)
a=p.parse_args()
m=read(a.native/'manifest.json')
FINAL='3495e5c6b39578d3e83ddf09054a459ce4c26457e1bcafc55b40d6ef5729dfe2'
final=m['source_sha256']==FINAL
river=m['source_sha256'] in (RIVER,FINAL)
assert m['source_sha256'] in (MASTER,RIVER,FINAL) and m['status']=='EXPORTED_CANDIDATE_NOT_GAMEPLAY_ACTIVE'
if river:assert m['review_scope']==('G1_FINAL_BEAUTY_PRESENTATION_ONLY' if final else 'G1_RIVER_PRESENTATION_ONLY')
assert sha(a.geometry)==GEOMETRY_SHA
g=read(a.geometry)
assert g['source_sha256']==MASTER and g['schema']=='tmb.tsm05.spatial_binding_source.v1'
assert len(m['compounds'])==len(g['compounds'])==13
for r in m['ground']+m['compounds']+m['parity']+[m['heightfield']]:
    assert sha(a.native/r['file'])==r['sha256'],r['file']
# One row per actual named fixture; source bounds, no synthetic XYZ.
# Distinct IDs for individual candidates, not paid BuildingState IDs.
out={'schema':'tmb.tsm05.measured_fixture_index.v1','source_sha256':m['source_sha256'],
     'geometry_sha256':GEOMETRY_SHA,'source_artifact':17818700996,
     'status':'MEASURED_FIXTURES_NOT_CANONICAL_CAPACITY','sites':{},
     'holds':g['holds']}
counts=Counter()
for site in m['compounds']:
    key=site['key'];record=g['compounds'][key]
    assert record['lock_sha256']==site['source_sha256'],key
    delta_z=0.0
    if river:
        old=record['site_matrix'];new=m['locked_site_matrices'][key]
        assert len(old)==len(new)==4
        assert all(abs(old[i][j]-new[i][j])<1e-6 for i in range(4) for j in range(4) if (i,j)!=(2,3)),key
        assert abs(new[2][3])<1e-6 and site['xyz']==[new[0][3],-new[1][3],new[2][3]],key
        delta_z=new[2][3]-old[2][3]
    rows=[]
    for o in record['source_objects']:
        if not o['roles']:continue
        b=o['bounds'];lo=b['min'];hi=b['max']
        assert finite(lo+hi+o['source_origin']) and all(x<=y for x,y in zip(lo,hi)),o['object']
        origin=list(o['source_origin']);matrix=[list(r) for r in o['source_matrix']]
        if river:
            lo=list(lo);hi=list(hi);lo[2]+=delta_z;hi[2]+=delta_z
            origin[2]+=delta_z;matrix[2][3]+=delta_z
            b={'min':lo,'max':hi}
        center=[(x+y)*.5 for x,y in zip(lo,hi)]
        rows.append({'id':key+'/'+o['object'],'object':o['object'],'roles':o['roles'],
                     'bounds':b,'center_xyz':center,'source_origin':origin,
                     'source_matrix':matrix})
        counts.update(o['roles'])
    assert len(rows)==record['named_fixtures'],key
    # Keep actual house and porch as separate source features. No allocation
    # until independent alpha layers and paid placement IDs are available.
    houses=[r['id'] for r in rows if 'housing_fixture' in r['roles']]
    out['sites'][key]={'lock_sha256':record['lock_sha256'],'site_xyz':site['xyz'],
                       'footprint':site['footprint'],'boundary_xy':site['south_boundary'],
                       'fixtures':rows,'housing_candidates':houses,'visual_z_delta':delta_z}
if river:
    out['status']='MEASURED_FIXTURES_TRANSLATED_Z_NOT_CANONICAL_CAPACITY'
    out['holds']=list(g['holds'])+list(m['hold'])
    out['transform_proof']='13 identical source hashes and matrices except site Z; translation of measured original XYZ only'
out['role_counts']=dict(counts)
out['fixture_count']=sum(len(s['fixtures']) for s in out['sites'].values())
assert out['fixture_count']==231
assert len(out['sites']['residence']['housing_candidates'])==6
target=a.native/'measured_fixture_index.json'
target.write_text(json.dumps(out,ensure_ascii=False,separators=(',',':'))+'\n')
print('TSM05_MEASURED_FIXTURES',out['fixture_count'],dict(counts),'SHA256',sha(target),flush=True)
