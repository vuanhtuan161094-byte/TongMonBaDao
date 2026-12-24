
from pathlib import Path
import math, sys, json
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
import celestial as m
R=Path(__file__).parent
AA=json.loads((R/'anchors.json').read_text())
BG=np.array(Image.open(R/'ground.jpg').convert('RGB').resize((1280,720)))
X0,Y0,W,H=m.X0,m.Y0,m.W,m.H
X,Y=m.X,m.Y
BASE=m.linear(BG[Y0:Y0+H,X0:X0+W].astype(np.float32)/255)
FPS=60; FRAMES=96
CASES=[
("T_FAN","TIEN - HOI YEN","Phase 2 | lateral step, one broad fan"),
("S_FOCUS","THAN - VO NGAN / FOCUS","Phase 3 | one step, narrow focused strike"),
("S_WIDE","THAN - VO NGAN / WIDE","Alternative phase 3 | one step, one broad fan"),
("TA_RETURN","THUY ANH / RETURN - OFFENSE","One reserve | physical return with sweep"),
("TA_ESCAPE","THUY ANH / RETURN - DEFENSE","Alternative | physical return, zero strike"),
("TA_SHOT","THUY ANH / DETACHED SHOT","Alternative | real trace anchor, owner stays"),
("VT_PURSUIT","VO TUNG / PURSUIT","One reserve | physical pursuit, no counter"),
("VT_SUCCESS","VO TUNG / REACTIVE SUCCESS","Zero-damage step | actual miss -> delayed counter"),
("VT_FAIL","VO TUNG / REACTIVE FAIL","Zero-damage step | still inside footprint -> no counter"),
("HV","HOI VAN / T50","Paid later phase replaced by shot along prior trace"),
("HT","HOI THUY / T75","Shared F01 edge consumed once | same trace out/return")
]
P=lambda x,y:np.array([x,y],np.float32)
A0=P(522,340); A1=P(623,390); E=P(715,435)
def ease(x):return float(m.sm(0,1,x))
def travel(a,b,t,s,e):return a+(b-a)*ease((t-s)/(e-s))
def env(t,a,b,c,d):return m.env(t,a,b,c,d)
def zero():return np.zeros((H,W),np.float32)
def acc(g,e,gg,ee):g+=gg;e+=ee
def unit(a,b):
    d=np.asarray(b)-a;return d/max(1,float(np.linalg.norm(d)))
def body(a):return a+P(0,-52)
def enemy(a):return a+P(-20,-65)
def angle(d):return math.atan2(d[1],d[0])
def pose_at(t,start=.18,end=.43,attack=.48):
    if t<start:return 12
    if t<end:return int(12+14*ease((t-start)/(end-start)))
    if t<attack+.14:return 28
    return int(28+43*ease((t-attack-.14)/.32))
# Exact cached actor split; static target poses and translated real source poses, not new rig animation.
ACTORS=[];TARGETS=[]
for i,a in enumerate(AA):
    im=np.array(Image.open(R/'actor_frames'/f'{i:04d}.png').convert('RGBA'))
    cut=680
    ax,ay=np.round(a['A']).astype(int); bx,by=np.round(a['B']).astype(int)
    def extract(cx,cy,left):
        # Local transparent registered fixture, includes source contact shadow where present.
        crop=np.zeros((156,144,4),np.uint8)
        x1,x2=cx-72,cx+72;y1,y2=cy-128,cy+28
        raw=im[y1:y2,x1:x2].copy()
        if left:raw[:,max(0,cut-x1):]=0
        else:raw[:,:max(0,cut-x1)]=0
        crop[:raw.shape[0],:raw.shape[1]]=raw
        return crop
    ACTORS.append(extract(ax,ay,True))
    TARGETS.append(extract(bx,by,False))
def paste(b,im,pos,flip=False,tint=None,opacity=1.):
    if flip:im=im[:,::-1]
    cx,cy=np.round(pos).astype(int)
    x1,y1=cx-72-X0,cy-128-Y0
    x2,y2=x1+144,y1+156
    l,r=max(0,x1),min(W,x2);u,d=max(0,y1),min(H,y2)
    if l>=r or u>=d:return
    pix=im[u-y1:d-y1,l-x1:r-x1].astype(np.float32)/255
    a=pix[:,:,3:]*opacity
    rgb=m.linear(pix[:,:,:3]) if tint is None else np.array(tint,np.float32)[None,None,:]
    b[u:d,l:r]=b[u:d,l:r]*(1-a)+rgb*a
