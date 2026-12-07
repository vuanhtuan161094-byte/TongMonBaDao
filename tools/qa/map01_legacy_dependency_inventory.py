#!/usr/bin/env python3
"""Read-only inventory of legacy MAP01 candidates at the actual CI SHA.

Literal/path scans are conservative leads, never proof that generated names
or historical sources can be deleted. Keep shared/UI/PvE and legacy Saves.
"""
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)

prefixes = (
    "godot/art/onegame_world_r2/", "godot/art/map_d2_candidate/",
    "godot/art/tmb_original_buildings_v5/", "godot/art/tmb_buildings_ab_v7/",
    "godot/art/tmb_handpaint_v6/", "godot/art/tmb_rotation_b_candidates_v1/",
    "godot/art/reimagined_source_a_v3/", "godot/art/reimagined_source_a_v1/",
    "godot/art/art09_map01/",
)
tracked = [p.decode("utf-8") for p in git("ls-files", "-z").split(b"\0") if p]
candidates = [p for p in tracked if p.startswith(prefixes) and p.endswith((".png", ".webp", ".svg")) and not p.startswith("godot/art/onegame_world_r2/pve_") and not Path(p).name.startswith("map01_hud_")]
# Scan actual tracked runtime, CI, tests, source-generation and export files,
# excluding historical prose and large binary attachments. Keep any generated
# directory consumers visible even when the filename does not occur literally.
extensions = {".gd", ".tscn", ".tres", ".cfg", ".json", ".py", ".sh", ".yml", ".yaml", ".cjs", ".js", ".gdshader", ".toml", ".txt", ".cs"}
sources = {}
for path in tracked:
    if not path.startswith(("godot/", "tools/", ".github/")) or Path(path).suffix not in extensions:
        continue
    if path == "tools/qa/map01_legacy_dependency_inventory.py":
        continue
    if path.startswith("godot/art/") and Path(path).suffix not in {".json", ".cfg", ".txt"}:
        continue
    target = ROOT / path
    if target.is_file() and target.stat().st_size <= 8_000_000:
        sources[path] = target.read_text(encoding="utf-8", errors="replace")
rows = []
for path in candidates:
    name = Path(path).name
    parent = str(Path(path).parent)
    short_parent = parent.removeprefix("godot/")
    direct = [p for p,t in sources.items() if name in t and p != path]
    directory = [p for p,t in sources.items() if short_parent + "/" in t and p not in direct]
    rows.append({"path":path, "literal_consumers":direct, "directory_consumers_review":directory,
                 "status":"REFERENCED" if direct else ("DYNAMIC_REVIEW" if directory else "NO_LITERAL_MATCH_REVIEW")})
print(json.dumps({"head":git("rev-parse","HEAD").decode().strip(),"scanned_files":len(sources),"candidates":rows,
                  "limit":"No automatic deletion. Runtime/export validation and dynamic path review required."}, indent=2))
