#!/usr/bin/env python3
"""Studio V2 offline source-first 2D candidate. No runtime bindings or receipts."""
import argparse, hashlib, json, math, subprocess, shutil
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W,H,FPS,N=1280,720,24,63
SHA='23a5906585fdc973b35c740c4a1aa2feb339ebdb19ce871cf2d131885024ff35'
ID='tmb.skill.sword.ngu_kiem.ultimate.human'
CAST=np.array([370.,465.]); TARGET=np.array([820.,475.]); CENTER=CAST+[0,-68]
R=Image.Resampling

def clamp(x):return max(0.,min(1.,x))
def ease(t,a,b):
    x=clamp((t-a)/(b-a));return x*x*(3-2*x)
def bez(a,b,c,d,u):return (1-u)**3*a+3*(1-u)**2*u*b+3*(1-u)*u*u*c+u**3*d
def unit(v):return v/max(np.linalg.norm(v),1e-8)
def angle(v):return -math.degrees(math.atan2(float(v[0]),float(-v[1])))
def blank():return Image.new('RGBA',(W,H))
def stamp(dst,img,xy,scale=1.,rot=0.,opacity=1.,pivot=None):
    if opacity<=.001 or scale<=0:return
    sz=tuple(max(1,round(v*scale)) for v in img.size)
    q=img.resize(sz,R.LANCZOS)
    if rot:q=q.rotate(rot,R.BICUBIC,expand=True)
    if opacity<.999:q.putalpha(q.getchannel('A').point(lambda a:round(a*opacity)))
    if pivot is None or rot:pivot=(q.width/2,q.height/2)
    else:pivot=(pivot[0]*scale,pivot[1]*scale)
    dst.alpha_composite(q,(round(xy[0]-pivot[0]),round(xy[1]-pivot[1])))
def enhance(im,power=1.28):
    a=np.array(im.convert('RGBA'));x=a[:,:,3].astype(float)/255
    a[:,:,3]=np.rint((1-(1-x)**power)*255).astype('uint8');a[a[:,:,3]==0]=0
    return Image.fromarray(a,'RGBA')
def spectral(im):
    im=enhance(im,2.10);im=im.resize((round(im.width*1.25),im.height),R.BICUBIC);pad=Image.new('RGBA',(im.width+12,im.height+12));pad.alpha_composite(im,(6,6))
    glow=Image.new('RGBA',pad.size,(19,102,208,0));glow.putalpha(pad.getchannel('A').filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.6)).point(lambda a:round(a*.57)))
    return Image.alpha_composite(glow,pad)

def ring(i):
    a=2*math.pi*i/8-math.pi/2
    return np.array([105*math.cos(a),61*math.sin(a)])
def form(i,t):
    a=2*math.pi*i/8-math.pi/2+.16*ease(t,.45,1.02)
    return CENTER+np.array([105*math.cos(a),61*math.sin(a)])
def lane(i,u):
    if i==8:
        a=CENTER.copy();return bez(a,a+[130,-53],TARGET+[-130,-92],TARGET+[0,-38],u)
    a=form(i,1.1);v=ring(i);d=TARGET+[v[0]*.56,-50+v[1]*.70]
    b=a+np.array([150,-50]);c=d+np.array([-115,-47]);return bez(a,b,c,d,u)
def progress(t,i):
    delay=0 if i==8 else .013*(i%4)
    x=clamp((t-1.1-delay)/(.73-delay));return x*x*(2-x)
def heading(i,u):return unit(lane(i,min(1,u+.002))-lane(i,max(0,u-.002)))

