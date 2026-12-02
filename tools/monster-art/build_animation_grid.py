#!/usr/bin/env python3
"""Split a data-configured RGBA monster animation grid into verified cels."""
from __future__ import annotations
import argparse, hashlib, json
from pathlib import Path
from PIL import Image, ImageFilter

PIPELINE_VERSION = "monster-art-grid-v2"

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet", type=Path)
    ap.add_argument("config", type=Path)
    ap.add_argument("out", type=Path)
    args = ap.parse_args()
    cfg = json.loads(args.config.read_text(encoding="utf-8"))
    sheet = Image.open(args.sheet).convert("RGBA")
    grid = cfg["grid"]
    columns, rows = int(grid["columns"]), int(grid["rows"])
    if sheet.width < columns or sheet.height < rows:
        raise SystemExit("Invalid grid")
    source_sha = sha(args.sheet)
    config_sha = sha(args.config)
    cache_key = hashlib.sha256(f"{source_sha}:{config_sha}:{PIPELINE_VERSION}".encode()).hexdigest()
    out = args.out
    out.mkdir(parents=True, exist_ok=True)
    cell_w, cell_h = map(int, grid["cell_size"])
    alpha_floor = int(grid.get("alpha_floor", 8))
    core_alpha = int(grid.get("core_alpha", 64))
    dilation = int(grid.get("edge_dilation", 4))
    species = cfg["species"]
    species_by_id = {str(row["id"]): row for row in species}
    if len(species_by_id) != len(species):
        raise SystemExit("Duplicate species ID")
    for row in species:
        master = Path(row["master_path"])
        if not master.is_file():
            raise SystemExit(f"Missing master: {master}")
        row["master_sha256"] = sha(master)
        row["asset_state"] = "candidate"
    # The generator tends to draw each figure edge-to-edge inside its grid cell.
    # Measure a single envelope per species, then uniformly fit every cel in
    # that species to the same content box. This avoids clipped silhouettes
    # without changing proportions or making frame-to-frame scale jumps.
    fit_width, fit_height = map(int, grid.get("content_max_size", [cell_w - 10, cell_h - 10]))
    max_bbox_by_species = {sid: [0, 0] for sid in species_by_id}
    for layout in cfg["rows"]:
        direction, action, source_row = str(layout["direction"]), str(layout["action"]), int(layout["row"])
        counts = layout["frame_counts"]
        for species_index, sp in enumerate(species):
            sid = str(sp["id"])
            for frame in range(int(counts.get(sid, 0))):
                col = species_index * int(grid["frames_per_species_row"]) + frame
                x0, x1 = round(col * sheet.width / columns), round((col + 1) * sheet.width / columns)
                y0, y1 = round(source_row * sheet.height / rows), round((source_row + 1) * sheet.height / rows)
                probe = sheet.crop((x0, y0, x1, y1))
                a = probe.getchannel("A")
                a = a.point(lambda value: 0 if value <= alpha_floor else value)
                core = a.point(lambda value: 255 if value >= core_alpha else 0)
                if dilation > 0:
                    core = core.filter(ImageFilter.MaxFilter(dilation * 2 + 1))
                a = Image.composite(a, Image.new("L", probe.size, 0), core.point(lambda value: 255 if value else 0))
                bbox = a.point(lambda value: 255 if value >= 16 else 0).getbbox()
                if bbox is not None:
                    max_bbox_by_species[sid][0] = max(max_bbox_by_species[sid][0], bbox[2] - bbox[0])
                    max_bbox_by_species[sid][1] = max(max_bbox_by_species[sid][1], bbox[3] - bbox[1])
    fit_scale_by_species = {}
    for sid, (width, height) in max_bbox_by_species.items():
        if width <= 0 or height <= 0:
            raise SystemExit(f"No visible source pixels for species {sid}")
        scale = min(1.0, fit_width / width, fit_height / height)
        fit_scale_by_species[sid] = scale
        species_by_id[sid]["source_max_bbox"] = [width, height]
        species_by_id[sid]["cel_fit_scale"] = round(scale, 6)
    records = []
    action_counts = {str(row["id"]): {} for row in species}
    group_seen: dict[tuple[str,str,str], set[str]] = {}
    for layout in cfg["rows"]:
        direction, action, source_row = str(layout["direction"]), str(layout["action"]), int(layout["row"])
        counts = layout["frame_counts"]
        if direction not in ("se", "ne") or not 0 <= source_row < rows:
            raise SystemExit(f"Invalid row mapping: {layout}")
        for species_index, sp in enumerate(species):
            sid = str(sp["id"])
            count = int(counts.get(sid, 0))
            if not 0 <= count <= int(grid["frames_per_species_row"]):
                raise SystemExit(f"Invalid frame count {sid}/{direction}/{action}: {count}")
            start_col = species_index * int(grid["frames_per_species_row"])
            seen = group_seen.setdefault((sid, direction, action), set())
            saved_for_clip = 0
            for frame in range(count):
                col = start_col + frame
                x0, x1 = round(col * sheet.width / columns), round((col + 1) * sheet.width / columns)
                y0, y1 = round(source_row * sheet.height / rows), round((source_row + 1) * sheet.height / rows)
                cel = sheet.crop((x0, y0, x1, y1))
                if cel.width > cell_w or cel.height > cell_h:
                    raise SystemExit(f"Grid cell exceeds target at {source_row},{col}: {cel.size}")
                # Remove transparent color fringe, retain soft brush edges close
                # to opaque paint, and strip the generator's low-alpha cell haze.
                r,g,b,a = cel.split()
                a = a.point(lambda value: 0 if value <= alpha_floor else value)
                core = a.point(lambda value: 255 if value >= core_alpha else 0)
                if dilation > 0:
                    core = core.filter(ImageFilter.MaxFilter(dilation * 2 + 1))
                keep = core.point(lambda value: 255 if value else 0)
                a = Image.composite(a, Image.new("L", cel.size, 0), keep)
                cel.putalpha(a)
                pixels = cel.load()
                for py in range(cel.height):
                    for px in range(cel.width):
                        if pixels[px, py][3] == 0:
                            pixels[px, py] = (0,0,0,0)
                bbox = a.point(lambda value: 255 if value >= 16 else 0).getbbox()
                if bbox is None:
                    raise SystemExit(f"Empty cel {sid}/{direction}/{action}/{frame}")
                # Tight crop on visible paint, uniform species-level scale,
                # centered horizontally and bottom anchored at shared pivot.
                visible = cel.crop(bbox)
                scale = fit_scale_by_species[sid]
                out_w = max(1, round(visible.width * scale))
                out_h = max(1, round(visible.height * scale))
                visible = visible.resize((out_w, out_h), Image.Resampling.LANCZOS)
                padded = Image.new("RGBA", (cell_w,cell_h), (0,0,0,0))
                px = (cell_w-out_w)//2
                py = max(0, min(cell_h-out_h, int(grid["foot_pivot"][1])-out_h))
                padded.alpha_composite(visible, (px,py))
                digest = hashlib.sha256(padded.tobytes()).hexdigest()
                if digest in seen:
                    print(f"REUSED_IDENTICAL_POSE {sid}/{direction}/{action}/{frame}; not emitted as a distinct cel")
                    continue
                seen.add(digest)
                clip = out / sid / direction / action
                clip.mkdir(parents=True,exist_ok=True)
                path = clip / f"{saved_for_clip:02d}.png"
                padded.save(path,optimize=True)
                alpha_bbox = padded.getchannel("A").point(lambda value: 255 if value >= 16 else 0).getbbox()
                record = {
                    "species_id":sid,"direction":direction,"action":action,"frame":saved_for_clip,
                    "path":path.as_posix(),"source_cell":[source_row,col],
                    "size":[cell_w,cell_h],"pivot":list(grid["foot_pivot"]),
                    "alpha_bbox_16":list(alpha_bbox),"sha256":sha(path),"bytes":path.stat().st_size
                }
                records.append(record)
                saved_for_clip += 1
            action_counts[sid][f"{direction}/{action}"] = saved_for_clip
    for sp in species:
        sid = str(sp["id"])
        sp["action_frame_counts"] = {}
        for action in cfg["actions"]:
            sp["action_frame_counts"][action] = max(
                action_counts[sid].get(f"{direction}/{action}",0) for direction in ("se","ne"))
    result = {
        "schema":"tmb_monster_frame_sources_v1","status":"candidate_qa_pending",
        "owner_approval":"pending","art_self_review":"candidate_master_and_animation_sheet_reviewed",
        "generator":cfg.get("generator","OpenAI ImageGen"),
        "generator_model_version":cfg.get("generator_model_version","not_provided"),
        "generation_record":cfg.get("generation_record",""),
        "source_rights":cfg.get("source_rights","unknown"),
        "cache_key":cache_key,"config_sha256":config_sha,
        "source_sheet":args.sheet.as_posix(),"source_sheet_sha256":source_sha,
        "grid":{"columns":columns,"rows":rows,"source_size":list(sheet.size),
                "cell_size":[cell_w,cell_h],"content_max_size":[fit_width,fit_height],"alpha_floor":alpha_floor,
                "core_alpha":core_alpha,"edge_dilation":dilation},
        "directions":["se","ne"],"mirrored_playback":"horizontal_when_facing_left",
        "foot_pivot":list(grid["foot_pivot"]),"max_frames_by_tier":cfg["max_frames_by_tier"],
        "species":species,"actions":cfg["actions"],"rows":cfg["rows"],"records":records
    }
    manifest = out / "frame_sources.json"
    manifest.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"species":len(species),"frames":len(records),"cell_size":[cell_w,cell_h],
        "cache_key":cache_key,"manifest":str(manifest)},ensure_ascii=False))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
