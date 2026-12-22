#!/usr/bin/env python3
"""Apply Studio V2 craft upgrades to the exact original F10 source, non-destructively.
No game, asset registry, timing, gameplay, or runtime import changes.
"""
import argparse, hashlib, json, shutil, zipfile
from pathlib import Path
SHA='2e994cc41b497d225ae9d88fd0cf1506bb1a4ad2b5baa3ea15d0e34ee82fa8aa'
HERE=Path(__file__).resolve().parent

def replace(s,a,b):
    if s.count(a)!=1: raise ValueError('source anchor mismatch: '+a[:85])
    return s.replace(a,b,1)

def prepare(archive,out):
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=SHA: raise ValueError('original F10 archive SHA mismatch')
    if out.exists() and any(out.iterdir()): raise ValueError('use a fresh output directory')
    out.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(archive) as z:
        if z.testzip(): raise ValueError('bad ZIP CRC')
        for i in z.infolist():
            if Path(i.filename).name!=i.filename or i.is_dir(): raise ValueError('unexpected archive member')
            (out/i.filename).write_bytes(z.read(i))
    shutil.copyfile(out/'rain.cpp',out/'rain_original.cpp')
    shutil.copyfile(out/'impact.hpp',out/'impact_original.hpp')
    shutil.copyfile(out/'post.hpp',out/'post_original.hpp')
    shutil.copyfile(HERE/'craft_material.hpp',out/'craft_material.hpp')
    s=(out/'rain.cpp').read_text()
    # Existing source order retained; expose reusable functions before actual callers.
    s=replace(s,'void sigil(V o,float R,float rot,float opacity,float black,V col,bool main){','void craft_ground_impact();\nvoid sigil(V o,float R,float rot,float opacity,float black,V col,bool main){')
    s=replace(s,' float lit=(.53+.54*sq(sin(n*16+q*4+v*3))) * opacity;', ''' float az=atan2(v,u);float phase=main?ramp(1.37,2.39,t):ramp(.02,.54,t);
 float progress=sat(phase*1.26f-.22f*(az+pi)/T);
 float sector=e((progress-r*.22f)*3.2f);
 float flow=.5f+.5f*sin(az*8.f-r*12.f-t*7.2f+n*3.8f);
 float lit=(.40f+.43f*sector+.26f*flow)*opacity;''')
    s=replace(s,'(flame*217+fiss*432)','(flame*100+fiss*160)')
    s=replace(s,'glint(p,26+R*.06,col*(247*f));if(main)glow(p+V{0,-30,0},27,139,col*(41*f));', '''float phase=main?ramp(1.37,2.39,t):ramp(.02,.54,t);
 float active=e((phase*1.27f-i/8.f)*4.f);
 glint(p,19+R*.045,col*(194*f*active));if(main)glow(p+V{0,-30,0},23,115,col*(35*f*active));''')
    s=replace(s,' glow(cen,344,169,aqua*(17*open)+honey*(36*f));',' glow(cen,344,169,aqua*(17*open)+honey*(23*f));\n craft_ground_impact();')
    s=replace(s,'void blade(Blade b,int id,float phase){','void craft_blade_pixel(V&,V,V,float,float,float);\nvoid blade(Blade b,int id,float phase){')
    s=replace(s,''' float cov=sat(max(c.x,max(c.z,c.y))/172.f);
 float scan=pulse(v-300-171*sin(phase*.65),24);
 V tint=V{.84,.84,.84}+hue*(.34f+.28f*scan);
 if(v<140)tint={1.17,1.09,1.04};
 img[j][i]=img[j][i]*(1-.93f*f*cov)+c*tint*f;''',' craft_blade_pixel(img[j][i],c,hue,v,phase,f);')
    s=replace(s,'void wake(int i,Blade b){','#include "craft_material.hpp"\nvoid wake_original(int i,Blade b){')
    s=replace(s,'for(auto [z,i]:order)wake(i,path(i,t));','for(auto [z,i]:order)craft_wake(i,path(i,t));')
    s=replace(s,' line(start,tail,10,c*(f*55*k));\n line(start,tail,2.7,c*(f*203*k));',' vector<V> ribbon={start,start-d*(36+173*k*k)*.38f+normal(d)*4.f,tail};\n craft_ribbon(ribbon,c,9.f,f*k,t,j+9*b);')
    s=replace(s,' glint(foot,61*alpha,mix(c,white,.32)*(alpha*372));\n glow(foot,94,33,c*(97*alpha));',' float contactPeak=exp(-g*18.f);\n glint(foot,48*alpha,mix(c,white,.32)*(alpha*240+contactPeak*72));\n glow(foot,80+g*90,30+g*32,c*(61*alpha));')
    s=replace(s,'base();floorfx();accent();frost();flock();rain();heaven();strike();scatter();','base();craft_capture_base();floorfx();accent();frost();flock();rain();heaven();strike();scatter();')
    (out/'rain.cpp').write_text(s)
    s=(out/'impact.hpp').read_text()
    s=replace(s,'glow(cen,518,344,amber*(172*peak+11*tail));glint(cen,322*peak,pearl*605);','glow(cen,300,150,amber*(104*peak+7*tail));glint(cen,235*peak,pearl*525);')
    s=replace(s,'sprite(cen,16,1,528,374,0,amber*(.94*(1-e(q/.38))));','sprite(cen,16,1,400,280,0,amber*(.72*(1-e(q/.38))));')
    (out/'impact.hpp').write_text(s)
    s=(out/'post.hpp').read_text()
    s=replace(s,'V v=img[y*4+i][x*4+j];a=a+v*(sat((max(v.x,v.z)-94)/128)/16);','V v=craft_positive(img[y*4+i][x*4+j]-craft_base[y*4+i][x*4+j]);float peak=max(v.x,max(v.y,v.z));a=a+v*(e((peak-68.f)/178.f)/16.f);')
    s=replace(s,'z*(r==1?.246:.267)','z*(r==1?.20f:.155f)')
    s=replace(s,'float w=sat((peak-260)/540)*.92','float w=sat((peak-320)/720)*.64')
    (out/'post.hpp').write_text(s)
    receipt={"source_archive_sha256":SHA,"mode":"offline candidate","original_files_preserved":True,"changed":["rain.cpp","impact.hpp","post.hpp","craft_material.hpp"],"timing_unchanged":"original 60Hz source clock, final impact 4.35s, original camera and trajectories","limitations":"RGB source; no alpha-export or native/gameplay proof"}
    (out/'craft_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--archive',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();prepare(a.archive,a.out)
