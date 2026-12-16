"""One-off exact-ID cleanup: all 13 archives were privately backed up and SHA-256 verified.
No game sources, workflow runs, commits, caches, Saves or unlisted artifacts are deleted.
Fail closed on branch scan/API error. Only GitHub Actions evidence is targeted.
"""
import json, os, pathlib, subprocess, tempfile, time, urllib.request, urllib.error

REPO = "vuanhtuan161094-byte/TongMonBaDao"
BRANCH = "ops/durable-ci-source-migration-20261216"
CANON = "integration/pve-p0-playable-ui-20261103"
APPROVED = [
  [
    16951568216,
    49694864459,
    "pxt08-r21-terrain-godot-review",
    10468447,
    "6960f6d8d1c25e965fee808e3a4c31948fbdab239d9385f40e7e71f9ca7a0768"
  ],
  [
    16922795031,
    49627246724,
    "pxt07-AG04-godot-review",
    17985333,
    "61af34eded0ee8b7ba99756bf9972bc972043f4e5347b46450fdb2e8ee3e916c"
  ],
  [
    16922676049,
    49627246724,
    "pxt07-AG06A-godot-review",
    18067328,
    "525e93c90753ea61b914e602ded27b42db8bf61f3b63afe470c7413f28178e7e"
  ],
  [
    16922555209,
    49627246724,
    "pxt07-AG02-godot-review",
    20520981,
    "d7a0df84d314b79aacf79113a6a39710a1b861100ea62429ee329062f8037c54"
  ],
  [
    16922292231,
    49623834025,
    "one-game-web-browser-8c23a93a9d50debb9661b4bf7dd1e810e5f567f4",
    58967554,
    "779f21fc403b8472f6d01cf913252ea044393158e32bd8ab81e8eddc2667feb0"
  ],
  [
    16922111098,
    49627246724,
    "pxt07-AG01-godot-review",
    20824446,
    "908e86670d3af4ac1802a8b0b79dfc3efe5e3a2c2fbb67501dc2e05c2313ceb8"
  ],
  [
    16921533054,
    49627246724,
    "pxt07-AG06B-godot-review",
    18110554,
    "ffe6ff5c7bc6c4e71d19f1de758f671cbf26e727f9860238a0846a020190f788"
  ],
  [
    16921494525,
    49627246724,
    "pxt07-AG05-godot-review",
    21013641,
    "e6dddb96d8c264b4a0d4abcf99e70a1dd4647e3c7cb86521b6fbffb69c151c59"
  ],
  [
    16921184846,
    49627246724,
    "pxt07-AG03-godot-review",
    21386323,
    "97d32a08178e64f541900f6cf190793d3c0a0613d1fbdd199474446bd22e3570"
  ],
  [
    16921049405,
    49627246724,
    "pxt07-AG06C-godot-review",
    16975530,
    "8e38afeda8cdd8a82528a3725ecf31e16ae98ed8e9ed0c80c87aa5d504f48162"
  ],
  [
    16919031267,
    49620538097,
    "onegame-pve-movie-40c78b3c0e1c16d34e09e5c30ae3410be22f95df",
    3762530,
    "0e0cd0961f4ee8a1d55d1c8cbeef9541f07120ba122da6c2e7726836e5be3c8b"
  ],
  [
    16918894697,
    49623834025,
    "one-game-export-proof-8c23a93a9d50debb9661b4bf7dd1e810e5f567f4",
    605877,
    "a38548dcddebf162f51389466dbf4df5d0961fec4ed524be058c4101eb26f644"
  ],
  [
    16717313666,
    49212853290,
    "mining-visual-evidence-43e4e121d56ab7922905d8024b226883fe28c9f1",
    23608145,
    "99ff3ceacaa06c3dc3b72e2d2e7e4d5f85f24e06861347426ff4400cf2a5bd2b"
  ]
]

def git(*args):
    return subprocess.run(["git",*args],check=True,text=True,stdout=subprocess.PIPE).stdout

def remote_heads():
    result={}
    for line in git("ls-remote","--heads","origin").splitlines():
        sha, ref=line.split("\t",1)
        if not ref.startswith("refs/heads/"):
            raise RuntimeError("Unexpected remote ref")
        result[ref]=sha
    if not result or "refs/heads/"+CANON not in result:
        raise RuntimeError("Incomplete remote branch enumeration")
    return result

