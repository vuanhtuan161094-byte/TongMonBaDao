#!/usr/bin/env python3
"""Web-only texture import policy; never edit or remove source artwork.

Godot's Lossy texture import uses WebP storage. Restrict it to 12 opaque
facility backgrounds. Downsample only canonical AS50-AS71 frame textures;
their source canvases and socket coordinates stay unchanged in the renderer.
VFX frame downsampling is limited to referenced, whole-image PNGs: atlas-backed
frames are excluded because their coordinates use source image pixels. Run after
initial import and before a second import in the ephemeral CI checkout.
"""
from pathlib import Path
import json
import re
import struct
import sys

project = Path(sys.argv[1])
root = project / "art/uiux/premium"
scenes = sorted(root.glob("*_scene.webp"))
if len(scenes) != 12:
    raise SystemExit(f"expected 12 Premium scenes, got {len(scenes)}")
for source in scenes:
    meta = Path(str(source) + ".import")
    if not meta.is_file():
        raise SystemExit(f"missing generated import metadata: {meta}")
    text = meta.read_text(encoding="utf-8")
    if 'importer="texture"' not in text:
        raise SystemExit(f"not a texture import: {meta}")
    text, n = re.subn(r"(?m)^compress/mode=.*$", "compress/mode=1", text)
    text, q = re.subn(r"(?m)^compress/lossy_quality=.*$", "compress/lossy_quality=0.92", text)
    if n != 1 or q != 1:
        raise SystemExit(f"unexpected texture importer fields: {meta}")
    meta.write_text(text, encoding="utf-8")
    print(f"{source.name}: lossy storage, quality=0.92, source={source.stat().st_size} bytes")

registry = project / "src/presentation/p3/aschar_visual_identity_v1.gd"
registry_text = registry.read_text(encoding="utf-8")
entries = dict((int(actor), path) for actor, path in
    re.findall(r'(\d+):"(res://[^"\n]+\.tres)"', registry_text))
if set(entries) != set(range(48, 72)):
    raise SystemExit("expected the canonical AS48-AS71 visual identity registry")

socket_root = project / "assets/p3/baked_candidates/weapon_library_v1/candidate/actor_sockets"
frame_paths = set()
close_frame_paths = set()
for actor in range(50, 72):
    manifest = socket_root / f"AS{actor}_weapon_sockets_v9_3_candidate.json"
    if not manifest.is_file():
        raise SystemExit(f"missing AS{actor} socket manifest: {manifest}")
    data = json.loads(manifest.read_text(encoding="utf-8-sig"))
    rows = data.get("body_frames", [])
    if len(rows) != 96:
        raise SystemExit(f"AS{actor}: expected 96 source-canvas body frames, got {len(rows)}")
    for row in rows:
        path = str(row.get("path", ""))
        canvas = row.get("source_canvas_px", data.get("body_canvas_px", []))
        if not path.startswith("res://assets/p3/baked_candidates/aschar") or "/frames/" not in path or not path.endswith(".png"):
            raise SystemExit(f"AS{actor}: unexpected canonical frame path: {path}")
        if canvas != [384, 384]:
            raise SystemExit(f"AS{actor}: authored source canvas must stay 384x384, got {canvas}")
        frame_paths.add(path)
        if str(row.get("clip", "")).startswith(("idle_", "walk_")):
            close_frame_paths.add(path)

if len(frame_paths) != 22 * 96:
    raise SystemExit(f"expected 2112 unique canonical frame PNGs, got {len(frame_paths)}")

if len(close_frame_paths) != 22 * 32 or not close_frame_paths <= frame_paths:
    raise SystemExit(f"expected 704 unique authored idle/walk frames, got {len(close_frame_paths)}")

