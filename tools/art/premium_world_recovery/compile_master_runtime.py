#!/usr/bin/env python3
"""Compile the recovered master source into footprint-bound MAP01 texture assets.
No original source mutation, Save or gameplay edits, and no network access.
"""
import argparse, hashlib, io, json, math, zipfile, shutil
from pathlib import Path
import numpy as np
import cv2
from PIL import Image, ImageDraw, ImageFont

EXPECTED='c90256dc9b629f90cbfce01087662dbc52f06c5c66bbcfaa9f52fb2edebcb7cf'
SOURCE_SHA='6bc0d76c82c37318ea5ad0a3fe12172ad3fc5ee6'
# Actual footprints from SectResidenceSiteV1 and visual_anchor. Gate has no
# solid footprint; retain its open passage with a conservative visual span.
SITES={'main_hall':(7,5,0,0),'warehouse':(3,2,0,0),'forge':(3,3,0,0),
       'residence':(3,3,1,1),'cultivation':(2,2,-.5,-.5),
       'ren_than_duong':(2,2,-.5,-.5),'medicine':(2,2,-.5,-.5),
       'alchemy_hall':(3,3,0,0),'mine':(3,3,0,0),'linh_forest':(2,2,-.5,-.5),
       'spirit_field':(2,2,-.5,-.5),'guidance':(2,2,-.5,-.5),'gate':(2,5,0,0)}
SCALE=2; Z=math.sqrt(2*(25**2-13**2)); D=26/Z
sha=lambda b:hashlib.sha256(b).hexdigest()
def project(p):
    x,y,z=p;return np.array((25*(x-y),13*(x+y)-Z*z))*SCALE

def rotate(p,r):
    x,y,z=p;return np.array([(x,y,z),(-y,x,z),(-x,-y,z),(y,-x,z)][r%4],float)

def corners(bounds,r):
    lo,hi=bounds;return np.array([rotate((x,y,z),r) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])])

