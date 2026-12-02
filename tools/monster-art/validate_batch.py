#!/usr/bin/env python3
"""Batch validation for monster sprite source frames and Godot atlas metadata."""
from __future__ import annotations
import argparse, hashlib, json, sys
from collections import Counter
from pathlib import Path
from PIL import Image

EXPECTED = {"idle": 3, "run": 4, "attack": 4, "hit": 1, "die": 3}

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
    records = src.get("records", [])
    runtime_species = atlas.get("species", [])
    ids = [str(row.get("id", "")) for row in runtime_species]
    if not ids or len(ids) != len(set(ids)):
        errors.append("species IDs are empty or duplicated")
    if len(records) != len(ids) * 30:
        errors.append(f"expected {len(ids)*30} source cels, got {len(records)}")
    if atlas.get("status") != "candidate_qa_pending" or atlas.get("owner_approval") != "pending":
        errors.append("candidate and owner approval states must remain explicit")
    if not atlas.get("cache_key") or not atlas.get("source_rights") or not atlas.get("generation_record"):
        errors.append("cache identity and source provenance/rights status must be recorded")
    if atlas.get("max_authored_frames_per_species") != 30:
        errors.append("normal species frame ceiling must be 30")
    texture_path = Path("godot") / atlas["texture"].removeprefix("res://")
    if not texture_path.is_file():
        errors.append(f"missing Godot atlas {texture_path}")
        texture_size = (0, 0)
    else:
        if sha(texture_path) != atlas.get("texture_sha256"):
            errors.append("runtime atlas SHA256 mismatch")
        texture_size = Image.open(texture_path).size
        if list(texture_size) != atlas.get("texture_size"):
            errors.append("runtime atlas dimensions mismatch")
    if not args.contact_sheet.is_file():
        errors.append("missing contact sheet")
    source_by_clip = Counter((r["species_id"], r["direction"], r["action"]) for r in records)
    atlas_ids = set(ids)
    source_ids = {str(r.get("species_id", "")) for r in records}
    if source_ids != atlas_ids:
        errors.append("source and runtime species sets differ")
    by_hash = Counter(r.get("sha256", "") for r in records)
    duplicate_hash_count = sum(n - 1 for n in by_hash.values() if n > 1)
    grouped = {}
    for row in records:
        key = (row["species_id"], row["direction"], row["action"])
        grouped.setdefault(key, []).append(row)
        path = Path(row["path"])
        if not path.is_file():
            errors.append(f"missing source cel {path}")
            continue
        if sha(path) != row.get("sha256"):
            errors.append(f"source SHA256 mismatch {path}")
            continue
        im = Image.open(path).convert("RGBA")
        if list(im.size) != row.get("size") or im.size != (128, 128):
            errors.append(f"unexpected frame size {path}: {im.size}")
        if im.getchannel("A").point(lambda v: 255 if v >= 16 else 0).getbbox() is None:
            errors.append(f"empty alpha frame {path}")
    for sid in sorted(atlas_ids):
        for direction in ("se", "ne"):
            for action, expected_count in EXPECTED.items():
                key = (sid, direction, action)
                frames = sorted(grouped.get(key, []), key=lambda r: int(r["frame"]))
                if len(frames) != expected_count:
                    errors.append(f"{sid}/{direction}/{action}: expected {expected_count} frames, got {len(frames)}")
                if len({r.get("sha256") for r in frames}) < len(frames):
                    errors.append(f"duplicate cel inside {sid}/{direction}/{action}")
        sp = next((row for row in runtime_species if row.get("id") == sid), {})
        directions = sp.get("directions", {})
        if set(directions) != {"se", "ne"}:
            errors.append(f"{sid}: authored direction mapping must be SE and NE")
        for direction, actions in directions.items():
            if set(actions) != set(EXPECTED):
                errors.append(f"{sid}/{direction}: action set mismatch")
                continue
            for action, clip in actions.items():
                frames = clip.get("frames", [])
                if len(frames) != EXPECTED[action]:
                    errors.append(f"{sid}/{direction}/{action}: runtime frame count mismatch")
                for frame in frames:
                    rect = frame.get("rect", [])
                    if len(rect) != 4:
                        errors.append(f"{sid}/{direction}/{action}: malformed atlas rect")
                        continue
                    x, y, w, h = map(int, rect)
                    if x < 0 or y < 0 or w != 128 or h != 128 or x + w > texture_size[0] or y + h > texture_size[1]:
                        errors.append(f"{sid}/{direction}/{action}: atlas bounds failure {rect}")
    if atlas.get("directions_authored") != ["se", "ne"] or atlas.get("mirrored_playback") != "horizontal_when_facing_left":
        errors.append("direction/mirror contract mismatch")
    pivot = src.get("foot_pivot")
    if pivot != [64, 120] or atlas.get("foot_pivot") != pivot:
        errors.append("fixed per-frame foot pivot mismatch")
    for species in runtime_species:
        master = Path(str(species.get("master_path", "")))
        if not master.is_file() or sha(master) != species.get("master_sha256"):
            errors.append(f"master source missing or SHA256 mismatch: {master}")
        if species.get("tier") != "normal" or species.get("asset_state") != "candidate":
            errors.append(f"species status/tier must remain explicit candidate normal: {species.get('id')}")
    if duplicate_hash_count:
        warnings.append(f"{duplicate_hash_count} exact duplicate cels across the full batch; review source reuse")
    edge_touch = sum(1 for r in records if r.get("alpha_bbox_16", [0, 0, 128, 128])[0] == 0 or r.get("alpha_bbox_16", [0, 0, 128, 128])[2] == 128)
    if edge_touch:
        warnings.append(f"{edge_touch} cels contain visible alpha at a left/right cell edge; checked on contact sheet")
    if not errors:
        print(json.dumps({"result": "TECH_PASS", "species": len(ids), "frames": len(records),
                          "directions": 2, "actions": sorted(EXPECTED), "texture_size": texture_size,
                          "texture_sha256": atlas.get("texture_sha256"), "contact_sheet": str(args.contact_sheet),
                          "owner_approval": "pending", "art_state": "candidate_self_reviewed",
                          "warnings": warnings}, ensure_ascii=False))
        return 0
    print(json.dumps({"result": "FAIL", "errors": errors, "warnings": warnings}, ensure_ascii=False))
    return 1

if __name__ == "__main__":
    sys.exit(main())
