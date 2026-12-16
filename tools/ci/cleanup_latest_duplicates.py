"""One-off owner-authorized cleanup. Never delete a unique source, Save or workflow run.
Prove equivalence of every ZIP member (path, size, mode, SHA256), ignoring ZIP timestamps.
Preserve the immutable source IDs, newest per family/branch, nonterminal runs,
all literal cross-branch references, and the current canonical branch head.
"""
import concurrent.futures as cf
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import tempfile
import time
import urllib.error
import urllib.request
import zipfile

REPO = "vuanhtuan161094-byte/TongMonBaDao"
BRANCH = "ops/durable-ci-source-migration-20261216"
CANON = "integration/pve-p0-playable-ui-20261103"
ANCHORS = {
    "map01-imperial-living-source": (16046799898, 41468849, "dc96fa806de0897539722c041ea7e95be01e4e6a9ddeaf0a0aec2dda4bd2f414"),
    "map01-imperial-runtime": (16045176946,1120268,"1ac478774ce7c73b8e716e68a8ef21a4374b88978a5c02a3fa88f5807f9f71c1"),
    "forge-b2-physical-source": (16729093547,45594518,"b962288633372625f45198ea7ce159eb94de3e6db6c2a5c45234ee1036de06fb"),
}
PROTECTED_RUNS = {47784733352,47791142987,47868804332,47769976771,47676755338,47763750605,49199738549,48747201240,48948522907,48935081754,49240049458,47746271840,47749430770,48945076741,49195408591,49333604402,49573049739,49583784574,49608456187,49309836661,49330682622,49331022819}
HEADERS = {"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","X-GitHub-Api-Version":"2022-11-28"}

def git(*args):
    return subprocess.run(["git",*args],check=True,text=True,stdout=subprocess.PIPE).stdout

def remote_heads():
    result={}
    for line in git("ls-remote","--heads","origin").splitlines():
        sha,ref=line.split("\t",1)
        result[ref]=sha
    if "refs/heads/"+CANON not in result or "refs/heads/"+BRANCH not in result:
        raise RuntimeError("Incomplete remote branch enumeration")
    return result

def api(method,endpoint,missing_ok=False):
    req=urllib.request.Request("https://api.github.com/repos/"+REPO+endpoint,method=method,headers=HEADERS)
    try:
        with urllib.request.urlopen(req,timeout=60) as resp:
            b=resp.read()
            return resp.status,json.loads(b) if b else None
    except urllib.error.HTTPError as exc:
        if missing_ok and exc.code==404:
            return 404,None
        raise RuntimeError("GitHub API "+method+" "+str(exc.code)) from None

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,req,fp,code,msg,headers,newurl):
        return None

def download(a,path):
    req=urllib.request.Request("https://api.github.com/repos/"+REPO+"/actions/artifacts/"+str(a["id"])+"/zip",headers=HEADERS)
    try:
        with urllib.request.build_opener(NoRedirect).open(req,timeout=60) as resp:
            with path.open("wb") as f: shutil.copyfileobj(resp,f)
    except urllib.error.HTTPError as exc:
        if exc.code not in (301,302,303,307,308): raise
        target=exc.headers.get("Location","")
        if not target.startswith("https://"):raise RuntimeError("Unsafe download redirect")
        # Signed storage URL must not receive the GitHub bearer token.
        with urllib.request.urlopen(target,timeout=120) as resp,path.open("wb") as f:
            shutil.copyfileobj(resp,f)
    with path.open("rb") as f:
        h=hashlib.file_digest(f,"sha256").hexdigest()
    if path.stat().st_size!=a["size_in_bytes"] or "sha256:"+h!=a["digest"]:
        raise RuntimeError("Archive checksum mismatch")

def payload(a):
    with tempfile.TemporaryDirectory(prefix="tmb-dedup-") as td:
        p=pathlib.Path(td)/"artifact.zip"
        download(a,p)
        members={}
        with zipfile.ZipFile(p) as z:
            if sum(v.file_size for v in z.infolist())>2_000_000_000:
                raise RuntimeError("Unexpected expanded size")
            for v in z.infolist():
                if v.filename in members:raise RuntimeError("Duplicate ZIP entry")
                with z.open(v) as f: h=hashlib.file_digest(f,"sha256").hexdigest()
                members[v.filename]=(v.file_size,v.external_attr,h)
        return members

