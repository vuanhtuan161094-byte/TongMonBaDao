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
ALLOWED = {".gd", ".tscn", ".tres", ".godot", ".md", ".py", ".yml", ".yaml", ".json", ".csv", ".gdshader", ".cfg"}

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

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("terms", nargs="*", help="Case-insensitive path keywords, any match")
    p.add_argument("--limit", type=int, default=80)
    p.add_argument("--domain", help="Select a domain from the current routing index")
    p.add_argument("--history", action="store_true", help="Include history in this checkout only")
    p.add_argument("--asset-summary", action="store_true", help="Read-only committed asset SHA inventory")
    args = p.parse_args()
    if not 1 <= args.limit <= 500:
        p.error("limit must be 1..500")
    root = Path(git("rev-parse", "--show-toplevel").strip())
    head = git("rev-parse", "HEAD", cwd=root).strip()
    branch = git("rev-parse", "--abbrev-ref", "HEAD", cwd=root).strip()
    index = json.loads((root / INDEX).read_text(encoding="utf-8"))
    if branch != BRANCH:
        p.error(f"not the ONE GAME checkout ({branch}); sync the authorized branch first")
    if args.asset_summary:
        if args.terms or args.domain or args.history:
            p.error("--asset-summary cannot be combined with search options")
        print(json.dumps({"head": head, "branch": branch, **asset_summary(root, head, min(args.limit, 20))}, ensure_ascii=False, indent=2))
        return
    domains = index["domains"]
    if args.domain and args.domain not in domains:
        p.error("domain must be one of: " + ", ".join(domains))
    domain = domains.get(args.domain)
    paths = git("ls-files", "-z", cwd=root).split("\0")
    terms = [x.casefold() for x in args.terms]
    historical = set(index["historical_segments"])
    excluded_exact = set(index["historical_exact"])
    priority = set(index["read_first"]) | {INDEX}
    if domain:
        priority.update(domain["documents"])
    else:
        priority.update(index.get("execution_documents", []))
    out = []
    for name in paths:
        if not name or PurePosixPath(name).suffix.casefold() not in ALLOWED:
            continue
        lower = name.casefold()
        history_segments = historical - {"qa"} if args.domain == "ci" and name.startswith("tools/qa/") else historical
        if not args.history and (history_segments.intersection(lower.split("/")) or name in excluded_exact or "legacy" in lower):
            continue
        if domain and name not in priority and not name.startswith(tuple(domain["roots"])):
            continue
        if terms and not any(t in lower for t in terms):
            continue
        if not args.history and name not in priority:
            if name.startswith(("docs/", "wiki/", ".agents/skills/")) or PurePosixPath(name).suffix.casefold() == ".md":
                continue
            if not domain and not name.startswith(("godot/src/", "godot/data/", "godot/scenes/", "tools/", ".github/workflows/")):
                continue
        out.append(name)
    out.sort(key=lambda name: (name not in priority, not name.startswith("godot/src/simulation/"), name))
    print(json.dumps({"head": head, "branch": branch, "domain": args.domain,
                      "owner": domain["owner"] if domain else "select domain before writes",
                      "matched": len(out), "shown": min(len(out), args.limit),
                      "read_first": sorted(priority), "paths": out[:args.limit]}, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
