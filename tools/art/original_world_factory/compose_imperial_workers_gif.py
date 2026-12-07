#!/usr/bin/env python3
"""Reproducible 2.5D animation proof: real Blender backgrounds, original atlas cels.
No synthesized limb frames, no translation for idle/work, no runtime claims.
"""
import argparse,hashlib,json,math
from collections import Counter
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
ap=argparse.ArgumentParser();ap.add_argument('--packet',type=Path,required=True);ap.add_argument('--out',type=Path,required=True);a=ap.parse_args()
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
scene=json.loads((a.out/'active_scene_receipt.json').read_text());assert scene['rendered']
clips=json.loads((a.packet/'active_clips.json').read_text())['roles']
FRAMES=100;MS=80;CYCLE=FRAMES*MS
def timed(items,durations,t):
    assert len(items)==len(durations) and items
    t=t%sum(durations)
    for item,d in zip(items,durations):
        if t<d:return item
        t-=d
    raise AssertionError('timing')
def lerp_path(points,t):
    f=max(0,min(1,t))*(len(points)-1);i=min(int(f),len(points)-2);u=f-i
    return [(1-u)*x+u*y for x,y in zip(points[i],points[i+1])]
def state(p,t,idx):
    c=clips[p['profession']];t=(t+idx*720)%CYCLE;root=p['screen_root'];route=p.get('route')
    if route:
        # Short cyclic work/haul proof. Shift root only with original moving
        # cels. Phase offsets keep workers from moving in lockstep.
        points=p['screen_route'];wd=route['walk_direction'];cd=route['carry_direction']
        if t<1600:
            return lerp_path(points,1-t/1600),timed(c['walk'][wd],c['walk_ms'],t),'walk'
        if t<4800 and c['work']:
            return root,timed(c['work'],c['work_ms'],t-1600),'work'
        if t<4800:
            # No fictitious logistics work clip. Brief actual idle at loading end.
            return root,c['idle'][cd],'idle'
        if t<6400:
            return lerp_path(points,(t-4800)/1600),timed(c['carry'][cd],c['walk_ms'],t-4800),'carry'
        return points[-1],c['idle'][wd],'idle'
    if c['work']:return root,timed(c['work'],c['work_ms'],t),'work'
    return root,c['idle'][0],'idle'
cache={}
def image_for(q,size):
    k=(q['file'],size)
    if k not in cache:
        p=a.packet/q['file'];assert sha(p)==q['sha256'];im=Image.open(p).convert('RGBA')
        cache[k]=im.resize((size,size),Image.Resampling.LANCZOS)
    return cache[k]
result={'status':'PARTIAL_ACTIVE_PROOF','source_scene':scene['base_blend_sha256'],'frames':FRAMES,'duration_ms':MS,'views':{},'limits':scene['limits']+['Missing walks remain fixed-root work; representative logistics only. No completion claim for all eight movement cycles.']}
for name,v in scene['views'].items():
    bgpath=a.out/v['background'];assert sha(bgpath)==v['sha256']
    base=Image.open(bgpath).convert('RGBA');target=1600 if name=='FULL' else 1100
    factor=target/base.width;base=base.resize((target,round(base.height*factor)),Image.Resampling.LANCZOS)
    # Stable palette from actual background plus authored sprite colors.
    swatch=Image.new('RGB',(512,640));swatch.paste(base.convert('RGB').resize((512,300)),(0,0))
    for i,(role,c) in enumerate(clips.items()):
        q=c['work'][0] if c['work'] else c['idle'][0];im=image_for(q,120);swatch.paste(im,(i%4*128,310+i//4*128),im)
    palette=swatch.quantize(colors=256,method=Image.Quantize.MEDIANCUT)
    frames=[];activity={p['id']:{'modes':set(),'roots':set(),'cels':set()} for p in v['actors']}
    for f in range(FRAMES):
        canvas=base.copy();draws=[]
        for idx,p in enumerate(v['actors']):
            root,q,mode=state(p,f*MS,idx);c=clips[p['profession']]
            x,y,depth=root;size=max(1,round(p['canvas_px']*factor*c['body_scale']))
            # Same neutral-derived factor and source foot pivot across every
            # frame. Work/carry props do not change body scale.
            draws.append((depth,p,x*factor,y*factor,size,q,mode))
            act=activity[p['id']];act['modes'].add(mode);act['roots'].add((round(x,3),round(y,3)));act['cels'].add(q['sha256'])
        for depth,p,x,y,size,q,mode in sorted(draws,key=lambda d:-d[0]):
            r=max(1,round(size*.19));h=max(1,round(size*.065))
            shadow=Image.new('RGBA',(4*r+1,4*h+1),(0,0,0,0));d=ImageDraw.Draw(shadow)
            d.ellipse((r,h,3*r,3*h),fill=(10,15,12,80));shadow=shadow.filter(ImageFilter.GaussianBlur(max(.7,h*.35)))
            canvas.alpha_composite(shadow,(round(x-2*r),round(y-2*h)))
            im=image_for(q,size);canvas.alpha_composite(im,(round(x-size*.5),round(y-size*236/256)))
        if f==0:canvas.convert('RGB').save(a.out/f'ACTIVE_{name}.png')
        frames.append(canvas.convert('RGB').quantize(palette=palette,dither=Image.Dither.NONE))
    proof={}
    for p in v['actors']:
        act=activity[p['id']]
        if not p.get('route'):assert len(act['roots'])==1
        if p.get('route'):assert {'walk','carry'}<=act['modes'] and len(act['roots'])>2
        if clips[p['profession']]['work']:assert 'work' in act['modes'] and len(act['cels'])>1
        proof[p['id']]={'modes':sorted(act['modes']),'root_samples':len(act['roots']),'unique_source_cels':len(act['cels'])}
    gif=a.out/f'ACTIVE_{name}.gif';frames[0].save(gif,save_all=True,append_images=frames[1:],duration=MS,loop=0,optimize=False,disposal=1)
    im=Image.open(gif);assert im.n_frames>1
    result['views'][name]={'gif':gif.name,'sha256':sha(gif),'png_sha256':sha(a.out/f'ACTIVE_{name}.png'),'size':list(im.size),'encoded_frames':im.n_frames,'actor_proof':proof}
    print('ACTIVE_GIF',name,im.n_frames,len(proof),flush=True)
    (a.out/'active_animation_receipt.json').write_text(json.dumps(result,indent=2))
assert len(result['views'])==6
print('IMPERIAL_ACTIVE_GIF_COMPLETE',flush=True)
