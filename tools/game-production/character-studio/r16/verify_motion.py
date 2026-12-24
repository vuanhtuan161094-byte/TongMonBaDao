"""Check a 12-column R16 sheet set against the actual Godot player. Run beside sheets/."""
import ast,sys
from pathlib import Path
from PIL import Image
player=Path(sys.argv[1]) if len(sys.argv)>1 else Path('godot/src/presentation/p3/r16_motion.gd')
lines=player.read_text().splitlines()
def constant(key):
 return ast.literal_eval(next(s.split(':=',1)[1].strip() for s in lines if s.startswith('const '+key+' ')))
frames=constant('FRAMES')
actions=constant('ACTION')
assert sorted(actions.values())==list(range(len(frames)))
for name,n in actions.items():
 count=frames[n]
 with Image.open('sheets/%d.webp'%n) as sheet:
  assert sheet.mode=='RGBA'
  cols=12
  rows=(count+cols-1)//cols
  w,h=sheet.width//cols,sheet.height//rows
  assert (w*cols,h*rows)==sheet.size
  alpha=sheet.getchannel('A')
  margin=min(w,h)
  for i in range(cols*rows):
   x,y=i%cols*w,i//cols*h
   box=alpha.crop((x,y,x+w,y+h)).getbbox()
   if i>=count:
    assert box is None,(name,i,'nonempty padding')
    continue
   assert box is not None,(name,i,'empty')
   l,t,r,b=box
   margin=min(margin,l,t,w-r,h-b)
  print(name,count,w,h,margin)
  assert margin>=1,(name,'edge contact')
print(sum(frames),'frames checked')
