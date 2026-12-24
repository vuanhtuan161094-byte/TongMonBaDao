from pathlib import Path
import math, json, subprocess
import numpy as np, cv2
from scipy.spatial import cKDTree
from PIL import Image,ImageDraw,ImageFont
R=Path(__file__).parent
N=640; FPS=60
cv2.setNumThreads(2)
y,x=np.mgrid[:N,:N].astype(np.float32)
P=np.stack([x,y],-1)
def sat(a): return np.clip(a,0,1)
def sm(a,b,x):
    k=sat((x-a)/(b-a));return k*k*(3-2*k)
def env(t,a,b,c,d):return sm(a,b,t)*(1-sm(c,d,t))
def linear(v):return np.where(v<=.04045,v/12.92,((v+.055)/1.055)**2.4)
def srgb(v):return np.where(v<=.0031308,v*12.92,1.055*np.maximum(v,0)**(1/2.4)-.055)
def rgb8(v):return np.uint8(sat(srgb(v))*255+.5)
def read_rgba(path):
    a=cv2.imread(str(path),cv2.IMREAD_UNCHANGED)
    if a is None or a.shape[2]!=4:raise ValueError(path)
    a=a[:,:,[2,1,0,3]].astype(np.float32)/(65535 if a.dtype==np.uint16 else 255)
    return linear(a[:,:,:3]),a[:,:,3]
def save_rgba(path,color,a):
    rgba=np.dstack([sat(srgb(color)),sat(a)])
    cv2.imwrite(str(path),np.uint16(rgba[:,:,[2,1,0,3]]*65535+.5))
# The actual parent spline coordinates determine the refractive field.
D=json.loads((R/'geometry.json').read_text())
core=next(s for s in D['strips'] if s['name']=='core')
cent=np.asarray(core['centers'],np.float32)*.8
norm=np.asarray(core['normals'],np.float32)
_,ix=cKDTree(cent).query(P.reshape(-1,2));ix=ix.reshape(N,N)
U=ix.astype(np.float32)/(len(cent)-1)
NX=norm[ix,0];NY=norm[ix,1]
S=(x-cent[ix,0])*NX+(y-cent[ix,1])*NY
# Controlled asymmetric pressure profile. No displacement outside the near-cut band.
G=np.exp(-((S-7)/20)**2)*.95-np.exp(-((S+12)/27)**2)*.62
G*=sm(0,.06,U)*(1-sm(.95,1,U))
contact=np.array([548,255],np.float32)
CX=x-contact[0];CY=y-contact[1]
rad=np.sqrt(CX**2+CY**2); theta=np.arctan2(CY,CX)
rng=np.random.default_rng(8063)
frag=[]
for i in range(12):
    a=-1.9+rng.uniform(-1.25,1.1); vel=rng.uniform(90,250)
    frag.append((a,vel,rng.uniform(4,15),rng.uniform(.13,.37),rng.uniform(.5,1.)))