total_source_bytes = 0
for res_path in sorted(frame_paths):
    source = project / res_path[6:]
    meta = Path(str(source) + ".import")
    if not source.is_file() or not meta.is_file():
        raise SystemExit(f"missing canonical frame or generated importer metadata: {source}")
    with source.open("rb") as stream:
        header = stream.read(24)
    if len(header) != 24 or header[:8] != b"\x89PNG\r\n\x1a\n":
        raise SystemExit(f"not a valid PNG source: {source}")
    width, height = struct.unpack(">II", header[16:24])
    if (width, height) != (384, 384):
        raise SystemExit(f"{source}: expected 384x384 source art, got {width}x{height}")
    text = meta.read_text(encoding="utf-8")
    if 'importer="texture"' not in text:
        raise SystemExit(f"not a texture import: {meta}")
    if not re.search(r"(?m)^compress/mode=0$", text):
        raise SystemExit(f"ASCHAR frame imports must stay lossless: {meta}")
    # Preserve a little more real source detail in the near-view idle/walk
    # clips. Other actions and all source PNGs stay unchanged.
    target = 192 if res_path in close_frame_paths else 160
    text, count = re.subn(r"(?m)^process/size_limit=.*$", f"process/size_limit={target}", text)
    if count != 1:
        raise SystemExit(f"unexpected size-limit importer field count ({count}): {meta}")
    meta.write_text(text, encoding="utf-8")
    total_source_bytes += source.stat().st_size

print(f"AS50-AS71: {len(close_frame_paths)} idle/walk frames capped at 192px, {len(frame_paths)-len(close_frame_paths)} other frames at 160px; {total_source_bytes} original bytes and lossless mode preserved.")

factory = project / "data/presentation/pve_factory_r2.json"
factory_data = json.loads(factory.read_text(encoding="utf-8"))
vfx_frames = {}
for binding in factory_data.get("bindings", {}).values():
    for phase in binding.get("phases", {}).values():
        display_width = int(phase.get("width", 0))
        for frame in phase.get("frames", []):
            path = str(frame.get("path", ""))
            if not path.startswith("res://assets/p3/vfx/factory_r2/") or not path.endswith(".png"):
                continue
            row = vfx_frames.setdefault(path, {"regions": set(), "widths": set()})
            row["regions"].add(tuple(frame.get("region", [])))
            row["widths"].add(display_width)

whole_image_vfx = []
for path, row in vfx_frames.items():
    if row["regions"] != {()}:
        continue
    source = project / path[6:]
    if not source.is_file():
        raise SystemExit(f"missing factory VFX source: {source}")
    with source.open("rb") as stream:
        header = stream.read(24)
    if len(header) != 24 or header[:8] != b"\x89PNG\r\n\x1a\n":
        raise SystemExit(f"not a valid PNG source: {source}")
    width, height = struct.unpack(">II", header[16:24])
    if max(width, height) > 1024:
        if not row["widths"] or min(row["widths"]) <= 0:
            raise SystemExit(f"invalid configured display width for {path}: {row['widths']}")
        whole_image_vfx.append((source, width, height, max(row["widths"])))

if len(whole_image_vfx) != 13:
    raise SystemExit(f"expected 13 large whole-image factory VFX PNGs, got {len(whole_image_vfx)}")
for source, width, height, display_width in sorted(whole_image_vfx):
    meta = Path(str(source) + ".import")
    if not meta.is_file():
        raise SystemExit(f"missing generated VFX import metadata: {meta}")
    text = meta.read_text(encoding="utf-8")
    if 'importer="texture"' not in text or not re.search(r"(?m)^compress/mode=0$", text):
        raise SystemExit(f"factory VFX must remain a lossless texture import: {meta}")
    text, count = re.subn(r"(?m)^process/size_limit=.*$", "process/size_limit=384", text)
    if count != 1:
        raise SystemExit(f"unexpected size-limit importer field count ({count}): {meta}")
    meta.write_text(text, encoding="utf-8")

print(f"Factory VFX: 13 whole-image PNG imports capped at 384px (maximum configured draw width 159px); source art and lossless mode preserved.")
print("Atlas-backed VFX frames, weapon files and alpha UI textures kept at original import dimensions.")
