"""Owner-authorized latest-only cleanup of superseded reproducible evidence and builds.
Never delete runs, saves, unique sources, or referenced artifacts. Keep newest per family/branch and newest successful if different;
require age >=24h and terminal run, preserve all source pins.
"""
import collections, datetime as dt, hashlib, json, os, pathlib, re, subprocess, tempfile, time, zipfile
from cleanup_verified_evidence import api, git, remote_heads, REPO, BRANCH

# Exact upload families inspected in ci-smoke, wiki-player-pages, p3-o2,
# art05, and chg01. All evidence paths are generated outputs; toolkits
# are reproducible from pinned official releases. Never match arbitrary names.
EVIDENCE = {
 "one-game-web-browser", "one-game-export-proof", "field-visual-evidence",
 "mining-visual-evidence", "forge-visual-evidence", "onegame-pve-movie",
 "chg01-effekseer-toolkit", "tri03-playable-flow", "tri02-source-a-p32-live",
 "o2-recruitment-trace", "p3-6a-preview", "hall-fullscreen",
 "facility-fullscreen", "map01-real-godot", "onegame-capture-early",
 "onegame-overhaul-screens-video", "TMB_VFX_PLAYTEST_WINDOWS",
 "QA49_WINDOWS_BUILD_EVIDENCE"
}
CANON = {}
PROTECTED_RUNS = {47784733352,47791142987,47868804332,47769976771,47676755338,47763750605,49199738549,48747201240,48948522907,48935081754,49240049458,47746271840,47749430770,48945076741,49195408591,49333604402,49573049739,49583784574,49608456187,49309836661,49330682622,49331022819}
PATTERN = re.compile(r'^(.+)-([0-9a-f]{40})$')
MAX_DELETE=400

def family(a):
    if a["name"] in EVIDENCE: return a["name"]
    m=PATTERN.fullmatch(a["name"])
    return m.group(1) if m else ""

def list_artifacts():
    out={}
    for page in range(1,101):
        _,data=api("GET",f"/actions/artifacts?per_page=100&page={page}")
        rows=data["artifacts"]
        for a in rows:
            out[a["id"]]=a
        if len(rows)<100: break
    return list(out.values())

def signature(a, path):
    url=f"https://api.github.com/repos/{REPO}/actions/artifacts/{a['id']}/zip"
    subprocess.run(["curl","-fLsS","--retry","2","--connect-timeout","20",
      "--max-time","180","-H","Authorization: Bearer "+os.environ["GH_TOKEN"],
      "-H","Accept: application/vnd.github+json","-o",str(path),url],check=True)
    with path.open("rb") as f:
        digest=hashlib.file_digest(f,"sha256").hexdigest()
    if path.stat().st_size!=a["size_in_bytes"] or a["digest"]!="sha256:"+digest:
        raise RuntimeError("Archive hash mismatch")
    sig={}
    with zipfile.ZipFile(path) as z:
        for item in z.infolist():
            if item.filename in sig: raise RuntimeError("Duplicate ZIP entry")
            with z.open(item) as f:
                sig[item.filename]=(item.file_size, item.external_attr,hashlib.file_digest(f,"sha256").hexdigest())
    return sig

