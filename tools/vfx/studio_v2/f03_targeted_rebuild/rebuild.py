
from pathlib import Path
import math,sys,json,subprocess
import numpy as np,cv2
from PIL import Image,ImageDraw,ImageFont
import celestial as lock
R=Path(__file__).parent; cv2.setNumThreads(2)
AA=json.loads((R/'anchors.json').read_text())
BG=np.array(Image.open(R/'ground.jpg').convert('RGB').resize((1280,720)))
X0,Y0,W,H=lock.X0,lock.Y0,lock.W,lock.H
X,Y=lock.X,lock.Y
BASE=lock.linear(BG[Y0:Y0+H,X0:X0+W].astype(np.float32)/255)
MAP={k:np.load(R/f'{k}_pigment.npz')['maps'].astype(np.float32) for k in ('fan','focus','counter','recall','anchor')}
P=lambda x,y:np.array([x,y],np.float32)
A0=P(522,340);A1=P(623,390);E=P(715,435)
def ease(x):return float(lock.sm(0,1,x))
def env(t,a,b,c,d):return lock.env(t,a,b,c,d)
def travel(a,b,t,s,e):return a+(b-a)*ease((t-s)/(e-s))
def unit(a,b):
    d=b-a;return d/max(1.,float(np.linalg.norm(d)))
def body(p):return p+P(0,-52)
def target(p):return p+P(-12,-58)
def ang(d):return math.atan2(d[1],d[0])
def blank():return np.zeros((H,W),np.float32)
def acc(g,e,gg,ee):g+=gg;e+=ee
def add(b,g,e):
    # Independent local coverage, blue density and pearl radiance; bounded bloom.
    a=1-np.exp(-g*1.75)
    c=np.clip(g,0,1)
    col=np.stack([.008+.035*c,.045+.18*c,.11+.40*c],-1)
    x=b*(1-a[...,None])+col*a[...,None]
    hot=np.clip(e,0,1)
    l=np.stack([.19+.81*hot,.60+.40*hot,.94+.06*hot],-1)*e[...,None]*1.18
    l+=cv2.GaussianBlur(l,(0,0),1.35)*.10+cv2.GaussianBlur(l,(0,0),4)*.045
    return x+(1-x)*(1-np.exp(-l))