def trail(dst,points,texture,width,opacity):
    """2D distance-field material reference: source-derived texture, body and hot core."""
    if opacity<.002 or np.linalg.norm(points[-1]-points[0])<1:return
    margin=round(width*3+3);lo=np.maximum(0,np.floor(points.min(axis=0)-margin).astype(int));hi=np.minimum([W,H],np.ceil(points.max(axis=0)+margin).astype(int))
    if np.any(hi<=lo):return
    yy,xx=np.mgrid[lo[1]:hi[1],lo[0]:hi[0]].astype('float32');best=np.full(xx.shape,1e10,dtype='float32');param=np.zeros_like(best)
    for j,(a,b) in enumerate(zip(points[:-1],points[1:])):
        v=b-a;d=float(v@v)
        if d<1e-8:continue
        q=np.clip(((xx-a[0])*v[0]+(yy-a[1])*v[1])/d,0,1)
        ds=(xx-a[0]-q*v[0])**2+(yy-a[1]-q*v[1])**2;m=ds<best;best[m]=ds[m];param[m]=(j+q[m])/(len(points)-1)
    w=np.maximum(.7,width*(.20+.80*np.maximum(0,np.sin(np.pi*param))**.65));dist=np.sqrt(best)/w
    tex=texture[np.minimum(len(texture)-1,(param*(len(texture)-1)).astype(int))]
    taper=np.maximum(0,np.sin(np.pi*np.clip(param,0,1)))**.65
    body=np.exp(-2.9*dist**2);core=np.exp(-26*dist**2);halo=np.exp(-.65*dist**2)
    alpha=np.clip((.48*body+.44*core+.10*halo)*taper*tex*opacity,0,1)
    color=np.empty((*xx.shape,4),dtype=np.uint8)
    color[:,:,:3]=np.clip(np.array([21.,112.,213.])+core[:,:,None]*np.array([205.,135.,42.]),0,255).astype('uint8')
    color[:,:,3]=np.rint(alpha*255).astype('uint8');color[color[:,:,3]==0]=0
    dst.alpha_composite(Image.fromarray(color,'RGBA'),tuple(lo))