# Separate impact module: asymmetric star/tear, directed cuts, peeling shards.
# Each independent primitive is a finite spatial field, not a second skill hit.
def impact(t):
    age=t-.265
    den=np.zeros_like(x);em=np.zeros((N,N,3),np.float32);dx=den.copy();dy=den.copy()
    if not 0<=age<.54:return den,em,dx,dy
    life=env(age,-.005,.026,.055,.24)
    f=1-math.exp(-10*age)
    # compressed dark void slit surrounded by the contact pressure ridge
    ang=-1.00;co,si=math.cos(ang),math.sin(ang)
    a=CX*co+CY*si;b=-CX*si+CY*co
    width=2.5+4*f
    slit=np.exp(-((b-.05*a)/width)**4)*np.exp(-(a/(14+39*f))**4)
    den+=slit*.84*life
    rim=np.exp(-((np.abs(b-.05*a)-width*.72)/1.15)**2)*np.exp(-(a/(15+40*f))**4)
    em+=rim[...,None]*np.array([.26,.68,1.0],np.float32)*life*.85
    white=np.array([.72,.94,1.25],np.float32);blue=np.array([.06,.38,.95],np.float32)
    # Not a radial explosion: four torn, asymmetric wedges share one contact.
    for j,(ang,length,w,weight) in enumerate([(-1.64,80,6,1),(-2.58,63,5,.72),(-.22,49,4,.62),(1.10,38,4,.44)]):
        co,si=math.cos(ang),math.sin(ang);a=CX*co+CY*si;b=-CX*si+CY*co
        L=8+length*f
        u=sat(a/L)
        taper=w*(.20+.80*np.maximum(0,1-u)**.7)
        curve=math.sin(j*1.8)*9*u*u*f
        wedge=np.exp(-((b-curve)/np.maximum(.7,taper))**2)*sm(-4,2,a)*(1-sm(L*.72,L,a))
        hot=np.exp(-((b-curve)/np.maximum(.55,taper*.24))**2)*sm(-4,0,a)*(1-sm(L*.57,L,a))
        k=life*weight
        den+=wedge*k*.22;em+=(wedge[...,None]*blue*.62+hot[...,None]*white*1.32)*k
    pulse=env(age,0,.014,.04,.115)
    em+=np.exp(-(rad/5.2)**2)[...,None]*white*2.0*pulse
    # Distorted local pressure wave: fragment it rather than drawing a perfect ring.
    rx=10+93*f; r=np.sqrt(CX*CX+(CY*1.22)**2)
    wave=np.exp(-((r-rx)/(2.0+1.4*f))**2)
    gap=sm(-.2,.7,np.cos(theta*3+age*5))
    ripple=wave*gap*env(age,.012,.046,.10,.31)
    em+=ripple[...,None]*blue*.31
    dx+=CX/np.maximum(rad,1)*ripple*4.4;dy+=CY/np.maximum(rad,1)*ripple*4.4
    for j,(a,v,lifetime_len,dur,intens) in enumerate(frag):
        if age>=dur:continue
        r=v*age;px=contact[0]+r*math.cos(a);py=contact[1]+r*math.sin(a)+35*age*age
        co,si=math.cos(a+.35*age),math.sin(a+.35*age)
        ax=(x-px)*co+(y-py)*si;ay=-(x-px)*si+(y-py)*co
        length=lifetime_len*(1-.62*age/dur)
        shape=sat(1-np.abs(ax)/length)*np.exp(-(ay/(.75+1.2*(1-age/dur)))**2)
        k=(1-age/dur)**1.7*sm(0,.026,age)*intens
        em+=shape[...,None]*np.array([.24,.70,1.08])*k*.85
    return sat(den),em,dx,dy
# The same exact Golden R01 ground used on both panels, dark graded to
# preserve the detail needed to observe actual background refraction.
ground_img=Image.open(R/'ground.jpg').convert('RGB').crop((230,60,870,700))
light=linear(np.asarray(ground_img,dtype=np.float32)/255)
dark=light*np.array([.13,.16,.27],np.float32)+np.array([.005,.008,.017],np.float32)
FONT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
BOLD=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',19)
# Keep linear premultiplied radiance; optical enhancement only in existing art support.
def fields(i,contact_on):
    t=(i-1)/60
    color,a=read_rgba(R/'frames'/f'rift_{i:04d}.png')
    premul=color*a[...,None]
    alpha_blur=cv2.GaussianBlur(a,(0,0),3.2)
    # The amount of refraction follows the rendered alpha and geometry, not a global warp.
    life=env(t,.045,.19,.56,.92)
    mag=G*life*(.40+.60*np.sin(11*U-t*16)**2)*sm(.008,.19,cv2.GaussianBlur(a,(0,0),9))
    dx=mag*NX*10.5;dy=mag*NY*10.5
    # Fine interior pearl currents; brightness restrained and only where original color supports it.
    ridge=sm(.09,.64,premul.max(2))
    wave=.32+.68*sm(-.30,.88,np.sin(31*U-t*21+S*.12))
    added=ridge*wave*life*.10
    em=added[...,None]*np.array([.16,.55,1.],np.float32)
    # Local halo only, no global bloom; this is a separate linear radiance field.
    core_lum=sm(.20,.87,premul.max(2))*a
    em+=cv2.GaussianBlur(core_lum,(0,0),2.2)[...,None]*np.array([.05,.22,.48],np.float32)*.12
    # Delayed afterglow follows the real cut; no new silhouette outside the original support.
    if i>29:
        c0,a0=read_rgba(R/'frames'/f'rift_{max(1,i-7):04d}.png')
        lum=(c0*a0[...,None]).max(2)
        tail=sm(.13,.54,lum)*(1-sm(.07,.50,a))
        residue=env(t,.48,.60,.75,.96)*tail*(.5+.5*np.sin(21*U-t*12+S*.2)**2)
        em+=residue[...,None]*np.array([.025,.16,.42],np.float32)*.26
    den=np.zeros_like(a)
    if contact_on:
        den,e2,x2,y2=impact(t);em+=e2;dx+=x2;dy+=y2
    return color,a,dx.astype(np.float32),dy.astype(np.float32),den,em

