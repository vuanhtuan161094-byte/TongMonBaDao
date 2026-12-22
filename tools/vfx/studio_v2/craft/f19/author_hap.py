#!/usr/bin/env python3
"""Original editable 2D lacquer / jade sword-case masters. No rejected F19 meshes.
Drawn as independent spine, two hinged doors and crown ornament in SVG.
PNG master is true straight RGBA; PNG exports retain common 512x768 canvas/pivot.
"""
from pathlib import Path
import argparse, math
import numpy as np
from PIL import Image, ImageDraw
import cairosvg
W,H=512,768
DEFS='''<defs>
 <linearGradient id="gold" x1="0" y1="0" x2="1" y2=".28"><stop offset="0" stop-color="#503015"/><stop offset=".16" stop-color="#8b5724"/><stop offset=".32" stop-color="#ebbd6b"/><stop offset=".41" stop-color="#fff2bd"/><stop offset=".54" stop-color="#a26b32"/><stop offset=".73" stop-color="#d5a451"/><stop offset=".88" stop-color="#70421c"/><stop offset="1" stop-color="#d0a65c"/></linearGradient>
 <linearGradient id="edge" x1="0" y1="0" x2="1" y2="0"><stop stop-color="#35241a"/><stop offset=".28" stop-color="#ad7e36"/><stop offset=".49" stop-color="#f4d08c"/><stop offset=".65" stop-color="#6b451f"/><stop offset="1" stop-color="#1e1f19"/></linearGradient>
 <linearGradient id="lacquer" x1=".08" y1="0" x2=".94" y2=".27"><stop stop-color="#0a1a1b"/><stop offset=".15" stop-color="#123a3b"/><stop offset=".30" stop-color="#326568"/><stop offset=".46" stop-color="#102b31"/><stop offset=".78" stop-color="#081a23"/><stop offset="1" stop-color="#20565a"/></linearGradient>
 <linearGradient id="jade" x1="0" y1="0" x2=".95" y2=".4"><stop stop-color="#092b32"/><stop offset=".22" stop-color="#3b9383"/><stop offset=".38" stop-color="#8fcead"/><stop offset=".55" stop-color="#2b6f67"/><stop offset=".74" stop-color="#10383f"/><stop offset="1" stop-color="#397c75"/></linearGradient>
 <linearGradient id="inside" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#040b0d"/><stop offset=".48" stop-color="#1c3436"/><stop offset="1" stop-color="#071111"/></linearGradient>
 <radialGradient id="gem" cx=".36" cy=".26" r=".8"><stop stop-color="#e0fff0"/><stop offset=".17" stop-color="#95debd"/><stop offset=".53" stop-color="#297b72"/><stop offset="1" stop-color="#092d3c"/></radialGradient>
 <linearGradient id="side" x1="0" y1="0" x2="1" y2="0"><stop stop-color="#8c6435"/><stop offset=".16" stop-color="#d6aa5a"/><stop offset=".32" stop-color="#3c483c"/><stop offset="1" stop-color="#111f23"/></linearGradient>
</defs>'''

def doc(body):return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{DEFS}{body}</svg>'

def p(d,fill='none',stroke='none',w=1,**kw):
 extra=' '.join(f'{k.replace("_","-")}="{v}"' for k,v in kw.items());return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round" {extra}/>'
def gold(d,w=3):return p(d,'none','#261d14',w+3)+p(d,'none','url(#gold)',w)+p(d,'none','#f0d39b',max(.7,w*.22),opacity='.67')
def cloud(x,y,s,flip=1):
 # Ancient ruyi relief with inner spiral, inlaid into the surface rather than a printed icon.
 d='M -34 10 C -53 -7 -43 -25 -25 -23 C -17 -45 9 -39 15 -23 C 35 -29 48 -10 33 2 C 23 14 7 9 5 -2 C 3 -10 13 -14 18 -8 M -28 7 C -19 15 -6 15 1 6 M -41 16 Q -4 30 38 13'
 return f'<g transform="translate({x} {y}) scale({flip*s} {s})">'+p(d,'none','#0b1517',6)+gold(d,2.5)+'</g>'
def leaf(x,y,a,s):
 return f'<g transform="translate({x} {y}) rotate({a}) scale({s})">'+p('M0 0 Q-18 -9 -25 -39 Q-2 -28 0 0 Q11 -27 32 -37 Q23 -9 0 0','url(#gold)','#4e351d',1.5)+p('M0 0 L-21 -31 M0 0 L25 -30','none','#f9dca1',1.2)+'</g>'
def jewel(x,y,s):
 return f'<g transform="translate({x} {y}) scale({s})">'+p('M0 -25 L17 -10 L21 6 L0 29 L-21 6 L-17 -10Z','url(#gold)','#3d2818',2)+p('M0 -19 L13 -6 L14 5 L0 20 L-14 5 L-13 -6Z','url(#gem)','#8de2be',1.2)+p('M0 -19 L0 20 M-13 -6 L13 -6 L0 20','none','#c7f5d8',1,opacity='.55')+'</g>'
