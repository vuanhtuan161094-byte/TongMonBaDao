#!/usr/bin/env python3
"""Private, offline JX2 R1/R2 validation and staging. No game-state mapping."""
import argparse, hashlib, json, math, zipfile
from pathlib import Path
from PIL import Image
from io import BytesIO

PIN = {1: '870e3252c8495fb1c0bfbdb98a6aaee1c60cf3e25001def676626b66c6e23635', 2: '44b40980c83824553cb0d3a4a1c26dba18967d6a4fee1feaae2fb8e062c1bcd7'}
def sha(data): return hashlib.sha256(data).hexdigest()
def file_sha(path):
    with path.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def require(ok, message):
    if not ok: raise ValueError(message)
def identity(version, row):
    # Never collapse baked outfit/weapon combinations into game equipment IDs.
    return f"R{version}/{row['atlas']}"
def audit(version, path):
    require(file_sha(path)==PIN[version], f'R{version} archive hash')
    prefix=f'JX2_HD_NATIVE_R{version}/'
    rows={}
    with zipfile.ZipFile(path) as z:
        require(z.testzip() is None, f'R{version} CRC')
        for row in json.loads(z.read(prefix+'manifest.json'))['clips']:
            k=identity(version,row)
            require(k not in rows and row['atlas'].startswith('atlas/'),k)
            data=z.read(prefix+row['atlas'])
            require(sha(data)==row['sha256'],k+' sha')
            with Image.open(BytesIO(data)) as im:
                size=list(im.size); im.verify()
            require(size==row['physical_atlas_size'] and max(size)<=4096,k+' size')
            require(row['pixel_density']==2 and row['logical_tile']==[384,320] and row['logical_pivot']==[192,235],k+' contract')
            t=row['logical_trim_origin']; e=row['logical_trim_size']; p=row['logical_pivot']
            require(all(math.isfinite(x) for x in t+e+p) and all(t[i]>=0 and e[i]>0 and t[i]+e[i]<=row['logical_tile'][i] for i in (0,1)),k+' trim')
            require(row['physical_trim_origin']==[x*2 for x in t] and row['physical_pivot']==[x*2 for x in p],k+' anchor')
            require(len(row['physical_frame_rects'])==row['frames'] and row['frames']>0 and math.isfinite(row['interval_raw']) and row['interval_raw']>0,k+' clock')
            for x,y,w,h in row['physical_frame_rects']:
                require(all(isinstance(v,int) for v in (x,y,w,h)) and x>=0 and y>=0 and w==2*e[0] and h==2*e[1] and x+w<=size[0] and y+h<=size[1],k+' region')
            rows[k]={'row':row,'zip_entry':prefix+row['atlas'],'encoded_bytes':len(data),'rgba_bytes':size[0]*size[1]*4}
    return rows

def stage(paths, output, keys, baseline=None):
    require(not output.exists(), 'Output must be a new private directory')
    rows={}
    for version,path in paths.items(): rows.update(audit(version,path))
    require(len(rows)==423 and sum(x['row']['frames'] for x in rows.values())==9780,'coverage')
    require(len(keys)==len(set(keys)) and all(k in rows for k in keys),'unknown or duplicate explicit key')
    output.mkdir(parents=True)
    pages=output/'pages'; pages.mkdir()
    selected={}
    for key in keys:
        item=rows[key]; row=item['row'].copy(); version=int(key[1]); filename=row['sha256']+'.bin'
        with zipfile.ZipFile(paths[version]) as z: data=z.read(item['zip_entry'])
        target=pages/filename
        if not target.exists(): target.write_bytes(data)
        require(file_sha(target)==row['sha256'],key+' staged hash')
        selected[key]={'row':row,'file':'pages/'+filename,'rgba_bytes':item['rgba_bytes'],'encoded_bytes':item['encoded_bytes']}
    # R1 stores the exact pre-HD Practical page hash. Do not substitute a
    # downsampled HD page for the original or invent an R2 comparison.
    if baseline:
        with zipfile.ZipFile(baseline) as z:
            original=json.loads(z.read('jx2_practical/manifest.json'))
            require(original['tile']==[384,320] and original['pivot']==[192,235] and original['cols']==8,'baseline geometry')
            source={r['atlas']:r for r in original['clips']}
            for key,item in selected.items():
                if not key.startswith('R1/'): continue
                row=item['row']; name=row['atlas_original']; old=source[name]
                require(all(old[k]==row[k] for k in ('family','weapon_id','action','source_sha256','frames','interval_raw','source_clip')),'baseline identity '+key)
                data=z.read('jx2_practical/atlas/'+name)
                require(sha(data)==old['sha256']==row['baseline_sha256'],'baseline hash '+key)
                with Image.open(BytesIO(data)) as im: size=list(im.size); im.verify()
                rects=[[i%8*384,i//8*320,384,320] for i in range(row['frames'])]
                require(all(x+w<=size[0] and y+h<=size[1] for x,y,w,h in rects),'baseline rect '+key)
                target=pages/(old['sha256']+'.bin'); target.write_bytes(data)
                item['baseline']={'file':'pages/'+target.name,'sha256':old['sha256'],'size':size,'rects':rects,'rgba_bytes':size[0]*size[1]*4,'encoded_bytes':len(data)}
    index={'schema':'jx2-hd-private-v1','scope':'single baked yaw, candidate only; exact source keys, not canonical equipment IDs','entries':selected}
    (output/'catalog.json').write_text(json.dumps(index,ensure_ascii=False,indent=2),encoding='utf-8')
    report={'archives':{str(v):{'sha256':PIN[v],'clips':sum(k.startswith(f'R{v}/') for k in rows),'frames':sum(x['row']['frames'] for k,x in rows.items() if k.startswith(f'R{v}/'))} for v in paths},'validated_clips':len(rows),'validated_frames':sum(x['row']['frames'] for x in rows.values()),'total_rgba_bytes':sum(x['rgba_bytes'] for x in rows.values()),'selected_clips':len(selected),'exact_r1_baseline_pairs':sum('baseline' in x for x in selected.values()),'selected_encoded_bytes':sum(p.stat().st_size for p in pages.iterdir()),'largest_selected_rgba_bytes':max((x['rgba_bytes'] for x in selected.values()),default=0),'status':'ARCHIVE_AND_STAGE_PASS_NOT_ENGINE'}
    (output/'stage_receipt.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(json.dumps(report,indent=2))

if __name__=='__main__':
    parser=argparse.ArgumentParser(__doc__); parser.add_argument('--r1',type=Path,required=True); parser.add_argument('--r2',type=Path,required=True); parser.add_argument('--out',type=Path,required=True); parser.add_argument('--key',action='append',required=True); parser.add_argument('--baseline',type=Path); a=parser.parse_args(); stage({1:a.r1,2:a.r2},a.out,a.key,a.baseline)