def grip(pos,i,flip=False):
    delta=np.asarray(AA[i]['grip'])-np.asarray(AA[i]['A'])
    if flip:delta[0]*=-1
    return pos+delta
def field(g,e,p,q,w,t,power,bend=0,phase=0):
    if power>.001 and np.linalg.norm(q-p)>2:
        gg,ee=m.celestial_field(np.asarray(p),np.asarray(q),w,t,power,bend,phase)
        acc(g,e,gg,ee)
def shot(g,e,p,q,t,s,dur,amp=1.,w=17):
    if t<s or t>s+dur+.16:return
    u=ease((t-s)/dur)
    h=p+(q-p)*u
    tail=p+(q-p)*max(0,u-.48)
    life=env(t,s,s+.055,s+dur,s+dur+.16)
    field(g,e,tail,h,w,t,amp*life,3,1.3)
def contact(g,e,hit,d,t,at,amp=1.):
    age=t-at
    if not 0<=age<.35:return
    f=1-math.exp(-8*age); k=env(age,-.01,.025,.055,.19)*amp
    star=m.sprite(16,4+min(3,int(age*26)),hit,(32+20*f,32+20*f),angle(d))
    acc(g,e,star*.32*k,star*k)
    k2=env(age,0,.03,.08,.28)*amp
    v=P(-d[1],d[0])
    for j in [-1,1]:
        end=hit+d*(22+38*f)+v*j*(11+20*f)
        field(g,e,hit,end,8,t,k2*.67,j*(9+10*f),7+j)
    sparks=m.sprite(14,8+min(7,int(age*22)),hit+d*10,(30+65*f,34+46*f),angle(d))
    acc(g,e,sparks*.12*k2,sparks*.42*k2)
def fan(g,e,origin,d,t,at,amp=1.,reach=112,spread=.72):
    age=t-at
    if not -.10<=age<.30:return
    # ONE continuous angular sheet; no independent emitted blades/damage events.
    ang=angle(d);dx=X-origin[0];dy=Y-origin[1]
    co,si=np.cos(ang),np.sin(ang)
    ax=dx*co+dy*si;lat=-dx*si+dy*co
    rr=np.sqrt(ax*ax+lat*lat);th=np.arctan2(lat,ax)
    f=ease((age+.10)/.18)
    edge=reach*(.28+.72*f)*(1+.045*np.sin(7*th-12*age))
    gate=m.sm(-spread-.12,-spread+.06,th)*(1-m.sm(spread-.06,spread+.12,th))
    gate*=m.sm(-spread-.15,-spread+.08,th+2*spread*(1-f))
    arc=np.exp(-((rr-edge)/(9+5*(1-f)))**2)
    tail=np.exp(-((rr-edge+15)/22)**2)*.40
    life=env(age,-.10,-.025,.075,.30)*amp
    tex=m.sprite(6,8+min(7,int(f*7)),origin+d*reach*(.28+.72*f)*.55,(reach*1.35,reach*1.5),ang-.7)
    G=gate*(arc*.42+tail*.48)*(0.72+.28*np.sin(8*th+rr*.09-age*18)**2)*life
    E=gate*(arc*.81+tail*.21+tex*.40)*life
    acc(g,e,G,E)
def wake(g,e,a,b,t,s,at,amp=.55):
    if t<s or t>at+.19:return
    p=travel(a,b,max(s,t-.13),s,at);q=travel(a,b,t,s,at)
    field(g,e,body(p),body(q),13,t,env(t,s,s+.07,at,at+.19)*amp,-5,4)
def ghost(b,p,t,opacity,flip=False):
    paste(b,ACTORS[12],p,flip,tint=[.018,.20,.39],opacity=opacity)