def compact_layout(kind,w,h):
    """Use the original World T4 module kit to fit small live plots.
    This adapts composition, not gameplay. All pieces retain their true source
    geometry, rotation and depth; ground is added separately at live scale.
    """
    rows=[]
    def add(k,x,y,s=1.,r=0,z=0): rows.append((k,np.array([x,y,z],float),r,s,'compact_master'))
    def canopy(k,length,atx,aty,s,closed=False):
        add(k,atx-length*s/2,aty,s)
        for x in [-length/2+.23,length/2-.23]:
            for y in [-.60,.60]: add('column',atx+x*s,aty+y*s,s)
        if closed:
            for x in range(int(length//2)): add('wall_2m',atx-length*s/2+2*x*s,aty-.60*s,s)
        for x in range(int(length//2)):
            for y in [-.60,.60]:add('beam_2m',atx-length*s/2+2*x*s,aty+y*s,s)
    def pavilion(k,x,y,s):
        add(k,x,y,s)
        for dx in [-1,1]:
            for dy in [-1,1]: add('column',x+dx*s,y+dy*s,s)
    if kind=='forge':
        canopy('roof_4m',4,0,-.62,.59,True)
        add('furnace',-.90,.48,.86);add('anvil',.12,.55,.92);add('bench_bellows',.95,.50,.72)
        add('ore_crate',-.80,1.06,.76);add('weapon_rack',1.00,-.03,.72)
    elif kind=='warehouse':
        canopy('roof_4m',4,0,-.32,.60,True);add('shelf',-.82,-.20,.66);add('shelf',.75,-.20,.66)
        add('ore_crate',-.80,.59,.72);add('ore_crate',.02,.59,.72);add('handcart',.86,.55,.64)
    elif kind=='residence':
        canopy('roof_4m',4,0,-.53,.62,True);add('seat',-.73,.55,.85);add('seat',.75,.55,.85)
        add('water_bowl',0,.58,.83);add('jade_lantern',-.98,.12,.65);add('jade_lantern',.98,.12,.65)
    elif kind=='cultivation':
        pavilion('roof_hip_jade',0,-.35,.46);add('meditation_mat',0,-.35,.80)
        add('meditation_mat',-.5,.55,.65);add('meditation_mat',.5,.55,.65);add('jade_lantern',.7,-.40,.55)
    elif kind=='ren_than_duong':
        add('ground_court',0,0,.60);add('training_post',-.48,-.28,.85);add('training_post',.48,-.28,.85)
        add('weapon_rack',-.45,.57,.69);add('seat',.45,.57,.66)
    elif kind=='alchemy_hall':
        canopy('roof_7m_amber',7,0,-.62,.39,True);add('dan_cauldron',0,.28,.92);add('herb_table',-.88,.28,.70)
        add('herb_planter',.88,.28,.74);add('herb_tray',-.58,.95,.80);add('ritual_censer',.58,.95,.80)
    elif kind=='mine':
        add('mine_face',-.66,-.52,.94);add('mine_face',.65,-.52,.94);add('ore_crystal',-.70,.57,.9)
        add('ore_boulder',.02,.42,.82);add('ore_crate',.85,.45,.80);add('handcart',.40,1.06,.68)
    elif kind=='linh_forest':
        add('tree_stump',-.42,.46,.80);add('log_stack',.49,.48,.76);add('handcart',.47,-.38,.62)
    elif kind=='spirit_field':
        for x in [-.48,.48]:
            for y in [-.48,.48]:add('herb_bed',x,y,.94)
        add('water_bowl',0,0,.58)
    elif kind=='guidance':
        pavilion('roof_hip_jade',0,-.24,.51);add('guidance_beacon',0,-.24,.75)
        add('notice_stand',-.55,.62,.70);add('jade_lantern',.55,.62,.68)
    else: raise ValueError(kind)
    return rows

def compile_pack(src,out,scenery):
    cv2.setNumThreads(1)
    assert sha(src.read_bytes())==EXPECTED,'wrong master source'
    z=zipfile.ZipFile(src); assert z.testzip() is None
    r=json.loads(z.read('MASTER_RECEIPT.json')); assert len(r['original_required_ids'])==53 and len(r['records'])==232
    a=json.loads(z.read('manifests/at09_original_assembly.json')); e=json.loads(z.read('manifests/evolving_layouts.json'))
    original={x['map_kind']:x for x in a['sites'] if x['map_kind'] is not None}
    assert set(original)==set(SITES)
    rec={(x['id'],x['rotation']):x for x in r['records']}; cache={}; lm={(x['asset'],x['rotation']):x for x in r['landmarks']}
    for (name,rotation),row in rec.items():
        if 'geometry_bounds' not in row: row['geometry_bounds']=rec[row['host'],rotation]['geometry_bounds']
    root=out/'godot/art/map01/master';root.mkdir(parents=True,exist_ok=True)
    manifest={'schema':'tmb.map01.master.runtime.v1','master_sha256':EXPECTED,'source_head':SOURCE_SHA,'pixel_scale':2,'projection':[50,26],'sites':{},'decor':{},'materials':{},'limits':['Compact source-module composition, not the original expanded World T4 layout.','A/B are independently reassembled from real module directions. The best current source style is fixed for all levels; no new upgrade rule.','No original preview workers, routes, stock, or production quantities imported.','Gate and medicine use corrected original landmark source; no per-pixel depth available for these two.','Offline source-art fit only; native actor occlusion, click targets, Save and Web acceptance remain required.']}
    def read_module(k,rot):
        key=(k,rot)
        if key not in cache:
            row=rec[key];raw=z.read(row['sprite']);db=z.read(row['depth']);assert sha(raw)==row['sprite_sha256'] and sha(db)==row['depth_sha256']
            im=Image.open(io.BytesIO(raw)).convert('RGBA');dep=np.load(io.BytesIO(db),allow_pickle=False)['depth'];assert dep.shape==(im.height,im.width)
            cache[key]=(im,dep,np.array(row['anchor_2x'],float))
        return cache[key]
    # Four exact, independently authored Blender landscapes. Exclude all 19
    # inherited AT02 billboards from public runtime, including forest composites.
    scenery_ids={'bamboo':(15930284025,'bamboo_court'),'pond':(15930284025,'moon_lotus_pond'),'rock_cluster':(15929948063,'cloud_rockery'),'peach':(15929948063,'peach_blossom_grove')}
    scenery_sha={15930284025:'48b588090340286fca2865b94c641b6f7505b0323301979f05ef59e03bee3284',15929948063:'d53a007a9ee008e81c92bcda53ee624fe2795a7337bcbc187dd49d7a3a124ac3'}
    scenery_archives={}
    for aid,digest in scenery_sha.items():
        path=scenery/f'github-actions-artifact-{aid}.zip';assert sha(path.read_bytes())==digest
        arc=zipfile.ZipFile(path);assert arc.testzip() is None
        scenery_archives[aid]=(arc,json.loads(arc.read('manifest.json')))
    def read_original_decor(k,rot=0):
        aid,asset=scenery_ids[k];arc,doc=scenery_archives[aid]
        rr=next(x for x in doc['records'] if x['asset']==asset and x['rotation']==rot)
        assert rr['original_geometry'] and sha(arc.read(rr['sprite']))==rr['sha256']
        return Image.open(io.BytesIO(arc.read(rr['sprite']))).convert('RGBA'),rr,arc.read(rr['sprite']),aid
    def read_decor(k):return read_original_decor(k)[0]
    def save(im,name,anchor,extra=None):
        path=root/name;im.save(path,optimize=True)
        data={'file':name,'size':[im.width,im.height],'anchor':[round(float(v),6) for v in anchor],'sha256':sha(path.read_bytes())}
        if extra:data.update(extra)
        return data
    def compose(kind,rot):
        w,h,cx,cy=SITES[kind]; spec=original[kind]; group=[]; source_t4=next(x for x in e if x['id']==spec['id'] and x['tier']==4)
        if kind in ('gate','medicine'):
            ident='celestial_gate' if kind=='gate' else 'herbal_gallery'; sr=lm[(ident,(rot+1)%4 if kind=='gate' else rot)];b=z.read(sr['path']);assert sha(b)==sr['sha256'];im=Image.open(io.BytesIO(b)).convert('RGBA')
            lo=np.array(sr['bounds_min']);hi=np.array(sr['bounds_max']); s=min((w-.12)/(hi[0]-lo[0]),(h-.12)/(hi[1]-lo[1]),1.)
            new=tuple(max(1,round(v*s)) for v in im.size);im=im.resize(new,Image.Resampling.LANCZOS);anchor=np.array(sr['anchor_2x'])*s-project((cx,cy,0))
            return save(im,f'{kind}_{rot}.png',anchor,{'footprint':[w,h],'center_offset':[cx,cy],'source':'corrected_original_landmark','source_asset':sr['path'],'source_sha256':sr['sha256'],'fit_scale':s})
        # Keep the functional base core. Never shrink an entire large T4 site
        # cache into a footprint. Only include new T4 components wholly inside
        # the original core; exterior expansion is not actual game capacity.
        for item in spec['instances']:
            group.append((item['module'],np.array(item['origin'],float),int(item['rotation']),1.0,'core'))
        core=np.array(source_t4['core_offset']);cw,ch=spec['plot']
        additions=0
        for item in source_t4['new_instances']:
            k=item['module'];p=np.array(item['origin'],float);p[:2]-=core;ro=int(item['rotation']);s=float(item.get('scale',1.0))
            bb=corners(rec[k,ro]['geometry_bounds'],ro)*s+p
            if k in ('paving','earth_tile','quarry_tile','grove_base') or np.any(bb[:,:2].min(0)<0) or np.any(bb[:,:2].max(0)>[cw,ch]):continue
            # Don't add duplicate objects into the same core work point.
            if any(np.linalg.norm(p[:2]-q[:2])<.75 for _,q,_,_,_ in group):continue
            group.append((k,p,ro,s,'t4_core_contained')); additions+=1
        compact=kind!='main_hall'
        if compact:
            group=compact_layout(kind,w,h);additions=0
        # Rotate the actual component positions and direction-specific sprites.
        transformed=[];all_bounds=[]
        for k,p,ro,s,origin in group:
            p=rotate(p,rot);rr=(ro+rot)%4;bb=corners(rec[k,rr]['geometry_bounds'],rr)*s+p
            transformed.append((k,p,rr,s,origin));all_bounds.append(bb)
        b=np.concatenate(all_bounds);lo=b.min(0);hi=b.max(0)
        fit=min((w-.10)/(hi[0]-lo[0]),(h-.10)/(hi[1]-lo[1]),1.0);center=(lo+hi)/2;center[2]=0
        shift=np.array([cx,cy,0])-fit*center
        mapped=b*fit+shift
        assert np.all(mapped[:,:2].min(0)>=[cx-w/2-1e-6,cy-h/2-1e-6]) and np.all(mapped[:,:2].max(0)<=[cx+w/2+1e-6,cy+h/2+1e-6])
        layers=[];items=[]
        if compact:
            floor='earth_tile' if kind in ('linh_forest','spirit_field') else ('quarry_tile' if kind=='mine' else 'paving')
            # At the live cell scale. Floor origin uses tile edges, not centers.
            for ix in range(w):
                for iy in range(h):
                    p=np.array([cx-w/2+ix,cy-h/2+iy,0.]);im,dep,pivot=read_module(floor,0);raw=np.array(im);dd=dep+p[0]+p[1];layers.append((raw,dd,np.rint(project(p)-pivot).astype(int)))
        for k,p,rr,s,origin in transformed:
            im,dep,pivot=read_module(k,rr);s*=fit;p=p*fit+shift
            size=tuple(max(1,round(v*s)) for v in im.size);raw=np.array(im.resize(size,Image.Resampling.LANCZOS));dd=cv2.resize(dep,size,interpolation=cv2.INTER_NEAREST)*s+p[0]+p[1]+D*p[2]
            # Recover only antialias edges with neighbouring valid depth.
            for _ in range(2):
                mx=cv2.dilate(dd,np.ones((3,3),np.uint8));mask=(raw[:,:,3]>=8)&(dd<-1e6)&(mx>-1e6);dd[mask]=mx[mask]
            dd[raw[:,:,3]<8]=-1e10
            left=np.rint(project(p)-pivot*s).astype(int);layers.append((raw,dd,left))
            items.append({'id':k,'rotation':rr,'source':origin,'origin':[round(float(v),6) for v in p],'scale':round(s,6)})
        # Reuse real original Blender bamboo, actual four camera orientations.
        # The complete 2x2 lot is not enlarged. Existing logging props remain.
        if kind=='linh_forest':
            im,rr,_,aid=read_original_decor('bamboo',rot)
            lo2=np.array(rr['bounds_min']);hi2=np.array(rr['bounds_max']);
            factor=min(1.28/(hi2[0]-lo2[0]),1.05/(hi2[1]-lo2[1]))
            # Place the smaller grove behind the existing stump/log work area.
            grove_center=np.array([cx,cy,0])+rotate((0,-.35,0),rot)
            local_center=(lo2+hi2)/2;local_center[2]=0
            pp=grove_center-factor*local_center
            nw,nh=(max(1,round(im.width*factor)),max(1,round(im.height*factor)))
            raw=np.array(im.resize((nw,nh),Image.Resampling.LANCZOS));pivot=np.array(rr['anchor_2x'])*factor
            dd=np.broadcast_to(D*np.maximum(0,(pivot[1]-np.arange(nh)[:,None])/SCALE/Z),raw.shape[:2]).copy()+pp[0]+pp[1]
            dd[raw[:,:,3]<8]=-1e10;layers.append((raw,dd,np.rint(project(pp)-pivot).astype(int)))
            items.append({'id':'bamboo_court','rotation':rot,'source':'original_blender_scenery','artifact_id':aid,'sha256':rr['sha256'],'origin':pp.tolist(),'scale':factor})
        assert kind!='main_hall' or not spec.get('billboards')
        mins=np.min([p for _,_,p in layers],0)-2;maxs=np.max([p+[im.shape[1],im.shape[0]] for im,_,p in layers],0)+2;W,H=(maxs-mins).tolist();assert W<=900 and H<=900
        canvas=np.zeros((H,W,4),np.float32);dep=np.full((H,W),-1e10,np.float32)
        for im,dd,p in layers:
            x,y=p-mins;hh,ww=im.shape[:2];v=dep[y:y+hh,x:x+ww];mask=(im[:,:,3]>=8)&(dd>-1e6)&(dd>=v-.02);aa=im[:,:,3:4].astype(np.float32)/255*mask[:,:,None];dst=canvas[y:y+hh,x:x+ww];dst[:,:,:3]=im[:,:,:3]*aa+dst[:,:,:3]*(1-aa);dst[:,:,3:4]=aa+dst[:,:,3:4]*(1-aa);v[mask]=np.maximum(v[mask],dd[mask])
        alpha=canvas[:,:,3:4];rgb=np.divide(canvas[:,:,:3],alpha,out=np.zeros_like(canvas[:,:,:3]),where=alpha>0);rgba=np.concatenate([rgb,alpha*255],2).clip(0,255).astype(np.uint8)
        assert np.any(rgba[:,:,3]>=128); assert np.all(dep[rgba[:,:,3]>=128]>-1e6)
        im=Image.fromarray(rgba,'RGBA');im_name=f'{kind}_{rot}.png';row=save(im,im_name,-mins,{'footprint':[w,h],'center_offset':[cx,cy],'source':'master_module_composite','compact_reassembly':compact,'fit_scale':fit,'modules':len(group),'t4_core_additions':additions,'source_bounds':b.min(0).tolist()+b.max(0).tolist(),'actual_bounds':mapped.min(0).tolist()+mapped.max(0).tolist(),'instances':items});return row
    for kind in SITES:
        manifest['sites'][kind]={'A':compose(kind,0),'B':compose(kind,1)}
    for name in scenery_ids:
        im,rr,raw,aid=read_original_decor(name)
        filename=f'decor_{name}.png';(root/filename).write_bytes(raw)
        manifest['decor'][name]={'file':filename,'size':list(im.size),'anchor':rr['anchor_2x'],'sha256':rr['sha256'],'source':'original_blender_world_factory','artifact_id':aid,'source_asset':rr['asset'],'source_rotation':0}
    manifest['rights_scope']='Runtime only: no inherited AT02 billboard, terrain photo, preview characters or source archive. Original project geometry and CC BY/CC0-derived props; four original Blender landscapes. See CREDITS.txt.'
    # Exact source paving core, alpha diamond, cropped to projected cell bounds.
    im,_,pivot=read_module('paving',0);cc=pivot+project((.5,.5,0));rect=tuple(round(x) for x in [cc[0]-50,cc[1]-26,cc[0]+50,cc[1]+26]);tile=im.crop(rect);manifest['materials']['paving']=save(tile,'paving.png',(50,26),{'source':'master_paving_crop'})
    # World T4 palette and continuous deterministic noise; seamless periodic
    # grayscale texture, color is applied by runtime world-coordinate mesh.
    yy,xx=np.mgrid[0:256,0:256];n=1+.032*np.sin(2*np.pi*(xx+2*yy)/256)+.018*np.cos(2*np.pi*(3*xx-yy)/256)+.008*np.sin(2*np.pi*(11*xx+7*yy)/256);g=np.rint(np.clip(236*n,0,255)).astype(np.uint8);im=Image.fromarray(np.stack([g,g,g,np.full_like(g,255)],2),'RGBA');manifest['materials']['meadow']=save(im,'meadow.png',(128,128),{'source':'world_t4_palette_periodic_material'})
    (root/'CREDITS.txt').write_bytes(z.read('CREDITS_inherited.txt')+b'\nRuntime scope: no inherited AT02 landscape billboards, preview characters or third-party terrain images are included. Original project procedural geometry and palettes from the AT09 Modular Catalogue; original Blender scripted landmark and scenery models from commits 3235d1c1 and 0452a464 (tools/art/grand_original_architecture/create_original.py and tools/art/original_world_factory/factory.py). Four original landscape images are byte-identical to the verified Factory Actions artifacts 15930284025 and 15929948063. The two forest sprites recompose the original Blender bamboo and credited project logging modules.\n')
    (root/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2))
    # Offline catalogue at true runtime scale, no game screen or mock actors.
    sheet=Image.new('RGB',(1200,1350),'#e6e8de');draw=ImageDraw.Draw(sheet);font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',18);title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',23);draw.text((24,16),'MAP01 V4 | MASTER compact source atlas',font=title,fill='#213b31');draw.text((24,48),'Source reassembly, actual footprint dimensions, A/B views | not Godot runtime',font=font,fill='#526158')
    for i,(kind,views) in enumerate(manifest['sites'].items()):
        x=20+(i%3)*393;y=85+(i//3)*249;draw.rounded_rectangle((x,y,x+379,y+233),radius=9,fill='#cdd8c6');draw.text((x+10,y+7),kind+'  '+str(SITES[kind][:2]),font=font,fill='#213b31')
        for j,k in enumerate(['A','B']):
            row=views[k];im=Image.open(root/row['file']);im=im.resize((max(1,round(im.width/2)),max(1,round(im.height/2))),Image.Resampling.LANCZOS);im.thumbnail((179,176));sheet.paste(im,(x+8+j*189+(179-im.width)//2,y+37+(176-im.height)//2),im);draw.text((x+12+j*189,y+211),k,font=font,fill='#43554a')
    sheet.save(out/'TMB_MAP01_V4_compact_atlas.jpg',quality=94,subsampling=0)
    print('COMPILER PASS',len(manifest['sites']), 'sites',sum(len(v) for v in manifest['sites'].values()),'views',len(manifest['decor']),'decor',len(manifest['materials']),'materials',flush=True)
    print('PACK',root,flush=True)

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--master',type=Path,required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--scenery',type=Path,required=True);args=p.parse_args();compile_pack(args.master,args.out,args.scenery)