def main():
    assert os.environ["GITHUB_REPOSITORY"]==REPO
    assert os.environ["GITHUB_REF"]=="refs/heads/"+BRANCH
    initial=remote_heads()
    git("fetch","--no-tags","--depth=1","--filter=blob:none","origin","+refs/heads/*:refs/remotes/origin/*")
    refs=[]
    for name,sha in initial.items():
        ref="refs/remotes/origin/"+name[len("refs/heads/"):]
        if git("rev-parse",ref).strip()!=sha: raise RuntimeError("Branch changed")
        refs.append(ref)
    rows=list_artifacts()
    buckets=collections.defaultdict(list)
    for a in rows:
        fam=family(a)
        if fam in EVIDENCE or fam in CANON:
            buckets[(fam,a.get("workflow_run",{}).get("head_branch"))].append(a)
    cutoff=dt.datetime.now(dt.timezone.utc)-dt.timedelta(hours=24)
    candidates=[]
    run_cache={}
    def get_run(a):
        run=a.get("workflow_run",{}).get("id")
        if not run: return {}
        if run not in run_cache:
            status,rr=api("GET",f"/actions/runs/{run}",True)
            run_cache[run]=rr if status==200 else {}
        return run_cache[run]
    for (fam,branch),items in buckets.items():
        if not branch: continue
        items.sort(key=lambda a:(a["created_at"],a["id"]),reverse=True)
        # Retain newest evidence AND newest successful result if different.
        # Missing run metadata does not justify deletion.
        valid=[a for a in items if not a.get("expired")]
        if not valid: continue
        newest=valid[0]
        newest_result=get_run(newest)
        if newest_result.get("status")!="completed": continue
        keep={newest["id"]}
        for a in valid:
            rr=get_run(a)
            if rr.get("status")=="completed" and rr.get("conclusion")=="success":
                keep.add(a["id"])
                break
        # Only remove older terminal evidence; preserve at least one successful
        # result if there is one, even if the newest is a failure.
        for a in valid:
            if a["id"] in keep: continue
            if a["expired"] or a["id"] in CANON.values() or not a.get("digest","").startswith("sha256:"): continue
            if dt.datetime.fromisoformat(a["created_at"].replace("Z","+00:00"))>cutoff: continue
            if not a.get("workflow_run",{}).get("id"): continue
            if a["workflow_run"]["id"] in PROTECTED_RUNS or a["workflow_run"].get("head_sha") in initial.values(): continue
            candidates.append(a)
    # Exact strings only; all current branch tips and executable/config files.
    patterns=sorted({str(v) for a in candidates for v in (a["id"],a["workflow_run"]["id"],a["name"])})
    if not patterns: print("No eligible old artifacts");return
    with tempfile.TemporaryDirectory() as td:
        p=pathlib.Path(td);pf=p/"patterns";pf.write_text("\n".join(patterns)+"\n")
        matches=subprocess.run(["git","grep","-I","-n","-F","-f",str(pf),*refs,"--",
            ":(glob)**/*.yml",":(glob)**/*.yaml",":(glob)**/*.py",":(glob)**/*.sh",
            ":(glob)**/*.ps1",":(glob)**/*.gd",":(glob)**/*.json",":(glob)**/*.toml",
            ":(glob)**/*.cfg",":(glob)**/*.js",":(glob)**/*.cjs",":(glob)**/*.ts",
            ":(exclude)tools/ci/cleanup_verified_evidence.py",
            ":(exclude)tools/ci/cleanup_duplicate_sources.py",
            ":(exclude)tools/ci/cleanup_reproducible_evidence.py",
            ":(exclude)tools/ci/cleanup_latest_evidence.py",
            ":(exclude)tools/ci/cleanup_latest_duplicates.py",
            ":(exclude).github/workflows/ops-cleanup-latest.yml",
            ":(exclude).github/workflows/ops-cleanup-verified.yml",
            ":(exclude).github/workflows/ops-cleanup-reproducible.yml"],
            stdout=subprocess.PIPE,text=True)
        if matches.returncode not in (0,1): raise RuntimeError("Dependency scan failed")
        if remote_heads()!=initial: raise RuntimeError("Branches changed")
        count=0;total=0;deleted=[];canon_sig={};held=collections.Counter()
        # Largest first. Bounded deletion batch and actual SHA comparison for source copies.
        for a in sorted(candidates,key=lambda a:a["size_in_bytes"],reverse=True):
            if count>=MAX_DELETE: break
            aid=a["id"];run=a["workflow_run"]["id"];fam=family(a)
            if any(str(x) in matches.stdout for x in (aid,run,a["name"])):
                held["reference"]+=1;continue
            if run not in run_cache:
                status,rr=api("GET",f"/actions/runs/{run}",True)
                run_cache[run]=rr if status==200 else {}
            rr=run_cache[run]
            if rr.get("status")!="completed" or rr.get("conclusion") not in ("success","failure","cancelled","timed_out","skipped","neutral","action_required","stale"):
                held["not_terminal"]+=1;continue
            status,live=api("GET",f"/actions/artifacts/{aid}",True)
            if status==404: continue
            if any(live.get(k)!=a.get(k) for k in ("name","digest","size_in_bytes","workflow_run","expired")):
                held["metadata"]+=1;continue
            if fam in CANON:
                try:
                    if fam not in canon_sig:
                        status,base=api("GET",f"/actions/artifacts/{CANON[fam]}",True)
                        if status!=200: raise RuntimeError("Canonical source missing")
                        canon_sig[fam]=signature(base,p/"base.zip")
                        (p/"base.zip").unlink()
                    sig=signature(live,p/"copy.zip")
                    (p/"copy.zip").unlink()
                    if sig!=canon_sig[fam]:
                        held["unique_source"]+=1;continue
                except Exception as exc:
                    held["source_check_error"]+=1
                    print("KEEP_SOURCE_CHECK",aid,type(exc).__name__)
                    continue
            if remote_heads()!=initial: raise RuntimeError("Branches changed; stop")
            status,_=api("DELETE",f"/actions/artifacts/{aid}")
            if status!=204: raise RuntimeError("Delete failed")
            for attempt in range(10):
                absent,_=api("GET",f"/actions/artifacts/{aid}",True)
                if absent==404: break
                time.sleep(min(2**attempt,10))
            if absent!=404: raise RuntimeError("Deletion not confirmed")
            count+=1;total+=a["size_in_bytes"];deleted.append(aid)
            print("DELETED_VERIFIED",aid,fam,a["size_in_bytes"],flush=True)
        result={"deleted_count":count,"deleted_bytes":total,"deleted_ids":deleted,"held":dict(held),"candidate_count":len(candidates),"snapshot_count":len(rows)}
        print("CLEANUP_RESULT",json.dumps(result),flush=True)
        with open(os.environ["GITHUB_STEP_SUMMARY"],"a") as f:f.write("## Verified reproducible cleanup\n\n"+json.dumps(result,indent=2)+"\n")

if __name__=="__main__":main()
