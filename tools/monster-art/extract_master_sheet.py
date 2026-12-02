#!/usr/bin/env python3
"""Extract isolated RGBA monster masters from one transparent concept sheet."""
from __future__ import annotations
import argparse, hashlib, json
from pathlib import Path
import numpy as np
from PIL import Image
try:
    import cv2
except ImportError:
    cv2 = None

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet", type=Path)
    ap.add_argument("config", type=Path)
    ap.add_argument("out", type=Path)
    args = ap.parse_args()
    cfg = json.loads(args.config.read_text(encoding="utf-8"))
    if args.out.exists():
        raise SystemExit(f"Refusing overwrite: {args.out}")
    source = Image.open(args.sheet).convert("RGBA")
    rgba = np.asarray(source)
    alpha = rgba[:, :, 3]
    if alpha.min() != 0 or float((alpha == 0).mean()) < 0.12:
        raise SystemExit("Expected transparent source sheet; opaque background rejected")
    core_threshold = int(cfg.get("core_alpha", 64))
    binary = alpha >= core_threshold
    if cv2 is not None:
        count, labels, stats, _ = cv2.connectedComponentsWithStats(binary.astype(np.uint8), connectivity=8)
        components = [
            (int(stats[i, cv2.CC_STAT_LEFT]), int(stats[i, cv2.CC_STAT_TOP]),
             int(stats[i, cv2.CC_STAT_WIDTH]), int(stats[i, cv2.CC_STAT_HEIGHT]),
             int(stats[i, cv2.CC_STAT_AREA]), i)
            for i in range(1, count) if int(stats[i, cv2.CC_STAT_AREA]) >= int(cfg.get("min_component_pixels", 10000))
        ]
    else:
        from scipy import ndimage
        labels, count = ndimage.label(binary, structure=np.ones((3, 3), dtype=np.uint8))
        areas = np.bincount(labels.ravel())
        components = []
        for label_id in range(1, count + 1):
            area = int(areas[label_id])
            if area < int(cfg.get("min_component_pixels", 10000)):
                continue
            rows, cols = np.nonzero(labels == label_id)
            components.append((int(cols.min()), int(rows.min()), int(cols.max()+1-cols.min()),
                               int(rows.max()+1-rows.min()), area, label_id))
    components.sort(key=lambda row: row[0])
    species = cfg["species"]
    if len(components) != len(species):
        raise SystemExit(f"Expected {len(species)} isolated monsters, found {len(components)} significant components")
    args.out.mkdir(parents=True)
    records = []
    margin = int(cfg.get("crop_margin", 12))
    edge = int(cfg.get("edge_dilation", 4))
    alpha_floor = int(cfg.get("alpha_floor", 8))
    for spec, (x, y, w, h, area, label_id) in zip(species, components):
        x0, y0 = max(0, x-margin), max(0, y-margin)
        x1, y1 = min(source.width, x+w+margin), min(source.height, y+h+margin)
        labels_crop = labels[y0:y1, x0:x1]
        core = (labels_crop == label_id).astype(np.uint8) * 255
        if edge:
            size = edge*2+1
            if cv2 is not None:
                core = cv2.dilate(core, np.ones((size, size), np.uint8))
            else:
                from scipy import ndimage
                core = ndimage.binary_dilation(core > 0, structure=np.ones((size, size), dtype=bool)).astype(np.uint8)*255
        crop = rgba[y0:y1, x0:x1].copy()
        keep = (core > 0) & (crop[:, :, 3] > alpha_floor)
        crop[:, :, 3] = np.where(keep, crop[:, :, 3], 0).astype(np.uint8)
        crop[crop[:, :, 3] == 0, :3] = 0
        out_path = args.out / f"{spec['id']}_master.png"
        Image.fromarray(crop, "RGBA").save(out_path, optimize=True)
        alpha_box = Image.open(out_path).getchannel("A").point(lambda v: 255 if v >= 16 else 0).getbbox()
        if alpha_box is None or alpha_box[0] == 0 or alpha_box[1] == 0 or alpha_box[2] == crop.shape[1] or alpha_box[3] == crop.shape[0]:
            raise SystemExit(f"Extracted silhouette is empty or clipped: {out_path}")
        records.append({**spec, "path": out_path.as_posix(), "sha256": sha(out_path),
            "dimensions": [int(crop.shape[1]), int(crop.shape[0])], "bytes": out_path.stat().st_size,
            "source_component_bbox": [x, y, x+w, y+h], "source_component_area": area,
            "source_crop_bbox": [x0, y0, x1, y1]})
    manifest = {"schema":"tmb_monster_master_extraction_v1", "status":"art_candidate_unassigned",
        "source_sheet":args.sheet.as_posix(), "source_sheet_sha256":sha(args.sheet),
        "config_sha256":sha(args.config), "extractor":"tools/monster-art/extract_master_sheet.py",
        "core_alpha":core_threshold, "edge_dilation":edge, "alpha_floor":alpha_floor,
        "reference_rights":"owner-provided references; redistribution rights not established",
        "gameplay_registry_changed":False,"species":records}
    (args.out / "master_manifest.json").write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"status":"TECH_PASS","masters":len(records),"sha256":sha(args.sheet),"output":str(args.out)},ensure_ascii=False))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
