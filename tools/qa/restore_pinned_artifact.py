#!/usr/bin/env python3
"""Restore exact pinned ZIPs from local parts, GitHub, or authenticated private Drive."""
import argparse, hashlib, json, os, pathlib, re, shutil, stat, sys, tempfile
import urllib.error, urllib.parse, urllib.request, zipfile
ROOT = pathlib.Path(__file__).resolve().parents[2]
REPO = 'vuanhtuan161094-byte/TongMonBaDao'
BLOCK = 1024 * 1024
class Unavailable(Exception):
    pass

def check(ok, message):
    if not ok:
        raise ValueError(message)

def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def verify(path, pin):
    check(path.stat().st_size == pin['bytes'] and sha(path) == pin['sha256'], 'pinned archive mismatch')

class SafeRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        u = urllib.parse.urlsplit(newurl)
        check(u.scheme == 'https' and not u.username and not u.password, 'unsafe redirect')
        new = super().redirect_request(req, fp, code, msg, headers, newurl)
        if new and urllib.parse.urlsplit(req.full_url).netloc != u.netloc:
            new.remove_header('Authorization')
        return new
OPENER = urllib.request.build_opener(SafeRedirect())

def request(url, token=None, data=None):
    check(urllib.parse.urlsplit(url).scheme == 'https', 'HTTPS required')
    headers = {'User-Agent':'TMB-pinned-restore/1'}
    if token: headers['Authorization'] = 'Bearer '+token
    if data: headers['Content-Type'] = 'application/x-www-form-urlencoded'
    try:
        return OPENER.open(urllib.request.Request(url,data=data,headers=headers),timeout=90)
    except (urllib.error.URLError,TimeoutError):
        raise Unavailable('source unavailable') from None

def download(url,path,size,token):
    try:
        with request(url,token) as inp,path.open('wb') as out:
            count=0
            while b:=inp.read(BLOCK):
                count+=len(b);check(count<=size,'oversize response');out.write(b)
    except (OSError,TimeoutError):
        raise Unavailable('download interrupted') from None
    check(count==size,'response length mismatch')

def read_json(url,token=None,data=None):
    with request(url,token,data) as f: raw=f.read(BLOCK+1)
    check(len(raw)<=BLOCK,'metadata exceeds cap');return json.loads(raw)

def drive(aid,pin,target,tmp):
    config=os.environ.get('TMB_ARCHIVE_DRIVE_AUTH','')
    if not config: raise Unavailable('private Drive credentials not configured')
    a=json.loads(config)
    check(re.fullmatch(r'[A-Za-z0-9_-]+',a['map_file_id']),'bad map ID')
    token=read_json('https://oauth2.googleapis.com/token',data=urllib.parse.urlencode({
        'client_id':a['client_id'],'client_secret':a['client_secret'],'refresh_token':a['refresh_token'],'grant_type':'refresh_token'}).encode())['access_token']
    api='https://www.googleapis.com/drive/v3/files/'
    parts=read_json(api+a['map_file_id']+'?alt=media',token)['artifact_'+aid]
    check(1<=len(parts)<=32 and sum(x['bytes'] for x in parts)==pin['bytes'],'bad part map')
    with target.open('wb') as out:
        for i,x in enumerate(parts):
            check(re.fullmatch(r'[A-Za-z0-9_-]+',x['id']) and re.fullmatch(r'[a-f0-9]{64}',x['sha256']) and type(x['bytes']) is int and x['bytes']>0,'bad part pin')
            part=tmp/f'part-{i}';download(api+x['id']+'?alt=media',part,x['bytes'],token);verify(part,x)
            with part.open('rb') as inp: shutil.copyfileobj(inp,out,BLOCK)
    verify(target,pin)

def extract(archive,destination,tmp,overlay=False):
    stage=tmp/'stage';stage.mkdir()
    with zipfile.ZipFile(archive) as z:
        items=z.infolist();check(0<len(items)<=30000 and sum(x.file_size for x in items)<=4*1024**3,'archive expansion cap')
        seen=set()
        for x in items:
            name=x.filename.rstrip('/');parts=name.split('/')
            check(name and not any(p in ('','.','..') for p in parts) and not any(c in name for c in ('\\',':','\0')),'unsafe ZIP path')
            check(name not in seen and stat.S_IFMT(x.external_attr>>16) in (0,stat.S_IFREG,stat.S_IFDIR) and not x.flag_bits&1,'unsafe ZIP entry');seen.add(name)
            target=stage.joinpath(*parts)
            if x.is_dir():target.mkdir(parents=True,exist_ok=True)
            else:
                target.parent.mkdir(parents=True,exist_ok=True)
                with z.open(x) as inp,target.open('xb') as out:shutil.copyfileobj(inp,out,BLOCK)
    dest=destination.absolute();check(not any(p.is_symlink() for p in (dest,*dest.parents)),'symlink destination')
    files=sorted(p for p in stage.rglob('*') if p.is_file())
    for src in files:
        d=dest/src.relative_to(stage)
        check(not any(p.is_symlink() for p in (d,*d.parents)),'symlink member')
        check(not any(p.exists() and not p.is_dir() for p in d.parents),'parent type conflict')
        check(not d.exists() or (d.is_file() and (overlay or sha(d)==sha(src))),'destination conflict')
    for src in files:
        d=dest/src.relative_to(stage);d.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,d)
    return len(files)

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--artifact-id',required=True);p.add_argument('--destination',required=True,type=pathlib.Path);p.add_argument('--local-part',action='append',type=pathlib.Path,default=[]);p.add_argument('--overlay',action='store_true');a=p.parse_args()
    pin=json.loads((ROOT/'tools/qa/pinned_artifacts.json').read_text())['artifacts'][a.artifact_id]
    with tempfile.TemporaryDirectory(prefix='tmb-pinned-') as d:
        tmp=pathlib.Path(d);archive=tmp/'artifact.zip'
        if a.local_part:
            check(sum(x.stat().st_size for x in a.local_part)==pin['bytes'],'local length mismatch')
            with archive.open('wb') as out:
                for part in a.local_part:
                    with part.open('rb') as inp:shutil.copyfileobj(inp,out,BLOCK)
            verify(archive,pin);source='local'
        else:
            try:
                token=os.environ.get('GH_TOKEN')
                if not token:raise Unavailable('GitHub token absent')
                download('https://api.github.com/repos/'+REPO+'/actions/artifacts/'+a.artifact_id+'/zip',archive,pin['bytes'],token);verify(archive,pin);source='github'
            except Unavailable:
                drive(a.artifact_id,pin,archive,tmp);source='private_drive'
        count=extract(archive,a.destination,tmp,a.overlay)
        print('PINNED_ARTIFACT_PASS',json.dumps({'id':a.artifact_id,'source':source,'sha256':pin['sha256'],'bytes':pin['bytes'],'files':count}))

if __name__=='__main__':
    try:main()
    except Exception as e:
        print('PINNED_ARTIFACT_FAIL',type(e).__name__,file=sys.stderr);sys.exit(1)
