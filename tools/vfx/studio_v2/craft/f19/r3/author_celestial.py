#!/usr/bin/env python3
"""Original editable silver-jade sword / spirit case art. No reference pixels copied.
The 10 profiles are paired in a 20-sword fan; color is subordinate to the silver silhouette.
"""
from pathlib import Path
import math, argparse, cairosvg
from PIL import Image, ImageDraw, ImageFont
C=['#81d4c2','#e5a0a3','#dbbf82','#c9dff1','#81bfe7']
N=['Moc_Lien','Moc_Diep','Hoa_Phuong','Hoa_Lien','Tho_Son','Tho_Long','Kim_Vu','Kim_Van','Thuy_Luu','Thuy_Nguyet']

def defs(ac):
 return f'''<defs>
 <linearGradient id="metal"><stop stop-color="#344b64"/><stop offset=".11" stop-color="#d5e3ee"/><stop offset=".24" stop-color="#fff"/><stop offset=".43" stop-color="#9dafc8"/><stop offset=".55" stop-color="#e9f6ff"/><stop offset=".73" stop-color="#536b89"/><stop offset=".89" stop-color="#f6fbff"/><stop offset="1" stop-color="#8fa2bb"/></linearGradient>
 <linearGradient id="glass"><stop stop-color="#729eb8" stop-opacity=".35"/><stop offset=".13" stop-color="#f0ffff" stop-opacity=".95"/><stop offset=".38" stop-color="{ac}" stop-opacity=".34"/><stop offset=".49" stop-color="#d6f4ff" stop-opacity=".78"/><stop offset=".55" stop-color="#81a8c5" stop-opacity=".21"/><stop offset=".82" stop-color="{ac}" stop-opacity=".46"/><stop offset=".96" stop-color="#ecffff" stop-opacity=".95"/><stop offset="1" stop-color="#799db9" stop-opacity=".66"/></linearGradient>
 <linearGradient id="grip" x2="1" y2="0"><stop stop-color="#4b607a"/><stop offset=".22" stop-color="#d0e3ef"/><stop offset=".52" stop-color="#e8f7ff"/><stop offset=".79" stop-color="#9cbbd1"/><stop offset="1" stop-color="#405a78"/></linearGradient>
 <radialGradient id="gem" cx=".36" cy=".28" r=".8"><stop stop-color="#f4ffff"/><stop offset=".25" stop-color="{ac}"/><stop offset=".7" stop-color="#466d93"/><stop offset="1" stop-color="#26384b"/></radialGradient>
 <linearGradient id="veil" x1="0" y1="1" x2="0" y2="0"><stop stop-color="#d5f0ff" stop-opacity=".55"/><stop offset=".45" stop-color="{ac}" stop-opacity=".10"/><stop offset="1" stop-color="#c9ecff" stop-opacity=".38"/></linearGradient>
 </defs>'''
def path(d,fill='url(#metal)',stroke='#d8e7f4',sw=2,extra=''):
 return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round" {extra}/>'
def group(s,tr):return f'<g transform="{tr}">{s}</g>'
def gem(x,y,r=10):
 return f'<ellipse cx="{x}" cy="{y}" rx="{r*.84}" ry="{r*1.22}" fill="url(#metal)" stroke="#e5f5ff" stroke-width="2"/><ellipse cx="{x}" cy="{y}" rx="{r*.65}" ry="{r*.92}" fill="url(#gem)"/><path d="M{x-r*.3} {y-r*.55} q {r*.3} {-r*.25} {r*.6} 0" fill="none" stroke="#f0ffff" stroke-width="1.5"/>'

def petal(length,width):
 return path(f'M0 0 C{-width} {-length*.25} {-width*.6} {-length*.73} 0 {-length} C{width*.7} {-length*.73} {width} {-length*.25} 0 0 Z')+path(f'M0 -4 Q{-width*.26} {-length*.4} 0 {-length+5}','none','#536e8d',1.5)

