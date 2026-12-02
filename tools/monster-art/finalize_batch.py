#!/usr/bin/env python3
"""Assemble a runtime atlas manifest and a labeled 1x monster contact sheet."""
from __future__ import annotations
import argparse, hashlib, json
from collections import defaultdict
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ACTIONS = {"idle": {"fps": 6.0, "loop": True}, "run": {"fps": 8.0, "loop": True},
           "attack": {"fps": 8.0, "loop": False, "contact_frame": 2},
           "hit": {"fps": 1.0, "loop": False}, "die": {"fps": 8.0, "loop": False}}

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("frame_sources", type=Path)
    ap.add_argument("packed_atlas", type=Path)
    ap.add_argument("texture", type=Path)
    ap.add_argument("runtime_manifest", type=Path)
    ap.add_argument("contact_sheet", type=Path)
    ap.add_argument("--resource-path", required=True)
    args = ap.parse_args()
    src = json.loads(args.frame_sources.read_text(encoding="utf-8"))
    packed = json.loads(args.packed_atlas.read_text(encoding="utf-8"))
    source_rows = {row["path"]: row for row in src["records"]}
    rects = {}
    for frame in packed["frames"]:
        key = Path(frame["file"]).as_posix()
        if frame["page"] != 0:
            raise SystemExit("Batch requires one runtime atlas page")
        rects[key] = frame["rect"]
    if set(rects) != set(source_rows):
        raise SystemExit("Packed atlas frame paths do not exactly match source frame paths")
    texture_sha = sha(args.texture)
    atlas = Image.open(args.texture).convert("RGBA")
    width, height = atlas.size
    entries = defaultdict(lambda: defaultdict(lambda: defaultdict(list)))
    for path, row in source_rows.items():
        rect = rects[path]
        entries[row["species_id"]][row["direction"]][row["action"]].append({
            "frame": row["frame"], "rect": rect, "pivot": row["pivot"],
            "source_path": path, "source_sha256": row["sha256"]
        })
    species = []
    for item in src["species"]:
        sid = item["id"]
        actions = {}
        for direction in src["directions"]:
            actions[direction] = {}
            for action, meta in src["actions"].items():
                frames = sorted(entries[sid][direction][action], key=lambda value: value["frame"])
                actions[direction][action] = {**meta, "frames": frames}
        species.append({**item, "directions": actions})
    result = {
        "schema": "tmb_monster_runtime_atlas_v1", "status": "candidate_qa_pending",
        "owner_approval": "pending", "art_self_review": "candidate_reviewed_at_1x",
        "generator": src.get("generator", "unknown"),
        "generator_model_version": src.get("generator_model_version", "not_provided"),
        "generation_record": src.get("generation_record", ""),
        "source_rights": src.get("source_rights", "unknown"),
        "cache_key": src.get("cache_key", ""),
        "source_sheet": src["source_sheet"], "source_sheet_sha256": src["source_sheet_sha256"],
        "texture": args.resource_path, "texture_sha256": texture_sha,
        "texture_size": [width, height], "atlas_padding": packed["padding"],
        "cell_size": src["grid"].get("cel", src["grid"].get("cell_size")), "foot_pivot": src.get("foot_pivot", [64, 120]),
        "directions_authored": src["directions"],
        "mirrored_playback": "horizontal_when_facing_left",
        "contact_sheet": str(args.contact_sheet), "species": species,
        "max_frames_by_tier": src.get("max_frames_by_tier", {"normal": 30, "elite": 46, "boss": 58}),
        "gameplay_authority_changed": False, "combat_timing_changed": False,
        "save_or_economy_changed": False,
    }
    args.runtime_manifest.parent.mkdir(parents=True, exist_ok=True)
    args.runtime_manifest.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # One contact sheet; each source cel remains at its native 128x128 pixels.
    cell = int(src["grid"].get("cel", src["grid"].get("cell_size"))[0]); label_w = 220; gap = 12
    panel_header = 42; row_h = cell + 24; actions = list(src["actions"])
    sheet = Image.new("RGBA", (label_w + len(src["species"]) * 4 * cell, 2 * (panel_header + len(actions) * row_h) + gap), (238, 229, 210, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        heading = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    except OSError:
        heading = small = ImageFont.load_default()
    y0 = 0
    for direction, title in (("se", "SE · mặt trước 3/4"), ("ne", "NE · mặt sau 3/4")):
        draw.text((10, y0 + 10), title, font=heading, fill=(43, 48, 42, 255))
        for sidx, item in enumerate(src["species"]):
            x = label_w + sidx * 4 * cell
            draw.text((x + 4, y0 + 12), item["name"] + " · " + item["id"], font=small, fill=(43, 48, 42, 255))
        y = y0 + panel_header
        for action in actions:
            draw.text((8, y + 5), action.upper(), font=small, fill=(43, 48, 42, 255))
            for sidx, item in enumerate(src["species"]):
                frame_paths = [row["path"] for row in src["records"]
                    if row["species_id"] == item["id"] and row["direction"] == direction and row["action"] == action]
                frame_paths.sort()
                for fidx, frame_path in enumerate(frame_paths):
                    image = Image.open(frame_path).convert("RGBA")
                    x = label_w + sidx * 4 * cell + fidx * cell
                    tile = Image.new("RGBA", (cell, cell), (238, 229, 210, 255))
                    tile.alpha_composite(image)
                    sheet.alpha_composite(tile, (x, y))
                    draw.text((x + 3, y + cell + 3), str(fidx), font=small, fill=(65, 63, 54, 255))
            y += row_h
        y0 += panel_header + len(actions) * row_h + gap
    args.contact_sheet.parent.mkdir(parents=True, exist_ok=True)
    sheet.convert("RGB").save(args.contact_sheet, optimize=True)
    print(json.dumps({"atlas_manifest": str(args.runtime_manifest), "texture_sha256": texture_sha,
                      "contact_sheet": str(args.contact_sheet), "size": [width, height],
                      "species": len(species), "frames": len(src["records"])}, ensure_ascii=False))

if __name__ == "__main__":
    main()
