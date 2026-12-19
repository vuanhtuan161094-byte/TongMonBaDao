#!/usr/bin/env python3
"""Bounded current-checkout context and read-only Git asset inventory."""
import argparse
import fnmatch
import json
import re
import subprocess
from collections import defaultdict
from pathlib import Path, PurePosixPath

BRANCH = "integration/pve-p0-playable-ui-20261103"
INDEX = "docs/operations/luna/GAMEPLAY_INDEX.json"
ALLOWED = {".gd", ".tscn", ".tres", ".godot", ".md", ".py", ".yml", ".yaml", ".json", ".csv", ".gdshader", ".cfg", ".js", ".cjs", ".mjs"}

def git(*args, cwd=None):
    return subprocess.check_output(["git", *args], cwd=cwd, text=True, encoding="utf-8", errors="replace")

def asset_summary(root, head, limit):
    """Committed blob sizes only; glob matching is an estimate, not a PCK manifest."""
    preset = git("show", f"{head}:godot/export_presets.cfg", cwd=root)
    match = re.search(r'^exclude_filter="([^"]*)"$', preset, re.M)
    if not match:
        raise ValueError("Web exclusion filter not found")
    filters = match.group(1).split(",")
    groups = defaultdict(list)
    excluded, excluded_bytes, asset_bytes, asset_count = 0, 0, 0, 0
    roots = ("godot/assets/", "godot/art/", "godot/labs/", "source_art/")
    for entry in git("ls-tree", "-r", "-l", "-z", head, cwd=root).split("\0"):
        if not entry:
            continue
        meta, path = entry.split("\t", 1)
        mode, kind, sha, size = meta.split()
        if kind != "blob" or not path.startswith(roots):
            continue
        size = int(size)
        asset_count += 1
        asset_bytes += size
        if size >= 1024:
            groups[sha].append((path, size))
        if path.startswith("godot/") and any(fnmatch.fnmatchcase(path[6:], pat) for pat in filters):
            excluded += 1
            excluded_bytes += size
    duplicates = sorted((v for v in groups.values() if len(v) > 1),
                        key=lambda v: (-(len(v)-1)*v[0][1], v[0][0]))
    return {"asset_files": asset_count, "logical_bytes": asset_bytes,
            "duplicate_groups": len(duplicates),
            "duplicate_logical_bytes": sum((len(v)-1)*v[0][1] for v in duplicates),
            "web_exclusion_candidates": excluded, "web_exclusion_candidate_bytes": excluded_bytes,
            "largest_duplicate_groups": [{"paths": [p for p, _ in v], "blob_bytes": v[0][1]}
                                         for v in duplicates[:limit]],
            "note": "SHA identity does not prove safe removal; glob estimate is not measured Web/PCK size. No files changed."}

def routing_priority(index, domain=None):
    """Preserve the approved read order; dependencies are not auto-expanded."""
    domains = index["domains"]
    if domain is not None and domain not in domains:
        raise ValueError("domain must be one of: " + ", ".join(domains))
    scoped = domains[domain]["documents"] if domain is not None else index.get("execution_documents", [])
    return list(dict.fromkeys([*index["read_first"], INDEX, *scoped]))


def routing_paths(paths, index, domain=None, history=False):
    """One eligibility policy for path discovery and lexical knowledge search."""
    priority = routing_priority(index, domain)
    rank = {name: i for i, name in enumerate(priority)}
    roots = tuple(index["domains"][domain]["roots"]) if domain is not None else ("godot/src/", "godot/data/", "godot/scenes/")
    historical = set(index["historical_segments"])
    excluded_exact = set(index["historical_exact"])
    out = []
    for name in paths:
        suffix = PurePosixPath(name).suffix.casefold()
        if not name or suffix not in ALLOWED:
            continue
        lower = name.casefold()
        if domain is not None and name not in rank and not name.startswith(roots):
            continue
        if not history:
            segments = historical - {"qa"} if domain == "ci" and name.startswith("tools/qa/") else historical
            if segments.intersection(lower.split("/")) or name in excluded_exact or "legacy" in lower:
                continue
            if name not in rank and (suffix == ".md" or name.startswith(("docs/", "wiki/", ".agents/skills/")) or not name.startswith(roots)):
                continue
        out.append(name)
    out.sort(key=lambda name: (rank.get(name, len(rank)), not name.startswith("godot/src/simulation/"), name))
    return out


# GDScript lexical retrieval only; not a semantic parser. Exact HEAD source.
FUNC_DEF = re.compile(r'^([ \t]*)(?:static\s+)?func\s+([A-Za-z_]\w*)\s*\(')

