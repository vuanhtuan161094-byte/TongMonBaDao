from intake import *
import sys
import numpy as np
from PIL import Image
base=Path(__file__).resolve().parent
out=Path(sys.argv[1])
src=base/'source'
ledger(out)
extract(src,out,None)
data=json.loads((out/'audit.json').read_text())
data.update(canvas=280,anchor=[140,244],clips={})
start=0
for name,poses in POSES.items():
 data['clips'][name]=list(range(start,start+len(poses)))
 start+=len(poses)
data['ms']=[100]*36
data['timing']='10 fps preview from AS48_V3.tres; CHR01 gameplay timing unconfirmed'
for d in VIEWS:
 folder=out/atlas(d)
 sheet=Image.new('RGBA',(1680,1680))
 group=[r for r in data['frames'] if r['atlas']==atlas(d)]
 for i,r in enumerate(group):
    im=Image.open(folder/(r['frame']+'.rgba.png'))
    a=np.asarray(im)[:,:,3]
    y,x=np.where(a>140)
    left,top,right,bottom=im.getbbox()
    # Robust torso axis, avoiding the staff and flying ends of the robe.
    torso=x[(y>top+.36*(bottom-top))&(y<top+.66*(bottom-top))]
    root=round(float(np.median(torso)))
    if i==0:
        bias=round(float(np.median(x[y>bottom-10])))-root
    root+=bias
    lift=max(0,min(18,195-bottom)) if 6<=i<12 else 0
    ox,oy=140-root,244-bottom-lift
    ox=max(3-left,min(277-right,ox))
    assert oy+top>0
    canvas=Image.new('RGBA',(280,280))
    canvas.alpha_composite(im,(ox,oy))
    assert canvas.getchannel('A').getbbox()==(left+ox,top+oy,right+ox,bottom+oy)
    canvas.save(folder/(r['frame']+'.final.png'))
    sheet.paste(canvas,(i%6*280,i//6*280))
    r.update(translation=[ox,oy],ground_anchor=[140,244],lift=lift,
        classification='REPAIRABLE',source_height=bottom-top)
    if right==im.width and r['box'][2]==1254:r['flags'].append('sheet edge')
    if r['frame'].startswith('Run'):r['flags'].append('leg alternation / occlusion review')
    if d=='NE' and i in (26,27):r['flags'].append('weak recoil')
    if d=='NW' and i in range(18,26):r['flags'].append('free hand occluded')
 data.setdefault('idle_height',{})[d]=int(np.median([r['source_height'] for r in group[:6]]))
 sheet.save(out/(d+'.png'),optimize=True)
(out/'audit.json').write_text(json.dumps(data,indent=1)+'\n')
