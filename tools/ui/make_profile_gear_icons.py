from PIL import Image,ImageDraw,ImageFilter
from pathlib import Path
import sys
S=3
N=96
atlas=Image.new('RGBA',(N*4,N*3))
# Original painted-style slot silhouettes: dark contour, layered metal/jade,
# subdued warm edge and precise highlight. Each cell is transparent.
dark='#172b2a'; gold='#b99559'; rim='#e8d2a0'; steel='#789a98'; pale='#c4ded6'; jade='#387b72'; deep='#284c48'; cloth='#753e41'; red='#be7861'
def render(k):
 im=Image.new('RGBA',(N*S,N*S)); d=ImageDraw.Draw(im)
 def xy(p): return tuple(round(v*S) for v in p)
 def poly(p,c,o=dark,w=2):
  q=[xy(a) for a in p];d.polygon(q,fill=c)
  if o: d.line(q+[q[0]],fill=o,width=max(1,round(w*S)),joint='curve')
 def line(p,c,w=2):d.line([xy(a) for a in p],fill=c,width=round(w*S),joint='curve')
 def ell(b,c,o=dark,w=2):d.ellipse(xy(b),fill=c,outline=o,width=round(w*S))
 def rect(b,c,o=dark,w=2,r=4):d.rounded_rectangle(xy(b),radius=r*S,fill=c,outline=o,width=w*S)
 def gem(x,y,r=10):
  poly([(x,y-r),(x+r,y),(x,y+r),(x-r,y)],jade,gold,2);poly([(x,y-r+3),(x+3,y),(x,y+4),(x-r+3,y)],pale,None);line([(x+3,y),(x,y+r-1)],deep,2)
 if k=='weapon':
  poly([(21,74),(30,82),(40,65),(33,58)],cloth);poly([(29,62),(35,68),(84,12),(86,6),(77,9)],steel,gold);poly([(35,62),(80,12),(83,9),(40,58)],pale,None);line([(23,51),(46,74)],gold,6);line([(25,50),(46,70)],rim,2);gem(25,76,6)
 elif k=='armor':
  poly([(30,15),(42,23),(54,23),(66,15),(82,29),(72,46),(62,39),(65,80),(31,80),(34,39),(24,46),(14,29)],deep,gold)
  poly([(34,25),(48,33),(62,25),(61,48),(48,58),(35,48)],steel,rim);poly([(31,57),(48,67),(65,57),(63,77),(33,77)],jade,gold);gem(48,43,7)
 elif k=='talisman':
  poly([(35,10),(70,20),(64,79),(44,86),(25,70),(30,42),(22,24)],gold,rim);poly([(39,19),(61,26),(55,72),(44,77),(34,67)],'#e4ca86',deep);line([(47,29),(40,43),(52,43),(42,55),(49,55),(43,68)],cloth,4);gem(49,16,6)
 elif k=='head':
  poly([(21,68),(22,37),(31,21),(48,11),(65,21),(74,37),(75,68),(61,59),(48,75),(35,59)],deep,gold);poly([(29,37),(48,19),(67,37),(61,53),(35,53)],steel,rim);poly([(21,59),(35,50),(48,58),(61,50),(75,59),(71,72),(58,66),(48,77),(38,66),(25,72)],jade,gold);gem(48,39,7)
 elif k=='cloak':
  poly([(33,13),(63,13),(65,30),(81,80),(61,74),(48,87),(33,74),(15,80),(31,30)],cloth,gold);poly([(35,24),(46,34),(35,72),(23,75)],red,None);poly([(51,34),(61,24),(73,75),(61,71)],'#422e35',None);line([(31,30),(48,38),(65,30)],rim,2);gem(48,32,6)
 elif k=='bracers':
  for x,flip in [(24,0),(57,1)]:
   poly([(x-8,20),(x+16,26),(x+13,75),(x-12,69)],deep,gold);poly([(x-5,28),(x+11,32),(x+7,64),(x-8,60)],steel,rim);line([(x-8,42),(x+12,47)],jade,5);line([(x-11,61),(x+8,66)],gold,4)
 elif k=='gloves':
  poly([(20,42),(18,23),(24,19),(30,40),(31,14),(37,13),(40,37),(44,16),(49,17),(49,41),(54,24),(60,27),(58,50),(74,47),(78,53),(61,69),(55,83),(26,77)],deep,gold);poly([(28,51),(47,42),(58,54),(51,73),(33,72)],steel,rim);gem(43,60,7)
 elif k=='belt':
  poly([(11,36),(85,36),(81,63),(15,63)],cloth,gold);line([(14,41),(82,41)],red,3);line([(15,58),(81,58)],rim,2);rect((32,29,64,70),gold,deep,3,6);rect((37,34,59,65),deep,rim,2,4);gem(48,50,10)
 elif k=='boots':
  for x in [13,51]:
   poly([(x+6,13),(x+24,15),(x+24,57),(x+30,65),(x+35,78),(x+31,84),(x+1,84),(x-2,75),(x+5,63)],deep,gold);poly([(x+8,20),(x+21,21),(x+21,49),(x+7,47)],steel,rim);line([(x+6,35),(x+22,36)],jade,5);line([(x+1,78),(x+32,78)],rim,2)
 elif k=='pendant':
  line([(27,10),(28,33),(48,47),(68,33),(69,10)],gold,3);ell((21,8,31,18),gold,rim);ell((64,8,74,18),gold,rim);poly([(48,31),(70,51),(62,76),(48,86),(34,76),(26,51)],gold,rim);gem(48,58,20);line([(48,77),(48,86)],rim,2)
 elif k=='ring':
  ell((17,28,79,85),gold,dark,3);ell((24,35,72,78),deep,rim,3);ell((32,43,64,71),'#00000000',dark,2);poly([(28,29),(36,13),(60,13),(68,29),(48,44)],gold,rim);gem(48,28,15);line([(22,49),(23,63),(34,76)],rim,3)
 return im.resize((N,N),Image.Resampling.LANCZOS)
for i,k in enumerate(['weapon','armor','talisman','head','cloak','bracers','gloves','belt','boots','pendant','ring']):
 atlas.paste(render(k),((i%4)*N,(i//4)*N))
out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('godot/art/uiux/imperial_ui02/resources/profile_gear_atlas.png')
out.parent.mkdir(parents=True,exist_ok=True)
atlas.save(out,optimize=True)
