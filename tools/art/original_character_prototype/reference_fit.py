"""Original hand-authored 2D turnaround, independent of Blender output; mask fitting QA."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
import json, numpy as np, sys, hashlib
N=576; GROUND=455.584; PPU=212.132032*.55
INK='#25343a'; HAIR='#26333e'; HIGH='#3b4b57'; SKIN='#e7bb9c'; IVORY='#f0e8d3'; JADE='#2e655b'; LIGHT='#5d9380'; DARK='#1c4243'; GOLD='#c5a56a'; STEEL='#a9c4cd'
def shape(d,points,color,smooth=True,width=2):
    if smooth:
        p=points; q=[]
        for i in range(len(p)):
            a,b,c,e=[np.array(p[j%len(p)],float) for j in (i-1,i,i+1,i+2)]
            for u in np.linspace(0,1,12,endpoint=False):
                q.append(tuple(.5*((2*b)+(-a+c)*u+(2*a-5*b+4*c-e)*u*u+(-a+3*b-3*c+e)*u*u*u)))
    else:q=points
    d.polygon(q,fill=color)
    if width:d.line(q+[q[0]],fill=INK,width=width,joint='curve')
def line(d,p,c,w=2):d.line(p,fill=c,width=w,joint='curve')
def front():
    im=Image.new('RGBA',(N,N));d=ImageDraw.Draw(im)
    shape(d,[(265,413),(282,420),(282,450),(265,456),(251,451),(253,436)],DARK)
    shape(d,[(294,420),(309,414),(323,443),(319,453),(300,456),(291,447)],DARK)
    shape(d,[(248,145),(233,176),(235,226),(230,259),(250,277),(259,239),(276,207),(270,160)],HAIR)
    shape(d,[(322,145),(343,176),(342,222),(349,249),(338,276),(317,252),(306,208),(307,164)],HAIR)
    shape(d,[(266,218),(310,218),(322,245),(310,292),(325,345),(355,411),(365,433),(329,441),(291,433),(252,443),(211,434),(223,402),(252,340),(266,293),(253,246)],JADE)
    shape(d,[(278,284),(298,286),(301,334),(316,387),(326,432),(288,435),(254,437),(270,376)],IVORY)
    shape(d,[(269,292),(253,341),(232,395),(218,431),(250,436),(262,395),(279,320)],LIGHT)
    shape(d,[(301,295),(325,350),(349,402),(360,432),(330,436),(312,383),(292,319)],DARK)
    shape(d,[(259,225),(242,235),(225,259),(209,286),(205,312),(218,326),(238,325),(245,299),(257,270),(270,242)],JADE)
    shape(d,[(315,225),(333,236),(351,261),(367,287),(375,309),(363,326),(342,324),(329,298),(320,268),(308,242)],JADE)
    line(d,[(206,311),(218,317),(237,317)],GOLD,3);line(d,[(343,316),(360,318),(373,307)],GOLD,3)
    shape(d,[(212,318),(225,316),(233,327),(225,339),(213,336),(208,328)],SKIN)
    shape(d,[(348,317),(361,315),(370,326),(362,337),(350,335),(344,326)],SKIN)
    shape(d,[(355,324),(370,320),(380,331),(367,337)],GOLD,False)
    shape(d,[(368,333),(382,328),(399,355),(433,414),(429,424),(417,415),(379,366)],STEEL,False)
    line(d,[(377,336),(420,410)],'#e9eff0',2)
    shape(d,[(263,281),(311,281),(312,295),(263,295)],DARK,False)
    line(d,[(264,282),(311,282)],GOLD,2)
    shape(d,[(283,283),(292,280),(302,288),(292,297),(283,294)],GOLD,False)
    shape(d,[(291,284),(298,288),(291,293),(285,288)],LIGHT,False,0)
    shape(d,[(268,218),(282,234),(305,257),(296,265),(267,244),(258,228)],IVORY,False)
    shape(d,[(305,218),(316,225),(291,251),(272,281),(260,281),(280,251)],IVORY,False)
    line(d,[(306,220),(284,248),(262,281)],GOLD,2)
    shape(d,[(280,297),(291,298),(286,350),(278,375),(273,350)],DARK,False)
    shape(d,[(245,132),(265,113),(305,113),(330,133),(338,163),(335,190),(316,212),(288,220),(263,211),(242,190),(239,162)],SKIN)
    shape(d,[(240,158),(229,166),(233,185),(244,191),(247,178)],SKIN)
    shape(d,[(334,157),(344,166),(341,184),(331,190),(328,176)],SKIN)
    shape(d,[(242,172),(230,149),(233,124),(246,105),(267,97),(291,97),(317,101),(337,119),(346,144),(336,168),(328,149),(316,132),(305,145),(285,155),(292,132),(269,147),(246,151)],HAIR)
    shape(d,[(274,101),(270,87),(277,78),(288,75),(300,81),(305,91),(301,102)],HAIR)
    line(d,[(269,96),(304,96)],GOLD,4);line(d,[(268,91),(310,85)],GOLD,2)
    line(d,[(251,124),(270,111),(294,108)],HIGH,3);line(d,[(287,133),(312,113),(329,124)],HIGH,3)
    shape(d,[(243,149),(247,170),(246,193),(237,214),(241,183),(233,161)],HAIR)
    shape(d,[(328,147),(339,159),(338,184),(342,208),(330,190),(329,168)],HAIR)
    for cx in (269,307):
        shape(d,[(cx-13,174),(cx-6,167),(cx+6,167),(cx+13,174),(cx+5,179),(cx-7,179)],'#fff7e6',True,1)
        d.ellipse((cx-5,168,cx+5,180),fill='#4c4038');d.ellipse((cx-2,169,cx+3,177),fill=INK);d.ellipse((cx-2,169,cx,171),fill='white')
    line(d,[(255,162),(267,159),(279,161)],INK,3);line(d,[(296,161),(307,159),(319,161)],INK,3)
    line(d,[(288,180),(285,190),(289,191)],'#be8c75',2);line(d,[(280,202),(288,203),(295,201)],'#965f59',2)
    line(d,[(232,425),(252,430),(268,428)],GOLD,2);line(d,[(321,429),(340,432),(352,428)],GOLD,2)
    return im
def side():
    im=Image.new('RGBA',(N,N));d=ImageDraw.Draw(im)
    shape(d,[(272,420),(307,420),(316,448),(303,456),(265,454),(254,449),(258,437)],DARK)
    shape(d,[(274,217),(302,218),(310,252),(300,290),(316,347),(333,415),(337,434),(298,441),(257,437),(249,427),(263,363),(269,294),(263,249)],JADE)
    shape(d,[(277,289),(290,291),(290,355),(284,416),(278,436),(256,435),(261,397)],IVORY)
    shape(d,[(267,232),(283,233),(291,256),(282,280),(272,308),(261,325),(246,317),(249,292),(259,261)],JADE)
    line(d,[(246,315),(260,320),(271,309)],GOLD,3)
    shape(d,[(248,316),(259,318),(262,329),(254,338),(244,335),(241,327)],SKIN)
    shape(d,[(247,326),(258,326),(250,346),(239,382),(221,424),(225,400),(239,355)],STEEL,False)
    line(d,[(244,324),(260,328)],GOLD,4)
    line(d,[(268,287),(301,288)],GOLD,3)
    shape(d,[(267,224),(282,236),(270,250),(263,241)],IVORY,False)
    shape(d,[(312,124),(335,153),(345,190),(348,225),(346,257),(357,291),(349,310),(337,295),(330,265),(321,247),(316,206),(309,166)],HAIR)
    shape(d,[(326,158),(339,193),(337,233),(343,278),(351,299),(345,268),(346,224),(336,181)],HIGH)
    shape(d,[(264,123),(292,113),(314,125),(323,152),(316,187),(303,210),(282,221),(264,209),(252,192),(245,181),(250,172),(248,153)],SKIN)
    shape(d,[(250,157),(244,140),(253,116),(270,100),(296,96),(319,110),(335,132),(333,158),(317,187),(304,198),(305,169),(293,147),(275,137),(259,145)],HAIR)
    shape(d,[(279,100),(276,86),(286,76),(298,77),(307,88),(303,100)],HAIR)
    line(d,[(276,95),(306,95)],GOLD,4)
    shape(d,[(309,162),(319,160),(323,174),(314,184),(307,178)],SKIN)
    line(d,[(251,166),(264,163)],INK,3);line(d,[(250,173),(262,173)],INK,3)
    d.ellipse((253,171,257,177),fill=INK)
    line(d,[(251,200),(259,201)],'#965f59',2)
    line(d,[(261,431),(299,436),(333,430)],GOLD,2)
    return im
def back(f):
    im=ImageOps.mirror(f);d=ImageDraw.Draw(im)
    alpha=im.getchannel('A'); overlay=Image.new('RGBA',im.size);o=ImageDraw.Draw(overlay)
    shape(o,[(238,229),(267,216),(311,217),(338,233),(317,292),(333,354),(362,433),(291,438),(214,434),(253,348),(265,292)],JADE)
    shape(o,[(244,139),(252,114),(281,98),(314,108),(338,134),(338,168),(330,200),(339,242),(325,283),(310,266),(292,291),(276,270),(260,278),(246,243),(244,200)],HAIR)
    line(o,[(263,143),(259,190),(268,236),(275,262)],HIGH,3);line(o,[(295,123),(305,166),(303,215),(313,262)],HIGH,3)
    line(o,[(264,290),(312,290)],GOLD,3);line(o,[(230,430),(282,435),(337,432)],GOLD,2)
    overlay.putalpha(Image.fromarray(np.minimum(np.array(overlay.getchannel('A')),np.array(alpha)).astype('uint8')))
    im=Image.alpha_composite(im,overlay);im.putalpha(alpha);return im
def mask(im): return np.array(im.getchannel('A'))>=128
def iou(a,b): return float((a&b).sum()/max(1,(a|b).sum()))
def bounds_by_rows(m,ys):
    vals=[]
    for y in ys:
        xx=np.where(m[max(0,y-5):min(N,y+6)].any(axis=0))[0]
        vals.append([int(xx.min()),int(xx.max())] if len(xx) else None)
    return vals
def run(out,baseline=None,actual=None):
    out=Path(out);out.mkdir(parents=True,exist_ok=True)
    f=front(); views={'front':f,'side':side(),'back':back(f)}
    rows=[90,120,155,185,208,235,265,295,325,355,385,415,438,450]
    sheet=Image.new('RGB',(N*3,N+24),(235,237,232)); d=ImageDraw.Draw(sheet)
    report={'target':'ORIGINAL_AT10_CONCEPT_A','canvas':N,'ground_px':GROUND,'source':'original manually authored contour artwork; no third party image','sample_rows':rows,'views':{}}
    previous=json.loads(Path(__file__).with_name('reference_baseline.json').read_text())
    report['baseline_provenance']=previous['provenance']
    if actual:
        manifest=json.loads((Path(actual)/'manifest.json').read_text())
        for view in manifest['reference_views']:
            assert view['projection']=='orthographic'
            assert abs(view['ground_anchor'][0]-288)<.01 and abs(view['ground_anchor'][1]-GROUND)<.01,view
            assert abs(view['px_per_world_unit']-212.132032)<.01,view
    for j,(name,im) in enumerate(views.items()):
        im.save(out/f'concept_{name}.png');m=mask(im); data={'target_bbox':list(im.getchannel('A').getbbox()),'target_row_bounds':bounds_by_rows(m,rows),'target_mask_sha256':hashlib.sha256(np.packbits(m).tobytes()).hexdigest()}
        locked_hashes={'front':'32451f7d096db3a0c947ee7fc44e01a853fd5065284878642bd608824ddec2a7',
            'side':'8b74c864fcc030415bf522725394b4d787b54a38b14cc7a13b0a76ebd824ba18',
            'back':'1d1ed397ad347d0eded88086adb673179a3e22f95bfa5178c9bbc917921d800e'}
        assert data['target_mask_sha256']==locked_hashes[name],('CONCEPT_A_MASK_CHANGED',name)
        prev=previous['views'][name]
        data['baseline_iou']=prev['iou'];data['baseline_row_bounds']=prev['row_bounds']
        assert data['target_row_bounds']==prev['target_row_bounds'],('target raster changed; recalibrate',name)
        panel=Image.alpha_composite(Image.new('RGBA',im.size,(235,237,232,255)),im).convert('RGB');sheet.paste(panel,(j*N,24));d.text((j*N+12,7),name.upper()+' / original 2D concept',fill='#273c39')
        for label,folder in [('baseline',baseline),('actual',actual)]:
            if folder:
                src=Image.open(Path(folder)/f'jade_cultivator_ref_{name}.png').convert('RGBA')
                assert src.size==(N,N)
                a=mask(src);data[label+'_iou']=iou(m,a);data[label+'_row_bounds']=bounds_by_rows(a,rows)
                bands=[(70,120),(120,160),(160,220),(220,270),(270,340),(340,395),(395,445),(445,465)]
                data[label+'_band_diagnostics']=[{'y':[lo,hi],'iou':iou(m[lo:hi],a[lo:hi]),
                    'missing_px':int((m[lo:hi]&~a[lo:hi]).sum()),'excess_px':int((a[lo:hi]&~m[lo:hi]).sum())}
                    for lo,hi in bands]
                pix=np.full((N,N,3),[232,235,232],dtype=np.uint8);pix[m&a]=[56,135,107];pix[m&~a]=[48,135,207];pix[a&~m]=[228,118,77];Image.fromarray(pix).save(out/f'{label}_overlay_{name}.png')
        if actual:
            data['iou_delta']=data['actual_iou']-data['baseline_iou']
            data['silhouette_gate']='PASS' if data['actual_iou']>=.85 else 'BELOW_TARGET'
        report['views'][name]=data
    if actual:
        report['silhouette_gate']='PASS' if all(v['silhouette_gate']=='PASS' for v in report['views'].values()) else 'BELOW_TARGET'
        report['mean_actual_iou']=sum(v['actual_iou'] for v in report['views'].values())/3
        report['mean_baseline_iou']=sum(v['baseline_iou'] for v in report['views'].values())/3
        report['previous_r5_iou']={'front':0.7978601764129369,'side':0.8123748052526152,'back':0.7978113068866248}
        report['delta_vs_r5']={k:v['actual_iou']-report['previous_r5_iou'][k] for k,v in report['views'].items()}
        report['concept_a_mask_lock']='PASS'
        report['art_gate']='MANUAL_REVIEW_REQUIRED'
        report['landmark_gate']='NOT_MEASURED'
        # A failed art target is not a failed render; keep evidence for the next correction.
        manifest['reference_fit']={k:report[k] for k in ('silhouette_gate','mean_actual_iou','mean_baseline_iou','art_gate','landmark_gate')}
        (Path(actual)/'manifest.json').write_text(json.dumps(manifest,indent=2))
    sheet.save(out/'concept_sheet.jpg',quality=95)
    (out/'reference_fit_report.json').write_text(json.dumps(report,indent=2))
    print(json.dumps(report,indent=2))
if __name__=='__main__':run(sys.argv[1],sys.argv[2] if len(sys.argv)>2 and sys.argv[2]!='-' else None,sys.argv[3] if len(sys.argv)>3 else None)
