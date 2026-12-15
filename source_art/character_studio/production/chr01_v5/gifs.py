from PIL import Image,ImageDraw
import json,sys
from pathlib import Path
p=Path(sys.argv[1])
data=json.loads((p/'audit.json').read_text())
dest=p/'GIF'
dest.mkdir(exist_ok=True)
dirs=['SE','SW','NE','NW']
def save(name,imgs):
 imgs[0].save(dest/(name+'.gif'),save_all=True,append_images=imgs[1:],duration=100,loop=0,disposal=2)
def view(sprites,labels,size=240):
 frame=Image.new('RGB',(size*len(labels),size+20),'#232634')
 for i,im in enumerate(sprites):
    a=im.convert('RGBA').copy()
    a.thumbnail((size,size),Image.Resampling.LANCZOS)
    frame.paste(a,(i*size+(size-a.width)//2,(size-a.height)//2),a)
    ImageDraw.Draw(frame).text((i*size+10,size),labels[i],fill='#ebdabe')
 return frame
allframes=[]
for j,d in enumerate(dirs):
 a=Image.open(p/(d+'.png'))
 frames=[a.crop((i%6*280,i//6*280,i%6*280+280,i//6*280+280)) for i in range(36)]
 allframes.append(frames)
 imgs=[view([im],[d+' '+str(i+1)]) for i,im in enumerate(frames)]
 for k,seq in data['clips'].items():
    save(d+'-'+k,[imgs[i] for i in seq])
 save(d+'-all',imgs)
 raw=Image.open(Path(__file__).resolve().parent/'source'/('ATLAS0'+str(j+1)+'_'+d+'.png'))
 save(d+'-before-after',[view([raw.crop(tuple(data['frames'][j*36+i]['box'])),im],['Source','RGBA'],200) for i,im in enumerate(frames)])
sync=[view([f[i] for f in allframes],dirs) for i in range(36)]
save('comparison',sync)
save('transitions',[sync[i] for name in 'Idle Run Idle Attack Idle Cast Idle Hit Idle Defeat Idle Victory Idle'.split() for i in data['clips'][name]])
