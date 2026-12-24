#!/usr/bin/env python3
"""Restore exact pinned ZIPs from local parts, GitHub, or authenticated private Drive."""
import argparse, hashlib, json, os, pathlib, re, shutil, stat, sys, tempfile, time
import urllib.error, urllib.parse, urllib.request, zipfile
ROOT = pathlib.Path(__file__).resolve().parents[2]
REPO = 'vuanhtuan161094-byte/TongMonBaDao'
BLOCK = 1024 * 1024
class Unavailable(Exception):
    """Only fixed stage labels and safe status codes may be printed."""
    def __init__(self, stage, code):
        self.stage, self.code = stage, code
        super().__init__(stage + ':' + code)

OAUTH_ERRORS = {'invalid_grant', 'invalid_client', 'unauthorized_client',
                'invalid_request', 'invalid_scope', 'unsupported_grant_type',
                'access_denied', 'temporarily_unavailable'}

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
        # Never redirect a credential-bearing OAuth POST.
        check(req.data is None, 'redirected credential POST denied')
        new = super().redirect_request(req, fp, code, msg, headers, newurl)
        if new and urllib.parse.urlsplit(req.full_url).netloc != u.netloc:
            new.remove_header('Authorization')
        return new
OPENER = urllib.request.build_opener(SafeRedirect())

def request(url, token=None, data=None, *, stage):
    check(urllib.parse.urlsplit(url).scheme == 'https', 'HTTPS required')
    headers = {'User-Agent':'TMB-pinned-restore/2'}
    if token: headers['Authorization'] = 'Bearer '+token
    if data: headers['Content-Type'] = 'application/x-www-form-urlencoded'
    for attempt in range(3):
        try:
            return OPENER.open(urllib.request.Request(url,data=data,headers=headers),timeout=90)
        except urllib.error.HTTPError as error:
            status = error.code
            code = 'HTTP_' + str(status)
            if stage == 'oauth_token':
                # Do not print response bodies, account data, URLs or tokens.
                try:
                    kind = json.loads(error.read(8192)).get('error')
                    if isinstance(kind,str) and kind in OAUTH_ERRORS:
                        code += '_' + kind
                except (ValueError, TypeError, OSError, AttributeError):
                    pass
            error.close()
            if status in (429,500,502,503,504) and attempt < 2:
                time.sleep(2**attempt)
                continue
            raise Unavailable(stage,code) from None
        except (urllib.error.URLError,TimeoutError):
            if attempt < 2:
                time.sleep(2**attempt)
                continue
            raise Unavailable(stage,'NETWORK_UNAVAILABLE') from None

def download(url,path,size,token,*,stage):
    try:
        with request(url,token,stage=stage) as inp,path.open('wb') as out:
            count=0
            while b:=inp.read(BLOCK):
                count+=len(b);check(count<=size,'oversize response');out.write(b)
    except (OSError,TimeoutError):
        raise Unavailable(stage,'TRANSFER_INTERRUPTED') from None
    check(count==size,'response length mismatch')

def read_json(url,token=None,data=None,*,stage):
    with request(url,token,data,stage=stage) as f: raw=f.read(BLOCK+1)
    check(len(raw)<=BLOCK,'metadata exceeds cap')
    try:
        return json.loads(raw)
    except (ValueError,UnicodeError):
        raise Unavailable(stage,'INVALID_JSON') from None