# Articulated spine: distinct deep cavity, rails, octagonal mouth, crown, pommel and machined relief.
back=''
back+=p('M160 87 L206 45 L308 55 L367 92 L388 153 L359 638 L294 714 L256 744 L207 708 L142 645 L119 158Z','url(#side)','#132226',4)
back+=p('M145 105 L196 69 L303 69 L358 104 L376 154 L344 631 L281 700 L256 725 L230 703 L165 632 L134 154Z','url(#gold)','#4a2d15',3)
back+=p('M157 121 L202 87 L299 87 L343 121 L361 164 L333 622 L276 682 L256 708 L237 683 L179 622 L150 163Z','url(#lacquer)','#e1be77',2)
back+=p('M177 132 L215 109 L294 109 L331 132 L344 169 L321 591 L276 640 L236 640 L190 590 L166 169Z','url(#inside)','#4c3b23',5)
back+=p('M184 132 L214 113 L295 113 L326 132 L339 169 L314 581 L272 629 L240 629 L197 581 L172 169Z','none','#52786a',2)
# Raised rim and 5 independent rail slots, dark interior with actual depth cues.
for j,col in enumerate(['#55c893','#e16a3a','#d6a341','#b38ae4','#66bdf1']):
 x=199+j*28
 back+=p(f'M{x-9} 143 L{x+9} 143 L{x+7} 500 L{x} 544 L{x-7} 500Z','#090f12','#534b33',2)
 back+=p(f'M{x-7} 150 L{x-5} 468 L{x} 502 L{x+5} 468 L{x+7} 150','none','#a78c53',2)
 back+=p(f'M{x-3} 173 L{x-2} 439 L{x} 456 L{x+2} 439 L{x+3} 173','none',col,2,opacity='.80')
 back+=p(f'M{x-10} 139 L{x} 129 L{x+10} 139 L{x} 149Z','url(#gold)','#4a2f1b',1.4)
 back+=f'<circle cx="{x}" cy="139" r="4.5" fill="{col}" stroke="#e3d9b8" stroke-width=".9"/>'
# Sculptural shoulder plates / exposed sides.
for flip in [1,-1]:
 back+=f'<g transform="translate(256 0) scale({flip} 1) translate(-256 0)">'
 back+=p('M148 112 L172 98 L180 138 L168 185 L173 540 L190 606 L213 647 L194 655 L163 621 L150 548 L134 163Z','url(#edge)','#4f331d',2)
 back+=gold('M150 128 L154 188 L163 540 Q170 593 196 626',3)
 for y in [204,304,404,504]:
  back+=p(f'M151 {y} l19 -8 l1 22 l-18 9Z','url(#gold)','#48301c',1.4)
  back+=f'<circle cx="161" cy="{y+6}" r="4" fill="#172a28" stroke="#d4ae66" stroke-width="1.5"/>'
 back+=cloud(159,566,.38)
 back+='</g>'
# Top cap has actual recessed mouth, not a floating flat lid.
back+=p('M151 116 L194 78 L303 77 L360 117 L342 147 L173 147Z','url(#gold)','#36291b',3)
back+=p('M169 116 L202 89 L298 89 L341 115 L325 133 L185 133Z','#080f14','#ddb977',2.5)
back+=p('M178 114 L205 95 L296 95 L331 114 L319 126 L191 126Z','url(#inside)','#345951',1.5)
for j in range(5):
 x=205+j*25;back+=p(f'M{x-7} 106 L{x+7} 106 L{x+9} 117 L{x-9} 117Z','#020a0f','#ad8a4c',1.1)
back+=p('M149 119 L173 147 L342 147 L362 119 L357 154 L340 163 L176 163 L154 154Z','url(#edge)','#513319',2)
back+=gold('M175 148 L338 148',2)
# bottom fitting / joint.
back+=p('M190 591 L212 622 L256 647 L301 622 L322 591 L317 643 L285 690 L256 731 L226 690 L195 643Z','url(#gold)','#422d17',3)
back+=p('M208 624 L256 659 L304 624 L292 661 L256 712 L220 661Z','url(#lacquer)','#e0b66e',2)
back+=jewel(256,666,.72)
back+=gold('M222 651 Q256 636 290 651 M232 690 L256 721 L279 690',2.5)
# Each door is designed as an elongated sculpted shield, closing against the center seam.
# Door pivot (256,625) shared; right is an exact mirrored sculpt of the left.
left=p('M151 151 L183 119 L229 133 L256 151 L256 616 L224 643 L202 624 L169 596 L155 546Z','url(#gold)','#3b2819',3)
left+=p('M162 156 L185 133 L225 145 L247 159 L246 608 L223 631 L203 613 L180 590 L168 538Z','url(#lacquer)','#e7c580',2)
left+=p('M172 172 L189 151 L220 158 L237 170 L236 594 L223 614 L193 587 L181 535Z','url(#jade)','#73512e',2)
left+=p('M181 190 L192 166 L220 174 L229 184 L228 580 L222 597 L201 578 L190 531Z','url(#lacquer)','#bf9d60',1.4)
# spine detail: subtle serpentine relief and engraved flowing cloud designs.
left+=gold('M187 198 Q228 218 210 250 C180 284 192 317 218 335 C238 352 215 384 199 410 C182 444 199 479 223 495',3.4)
left+=gold('M195 201 Q217 215 202 240 C184 262 185 286 199 302 M204 426 C221 443 228 465 213 483',1.8)
for x,y,s,fl in [(204,213,.58,1),(202,274,.65,-1),(210,346,.65,1),(202,420,.64,-1),(214,499,.55,1)]:left+=cloud(x,y,s,fl)
for y in [185,327,541]:
 left+=p(f'M173 {y} Q195 {y-24} 236 {y-4} L237 {y+19} Q198 {y+1} 177 {y+22}Z','url(#edge)','#3e2b18',1.5)
 left+=gold(f'M178 {y+4} Q200 {y-9} 234 {y+3}',2)
