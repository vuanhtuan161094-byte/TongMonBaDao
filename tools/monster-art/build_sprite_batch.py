#!/usr/bin/env python3
"""Split a fixed 12x8 ImageGen monster sheet into frame-by-frame source cels.

Art stays pixel-authored by ImageGen; this script only crops exact cells, applies
an alpha floor to near-transparent background noise, hashes output and writes
review metadata. It never warps, interpolates, or invents frames.
"""
from __future__ import annotations
import argparse, hashlib, json
from pathlib import Path
from PIL import Image

SPECIES = [
    {"id": "truc_thu", "name": "Trúc Thử", "block": 0, "display_scale": 0.34,
     "tier": "normal", "cast_reuse_action": "idle", "master_path": "source_art/monsters/r1_calibration/masters/truc_thu_master.png"},
    {"id": "thanh_lang", "name": "Thanh Lang", "block": 1, "display_scale": 0.48,
     "tier": "normal", "cast_reuse_action": "idle", "master_path": "source_art/monsters/r1_calibration/masters/thanh_lang_master.png"},
    {"id": "hac_lang", "name": "Hắc Lang", "block": 2, "display_scale": 0.52,
     "tier": "normal", "cast_reuse_action": "idle", "master_path": "source_art/monsters/r1_calibration/masters/hac_lang_master.png"},
]
ROWS = [
    ("se", "idle", 3), ("se", "run", 4), ("se", "attack", 4),
    ("se", "hit", 1), ("se", "die", 3),
    ("ne", "idle", 3), ("ne", "run", 4), ("ne", "attack", 4),
    ("ne", "hit", 1), ("ne", "die", 3),
]
ROW_TO_SOURCE = {
    ("se", "idle"): (0, 0), ("se", "run"): (1, 0), ("se", "attack"): (2, 0),
    ("se", "hit"): (3, 0), ("se", "die"): (3, 1),
    ("ne", "idle"): (4, 0), ("ne", "run"): (5, 0), ("ne", "attack"): (6, 0),
    ("ne", "hit"): (7, 0), ("ne", "die"): (7, 1),
}

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--alpha-floor", type=int, default=8)
    ap.add_argument("--pivot", nargs=2, type=int, default=(64, 120))
    args = ap.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    source = Image.open(args.sheet).convert("RGBA")
    if source.width % 12 or source.height % 8:
        raise SystemExit(f"Expected exact 12x8 grid; got {source.size}")
    cw, ch = source.width // 12, source.height // 8
    if cw != ch:
        raise SystemExit(f"Expected square cels; got {cw}x{ch}")
    source_sha = sha(args.sheet)
    species = []
    for item in SPECIES:
        master_path = Path(item["master_path"])
        if not master_path.is_file():
            raise SystemExit(f"Missing master source: {master_path}")
        species.append({**item, "master_sha256": sha(master_path), "asset_state": "candidate"})
    cache_key = hashlib.sha256((source_sha + ":monster-art-r1-v1:" +
        str(args.alpha_floor) + ":" + str(tuple(args.pivot))).encode("utf-8")).hexdigest()
    records = []
    for sp in species:
        block = int(sp["block"])
        sp_dir = args.out / str(sp["id"])
        for direction, action, count in ROWS:
            row, first = ROW_TO_SOURCE[(direction, action)]
            action_dir = sp_dir / direction / action
            action_dir.mkdir(parents=True, exist_ok=True)
            for frame in range(count):
                col = block * 4 + first + frame
                x, y = col * cw, row * ch
                cel = source.crop((x, y, x + cw, y + ch))
                px = cel.load()
                for py in range(ch):
                    for pxx in range(cw):
                        r, g, b, a = px[pxx, py]
                        if a <= args.alpha_floor:
                            px[pxx, py] = (0, 0, 0, 0)
                alpha = cel.getchannel("A")
                bbox = alpha.point(lambda v: 255 if v >= 16 else 0).getbbox()
                if bbox is None:
                    raise SystemExit(f"Empty frame: {sp['id']} {direction} {action} {frame}")
                out_file = action_dir / f"{frame:02d}.png"
                cel.save(out_file, optimize=True)
                records.append({
                    "species_id": sp["id"], "direction": direction, "action": action,
                    "frame": frame, "path": out_file.as_posix(), "source_cell": [row, col],
                    "size": [cw, ch], "pivot": list(args.pivot), "alpha_bbox_16": list(bbox),
                    "sha256": sha(out_file), "bytes": out_file.stat().st_size,
                })
    manifest = {
        "schema": "tmb_monster_frame_sources_v1", "status": "candidate_qa_pending",
        "owner_approval": "pending", "art_self_review": "candidate_reviewed_at_native_128px",
        "generator": "OpenAI ImageGen", "generator_model_version": "not_provided",
        "generation_record": "source_art/monsters/r1_calibration/generation_record.json",
        "source_rights": "generated_candidate; owner-provided reference redistribution rights unknown",
        "cache_key": cache_key,
        "source_sheet": args.sheet.as_posix(), "source_sheet_sha256": source_sha,
        "grid": {"columns": 12, "rows": 8, "cel": [cw, ch], "alpha_floor": args.alpha_floor},
        "directions": ["se", "ne"], "mirrored_playback": "horizontal_when_facing_left",
        "foot_pivot": list(args.pivot), "species": species,
        "max_frames_by_tier": {"normal": 30, "elite": 46, "boss": 58},
        "actions": {
            "idle": {"frames_per_direction": 3, "fps": 6, "loop": True},
            "run": {"frames_per_direction": 4, "fps": 8, "loop": True},
            "attack": {"frames_per_direction": 4, "fps": 8, "loop": False, "contact_frame": 2},
            "hit": {"frames_per_direction": 1, "fps": 1, "loop": False},
            "die": {"frames_per_direction": 3, "fps": 8, "loop": False},
        },
        "records": records,
    }
    out_manifest = args.out / "frame_sources.json"
    out_manifest.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"species": len(SPECIES), "frames": len(records), "cel": [cw, ch], "manifest": str(out_manifest)}, ensure_ascii=False))

if __name__ == "__main__":
    main()
