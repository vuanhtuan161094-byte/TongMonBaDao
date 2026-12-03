"""Build one offline VFX review HTML from an authorized normalized catalog.
No runtime changes, asset generation, downloads, or source-file writes.
Requires Pillow (already included in the game-production toolkit).
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import json
import re
from pathlib import Path

from PIL import Image


def build(catalog, output, template, textures=None, source_config=None,
          ids=None, max_mib=128):
    catalog, output, template = map(Path, (catalog, output, template))
    if output.exists():
        raise FileExistsError(output)
    if (textures is None) == (source_config is None):
        raise ValueError("choose exactly one source mode")
    raw = json.loads(catalog.read_text(encoding="utf-8-sig"))
    if raw.get("errors") or not isinstance(raw.get("records"), list):
        raise ValueError("catalog must contain valid normalized records")
    roots = (json.loads(Path(source_config).read_text(encoding="utf-8-sig"))["roots"]
             if source_config else {})
    rows, payloads, seen = [], {}, set()
    wanted = set(ids or [])
    total = 0
    for row in raw["records"]:
        rid, sha = row["record_id"], row["sha256"]
        if not isinstance(rid, str) or not rid or rid in seen:
            raise ValueError("missing or duplicate record ID")
        seen.add(rid)
        if wanted and rid not in wanted:
            continue
        if not re.fullmatch(r"[a-f0-9]{64}", sha):
            raise ValueError(f"invalid SHA-256: {rid}")
        if textures is not None:
            root = Path(textures).resolve(strict=True)
            name = sha + ".webp"
        else:
            root = Path(roots[row["source_id"]]).resolve(strict=True)
            name = row["filename"]
        if not name or name in (".", "..") or "/" in name or chr(92) in name:
            raise ValueError(f"unsafe source filename: {rid}")
        path = (root / name).resolve(strict=True)
        if path.parent != root or not path.is_file():
            raise ValueError(f"source escapes configured directory: {rid}")
        size = path.stat().st_size
        if size != int(row["bytes"]):
            raise ValueError(f"byte count mismatch: {rid}")
        if sha not in payloads and total + size > max_mib * 1024 * 1024:
            raise ValueError("unique payload limit exceeded; select fewer IDs")
        data = path.read_bytes()
        if hashlib.sha256(data).hexdigest() != sha:
            raise ValueError(f"SHA-256 mismatch: {rid}")
        with Image.open(path) as image:
            if image.format != "WEBP" or list(image.size) != row["size_px"]:
                raise ValueError(f"image format/dimensions mismatch: {rid}")
            image.verify()
        if sha not in payloads:
            total += len(data)
            payloads[sha] = "data:image/webp;base64," + base64.b64encode(data).decode("ascii")
        rows.append(row)
    if wanted - seen or not rows:
        raise ValueError("unknown requested IDs or empty selection")
    model = {"records": rows, "textures": payloads, "statistics": {
        "source_occurrences": len(rows), "unique_sha256_textures": len(payloads),
        "duplicate_occurrences_removed_from_texture_pool": len(rows) - len(payloads)}}
    html = template.read_text(encoding="utf-8")
    marker = "__JX_VFX_DATA__"
    if html.count(marker) != 1:
        raise ValueError("gallery template marker missing or ambiguous")
    # Escape script-closing markup in user-authored metadata.
    embedded = json.dumps(model, ensure_ascii=True, separators=(",", ":")).replace("<", "\\u003c")
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("x", encoding="utf-8") as stream:
        stream.write(html.replace(marker, embedded))
    return {"records": len(rows), "unique_textures": len(payloads),
            "verified_payload_bytes": total, "output": str(output),
            "runtime_acceptance": "NOT_RUN"}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("catalog", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--textures", type=Path)
    group.add_argument("--source-config", type=Path)
    parser.add_argument("--ids-file", type=Path, help="one selected record ID per line")
    parser.add_argument("--max-mib", type=int, default=128)
    args = parser.parse_args()
    if args.max_mib <= 0:
        parser.error("--max-mib must be positive")
    ids = args.ids_file.read_text(encoding="utf-8-sig").splitlines() if args.ids_file else None
    report = build(args.catalog, args.out, Path(__file__).resolve().parents[1] / "gallery_template.html",
                   args.textures, args.source_config,
                   [x.strip() for x in ids if x.strip()] if ids else None, args.max_mib)
    print(json.dumps(report, ensure_ascii=False))


if __name__ == "__main__":
    main()