left+=jewel(211,324,.63)+leaf(204,178,-16,.65)+leaf(214,542,160,.55)
left+=gold('M246 158 L245 611 M163 158 L170 536 Q176 579 202 608',2)
# raised crown antler/wing fitting, not a rectangular tube.
left+=p('M149 151 L139 131 L146 110 L169 98 L183 113 L186 139 L173 160Z','url(#gold)','#49331f',2)
left+=p('M147 130 Q155 106 168 105 L172 139 L162 149Z','url(#jade)','#cfac6b',1)
left+=p('M203 623 L219 650 L245 648 L256 619 L243 608 L223 630Z','url(#gold)','#45301a',2)
left+=f'<circle cx="244" cy="628" r="9" fill="url(#edge)" stroke="#53361a" stroke-width="2"/><circle cx="244" cy="628" r="4" fill="#32514b" stroke="#f1d191" stroke-width="1"/>'
right='<g transform="translate(512 0) scale(-1 1)">'+left+'</g>'
# Crown/lock clasp (separate). slides upward and retracts as wings unfold.
clasp=p('M256 111 L278 132 L273 166 L256 185 L239 166 L234 132Z','url(#gold)','#4c311d',2)+jewel(256,149,.67)+gold('M236 137 Q256 125 276 137 M241 169 L256 181 L271 169',2)

def generate(out):
 out.mkdir(parents=True,exist_ok=True)
 rng=np.random.default_rng(1902)
 # low-amplitude material grain plus directional hand-brushed polish, no painted new silhouette.
 for n,b in [('spine',back),('door_left',left),('door_right',right),('clasp',clasp)]:
  svg=doc(b);(out/(n+'.svg')).write_text(svg)
  png=cairosvg.svg2png(bytestring=svg.encode(),output_width=1024,output_height=1536)
  import io
  im=Image.open(io.BytesIO(png)).convert('RGBA').resize((W,H),Image.Resampling.LANCZOS)
  a=np.asarray(im).copy(); yy,xx=np.mgrid[:H,:W];grain=rng.normal(0,1,(H,W))*.018+np.sin(xx*.13+yy*.11+1.7*np.sin(yy*.021))*.012
  col=a[...,:3].astype(np.float32);col*=1+grain[...,None];a[...,:3]=np.clip(col,0,255).astype('uint8');a[a[...,3]==0]=0
  Image.fromarray(a,'RGBA').save(out/(n+'.png'))
 # common hinge makes independent open / close animation possible.
 def master(op):
  b=Image.new('RGBA',(896,768));b.alpha_composite(Image.open(out/'spine.png').convert('RGBA'),(192,0))
  for n,ang in [('door_left',op),('door_right',-op)]:
   q=Image.new('RGBA',b.size);q.alpha_composite(Image.open(out/(n+'.png')).convert('RGBA'),(192,0))
   q=q.rotate(ang,resample=Image.Resampling.BICUBIC,center=(448,628));b.alpha_composite(q)
  if op<8:b.alpha_composite(Image.open(out/'clasp.png'),(192,0))
  return b
 for name,ang in [('closed',0),('open',32)]:master(ang).save(out/(name+'.png'))
 # common scale (visible case height equal); open wings fit inside each crop.
 board=Image.new('RGB',(1440,680),(23,30,37));d=ImageDraw.Draw(board)
 for i,(name,bg) in enumerate([('closed',(19,27,34)),('open',(19,27,34)),('open',(186,190,181))]):
  x=i*480;d.rectangle((x,0,x+479,680),fill=bg);im=Image.open(out/(name+'.png'));im=im.resize((480,411),Image.Resampling.LANCZOS);board.paste(im,(x,118),im)
  d.text((x+18,16),['CLOSED MASTER','OPEN - ARTICULATED','OPEN - LIGHT GROUND'][i],fill=(240,227,197) if i<2 else (26,40,40))
 board.save(out/'master_review.jpg',quality=95)
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--out',type=Path,required=True);a=p.parse_args();generate(a.out)
