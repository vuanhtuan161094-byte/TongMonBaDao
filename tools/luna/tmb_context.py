#!/usr/bin/env python3
"""Read-only, bounded tracked-path index for TMB agents; Python standard library."""
import argparse
import json
import subprocess
from pathlib import PurePosixPath

def git(*args):
    return subprocess.check_output(["git", *args], text=True, encoding="utf-8", errors="replace")

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("terms", nargs="*", help="Case-insensitive path keywords, any match")
    p.add_argument("--limit", type=int, default=80)
    args = p.parse_args()
    if not 1 <= args.limit <= 500:
        p.error("limit must be 1..500")
    paths = git("ls-files", "-z").split("\0")
    allowed = {".gd", ".tscn", ".tres", ".godot", ".md", ".py", ".yml", ".yaml", ".json", ".csv", ".gdshader", ".cfg"}
    terms = [x.casefold() for x in args.terms]
    out = []
    for name in paths:
        if not name:
            continue
        path = PurePosixPath(name)
        if path.suffix.casefold() not in allowed:
            continue
        if any(x in name.casefold().split("/") for x in ("outputs", "archive", ".godot", "qa_evidence")):
            continue
        if terms and not any(t in name.casefold() for t in terms):
            continue
        out.append(name)
    print(json.dumps({"head": git("rev-parse", "HEAD").strip(), "matched": len(out), "shown": min(len(out), args.limit), "paths": out[:args.limit]}, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