def gd_symbols(source, names):
    lines = source.splitlines()
    out = []
    for start, line in enumerate(lines):
        match = FUNC_DEF.match(line)
        if not match or match.group(2) not in names:
            continue
        indent = len(match.group(1).expandtabs(4))
        end = start + 1
        # Include multi-line signatures and nested statements. An unindented
        # nonblank line ends a function except a closing signature delimiter.
        while end < len(lines):
            raw = lines[end]
            body = raw.lstrip(' \t')
            if body and len(raw[:len(raw)-len(body)].expandtabs(4)) <= indent and not body.startswith((')', ']', '}')):
                break
            end += 1
        while end > start+1 and not lines[end-1].strip():
            end -= 1
        out.append({'name': match.group(2), 'start_line': start+1, 'end_line': end,
                    'source': '\n'.join(lines[start:end])})
    return out


def symbol_packet(root, head, paths, names, max_chars, references=False, limit=80):
    """Read only exact matches in explicitly scoped committed GDScript files."""
    names = list(dict.fromkeys(names))
    if not names or len(names)>8 or any(not re.fullmatch(r'[A-Za-z_]\w*', s) for s in names):
        raise ValueError('use 1..8 exact GDScript function identifiers')
    files = [p for p in paths if p.endswith('.gd')]
    packet = {'head': head, 'kind': 'gdscript_lexical_exact_head', 'names': names,
              'definitions': [], 'references': [], 'omitted': 0,
              'note': 'Lexical references are candidates, not resolved calls. Omitted body is not approval. Fetch exact line range before edits.'}
    if not files:
        return packet
    cmd = ['git','grep','-l','-z','-F']
    for name in names: cmd += ['-e',name]
    result = subprocess.run(cmd+[head,'--',*files],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,encoding='utf-8')
    if result.returncode not in (0,1):
        raise RuntimeError(result.stderr.strip())
    hits = set(x.split(':',1)[1] for x in result.stdout.split('\0') if ':' in x)
    candidates = [p for p in files if p in hits]
    packet['candidate_files'] = len(candidates)
    packet['candidate_files_scanned'] = min(limit,len(candidates))
    packet['candidate_scan_truncated'] = len(candidates)>limit
    def fits():
        return len(json.dumps(packet,ensure_ascii=False,indent=2))+64 <= max_chars
    refs = []
    pattern = re.compile(r'\b(?:'+ '|'.join(map(re.escape,names))+r')\b')
    for path in candidates[:limit]:
        source = git('show',f'{head}:{path}',cwd=root)
        for item in gd_symbols(source,set(names)):
            row = {'path':path,**item}
            packet['definitions'].append(row)
            if not fits():
                packet['definitions'].pop()
                row = {k:v for k,v in row.items() if k!='source'}
                row['body_omitted']=True
                packet['definitions'].append(row)
                if not fits(): packet['definitions'].pop(); packet['omitted']+=1
        if references:
            for i,line in enumerate(source.splitlines(),1):
                if not line.lstrip().startswith('#') and not FUNC_DEF.match(line) and pattern.search(line):
                    refs.append({'path':path,'line':i,'text':line.strip()[:240]})
    for row in refs:
        packet['references'].append(row)
        if not fits(): packet['references'].pop(); packet['omitted']+=1
    packet['missing_names']=[n for n in names if not any(x['name']==n for x in packet['definitions'])]
    # Never emit a partial JSON record or silently exceed the cap.
    while len(json.dumps(packet,ensure_ascii=False,indent=2))>max_chars:
        if packet['references']: packet['references'].pop()
        elif packet['definitions']: packet['definitions'].pop()
        else: raise ValueError('metadata exceeds character budget')
        packet['omitted']+=1
    return packet

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("terms", nargs="*", help="Case-insensitive path keywords, any match")
    p.add_argument("--limit", type=int, default=80)
    p.add_argument("--domain", help="Select a domain from the current routing index")
    p.add_argument("--history", action="store_true", help="Include history in this checkout only")
    p.add_argument("--asset-summary", action="store_true", help="Read-only committed asset SHA inventory")
    p.add_argument("--visual-sync", action="store_true", help="Delegate integrated visual readiness to the canonical Skill Router")
    p.add_argument("--expected-head", help="Verified live PR72 HEAD for --visual-sync")
    p.add_argument("--baseline-sha", help="Exact native capture source SHA for --visual-sync")
    p.add_argument("--visual-intent", choices=("production","reference","candidate"), default="production")
    p.add_argument("--symbol", action="append", default=[], help="Exact GDScript function name; repeat up to eight")
    p.add_argument("--symbol-file", action="append", default=[], help="Exact committed .gd path; explicit read scope")
    p.add_argument("--references", action="store_true", help="Include bounded lexical reference candidates")
    p.add_argument("--max-chars", type=int, default=12000, help="Hard character cap on symbol JSON (1000..16000)")
    args = p.parse_args()
    if not 1000 <= args.max_chars <= 16000:
        p.error("max-chars must be 1000..16000")
    if (args.symbol_file or args.references) and not args.symbol:
        p.error("--symbol-file and --references require --symbol")
    if len(args.symbol_file) > 8:
        p.error("at most eight explicit symbol files")
    if not 1 <= args.limit <= 500:
        p.error("limit must be 1..500")
    root = Path(git("rev-parse", "--show-toplevel").strip())
    head = git("rev-parse", "HEAD", cwd=root).strip()
    branch = git("rev-parse", "--abbrev-ref", "HEAD", cwd=root).strip()
    index = json.loads((root / INDEX).read_text(encoding="utf-8"))
    if branch != BRANCH:
        p.error(f"not the ONE GAME checkout ({branch}); sync the authorized branch first")
    if args.visual_sync:
        if args.terms or args.domain or args.history or args.symbol or args.asset_summary:
            p.error("--visual-sync cannot be combined with discovery options")
        if args.expected_head != head:
            p.error("provide --expected-head from verified live PR72 HEAD")
        router = "tools/luna/tmb_skill_router.cjs"
        clean = subprocess.run(["git","diff","--quiet",head,"--",router],cwd=root)
        if clean.returncode != 0:
            p.error("uncommitted router changes; cannot run visual sync")
        cmd = ["node",str(root / router),"--expected-head",head,"--visual-sync",
               "--visual-intent",args.visual_intent]
        if args.baseline_sha:
            cmd += ["--baseline-sha",args.baseline_sha]
        try:
            result = subprocess.run(cmd,cwd=root)
        except FileNotFoundError:
            p.error("Node unavailable; visual production blocked; use exact connector gate")
        raise SystemExit(result.returncode)
    if args.expected_head or args.baseline_sha or args.visual_intent != "production":
        p.error("visual gate arguments require --visual-sync")
    if args.asset_summary:
        if args.terms or args.domain or args.history or args.symbol:
            p.error("--asset-summary cannot be combined with search options")
        print(json.dumps({"head": head, "branch": branch, **asset_summary(root, head, min(args.limit, 20))}, ensure_ascii=False, indent=2))
        return
    if args.symbol:
        # Explicit committed snapshot, not dirty worktree. Never expand the
        # domain's dependencies or historical roots implicitly.
        index = json.loads(git("show", f"{head}:{INDEX}", cwd=root))
        all_paths = git("ls-tree", "-r", "--name-only", "-z", head, cwd=root).split("\0")
        try:
            scope = routing_paths(all_paths, index, args.domain, args.history)
            if args.symbol_file:
                allowed = set(routing_paths(all_paths, index, None, args.history))
                if any(x not in allowed or not x.endswith(".gd") for x in args.symbol_file):
                    p.error("explicit symbol file must be an eligible tracked .gd; use --history only when authorized")
                scope = list(dict.fromkeys(args.symbol_file))
            if args.terms:
                scope = [x for x in scope if any(t.casefold() in x.casefold() for t in args.terms)]
            packet = symbol_packet(root, head, scope, args.symbol, args.max_chars,
                                   args.references, min(args.limit, 80))
        except (KeyError, ValueError, RuntimeError) as exc:
            p.error(str(exc))
        print(json.dumps(packet, ensure_ascii=False, indent=2))
        return
    domains = index["domains"]
    if args.domain and args.domain not in domains:
        p.error("domain must be one of: " + ", ".join(domains))
    domain = domains.get(args.domain)
    paths = git("ls-files", "-z", cwd=root).split("\0")
    terms = [x.casefold() for x in args.terms]
    priority = routing_priority(index, args.domain)
    out = [name for name in routing_paths(paths, index, args.domain, args.history)
           if not terms or any(t in name.casefold() for t in terms)]
    print(json.dumps({"head": head, "branch": branch, "domain": args.domain,
                      "owner": domain["owner"] if domain else "select domain before writes",
                      "matched": len(out), "shown": min(len(out), args.limit),
                      "read_first": priority, "paths": out[:args.limit]}, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