# Ten deliberately distinct silhouettes. Coordinates are in a 320 x 1152 master canvas.
def blade(i):
 g=i//2; k=i%2; ac=C[g]; cx=160
 w=[22,18,23,25,31,27,19,21,17,24][i]; tip=38; root=805; shoulder=145+20*(i%3)
 if i in [1,8]:
  outline=f'M160 38 Q{160-w*.32} 143 {160-w*.85} 278 C{160-w*1.03} 435 {160-w*.65} 605 {160-w} 770 L147 805 L173 805 L{160+w} 770 C{160+w*.65} 605 {160+w*1.03} 435 {160+w*.85} 278 Q{160+w*.32} 143 160 38 Z'
 elif i in [4,5]:
  outline=f'M160 38 L{160-w*.72} 142 L{160-w*.88} 462 L{160-w} 735 L{160-w*.65} 805 L{160+w*.65} 805 L{160+w} 735 L{160+w*.88} 462 L{160+w*.72} 142 Z'
 else:
  outline=f'M160 38 Q{160-w*.45} 110 {160-w*.70} {shoulder} L{160-w*.88} 680 Q{160-w*1.16} 754 {160-w*.60} 805 L{160+w*.60} 805 Q{160+w*1.16} 754 {160+w*.88} 680 L{160+w*.70} {shoulder} Q{160+w*.45} 110 160 38 Z'
 s=defs(ac)+path(outline,'url(#glass)','#345673',7)+path(outline,'none','#e0f7ff',2.6)
 # Facets and central ridge with actual see-through negative spaces.
 s+=path(f'M160 43 L{160-w*.44} {shoulder+28} L{160-w*.52} 742 L160 794 L{160+w*.54} 742 L{160+w*.40} {shoulder+28} Z','url(#veil)','#e8ffff',1.2)
 s+=path('M160 48 L160 794','none','#f4ffff',2.2)
 for sign in [-1,1]:
  s+=path(f'M{160+sign*w*.49} {shoulder} Q{160+sign*w*.76} 420 {160+sign*w*.60} 724','none','#b9e6fa',1.6)
  # etched rising cloud lines, brighter near guard
  for j in range(5):
   y=710-j*83; x=160+sign*w*.23
   s+=path(f'M{x} {y} q{sign*8} -11 {sign*2} -23 q{-sign*8} -8 0 -19','none',ac,1.7, 'opacity=".82"')
 # elaborate silver floral filigree at root, not merely straight line handles
 s+=path('M160 815 C128 792 137 764 119 740 C141 744 147 724 160 700 C173 724 179 744 201 740 C183 764 192 792 160 815 Z','url(#metal)','#d5e5f5',2)
 s+=path('M160 793 Q137 772 160 731 Q183 772 160 793 Z','url(#gem)','#ebf9ff',2)
 # guards by element: leaf, flame, mountain/dragon, cloud wings, flowing waves
 motifs=[
  'M160 821 C138 793 104 792 77 753 C79 789 111 818 137 833 C112 840 94 828 68 836 C104 858 137 848 160 854 Z',
  'M160 820 C143 790 121 795 96 766 C108 791 95 797 78 783 C95 828 126 831 144 837 L121 858 Q148 853 160 850 Z',
  'M160 824 C137 810 140 770 111 750 C121 787 86 784 76 748 C66 799 98 830 133 842 Q95 847 88 865 Q136 864 160 851 Z',
  'M160 823 C135 803 124 772 105 758 C117 788 111 806 86 795 C62 782 64 773 57 769 C60 815 100 843 145 844 L122 861 L160 852 Z',
  'M160 821 L137 792 L117 798 L102 767 L91 790 L62 786 L92 824 L129 844 L108 866 L160 855 Z',
  'M160 825 C121 789 100 796 94 778 C93 758 112 749 124 769 Q92 744 78 765 Q62 789 83 816 Q99 836 135 844 L117 865 L160 855 Z',
  'M160 821 C125 817 96 786 51 768 C75 791 78 810 99 824 L62 815 Q103 855 145 848 L132 868 L160 854 Z',
  'M160 821 C133 814 111 788 82 786 Q54 785 54 808 Q61 830 84 817 Q72 814 76 803 Q99 816 111 838 Q88 839 77 852 Q131 866 160 851 Z',
  'M160 825 Q134 802 139 776 Q111 777 108 800 Q79 800 58 775 Q70 820 111 832 Q83 838 75 859 Q120 844 160 854 Z',
  'M160 823 C133 813 118 786 130 758 C101 772 91 804 108 824 Q65 816 52 797 Q69 841 118 846 L96 868 Q142 865 160 852 Z']
 m=motifs[i]; guard=path(m,'url(#metal)','#4e6988',3)+path(m,'none','#eafaff',1.5)
 guard+=path('M153 839 Q124 825 96 806 Q119 837 148 845','none',ac,3)
 s+=guard+group(guard,'translate(320 0) scale(-1 1)')
 for angle in [-59,-31,0,31,59]:s+=group(petal(40+(i%3)*8,12+(i%2)*3),f'translate(160 827) rotate({angle})')
 s+=gem(160,823,14)
 # elegant long handgrip and carved pommel
 s+=path('M145 848 Q160 858 175 848 L171 1008 Q160 1024 149 1008 Z','url(#grip)','#536c8a',3)
 for y in range(868,1001,15):s+=path(f'M149 {y+8} L172 {y-5}','none','#f1f9ff',2.4)+path(f'M149 {y+12} L172 {y-1}','none','#7192ac',1.4)
 for y in [854,1006]:s+=path(f'M141 {y} Q160 {y+10} 179 {y} L176 {y+10} Q160 {y+19} 144 {y+10} Z','url(#metal)','#b7d4ec',1.5)
 s+=path('M149 1019 Q126 1035 140 1054 L160 1076 L180 1054 Q194 1035 171 1019 Z')+gem(160,1043,9)
 # thread and silk pennant deliberately off-axis, transparent, not a thick tassel.
 s+=path('M171 1057 C192 1054 209 1079 202 1092 C196 1104 183 1095 190 1084','none','#b5d5eb',2.8)
 s+=path('M202 1092 Q223 1105 234 1136 Q214 1126 198 1100 Z','url(#veil)',ac,1.3)
 return f'<svg xmlns="http://www.w3.org/2000/svg" width="320" height="1152" viewBox="0 0 320 1152">{s}</svg>'

