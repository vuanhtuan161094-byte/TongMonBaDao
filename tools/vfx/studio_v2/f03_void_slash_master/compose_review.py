from pathlib import Path
import cv2,numpy as np, subprocess
from PIL import Image,ImageDraw,ImageFont
R=Path(__file__).parent
def lin(x):return np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
def srgb(x):return np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,0)**(1/2.4)-.055)
def comp(path,color):
    a=cv2.imread(str(path),cv2.IMREAD_UNCHANGED)
    a=a.astype(np.float32)/(65535 if a.dtype==np.uint16 else 255)
    rgb=lin(a[:,:,[2,1,0]])
    alpha=a[:,:,3:4]
    ground=lin(np.array(color,np.float32)/255)
    rgb=rgb*alpha+ground*(1-alpha)
    return Image.fromarray(np.uint8(np.clip(srgb(rgb),0,1)*255))

fnt=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',19)
def panel(path):
    b=Image.new('RGB',(1280,720),(12,19,31))
    b.paste(comp(path,(8,16,31)),(0,40))
    b.paste(comp(path,(201,219,192)),(640,40))
    d=ImageDraw.Draw(b)
    d.text((22,10),'VOID SLASH / DARK',font=fnt,fill=(230,245,255))
    d.text((662,10),'VOID SLASH / LIGHT',font=fnt,fill=(230,245,255))
    d.text((22,687),'Blender Cycles | independent animated surfaces | no actor',font=fnt,fill=(188,210,225))
    return b

if __name__=='__main__':
    enc=subprocess.Popen(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size','1280x720','-framerate','60','-i','-','-c:v','libx264','-preset','fast','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',str(R/'VoidSlash_Review.mp4')],stdin=subprocess.PIPE)
    for i in range(1,61):
        enc.stdin.write(panel(R/'frames'/f'rift_{i:04d}.png').tobytes())
    enc.stdin.close()
    assert enc.wait()==0