def composite(dst,src):dst.alpha_composite(src)
def render(source,out):
    data=source.read_bytes();assert hashlib.sha256(data).hexdigest()==SHA,'Source hash mismatch'
    atlas=Image.open(source).convert('RGBA');assert atlas.size==(2048,3072)
    for n in ['rgba','materials','source_cels','phase_layers','dark','light']:(out/n).mkdir(parents=True,exist_ok=True)
    cells=[atlas.crop((i%4*512,i//4*512,(i%4+1)*512,(i//4+1)*512)) for i in range(24)]
    for i,c in enumerate(cells):c.save(out/'source_cels'/f'{i:02d}.png')
    blade=cells[10].crop((215,60,298,207));bbox=blade.getchannel('A').getbbox();assert bbox==(34,32,50,138),bbox
    blade=blade.crop(bbox);blade.save(out/'materials'/'original_spirit_blade.png');hero=spectral(blade);hero.save(out/'materials'/'spirit_blade_review.png')
    tex=np.array(blade.getchannel('A'),dtype=float).max(axis=1)/255;tex=.68+.32*tex/max(tex.max(),.01)
    Image.fromarray(np.uint8(tex[None,:]*255),'L').resize((256,8),R.BILINEAR).save(out/'materials'/'trail_source_profile.png')
    prepared=[enhance(c) for c in cells];metrics=[];samples={10:'charge',20:'formation',36:'flight',44:'convergence',49:'contact',57:'fade'}
    for k in range(N):
        t=k/FPS;charge,blades,trails,seal,impact=[blank() for _ in range(5)]
        if 0<t<1.1:
            j=min(4,int(ease(t,0,.43)*4.999));a=ease(t,0,.11)*(1-ease(t,.83,1.1))
            stamp(charge,prepared[j],CAST,.66,opacity=a,pivot=(256,330))
        if 0<t<1.83:
            for i in range(9):
                if i==8:spawn=.13;length=106
                else:spawn=.43+.055*(i%4);length=82
                vis=ease(t,spawn,spawn+.17)*(1-ease(t,1.64,1.83))
                if t<1.1:
                    p=CENTER if i==8 else form(i,t);axis=np.array([0.,-1.]) if i==8 else unit(p-CENTER)
                    q=ease(t,.98,1.1);axis=unit((1-q)*axis+q*heading(i,0))
                else:
                    u=progress(t,i);p=lane(i,u);axis=heading(i,u)
                    points=np.array([lane(i,progress(q,i)) for q in np.linspace(max(1.1,t-.25),t,24)])
                    trail(trails,points,tex,16 if i==8 else 10,ease(t,1.1,1.19)*(1-ease(t,1.69,1.88)))
                stamp(blades,hero,p,scale=length/hero.height,rot=angle(axis),opacity=vis)
        if 1.72<t<2.03:
            j=min(17,12+int(clamp((t-1.72)/.28)*5.999));a=ease(t,1.72,1.84)*(1-ease(t,1.98,2.03))
            stamp(seal,prepared[j],TARGET+[0,-48],.71,opacity=a,pivot=(256,256))
        if 2.0<=t<2.58:
            j=18+min(5,int(clamp((t-2)/.58)*5.999));a=1-ease(t,2.39,2.58)
            stamp(impact,prepared[j],TARGET,.73,opacity=a,pivot=(256,361))
        im=blank()
        for layer in [charge,trails,seal,blades,impact]:composite(im,layer)
        im.save(out/'rgba'/f'{k:03d}.png',compress_level=4)
        a=np.array(im.getchannel('A'));metrics.append({'frame':k,'nonzero':int((a>0).sum()),'alpha_ge_64':int((a>=64).sum()),'bbox':im.getchannel('A').getbbox()})
        if k in samples:
            for n,layer in zip(['charge','trail','seal','blades','impact'],[charge,trails,seal,blades,impact]):layer.save(out/'phase_layers'/f'{samples[k]}_{n}.png')
        for mode,bg in [('dark',(15,28,38,255)),('light',(173,182,175,255))]:
            canvas=Image.new('RGBA',(W,H),bg);canvas.alpha_composite(im);canvas.convert('RGB').save(out/mode/f'{k:03d}.png')
    assert metrics[0]['nonzero']==metrics[-1]['nonzero']==0
    assert all(metrics[k]['alpha_ge_64']>10 for k in [10,20,36,44,49,57])
    for mode in ['dark','light']:
        subprocess.run(['ffmpeg','-v','error','-y','-framerate',str(FPS),'-i',str(out/mode/'%03d.png'),'-c:v','libx264','-threads','2','-crf','18','-pix_fmt','yuv420p',str(out/(mode+'.mp4'))],check=True)
        subprocess.run(['ffmpeg','-v','error','-i',str(out/(mode+'.mp4')),'-f','null','-'],check=True)
        panel=Image.new('RGB',(1024,3*320),(18,29,37));d=ImageDraw.Draw(panel)
        for i,k in enumerate(samples):
            img=Image.open(out/mode/f'{k:03d}.png').crop((200,170,1060,620));img.thumbnail((512,285),R.LANCZOS);x=i%2*512;y=i//2*320;panel.paste(img,(x,y+23));d.text((x+8,y+5),f'{samples[k].upper()}  {k/FPS:.2f}s',fill='white')
        panel.save(out/(mode+'_contact.jpg'),quality=94)
    subprocess.run(['ffmpeg','-v','error','-y','-framerate',str(FPS),'-i',str(out/'dark'/'%03d.png'),'-vf','fps=16,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse',str(out/'preview.gif')],check=True)
    for mode in ['dark','light']:shutil.rmtree(out/mode)
    meta={'schema':'tmb.studio_v2.source_first_2d.v1','skill_id':ID,'source_sha256':SHA,'source_git_blob':'dc2d24afe23b14cc3df4289a42d526b5ebaa3f68','source_cels':24,'derived_sprite_crop':{'cel':10,'region':[249,92,16,106]},'output_size':[W,H],'fps':FPS,'frames':N,'preview_contract':{'cast_seconds':1.1,'contact_seconds':2,'target_cap':3,'effect':'damage','shape':'circle'},'shader':'CPU 2D material reference; Godot shader candidate not executed','owner_art_approved':False,'runtime_hold':True,'native_receipt_test':'NOT_EXECUTED','frame_metrics':metrics,'sha256':{str(p.relative_to(out)):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(out.rglob('*')) if p.is_file()}}
    (out/'manifest.json').write_text(json.dumps(meta,indent=2))

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();render(a.source,a.out)