def case(i):
 s=defs('#82c8eb')
 if i==0:
  d='M256 52 C225 75 190 82 175 120 C181 213 169 397 185 503 Q204 580 256 657 Q308 580 327 503 C343 397 331 213 337 120 C322 82 287 75 256 52 Z'
  s+=path(d,'url(#glass)','#345777',8)+path(d,'none','#dcf7ff',3)
  s+=path('M256 77 Q215 111 210 147 L212 492 Q229 560 256 615 Q283 560 300 492 L302 147 Q297 111 256 77 Z','url(#veil)','#cfeefe',2)
  for j in range(5):
   x=222+j*17;s+=path(f'M{x} 143 L{x} 510 Q256 570 256 618','none','#b8dfef',2.2,'opacity=".72"')
  for y in [164,278,392,505]:s+=path(f'M205 {y} Q256 {y+28} 307 {y} Q256 {y-28} 205 {y} Z','none','#d7f3ff',2)
  s+=gem(256,128,17)+gem(256,555,17)
 elif i in [1,2]:
  # filigree translucent shell shaped as a curved long petal, sharing the 256,628 hinge
  d='M256 628 C220 570 182 515 177 424 C177 330 196 221 184 128 C210 103 229 69 255 54 Q278 128 269 225 C259 359 276 520 256 628 Z'
  m=path(d,'url(#glass)','#345c7d',7)+path(d,'none','#dff7ff',2.8)
  m+=path('M253 82 Q220 149 219 287 Q209 431 256 604','none','#d4f1ff',3)
  for y in [163,230,307,384,464,533]:
   m+=path(f'M223 {y+27} Q188 {y} 224 {y-27} Q257 {y} 223 {y+27} Z','url(#veil)','#ceeafa',2)
   m+=path(f'M223 {y+15} Q209 {y} 223 {y-15} Q237 {y} 223 {y+15} Z','none','#6f9fc5',1.4)
  s+=m if i==1 else group(m,'translate(512 0) scale(-1 1)')
 else:
  # layered lotus-shaped hinge, not a metallic box lock
  for a in range(0,360,45):s+=group(petal(53,20),f'translate(256 628) rotate({a})')
  s+='<circle cx="256" cy="628" r="34" fill="url(#glass)" stroke="#e2f9ff" stroke-width="3"/><circle cx="256" cy="628" r="22" fill="none" stroke="#95b9d7" stroke-width="2"/>'+gem(256,628,16)
 return f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="768" viewBox="0 0 512 768">{s}</svg>'

def generate(out):
 out.mkdir(parents=True,exist_ok=True)
 for i,n in enumerate(N):
  s=blade(i);(out/f'sword_{i:02d}.svg').write_text(s);cairosvg.svg2png(bytestring=s.encode(),write_to=str(out/f'sword_{i:02d}.png'))
 for i,n in enumerate(['spine','door_left','door_right','clasp']):
  s=case(i);(out/f'{n}.svg').write_text(s);cairosvg.svg2png(bytestring=s.encode(),write_to=str(out/f'{n}.png'))
 # Master review against dark and light, actual unchanged source art.
 font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
 im=Image.new('RGB',(1440,1140),'#131e2c'); d=ImageDraw.Draw(im)
 d.text((36,18),'F19 R3  /  ETHEREAL CELESTIAL SWORDS  /  10 EDITABLE MASTERS',font=font,fill='#e8f3ff')
 for i,n in enumerate(N):
  x=20+i*140; a=Image.open(out/f'sword_{i:02d}.png').convert('RGBA'); a.thumbnail((125,510),Image.Resampling.LANCZOS)
  im.paste(a,(x+(125-a.width)//2,55),a);d.text((x+10,568),n.replace('_',' '),font=font,fill='#d0e3f5')
 d.rectangle((0,610,1440,1140),fill='#9ca9a0')
 for i,n in enumerate(['spine','door_left','door_right','clasp']):
  a=Image.open(out/f'{n}.png').convert('RGBA'); a.thumbnail((320,465),Image.Resampling.LANCZOS); im.paste(a,(32+i*350+(320-a.width)//2,635),a);d.text((120+i*350,1105),n,font=font,fill='#203448')
 im.save(out/'master_review.jpg',quality=94)
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('out',type=Path);generate(p.parse_args().out)
