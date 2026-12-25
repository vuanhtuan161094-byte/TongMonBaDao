"""CJ09 source-font audit; no runtime or font binaries in review outputs."""
import argparse, hashlib, io, json, os, pathlib, tempfile, unicodedata, urllib.request, urllib.parse
from PIL import Image, ImageDraw, ImageFont, features
from fontTools.ttLib import TTFont

ROOT=pathlib.Path(__file__).resolve().parent

def sha(b): return hashlib.sha256(b).hexdigest()
def git_blob(b): return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def download(m,f,filename,blob):
    url=f'https://raw.githubusercontent.com/google/fonts/{m["revision"]}/ofl/{f["id"]}/{urllib.parse.quote(filename)}'
    with urllib.request.urlopen(url,timeout=45) as r: b=r.read()
    if git_blob(b)!=blob: raise ValueError('Git blob mismatch: '+filename)
    return b

def required():
    chars=set('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789Đđ')
    for c in 'aăâeêioôơuưyAĂÂEÊIOÔƠUƯY':
        for mark in ('','\u0300','\u0301','\u0303','\u0309','\u0323'):
            chars.add(unicodedata.normalize('NFC',c+mark))
    return chars

def draw_board(name,raw,titles,sizes,output,weight=None):
    assert features.check('raqm'), 'RAQM required for shaping'
    tt=TTFont(io.BytesIO(raw)); cmap=tt.getBestCmap()
    missing=sorted(c for c in required() if ord(c) not in cmap or cmap[ord(c)]=='.notdef')
    marks=[hex(c) for c in (0x300,0x301,0x303,0x309,0x323,0x302,0x306,0x31b) if c not in cmap]
    fonts={s:ImageFont.truetype(io.BytesIO(raw),s,layout_engine=ImageFont.Layout.RAQM) for s in sizes}
    if weight is not None:
        for f in fonts.values(): f.set_variation_by_axes([weight])
    label=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',16)
    w,h=1280,2160; im=Image.new('RGB',(w,h),'#e4efeb'); d=ImageDraw.Draw(im)
    d.rectangle((0,0,w,106),fill='#173d40'); d.text((30,15),name+'  |  CJ09 typography audition',font=label,fill='#fff2cf'); d.text((30,48),'Actual font · 1× pixels · RAQM · language vi · no fallback',font=label,fill='#d7e5df')
    xs=[44,430,820]; rows=[]
    for x,s in zip(xs,sizes): d.text((x,118),f'{s}px',font=label,fill='#375957')
    for i,t in enumerate(titles):
        y=155+i*82
        if i%2==0:d.rectangle((22,y-5,w-22,y+75),fill='#d3e5df')
        for x,s in zip(xs,sizes):
            f=fonts[s]; opts={'language':'vi','direction':'ltr'}
            box=f.getbbox(t,**opts); bw=box[2]-box[0]; bh=box[3]-box[1]
            d.text((x-box[0],y+(75-bh)//2-box[1]),t,font=f,fill='#173d40',**opts)
            # Compare normalized and decomposed shaped metrics, not a proof of visual equality.
            nfd=unicodedata.normalize('NFD',t)
            advance=f.getlength(t,**opts); nfd_adv=f.getlength(nfd,**opts)
            rows.append({'title':t,'size':s,'bbox':box,'advance':advance,'nfd_advance_delta':round(nfd_adv-advance,4),'kern_delta':round(advance-f.getlength(t,features=['-kern'],**opts),4),'fits_column':bw<=365 and bh<=75})
    d.text((30,1810),'Vietnamese vowel + tone grid / uppercase and lowercase',font=label,fill='#375957')
    f=fonts[32]
    for i,c in enumerate('aăâeêioôơuưy'):
        forms=' '.join(unicodedata.normalize('NFC',v+m) for v in (c,c.upper()) for m in ('','\u0300','\u0301','\u0303','\u0309','\u0323'))
        x=30+(i%2)*625; y=1840+(i//2)*48
        d.text((x,y),forms,font=f,fill='#173d40',language='vi')
    d.text((30,2132),'Đ đ   |   visual review pending; font files excluded',font=label,fill='#375957')
    im.save(output)
    return {'font':name,'sha256':sha(raw),'cmap_missing':missing,'missing_combining_marks':marks,'rows':rows,'overflow_count':sum(not r['fits_column'] for r in rows)}

def main():
    p=argparse.ArgumentParser(); p.add_argument('--manifest',type=pathlib.Path,default=ROOT/'font_candidates.json');p.add_argument('--out',type=pathlib.Path,required=True);p.add_argument('--baseline',type=pathlib.Path);args=p.parse_args()
    m=json.loads(args.manifest.read_text()); args.out.mkdir(parents=True,exist_ok=True)
    results=[]
    if args.baseline:
        results.append(draw_board('Noto Serif Bold — local baseline only',args.baseline.read_bytes(),m['titles'],m['sizes_px'],args.out/'Baseline_Noto.png'))
    else:
        for f in m['fonts']:
            b=download(m,f,f['file'],f['blob']); license_bytes=download(m,f,'OFL.txt',f['license_blob'])
            assert len(b)==f['bytes'] and b'SIL OPEN FONT LICENSE Version 1.1' in license_bytes
            (args.out/(f['id']+'_OFL.txt')).write_bytes(license_bytes)
            result=draw_board(f['file'],b,m['titles'],m['sizes_px'],args.out/(f['id']+'.png'),f.get('weight')); result['source_blob']=f['blob'];results.append(result)
    report={'source_sha':os.environ.get('GITHUB_SHA'),'mode':'local_baseline_only' if args.baseline else 'eight_upstream_font_audition','render_engine':'Pillow RAQM/FreeType/HarfBuzz','title_count':len(m['titles']),'sizes':m['sizes_px'],'results':results}
    (args.out/'metrics.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n'); assert all(not r['cmap_missing'] for r in results)
    (args.out/'SHA256SUMS.txt').write_text(''.join(sha(p.read_bytes())+'  '+p.name+'\n' for p in sorted(args.out.iterdir()) if p.is_file() and p.name!='SHA256SUMS.txt'))
if __name__=='__main__':main()
