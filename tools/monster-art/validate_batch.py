#!/usr/bin/env python3
"""Batch validation for monster source cels, tier budgets and runtime atlases."""
from __future__ import annotations
import argparse, hashlib, json, sys
from collections import Counter
from pathlib import Path
from PIL import Image

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("frame_sources", type=Path)
    ap.add_argument("atlas_manifest", type=Path)
    ap.add_argument("contact_sheet", type=Path)
    args = ap.parse_args()
    src = json.loads(args.frame_sources.read_text(encoding="utf-8"))
    atlas = json.loads(args.atlas_manifest.read_text(encoding="utf-8"))
    errors, warnings = [], []
    records, species_rows = src.get("records", []), src.get("species", [])
    runtime_species = atlas.get("species", [])
    ids = [str(row.get("id", "")) for row in species_rows]
    atlas_ids = [str(row.get("id", "")) for row in runtime_species]
    if not ids or len(ids) != len(set(ids)):
        errors.append("source species IDs are empty or duplicated")
    if ids != atlas_ids:
        errors.append("runtime species order/set differs from source metadata")
    if atlas.get("status") != "candidate_qa_pending" or atlas.get("owner_approval") != "pending":
        errors.append("candidate and owner approval states must remain explicit")
    if not atlas.get("cache_key") or not atlas.get("source_rights") or not atlas.get("generation_record"):
        errors.append("cache identity and source provenance/rights status must be recorded")
    if atlas.get("source_sheet_sha256") != src.get("source_sheet_sha256"):
        errors.append("runtime and source sheet hashes differ")
    source_actions = src.get("actions", {})
    directions = src.get("directions", [])
    if set(directions) != {"se", "ne"}:
        errors.append("exactly two authored SE/NE directions are required")
    cell_size = src.get("grid", {}).get("cell_size", src.get("grid", {}).get("cel"))
    if not cell_size or len(cell_size) != 2:
        errors.append("source cell size missing")
        cell_size = [0, 0]
    cell_size = list(map(int, cell_size))
    texture_path = Path("godot") / atlas.get("texture", "").removeprefix("res://")
    if not texture_path.is_file():
        errors.append(f"missing Godot atlas {texture_path}")
        texture_size = (0, 0)
    else:
        if sha(texture_path) != atlas.get("texture_sha256"):
            errors.append("runtime atlas SHA256 mismatch")
        texture_size = Image.open(texture_path).size
        if list(texture_size) != atlas.get("texture_size"):
            errors.append("runtime atlas dimensions mismatch")
    if list(atlas.get("cell_size", [])) != cell_size:
        errors.append("runtime/source cell-size mismatch")
    if not args.contact_sheet.is_file():
        errors.append("missing contact sheet")
    if atlas.get("directions_authored") != ["se", "ne"] or atlas.get("mirrored_playback") != "horizontal_when_facing_left":
        errors.append("direction/mirror contract mismatch")
    if atlas.get("foot_pivot") != src.get("foot_pivot"):
        errors.append("runtime/source foot pivot mismatch")
    if atlas.get("max_frames_by_tier") != src.get("max_frames_by_tier"):
        errors.append("runtime/source tier frame ceilings differ")
    source_by_clip = {}
    grouped = {}
    for row in records:
        key = (str(row.get("species_id", "")), str(row.get("direction", "")), str(row.get("action", "")))
        grouped.setdefault(key, []).append(row)
        path = Path(row.get("path", ""))
        if not path.is_file():
            errors.append(f"missing source cel {path}")
            continue
        if sha(path) != row.get("sha256"):
            errors.append(f"source SHA256 mismatch {path}")
            continue
        im = Image.open(path).convert("RGBA")
        if list(im.size) != cell_size or im.size != (int(row["size"][0]), int(row["size"][1])):
            errors.append(f"unexpected frame size {path}: {im.size}")
        if im.getchannel("A").point(lambda value: 255 if value >= 16 else 0).getbbox() is None:
            errors.append(f"empty alpha frame {path}")
        source_by_clip[key] = source_by_clip.get(key, 0) + 1
    species_by_id = {str(row["id"]): row for row in species_rows}
    runtime_by_id = {str(row["id"]): row for row in runtime_species}
    expected_total = 0
    for sid, sp in species_by_id.items():
        tier = str(sp.get("tier", ""))
        ceilings = src.get("max_frames_by_tier", {})
        per_action = sp.get("action_frame_counts", {})
        total = 0
        for direction in directions:
            for action, meta in source_actions.items():
                expected = int(per_action.get(action, meta.get("frames_per_direction", 0)))
                total += expected
                rows = sorted(grouped.get((sid, direction, action), []), key=lambda row: int(row["frame"]))
                if len(rows) != expected:
                    errors.append(f"{sid}/{direction}/{action}: expected {expected} frames, got {len(rows)}")
                if len({row.get("sha256") for row in rows}) != len(rows):
                    errors.append(f"duplicate cel inside {sid}/{direction}/{action}; do not count held duplicates as authored frames")
                rt_sp = runtime_by_id.get(sid, {})
                rt_dirs = rt_sp.get("directions", {})
                if set(rt_dirs) != {"se", "ne"}:
                    errors.append(f"{sid}: runtime authored direction mapping must be SE and NE")
                    continue
                for rt_direction, actions in rt_dirs.items():
                    if set(actions) != set(source_actions):
                        errors.append(f"{sid}/{rt_direction}: runtime action set mismatch")
                        break
                    clip = actions.get(action, {})
                    frames = clip.get("frames", [])
                    if len(frames) != expected:
                        errors.append(f"{sid}/{rt_direction}/{action}: runtime frame count mismatch")
                    if any(list(frame.get("rect", [0,0,0,0])[2:]) != cell_size for frame in frames):
                        errors.append(f"{sid}/{rt_direction}/{action}: runtime atlas rect size mismatch")
                    for frame in frames:
                        rect = frame.get("rect", [])
                        if len(rect) != 4:
                            errors.append(f"{sid}/{rt_direction}/{action}: malformed atlas rect")
                            continue
                        x,y,w,h = map(int,rect)
                        if x < 0 or y < 0 or w != cell_size[0] or h != cell_size[1] or x+w > texture_size[0] or y+h > texture_size[1]:
                            errors.append(f"{sid}/{rt_direction}/{action}: atlas bounds failure {rect}")
        expected_total += total
        if not ceilings.get(tier):
            errors.append(f"{sid}: missing frame ceiling for tier {tier}")
        elif total > int(ceilings[tier]):
            errors.append(f"{sid}: {total} authored frames exceeds {tier} ceiling {ceilings[tier]}")
        master = Path(str(sp.get("master_path", "")))
        if not master.is_file() or sha(master) != sp.get("master_sha256"):
            errors.append(f"master source missing or SHA256 mismatch: {master}")
        if sp.get("asset_state") != "candidate":
            errors.append(f"{sid}: new monster artwork must remain candidate")
        if str(sp.get("cast_reuse_action", "")) not in set(source_actions) | {"idle"}:
            errors.append(f"{sid}: cast reuse action is not present in authored clip set")
    if len(records) != expected_total:
        errors.append(f"source record count mismatch: expected {expected_total}, got {len(records)}")
    by_hash = Counter(row.get("sha256", "") for row in records)
    duplicate_hash_count = sum(n - 1 for n in by_hash.values() if n > 1)
    if duplicate_hash_count:
        warnings.append(f"{duplicate_hash_count} exact duplicate cels across species/actions; review intentional source reuse")
    edge_touch = sum(1 for row in records if row.get("alpha_bbox_16", [1,0,0,0])[0] == 0 or row.get("alpha_bbox_16", [1,0,0,0])[2] == cell_size[0])
    if edge_touch:
        warnings.append(f"{edge_touch} cels contain visible alpha at a left/right cell edge; inspect contact sheet")
    if not errors:
        print(json.dumps({"result":"TECH_PASS","species":len(ids),"frames":len(records),
            "tiers":{sid:row.get("tier") for sid,row in species_by_id.items()},"directions":2,
            "actions":sorted(source_actions),"texture_size":texture_size,
            "texture_sha256":atlas.get("texture_sha256"),"contact_sheet":str(args.contact_sheet),
            "owner_approval":"pending","art_state":"candidate_self_reviewed","warnings":warnings},ensure_ascii=False))
        return 0
    print(json.dumps({"result":"FAIL","errors":errors,"warnings":warnings},ensure_ascii=False))
    return 1

if __name__ == "__main__":
    sys.exit(main())