def main():
    assert os.environ["GITHUB_REPOSITORY"]==REPO
    assert os.environ["GITHUB_REF"]=="refs/heads/"+BRANCH
    initial=remote_heads()
    rows={}
    for page in range(1,101):
        _,data=api("GET","/actions/artifacts?per_page=100&page="+str(page))
        for a in data["artifacts"]: rows[a["id"]]=a
        if len(data["artifacts"])<100: break
    else:raise RuntimeError("Artifact pagination limit")
    canon_head=initial["refs/heads/"+CANON]
    groups={k:[] for k in ANCHORS}
    for a in rows.values():
        for k in groups:
            if re.fullmatch(re.escape(k)+r"-[a-f0-9]{40}",a.get("name","")) and not a.get("expired"):
                groups[k].append(a)
    keep=set(v[0] for v in ANCHORS.values())
    candidates=[]
    for k,group in groups.items():
        by={}
        for a in group:by.setdefault(a.get("workflow_run",{}).get("head_branch",""),[]).append(a)
        for branch,items in by.items():
            keep.update(x["id"] for x in sorted(items,key=lambda v:(v["created_at"],v["id"]),reverse=True)[:1])
        for a in group:
            run=a.get("workflow_run",{})
            if (a["id"] in keep or run.get("id") in PROTECTED_RUNS or run.get("head_sha")==canon_head
                or not run.get("head_branch") or not a.get("digest")):continue
            if a["size_in_bytes"]!=ANCHORS[k][1]:continue
            candidates.append((k,a))
    print("CANDIDATES_EXACT_CONTENT_ONLY",len(candidates),sum(a["size_in_bytes"] for _,a in candidates))
    if not candidates:return
    git("fetch","--no-tags","--depth=1","--filter=blob:none","origin","+refs/heads/*:refs/remotes/origin/*")
    refs=[]
    for name,sha in initial.items():
        ref="refs/remotes/origin/"+name[len("refs/heads/"):]
        if git("rev-parse",ref).strip()!=sha:raise RuntimeError("Branch changed during preflight")
        refs.append(ref)
    patterns=sorted({str(x) for _,a in candidates for x in (a["id"],a["name"],a["workflow_run"]["id"])})
    with tempfile.TemporaryDirectory() as td:
        pf=pathlib.Path(td)/"patterns"
        pf.write_text("\n".join(patterns)+"\n")
        m=subprocess.run(["git","grep","-I","-n","-F","-f",str(pf),*refs,"--",
            ":(glob)**/*.yml",":(glob)**/*.yaml",":(glob)**/*.py",":(glob)**/*.sh",
            ":(glob)**/*.ps1",":(glob)**/*.gd",":(glob)**/*.json",":(glob)**/*.toml",
            ":(glob)**/*.cfg",":(glob)**/*.js",":(glob)**/*.cjs",":(glob)**/*.ts",
            ":(exclude)tools/ci/cleanup_duplicate_sources.py",
            ":(exclude)tools/ci/cleanup_latest_duplicates.py",
            ":(exclude)tools/ci/cleanup_latest_evidence.py",
            ":(exclude).github/workflows/ops-cleanup-latest.yml",
            ":(exclude)tools/ci/cleanup_verified_evidence.py",
            ":(exclude).github/workflows/ops-cleanup-duplicates.yml",
            ":(exclude).github/workflows/ops-cleanup-verified.yml"],
            stdout=subprocess.PIPE,text=True)
        if m.returncode not in (0,1):raise RuntimeError("Dependency scan failed")
    candidates=[(k,a) for k,a in candidates if not any(str(x) in m.stdout for x in (a["id"],a["name"],a["workflow_run"]["id"]))]
    if remote_heads()!=initial:raise RuntimeError("Remote refs changed; no deletion")
    original={}
    for k in {k for k,_ in candidates}:
        aid,size,digest=ANCHORS[k]
        _,a=api("GET","/actions/artifacts/"+str(aid))
        if a.get("expired") or a.get("size_in_bytes")!=size or a.get("digest")!="sha256:"+digest:
            raise RuntimeError("Immutable anchor mismatch")
        original[k]=payload(a)
    def compare(item):
        k,a=item
        try:
            _,run=api("GET","/actions/runs/"+str(a["workflow_run"]["id"]))
            if run.get("status")!="completed" or run.get("conclusion") not in ("success","failure","cancelled","timed_out","skipped","neutral","action_required","stale"):
                return k,a,False,"RUN_NOT_TERMINAL"
            return k,a,payload(a)==original[k],"PAYLOAD_COMPARE"
        except Exception as exc:
            return k,a,False,type(exc).__name__
    deleted=[]
    skipped=0
    with cf.ThreadPoolExecutor(max_workers=4) as pool:
        for k,a,equal,reason in pool.map(compare,candidates):
            if not equal:
                skipped+=1;print("KEEP",a["id"],reason,flush=True);continue
            if remote_heads()!=initial:raise RuntimeError("Remote refs changed; halt")
            aid=a["id"]
            status,live=api("GET","/actions/artifacts/"+str(aid),True)
            if status==404:continue
            if any(live.get(x)!=a.get(x) for x in ("id","digest","size_in_bytes","name","workflow_run")):
                skipped+=1;continue
            anchor_id,anchor_bytes,anchor_hash=ANCHORS[k]
            _,anchor=api("GET","/actions/artifacts/"+str(anchor_id))
            if anchor.get("expired") or anchor.get("digest")!="sha256:"+anchor_hash:
                raise RuntimeError("Anchor disappeared; halt")
            code,_=api("DELETE","/actions/artifacts/"+str(aid))
            if code!=204:raise RuntimeError("Unexpected delete response")
            for attempt in range(10):
                absent,_=api("GET","/actions/artifacts/"+str(aid),True)
                if absent==404:break
                time.sleep(min(2**attempt,15))
            if absent!=404:raise RuntimeError("Delete readback failed")
            deleted.append((aid,a["size_in_bytes"],k))
            print("DELETED_VERIFIED_DUPLICATE",aid,a["size_in_bytes"],k,flush=True)
    result={"deleted_count":len(deleted),"deleted_bytes":sum(x[1] for x in deleted),"skipped":skipped,"deleted":deleted}
    print("DUPLICATE_CLEANUP_RESULT",json.dumps(result),flush=True)
    with open(os.environ["GITHUB_STEP_SUMMARY"],"a") as f:f.write("## Exact duplicate cleanup\n\n"+json.dumps(result,indent=2)+"\n")

if __name__=="__main__":main()