def composite(bg,F,distortion=True):
    color,a,dx,dy,den,em=F
    if distortion:
        # Actual resampling of scene color, with small spectral separation.
        rem=[]
        for j,k in enumerate([.82,1.0,1.13]):
            rem.append(cv2.remap(bg[:,:,j],x+dx*k,y+dy*k,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT))
        bg=np.stack(rem,2)
    b=bg*(1-a[...,None])+color*a[...,None]
    b=b*(1-den[...,None])+np.array([.004,.012,.045],np.float32)*den[...,None]
    # Bounded additional radiance avoids white clipping on light backgrounds.
    b=b+(1-b)*(1-np.exp(-em))
    return Image.fromarray(rgb8(b))
def panel(i,with_hit=False):
    F=fields(i,with_hit)
    im=Image.new('RGB',(1280,720),(12,19,31));d=ImageDraw.Draw(im)
    im.paste(composite(dark,F),(0,40));im.paste(composite(light,F),(640,40))
    title='CONTACT STUDY' if with_hit else 'VOID SLASH / FINISH'
    d.text((17,9),title+'  •  DARK',font=BOLD,fill=(224,238,252))
    d.text((657,9),title+'  •  LIGHT',font=BOLD,fill=(224,238,252))
    d.text((18,689),f'{(i-1)/60:.2f}s  |  actual Blender source + local scene-color refraction / offline',font=FONT,fill=(180,201,220))
    return im,F
if __name__=='__main__':
    import sys
    if len(sys.argv)>1 and sys.argv[1]=='preview':
        for i,hit in [(21,False),(20,True),(40,False)]:
            if (R/'frames'/f'rift_{i:04d}.png').exists():panel(i,hit)[0].save(R/f'preview_{i}_{int(hit)}.png')
        sys.exit()
    out=R/'review.mp4';enc=subprocess.Popen(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size','1280x720','-framerate','60','-i','-','-c:v','libx264','-threads','3','-preset','fast','-crf','16','-pix_fmt','yuv420p','-movflags','+faststart',str(out)],stdin=subprocess.PIPE)
    samples=R/'pass_samples';samples.mkdir(exist_ok=True)
    for hit in (False,True):
        for i in range(1,61):
            im,F=panel(i,hit);enc.stdin.write(im.tobytes())
            if i in [15,20,27,38,49]:
                _,_,dx,dy,den,em=F
                # Independent float32 overlay radiance and signed scene displacement in pixels.
                np.savez_compressed(samples/f'{int(hit)}_{i:02d}.npz',displacement=np.stack([dx,dy],-1),overlay_radiance=em,contact_coverage=den)
                if (not hit and i in [20,38]) or (hit and i==20):im.save(R/f'preview_{i}_{int(hit)}.png')
    # Third segment: separate impact module, enlarged detail with the original scale noted.
    # Same contact generator and background, no slash pixels or second damage event.
    for i in range(1,61):
        den,em,dx,dy=impact((i-1)/60+.15)
        shift=np.float32([[1,0,-228],[0,1,65]])
        def shift_map(a):return cv2.warpAffine(a,shift,(N,N),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
        F=(np.zeros((N,N,3),np.float32),np.zeros((N,N),np.float32),shift_map(dx),shift_map(dy),shift_map(den),shift_map(em))
        im=Image.new('RGB',(1280,720),(12,19,31));d=ImageDraw.Draw(im)
        # The contact origin is close to the right edge of the whole slash; recenter the isolated module using a reflected ground pad.
        for j,bg in enumerate((dark,light)):
            c=composite(bg,F).crop((180,180,460,460)).resize((640,640),Image.Resampling.LANCZOS)
            im.paste(c,(640*j,40))
            d.text((640*j+17,9),'IMPACT DETAIL / '+('DARK' if j==0 else 'LIGHT'),font=BOLD,fill=(224,238,252))
        d.text((18,689),'Independent contact study | enlarged 2.29x | illustrative timing, no hit event',font=FONT,fill=(180,201,220))
        enc.stdin.write(im.tobytes())
        if i==13: im.save(R/'impact_detail.png')
    enc.stdin.close();assert enc.wait()==0
