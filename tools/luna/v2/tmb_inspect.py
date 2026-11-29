#!/usr/bin/env python3
"""Read-only TMB source, assets, CI and evidence discovery. Standard library."""
import argparse
import hashlib
import json
import re
import struct
import subprocess
from pathlib import Path

def git(*args):
    return subprocess.check_output(["git", *args])

def tracked():
    root = Path(git("rev-parse", "--show-toplevel").decode().strip())
    paths = git("-C", str(root), "ls-files", "-z").decode(errors="replace").split("\0")
    return root, [p for p in paths if p]

def match(query, *values):
    return all(any(t.casefold() in v.casefold() for v in values) for t in query.split())

def declarations(text):
    for i, line in enumerate(text.splitlines(), 1):
        m = re.match(r"^\s*(?:(?:static|@rpc)\s+)?(func|class_name|signal)\s+([A-Za-z_]\w*)", line)
        if m:
            yield {"line": i, "kind": m[1], "name": m[2], "signature": line.strip()[:300]}

def symbols(root, paths, query, api):
    for p in paths:
        if not p.startswith("godot/src/") or not p.endswith(".gd"):
            continue
        if api and not p.startswith("godot/src/simulation/"):
            continue
        f = root / p
        if f.is_file():
            for d in declarations(f.read_text(encoding="utf-8", errors="replace")):
                if match(query, p, d["signature"]):
                    yield {"path": p, **d}

def category(p):
    s = p.casefold()
    for k, keys in [
        ("actor", ("aschar", "actor", "disciple", "monster", "female")),
        ("vfx", ("vfx", "combat_v", "skill_fx", "spell")),
        ("world", ("map", "world", "terrain", "building", "facility", "sect")),
        ("ui", ("uiux", "hud", "icon", "font")),
        ("audio", (".ogg", ".wav", ".mp3"))]:
        if any(x in s for x in keys):
            return k
    return "other"

def assets(root, paths, query):
    extensions = {".png", ".webp", ".jpg", ".jpeg", ".svg", ".ogg", ".wav", ".mp3", ".ttf", ".otf", ".tres", ".atlas"}
    for p in paths:
        if not p.startswith(("godot/art/", "godot/assets/", "godot/data/", "source_art/")):
            continue
        f = root / p
        if f.suffix.lower() not in extensions or not match(query, p, category(p)):
            continue
        if f.is_file():
            yield {"path": p, "bytes": f.stat().st_size, "category_hint": category(p),
                   "res_path": "res://" + p[6:] if p.startswith("godot/") else None,
                   "approval": "UNKNOWN_VERIFY_REGISTRY"}

def ci(root, paths, query):
    for p in paths:
        if not p.startswith(".github/workflows/") or not p.endswith((".yml", ".yaml")):
            continue
        f = root / p
        if not f.is_file():
            continue
        s = f.read_text(encoding="utf-8", errors="replace")
        n = re.search(r"(?m)^name:\s*(.+)$", s)
        name = n[1].strip() if n else p
        if match(query, p, name):
            yield {"path": p, "name": name, "push_marker": bool(re.search(r"(?m)^\s+push:", s)),
                   "manual_marker": "workflow_dispatch" in s, "import_marker": "--import" in s,
                   "cache_marker": "actions/cache" in s, "reusable_marker": "workflow_call" in s}

def digest(f):
    h = hashlib.sha256()
    with f.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()

def png_size(f):
    with f.open("rb") as stream:
        b = stream.read(24)
    if len(b) == 24 and b[:8] == b"\x89PNG\r\n\x1a\n" and b[12:16] == b"IHDR":
        return list(struct.unpack(">II", b[16:24]))
    return None

def directory_report(directory, evidence=False):
    directory = Path(directory).resolve()
    if not directory.is_dir():
        raise ValueError("directory missing: " + str(directory))
    rows = []
    for f in sorted(directory.rglob("*")):
        if not f.is_file() or f.is_symlink():
            continue
        if evidence and f.suffix.lower() not in {".png", ".jpg", ".jpeg", ".webp", ".mp4", ".gif", ".avi"}:
            continue
        row = {"path": f.relative_to(directory).as_posix(), "bytes": f.stat().st_size}
        if evidence:
            row.update(sha256=digest(f), png_dimensions=png_size(f) if f.suffix.lower() == ".png" else None)
        rows.append(row)
    return rows