def api(method, endpoint, missing_ok=False):
    req=urllib.request.Request("https://api.github.com/repos/"+REPO+endpoint,
        method=method,headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],
        "Accept":"application/vnd.github+json","X-GitHub-Api-Version":"2022-11-28"})
    try:
        with urllib.request.urlopen(req,timeout=45) as resp:
            data=resp.read()
            return resp.status,json.loads(data) if data else None
    except urllib.error.HTTPError as exc:
        if missing_ok and exc.code==404:
            return 404,None
        raise RuntimeError("GitHub API "+method+" "+str(exc.code)) from None

def main():
    assert os.environ["GITHUB_REPOSITORY"]==REPO
    assert os.environ["GITHUB_REF"]=="refs/heads/"+BRANCH
    initial=remote_heads()
    git("fetch","--no-tags","--depth=1","--filter=blob:none","origin","+refs/heads/*:refs/remotes/origin/*")
    refs=[]
    for name,sha in initial.items():
        ref="refs/remotes/origin/"+name[len("refs/heads/"):]
        if git("rev-parse",ref).strip()!=sha:
            raise RuntimeError("Branch changed during preflight")
        refs.append(ref)
    patterns=sorted({str(x) for row in APPROVED for x in row[:3]})
    with tempfile.TemporaryDirectory() as td:
        pf=pathlib.Path(td)/"patterns"
        pf.write_text("\n".join(patterns)+"\n")
        matches=subprocess.run(["git","grep","-I","-n","-F","-f",str(pf),*refs,"--",
            ":(glob)**/*.yml",":(glob)**/*.yaml",":(glob)**/*.py",":(glob)**/*.sh",
            ":(glob)**/*.ps1",":(glob)**/*.gd",":(glob)**/*.json",":(glob)**/*.toml",
            ":(glob)**/*.cfg",":(glob)**/*.js",":(glob)**/*.cjs",":(glob)**/*.ts",
            ":(exclude).github/workflows/ops-cleanup-verified.yml",
            ":(exclude)tools/ci/cleanup_verified_evidence.py"],
            stdout=subprocess.PIPE,text=True)
        if matches.returncode not in (0,1):
            raise RuntimeError("Dependency scan failed")
    if remote_heads()!=initial:
        raise RuntimeError("Remote refs changed; no deletions")
    eligible=[]
    for aid,run,name,size,sha in APPROVED:
        if any(str(x) in matches.stdout for x in (aid,run,name)):
            print("KEEP_DEPENDENCY",aid);continue
        status,a=api("GET","/actions/artifacts/"+str(aid),True)
        if status==404:
            print("ALREADY_ABSENT",aid);continue
        if (a.get("name")!=name or a.get("size_in_bytes")!=size
            or a.get("digest")!="sha256:"+sha or a.get("expired")
            or a.get("workflow_run",{}).get("id")!=run
            or a.get("workflow_run",{}).get("head_branch")!=CANON):
            print("KEEP_METADATA_MISMATCH",aid);continue
        _,r=api("GET","/actions/runs/"+str(run))
        if r.get("status")!="completed" or r.get("conclusion")!="success":
            print("KEEP_RUN_NOT_PASS",aid);continue
        eligible.append((aid,size))
    if remote_heads()!=initial:
        raise RuntimeError("Remote refs changed; no deletions")
    deleted=[]
    for aid,size in eligible:
        status,_=api("DELETE","/actions/artifacts/"+str(aid))
        if status!=204: raise RuntimeError("Unexpected delete response")
        for attempt in range(10):
            absent,_=api("GET","/actions/artifacts/"+str(aid),True)
            if absent==404: break
            time.sleep(min(2**attempt, 15))
        if absent!=404: raise RuntimeError("Artifact absence not confirmed after retry")
        deleted.append((aid,size))
        print("DELETED_VERIFIED",aid,size)
    summary={"approved":len(APPROVED),"deleted_count":len(deleted),
             "deleted_bytes":sum(x[1] for x in deleted),"deleted_ids":[x[0] for x in deleted]}
    print("CLEANUP_RESULT",json.dumps(summary))
    with open(os.environ["GITHUB_STEP_SUMMARY"],"a") as f:
        f.write("## Verified evidence cleanup\n\n"+json.dumps(summary,indent=2)+"\n")

if __name__=="__main__":
    main()