def ground_zone(b,p,rx,ry,t,settle,success):
    # Schematic nonhoming committed hostile footprint, not actual game VFX.
    rr=np.sqrt(((X-p[0])/rx)**2+((Y-p[1])/ry)**2)
    if t<settle:k=.08+.08*ease(t/settle)
    else:k=.23*(1-ease((t-settle)/.18))
    edge=np.exp(-((rr-1)/.034)**2)
    a=np.clip((rr<=1)*k+edge*.56*(1-ease(max(0,t-settle)/.2)),0,.7)
    color=np.array([.66,.15,.018])
    b[:]=b*(1-a[...,None])+color*a[...,None]
def cue(b,pos,amp=1.):
    rr=np.sqrt(((X-pos[0])/13)**2+((Y-pos[1])/6)**2)
    a=np.exp(-((rr-1)/.1)**2)*.55*amp
    b[:]=b*(1-a[...,None])+np.array([.035,.55,.75])*a[...,None]
FONT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',20)
BOLD=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',26)
SMALL=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',16)
def render(case,i):
    t=i/FPS;g,e,f,k=zero(),zero(),zero(),zero();b=BASE.copy()
    flip=False;actor=A1.copy();pose=12;targets=[E.copy()];hit_times=[];anchors=[];zone=None
    msg="Later paid phase; timing illustrative"
    if case in ("T_FAN","S_FOCUS","S_WIDE"):
        # Distinct real lateral/back or forward step; strike only AFTER step.
        start=A1;end=P(578,421) if case=="T_FAN" else P(648,365)
        actor=travel(start,end,t,.14,.40);pose=pose_at(t,.14,.40,.49)
        wake(g,e,start,end,t,.14,.40)
        aim=unit(grip(end,28),enemy(E))
        if case!="S_FOCUS":
            origin=grip(end,28)
            reach=124 if case=="S_WIDE" else 112
            aim=unit(origin,enemy(E))
            targets=[]
            for delta in [-.62,0.,.62]:
                ang=angle(aim)+delta
                pt=origin+P(math.cos(ang),math.sin(ang))*(reach*.93)
                targets.append(pt+P(20,65))
            fan(f,k,origin,aim,t,.49,1.12 if case=="S_WIDE" else .88,reach,.77)
            for target in targets:
                contact(f,k,enemy(target),aim,t,.54,.60)
        else:
            targets=[P(758,445)]
            aim=unit(grip(end,28),enemy(targets[0]))
            shot(f,k,grip(end,28),enemy(targets[0]),t,.43,.12,1.55,19)
            contact(f,k,enemy(targets[0]),aim,t,.55,1.04)
        msg="Step first | ONE "+("wide fan" if case!="S_FOCUS" else "focused strike")
    elif case in ("TA_RETURN","TA_ESCAPE","TA_SHOT"):
        # anchor equals locked Phi Yen actual start, not a clone actor.
        anchor=A0;anchors=[anchor];msg="One reserve only | anchor = actual prior trace start"
        if case=="TA_SHOT":
            targets=[P(559,470)]; actor=A1.copy();pose=12
            shot(f,k,body(anchor),enemy(targets[0]),t,.32,.28,1.28,17)
            contact(f,k,enemy(targets[0]),unit(body(anchor),enemy(targets[0])),t,.60,.9)
            msg="Body stays | independent angle from anchor | no return"
        else:
            flip=True;actor=travel(A1,anchor,t,.18,.58);pose=pose_at(t,.18,.58,.48)
            wake(g,e,A1,anchor,t,.18,.58)
            if case=="TA_RETURN":
                targets=[P(554,397)]
                at=.39
                d=unit(A1,anchor)
                o=grip(actor,pose,True)
                if .31<t<.51:field(f,k,o,enemy(targets[0]),14,t,env(t,.31,.35,.42,.51)*.95,3,1)
                contact(f,k,enemy(targets[0]),d,t,at,.85)
                msg="Actual return path | offensive sweep only"
            else:
                targets=[E];msg="Actual return path | no offensive release"
    elif case=="VT_PURSUIT":
        start=A1;end=P(658,414)
        actor=travel(start,end,t,.18,.43);pose=pose_at(t,.18,.43,.48)
        wake(g,e,start,end,t,.18,.43)
        d=unit(body(end),enemy(E))
        shot(f,k,grip(end,28),enemy(E),t,.44,.12,1.15,15)
        contact(f,k,enemy(E),d,t,.56,.80)
        msg="One pursuit step and strike | no counter right"
    elif case in ("VT_SUCCESS","VT_FAIL"):
        start=A1;end=P(555,435) if case=="VT_SUCCESS" else P(644,399)
        actor=travel(start,end,t,.18,.43);pose=12 if t<.18 or t>.48 else int(12+10*ease((t-.18)/.25))
        flip=case=="VT_SUCCESS"
        wake(g,e,start,end,t,.18,.43,.62)
        zone=(start,55,32,.50,case=="VT_SUCCESS")
        if case=="VT_SUCCESS":
            if t>=.60:shot(f,k,body(start),enemy(E),t,.60,.22,1.30,17)
            contact(f,k,enemy(E),unit(body(start),enemy(E)),t,.82,.86)
            msg=("Tracked footprint | step deals ZERO damage" if t<.50 else "Old position hit / new position misses | counter "+("after 0.10s" if t<.60 else "from abandoned position"))
        else:
            if .50<=t<.73:
                pass # Hostile footprint only; no misleading owner-colored counter.
            msg="Step deals ZERO damage | still inside at settlement -> NO COUNTER"
    elif case in ("HV","HT"):
        # First demonstrate actual trace, then one replacement phase; no extra body action.
        actor=travel(A0,A1,t,.05,.34);pose=pose_at(t,.05,.34,.36)
        wake(g,e,A0,A1,t,.05,.34,.50)
        anchors=[A0]
        targets=[P(554,356)]
        p=body(A1);q=body(A0);d=unit(p,q)
        shot(f,k,p,q,t,.46,.30,1.05,15)
        contact(f,k,enemy(targets[0]),d,t,.68,.75)
        if case=="HT":
            shot(f,k,q,p,t,.80,.30,.86,14)
            contact(f,k,enemy(targets[0]),-d,t,.87,.55)
            msg="F01 edge consumed once at .46s | same trace out / return"
        else:msg="Actual prior body trace | later paid phase replaced by ONE shot"
    if zone:ground_zone(b,*zone[:3],t,zone[3],zone[4])
    for p in anchors:
        cue(b,p,.8);ghost(b,p,t,.19,False)
    # Rear VFX then actor and targets sorted by ground y; front VFX last.
    b=m.add(b,g,e)
    parts=[(actor,ACTORS[min(71,pose)],flip)]+[(p,TARGETS[0],False) for p in targets]
    for pos,im,fl in sorted(parts,key=lambda a:a[0][1]):paste(b,im,pos,fl)
    b=m.add(b,f,k)
    rgb=BG.copy();rgb[Y0:Y0+H,X0:X0+W]=np.uint8(m.sat(m.srgb(b))*255)
    im=Image.fromarray(rgb);dr=ImageDraw.Draw(im,'RGBA')
    caseinfo=next(x for x in CASES if x[0]==case)
    dr.rounded_rectangle((22,20,930,105),radius=10,fill=(11,23,38,214))
    dr.text((39,29),caseinfo[1],font=BOLD,fill=(226,246,255,255))
    dr.text((40,64),caseinfo[2],font=FONT,fill=(207,222,234,255))
    dr.rounded_rectangle((22,651,1258,701),radius=9,fill=(11,23,38,218))
    dr.text((40,665),msg,font=FONT,fill=(230,242,248,255))
    dr.text((1105,32),f"{t:.2f}s",font=SMALL,fill=(235,249,255,255),stroke_width=1,stroke_fill=(8,22,37,255))
    return im,(g,e,f,k)
if __name__=="__main__":
    case=sys.argv[1];out=R/'render'/case;out.mkdir(parents=True,exist_ok=True)
    idxs=list(map(int,sys.argv[2:])) or list(range(FRAMES))
    for i in idxs:
        im,ff=render(case,i);im.save(out/f'{i:04d}.png',compress_level=2)
        if i in [30,36,48,60]:
            for tag,g,e in [('rear',ff[0],ff[1]),('front',ff[2],ff[3])]:
                rgba,em=m.layer(g,e)
                rgba.save(out/f'{i:04d}_{tag}_rgba.png')
                cv2.imwrite(str(out/f'{i:04d}_{tag}_em16.png'),em)