def benchmark(a, b):
    baseline, candidate = [json.loads(Path(x).read_text(encoding="utf-8")) for x in (a, b)]
    comparable = all(baseline.get(k) is not None and baseline.get(k) == candidate.get(k)
                     for k in ("task", "model", "baseline_sha"))
    result = {"comparable_metadata": comparable, "acceptance": [baseline.get("acceptance"), candidate.get("acceptance")],
              "delta_candidate_minus_baseline": {}}
    for key in ("elapsed_seconds", "usage_delta", "rework_rounds"):
        x, y = baseline.get(key), candidate.get(key)
        same_unit = key != "usage_delta" or (baseline.get("usage_unit") and baseline.get("usage_unit") == candidate.get("usage_unit"))
        if comparable and same_unit and type(x) in (int, float) and type(y) in (int, float):
            result["delta_candidate_minus_baseline"][key] = y - x
    return result

def selftest():
    from tempfile import TemporaryDirectory
    assert [d["name"] for d in declarations("class_name Demo\nstatic func run():\n# func fake()\nsignal done")] == ["Demo", "run", "done"]
    assert match("mine work", "mine.gd", "perform_work") and not match("missing", "mine")
    assert category("godot/art/map01.png") == "world"
    with TemporaryDirectory() as d:
        p = Path(d)
        (p / "x.png").write_bytes(b"\x89PNG\r\n\x1a\n" + b"\0\0\0\rIHDR" + struct.pack(">II", 1280, 720))
        assert directory_report(p, True)[0]["png_dimensions"] == [1280, 720]
        base = {"task": "x", "model": "Luna Max", "baseline_sha": "abc", "elapsed_seconds": 20, "usage_delta": 2, "usage_unit": "u"}
        (p / "a.json").write_text(json.dumps(base))
        (p / "b.json").write_text(json.dumps({**base, "elapsed_seconds": 10, "usage_delta": 1}))
        assert benchmark(p / "a.json", p / "b.json")["delta_candidate_minus_baseline"]["elapsed_seconds"] == -10
    return {"selftest": "PASS", "scope": "synthetic helper tests only"}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="cmd", required=True)
    for name in ("symbols", "assets", "ci"):
        q = sub.add_parser(name)
        q.add_argument("--query", default="")
        q.add_argument("--limit", type=int, default=80)
        if name == "symbols":
            q.add_argument("--api", action="store_true")
    for name in ("web", "evidence"):
        q = sub.add_parser(name)
        q.add_argument("directory")
        q.add_argument("--limit", type=int, default=80)
    q = sub.add_parser("benchmark")
    q.add_argument("baseline")
    q.add_argument("candidate")
    sub.add_parser("selftest")
    a = p.parse_args()
    if hasattr(a, "limit") and not 1 <= a.limit <= 10000:
        p.error("limit must be 1..10000")
    if a.cmd == "selftest":
        result = selftest()
    elif a.cmd == "benchmark":
        result = benchmark(a.baseline, a.candidate)
    elif a.cmd in ("web", "evidence"):
        rows = directory_report(a.directory, a.cmd == "evidence")
        result = {"count": len(rows), "total_bytes": sum(x["bytes"] for x in rows),
                  "rows": sorted(rows, key=lambda x: (-x["bytes"], x["path"]))[:a.limit],
                  "note": "file inventory only; not visual approval or network payload"}
    else:
        root, paths = tracked()
        if a.cmd == "symbols":
            rows = list(symbols(root, paths, a.query, a.api))
        elif a.cmd == "assets":
            rows = sorted(assets(root, paths, a.query), key=lambda x: (-x["bytes"], x["path"]))
        else:
            rows = list(ci(root, paths, a.query))
        result = {"head": git("-C", str(root), "rev-parse", "HEAD").decode().strip(),
                  "matched": len(rows), "rows": rows[:a.limit],
                  "note": "tracked working tree, may contain local changes; lexical discovery only"}
    print(json.dumps(result, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
