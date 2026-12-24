"""Check the R18 pilot inputs or assess existing evidence without rerendering."""
import argparse, hashlib, json, re, subprocess, sys
from pathlib import Path

def require(ok, message):
    if not ok:
        raise ValueError(message)

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def source(a,b):
    for root,manifest,pin,folder,start,end in [
        (a,'pages.sha256','22287e230e177dbe58099b8e9fb5b535c7459486d94e4c02d84bad6d9c7b2e1a','pack',0,16),
        (b,'bridge.sha256','43e693585d88817bf88d6a189a77658d79979ae164ea9650a3c1808267041616','links',20,55)]:
        p=root/manifest
        require(sha(p)==pin, 'wrong manifest '+str(p))
        expected={f'{folder}/{i:02}_{j}.bin' for i in range(start,end) for j in range(8)}
        require({str(p.relative_to(root)) for p in (root/folder).glob('*.bin')}==expected,folder+' inventory')
        for line in p.read_text().splitlines():
            digest,name=line.split()
            require(name in expected and sha(root/name)==digest,'wrong page '+name)
            expected.remove(name)
        require(not expected,'incomplete '+manifest)
    return dict(pages=128,bridges=280)

def one(s,pattern,mode):
    rows=re.findall(pattern,s,re.M)
    require(len(rows)==1,mode+' missing or duplicate '+pattern[:15])
    return rows[0]

def review(root):
    out={'approval':'OPEN','fps_below_30':[]}
    for mode,count,t,hits,down in [('opt6',0,16,24,1),('fps70',0,16,162,0),
                                   ('duel',540,18,28,1),('crowd',300,10,105,0),
                                   ('sequence',1540,0,0,0)]:
        log=root/(mode+'.log')
        s=log.read_text()
        require(not re.search(r'ERROR:|FAIL |CRASH',s),mode+' runtime error')
        frames,changes,seen,misses,joined=map(int,one(s,r'^R18 (\d+) transitions (\d+) turns \d+ seen (\d+) misses (\d+) decoded \d+ bytes \d+ joined (\d+)$',mode))
        require(frames>0 and not misses and changes and joined and seen,mode+' missing motion')
        row=out[mode]=dict(log_sha256=sha(log),frames=frames,changes=changes,pairs=seen,joined=joined)
        if t:
            events,duration_down,duration=one(s,r'^EVENTS (.*) DOWN (\d+) TIME ([\d.]+)$',mode)
            e=json.loads(events)
            require(float(duration)==t and int(duration_down)==down and e.get('downed',0)==down and e.get('hit')==hits and e.get('battle_start')==1 and e.get('skill_release',0)>0,mode+' R18 combat drift')
            row['events']=e
        else:
            require((changes,seen,joined)==(120,128,600) and
                    re.findall(r'^POSE (\d+) \d+$',s,re.M)=='0 14 13 12 2 3 1 15 4 5 6 7 8 9 10 11'.split(), 'sequence coverage')
        if count:
            movie=root/(mode+'.mp4')
            data=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_streams','-of','json',movie]))['streams'][0]
            require(frames==count==int(data['nb_frames']) and (data['width'],data['height'],data['avg_frame_rate'])==(1280,720,'30/1'),mode+' video mismatch')
            subprocess.run(['ffmpeg','-v','error','-xerror','-i',movie,'-f','null','-'],check=True)
            row['video_sha256']=sha(movie)
        else:
            fps,p50,p95,peak,n,vis=one(s,r'^FPS ([\d.]+) P50 ([\d.]+) P95 ([\d.]+) MAX ([\d.]+) N (\d+) ALIVE IN VIEW ([\d-]+)$',mode)
            require(float(fps)>0 and 0<float(p50)<=float(p95)<=float(peak) and int(n)>0 and vis==('70-70' if mode=='fps70' else '13-14'),mode+' invalid benchmark')
            row.update(fps=float(fps),p95_ms=float(p95),samples=int(n),visible=vis)
            if float(fps)<30:
                out['fps_below_30'].append(mode)
    return out

if __name__=='__main__':
    p=argparse.ArgumentParser()
    g=p.add_mutually_exclusive_group(required=True)
    g.add_argument('--source',type=Path,nargs=2)
    g.add_argument('--review',type=Path)
    args=p.parse_args()
    try:
        print(json.dumps(source(*args.source) if args.source else review(args.review),indent=2))
    except (OSError,ValueError,KeyError,IndexError,subprocess.CalledProcessError) as e:
        sys.exit('BLOCKED '+str(e))