def drive(map_key,pin,target,tmp):
    config=os.environ.get('TMB_ARCHIVE_DRIVE_AUTH','')
    if not config: raise Unavailable('drive_config','SECRET_MISSING')
    try:
        a=json.loads(config)
        required=('client_id','client_secret','refresh_token','map_file_id')
        if not isinstance(a,dict) or not all(isinstance(a.get(k),str) and a[k].strip() for k in required):
            raise ValueError()
        if not re.fullmatch(r'[A-Za-z0-9_-]+',a['map_file_id']):
            raise ValueError()
    except (ValueError,TypeError):
        raise Unavailable('drive_config','SECRET_SCHEMA_INVALID') from None
    token_doc=read_json('https://oauth2.googleapis.com/token',data=urllib.parse.urlencode({
        'client_id':a['client_id'],'client_secret':a['client_secret'],'refresh_token':a['refresh_token'],'grant_type':'refresh_token'}).encode(),stage='oauth_token')
    token=token_doc.get('access_token') if isinstance(token_doc,dict) else None
    if not isinstance(token,str) or not token:
        raise Unavailable('oauth_token','TOKEN_MISSING')
    print('PRIVATE_DRIVE_STAGE oauth_token PASS',flush=True)
    api='https://www.googleapis.com/drive/v3/files/'
    registry=read_json(api+a['map_file_id']+'?alt=media',token,stage='drive_manifest')
    if not isinstance(registry,dict) or map_key not in registry:
        raise Unavailable('drive_manifest','PINNED_KEY_MISSING')
    parts=registry[map_key]
    check(isinstance(parts,list) and 1<=len(parts)<=32,'bad part count')
    for x in parts:
        check(isinstance(x,dict) and isinstance(x.get('id'),str) and re.fullmatch(r'[A-Za-z0-9_-]+',x['id']) and isinstance(x.get('sha256'),str) and re.fullmatch(r'[a-f0-9]{64}',x['sha256']) and type(x.get('bytes')) is int and x['bytes']>0,'bad part pin')
    check(sum(x['bytes'] for x in parts)==pin['bytes'],'bad part map')
    print('PRIVATE_DRIVE_STAGE drive_manifest PASS parts='+str(len(parts)),flush=True)
    with target.open('wb') as out:
        for i,x in enumerate(parts):
            part=tmp/f'part-{i}';download(api+x['id']+'?alt=media',part,x['bytes'],token,stage='drive_part_'+str(i+1));verify(part,x)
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
    p=argparse.ArgumentParser(description=__doc__)
    kind=p.add_mutually_exclusive_group(required=True)
    kind.add_argument('--artifact-id')
    kind.add_argument('--private-source')
    output=p.add_mutually_exclusive_group(required=True)
    output.add_argument('--destination',type=pathlib.Path)
    output.add_argument('--raw-output',type=pathlib.Path)
    p.add_argument('--local-part',action='append',type=pathlib.Path,default=[])
    p.add_argument('--overlay',action='store_true')
    a=p.parse_args()
    pins=json.loads((ROOT/'tools/qa/pinned_artifacts.json').read_text())
    if a.artifact_id:
        pin=pins['artifacts'][a.artifact_id]
        map_key='artifact_'+a.artifact_id
    else:
        pin=pins['private_sources'][a.private_source]
        map_key=pin['map_key']
    with tempfile.TemporaryDirectory(prefix='tmb-pinned-') as d:
        tmp=pathlib.Path(d);archive=tmp/'artifact.zip'
        if a.local_part:
            check(sum(x.stat().st_size for x in a.local_part)==pin['bytes'],'local length mismatch')
            with archive.open('wb') as out:
                for part in a.local_part:
                    with part.open('rb') as inp:shutil.copyfileobj(inp,out,BLOCK)
            verify(archive,pin);source='local'
        elif a.artifact_id:
            try:
                token=os.environ.get('GH_TOKEN')
                if not token:raise Unavailable('github_artifact','TOKEN_MISSING')
                download('https://api.github.com/repos/'+REPO+'/actions/artifacts/'+a.artifact_id+'/zip',archive,pin['bytes'],token,stage='github_artifact');verify(archive,pin);source='github'
            except Unavailable as error:
                print('PINNED_ARTIFACT_FALLBACK stage='+error.stage+' code='+error.code,flush=True)
                drive(map_key,pin,archive,tmp);source='private_drive'
        else:
            drive(map_key,pin,archive,tmp);source='private_drive'
        if a.raw_output:
            dest=a.raw_output.absolute()
            check(not any(x.is_symlink() for x in (dest,*dest.parents)),'symlink destination')
            with zipfile.ZipFile(archive) as z:
                check(z.testzip() is None,'bad ZIP CRC')
                count=len(z.infolist())
            dest.parent.mkdir(parents=True,exist_ok=True)
            if dest.exists():
                verify(dest,pin)
            else:
                with archive.open('rb') as inp,dest.open('xb') as out: shutil.copyfileobj(inp,out,BLOCK)
                verify(dest,pin)
        else:
            count=extract(archive,a.destination,tmp,a.overlay)
        print('PINNED_ARTIFACT_PASS',json.dumps({'id':a.artifact_id or a.private_source,'source':source,'sha256':pin['sha256'],'bytes':pin['bytes'],'files':count}))

if __name__=='__main__':
    try:main()
    except Unavailable as e:
        print('PINNED_ARTIFACT_FAIL stage='+e.stage+' code='+e.code,file=sys.stderr);sys.exit(1)
    except Exception as e:
        print('PINNED_ARTIFACT_FAIL',type(e).__name__,file=sys.stderr);sys.exit(1)