def stamped(kind,idx,center,wh,theta,mirror=False):
    src=MAP[kind][idx%16]
    if mirror:src=src[::-1]
    co,si=math.cos(theta),math.sin(theta)
    dx=X-center[0];dy=Y-center[1]
    xx=(dx*co+dy*si)/wh[0]+.5
    yy=(-dx*si+dy*co)/wh[1]+.5
    a=cv2.remap(src,(xx*511).astype(np.float32),(yy*511).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
    return a[:,:,0],a[:,:,1]
def cast(g,e,kind,t,s,peak,end,center,wh,theta,amp=1.,mirror=False):
    if not s<=t<end:return
    p=ease((t-s)/(end-s));life=env(t,s,min(s+.055,peak),peak,end)
    idx=min(15,int(p*16))
    gg,ee=stamped(kind,idx,center,wh,theta,mirror)
    acc(g,e,gg*life*amp,ee*life*amp)
def strike(g,e,a,b,t,s,dur,amp=1.,width=43,kind="focus"):
    if not s<=t<s+dur+.14:return
    d=unit(a,b);h=ease((t-s)/dur);L=max(12.,np.linalg.norm(b-a)*h)
    # Travelling compression pulse with separate leading edge and fading tail.
    head=a+d*L;length=max(20,min(L,92))
    mid=head-d*(length*.46)
    cast(g,e,kind,t,s,s+dur,s+dur+.14,mid,(length*1.32,width),ang(d),amp)
def sweep(g,e,origin,d,t,at,amp=1.,large=False,mirror=False):
    if not at-.13<=t<at+.27:return
    u=ease((t-(at-.13))/.23)
    a=ang(d)
    # The source is a painted crescent, not a procedural ring.
    # Original crescent diagonal runs bottom-left to top-right.
    angle=a+.68-1.10*u
    if mirror:angle=a-.68+1.10*u
    center=origin+d*(38+35*u)
    size=(128+38*u if large else 110+30*u)
    cast(g,e,'fan',t,at-.13,at+.055,at+.27,center,(size,size*.90),angle,amp,mirror)
    # A dim delayed pigmented wake, physically tied to same sweep; no second attack.
    if t>at-.045:
        cast(g,e,'fan',t,at-.045,at+.10,at+.31,center-d*12,(size*.90,size*.88),angle+.17,amp*.22,mirror)
def wake(g,e,a,b,t,s,end,amp=.45):
    if not s<=t<end+.18:return
    p=travel(a,b,max(s,t-.16),s,end);q=travel(a,b,t,s,end)
    d=unit(p,q)
    if np.linalg.norm(q-p)>3:
        cast(g,e,'focus',t,s,end,end+.18,body((p+q)*.5),(max(28,np.linalg.norm(q-p)*1.4),35),ang(d),amp)
def impact(g,e,hit,d,t,at,amp=1.):
    age=t-at
    if not 0<=age<.34:return
    u=ease(age/.20);life=env(age,0,.025,.06,.27)*amp
    a=ang(d)
    core=lock.sprite(16,min(7,4+int(age*25)),hit,(31+22*u,31+22*u),a)
    acc(g,e,core*.38*life,core*.8*life)
    sp=lock.sprite(14,min(15,8+int(age*23)),hit+d*13,(57+67*u,54+40*u),a)
    acc(g,e,sp*.40*life,sp*.68*life)
    # Directionally peeling crescent fragments from same contact, not extra strikes.
    for j in [-1,1]:
        v=P(-d[1],d[0])
        cast(g,e,'fan',t,at,at+.065,at+.29,hit+d*(10+25*u)+v*j*(7+13*u),(55+25*u,40+21*u),a+j*.8,amp*.38,j<0)
# Actor fixtures: exact cached Wuxia frames, separated and registered, remove faint detached shadow artifacts.
ACT=[];TARG=[]
for i,a in enumerate(AA):
    im=np.array(Image.open(R/'actor_frames'/f'{i:04d}.png').convert('RGBA'))
    for k,collection,left in [('A',ACT,True),('B',TARG,False)]:
        x,y=np.round(a[k]).astype(int)
        crop=im[y-126:y+24,x-70:x+70].copy()
        xs=np.arange(x-70,x+70)
        crop[:,xs>=680 if left else xs<680]=0
        a0=crop[:,:,3].astype(np.float32)/255
        core=(a0>.52).astype(np.uint8)
        nn,labs,stats,_=cv2.connectedComponentsWithStats(core,8)
        if nn>1:
            core=(labs==(1+int(np.argmax(stats[1:,cv2.CC_STAT_AREA])))).astype(np.uint8)
        keep=cv2.dilate(core,np.ones((5,5),np.uint8))
        crop[:,:,3]=np.uint8(np.clip((a0-.055)/.945,0,1)*keep*255)
        collection.append(crop)
def pose(t,s=.15,end=.40,hit=.49):
    if t<s:return 9
    if t<end:return int(12+15*ease((t-s)/(end-s)))
    if t<hit+.10:return 28
    return min(71,int(28+43*ease((t-hit-.10)/.30)))
def grip(p,i,flip=False):
    d=np.array(AA[i]['grip'])-np.array(AA[i]['A'])
    if flip:d[0]*=-1
    return p+d
def paste(b,im,p,flip=False,ghost=False,t=0,opacity=1.):
    if flip:im=im[:,::-1]
    x,y=np.round(p).astype(int)
    l,u=x-70-X0,y-126-Y0;r,d=l+140,u+150
    a,z=max(0,l),min(W,r);c,f=max(0,u),min(H,d)
    if a>=z or c>=f:return
    pix=im[c-u:f-u,a-l:z-l].astype(np.float32)/255
    al=pix[:,:,3]*opacity
    if ghost:
        # Real actor silhouette, optical contour and vertical erosion.
        yy,xx=np.mgrid[:al.shape[0],:al.shape[1]]
        edge=np.clip(al-cv2.GaussianBlur(al,(0,0),2),0,1)
        contour=cv2.morphologyEx((al>.12).astype(np.uint8),cv2.MORPH_GRADIENT,np.ones((3,3),np.uint8)).astype(np.float32)
        dissolve=np.clip((.30+.70*np.sin(xx*.17+yy*.21-t*8)**2)*(.65+.35*np.sin(yy*.09+t*4)**2),0,1)
        al=np.clip(al*.44*dissolve+contour*.24*opacity,0,.55)
        col=np.broadcast_to(np.array([.015,.21,.41],np.float32),pix[:,:,:3].shape).copy()
        col+=edge[...,None]*np.array([.36,.52,.53])+contour[...,None]*np.array([.22,.42,.50])
        lum=pix[:,:,:3].max(2)*dissolve
        col+=lum[...,None]*np.array([.08,.23,.36])
    else:col=lock.linear(pix[:,:,:3])
    b[c:f,a:z]=b[c:f,a:z]*(1-al[...,None])+col*al[...,None]
def hostile(b,p,t,settle=.5):
    rr=np.sqrt(((X-p[0])/55)**2+((Y-p[1])/32)**2)
    life=(1-ease((t-settle)/.20)) if t>=settle else 1.
    al=((rr<1)*(.08+.10*ease(t/settle))+np.exp(-((rr-1)/.035)**2)*.45)*life
    b[:]=b*(1-al[...,None])+np.array([.54,.105,.025])*al[...,None]
CASES=[
('T_FAN','TIEN / HOI YEN'),('S_FOCUS','THAN / VO NGAN - FOCUS'),('S_WIDE','THAN / VO NGAN - WIDE'),
('TA_RETURN','THUY ANH - OFFENSIVE RETURN'),('TA_ESCAPE','THUY ANH - DEFENSIVE RETURN'),('TA_SHOT','THUY ANH - DETACHED BLADE'),
('VT_PURSUIT','VO TUNG - PURSUIT'),('VT_SUCCESS','VO TUNG - REACTIVE SUCCESS'),('VT_FAIL','VO TUNG - REACTIVE FAIL'),
('HV','HOI VAN T50'),('HT','HOI THUY T75')]
FONT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',19)
BOLD=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',25)
FRAMES=84
def render(key,i):
    t=i/60.;g,e,f,k=blank(),blank(),blank(),blank();b=BASE.copy()
    actor=A1.copy();pi=12;flip=False;targets=[E];ghosts=[];msg=''
    if key in ('T_FAN','S_FOCUS','S_WIDE'):
        start=A1;end=P(576,420) if key=='T_FAN' else P(646,363)
        actor=travel(start,end,t,.14,.40);pi=pose(t,.14,.40,.49)
        wake(g,e,start,end,t,.14,.40)
        origin=grip(end,28)
        if key=='S_FOCUS':
            targets=[P(765,424)];hit=target(targets[0]);d=unit(origin,hit)
            strike(f,k,origin,hit,t,.42,.13,1.38,56)
            impact(f,k,hit,d,t,.55,1.0)
            msg='One narrow focused strike after one step'
        else:
            aim=unit(origin,P(707,368))
            # Fan targets staged along painted source sweep rather than a generic circle.
            targets=[P(708,399),P(659,445)] if key=='T_FAN' else [P(681,404),P(728,439),P(771,433)]
            sweep(f,k,origin,aim,t,.50,1.10 if key=='T_FAN' else 1.40,key=='S_WIDE')
            for tar in targets:impact(f,k,target(tar),aim,t,.525,.52)
            msg='One broad fan; legal side/back step' if key=='T_FAN' else 'Alternative third paid phase: one broad fan'
    elif key in ('TA_RETURN','TA_ESCAPE','TA_SHOT'):
        ghosts=[(A0,.76,False)]
        if key=='TA_SHOT':
            targets=[P(561,476)];hit=target(targets[0]);actor=A1;pi=12
            strike(f,k,body(A0),hit,t,.34,.26,1.15,42,"anchor")
            impact(f,k,hit,unit(body(A0),hit),t,.60,.8)
            msg='One reserve: blade from actual trace start; owner stays'
        else:
            actor=travel(A1,A0,t,.16,.56);pi=pose(t,.16,.56,.48);flip=True
            wake(g,e,A1,A0,t,.16,.56,.55)
            if key=='TA_RETURN':
                targets=[P(552,402)];hit=target(targets[0]);d=unit(A1,A0)
                strike(f,k,grip(actor,pi,True),hit,t,.34,.09,.91,41,"anchor")
                impact(f,k,hit,d,t,.43,.72)
                msg='One reserve: actual offensive return'
            else:msg='One reserve: defensive return; no attack'
    elif key=='VT_PURSUIT':
        end=P(650,404);actor=travel(A1,end,t,.16,.41);pi=pose(t,.16,.41,.47)
        wake(g,e,A1,end,t,.16,.41,.62)
        targets=[P(747,437)];hit=target(targets[0]);o=grip(end,28)
        strike(f,k,o,hit,t,.42,.13,1.05,42);impact(f,k,hit,unit(o,hit),t,.55,.78)
        msg='One pursuit; no reactive counter'
    elif key in ('VT_SUCCESS','VT_FAIL'):
        end=P(549,435) if key=='VT_SUCCESS' else P(643,402)
        actor=travel(A1,end,t,.16,.41);pi=pose(t,.16,.41,.50);flip=key=='VT_SUCCESS'
        hostile(b,A1,t,.50);wake(g,e,A1,end,t,.16,.41,.70)
        if key=='VT_SUCCESS':
            if .22<t<.65:ghosts=[(A1,.65*(1-ease((t-.40)/.26)),False)]
            strike(f,k,body(A1),target(E),t,.60,.22,1.25,48,"counter")
            impact(f,k,target(E),unit(body(A1),target(E)),t,.82,.86)
            msg='Zero damage step; committed footprint misses -> counter at +0.10s'
        else:msg='Zero damage step; remains in hostile footprint -> NO COUNTER'
    else:
        actor=travel(A0,A1,t,.06,.34);pi=pose(t,.06,.34,.38)
        wake(g,e,A0,A1,t,.06,.34,.55);ghosts=[(A0,.55,False)]
        targets=[travel(P(557,420),P(568,363),t,.35,.46)]
        p,q=body(A1),body(A0);hit=target(targets[0])
        strike(f,k,p,q,t,.46,.28,1.02,40,"recall");impact(f,k,hit,unit(p,q),t,.65,.66)
        if key=='HT':
            strike(f,k,q,p,t,.79,.28,.83,36,"recall")
            impact(f,k,hit,unit(q,p),t,.91,.50)
            msg='Shared F01 edge consumed once; same trace out / return'
        else:msg='Replacement of one paid later phase; no extra body action'
    b=add(b,g,e)
    for p,op,fl in ghosts:paste(b,ACT[12],p,fl,True,t,op)
    parts=[(actor,ACT[pi],flip)]+[(p,TARG[0],False) for p in targets]
    for p,img,fl in sorted(parts,key=lambda a:a[0][1]):paste(b,img,p,fl)
    b=add(b,f,k)
    out=BG.copy();out[Y0:Y0+H,X0:X0+W]=np.uint8(np.clip(lock.srgb(b),0,1)*255)
    im=Image.fromarray(out);d=ImageDraw.Draw(im,'RGBA')
    d.rounded_rectangle((22,20,940,69),radius=8,fill=(8,18,29,217))
    d.text((36,29),dict(CASES)[key],font=BOLD,fill=(229,246,255,255))
    d.rounded_rectangle((22,650,1258,700),radius=8,fill=(8,18,29,217))
    d.text((36,664),msg,font=FONT,fill=(235,245,255,255))
    d.text((1150,30),f'{t:.2f}s',font=FONT,fill=(255,255,255,255),stroke_width=1,stroke_fill=(8,18,29,255))
    return im
if __name__=='__main__':
    for key in sys.argv[1:]:
        dest=R/'clips';dest.mkdir(exist_ok=True)
        enc=subprocess.Popen(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size','1280x720','-framerate','60','-i','-','-c:v','libx264','-threads','2','-preset','ultrafast','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(dest/f'{key}.mp4')],stdin=subprocess.PIPE)
        for i in range(FRAMES):enc.stdin.write(render(key,i).tobytes())
        enc.stdin.close();assert enc.wait()==0
        print(key,'DONE',flush=True)
