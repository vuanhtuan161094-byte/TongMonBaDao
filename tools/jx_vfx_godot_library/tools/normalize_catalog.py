"""Read-only source metadata conversion for VFX Studio candidate review.

No textures are copied, no production manifests are modified, and catalog
evidence does not imply playable animation or permission to distribute art.
"""
from __future__ import annotations

import argparse
import json
import re
from collections import Counter
from pathlib import Path

from catalog_core import portable_record


def convert(data):
    records = data.get("vfx_records") if isinstance(data, dict) else data
    if not isinstance(records, list):
        raise ValueError("expected a record list or object containing vfx_records")
    rows, errors, seen = [], [], set()
    for i, row in enumerate(records):
        try:
            if not isinstance(row, dict):
                raise ValueError("record must be an object")
            rid = row["record_id"]
            if not isinstance(rid, str) or not rid or rid in seen:
                raise ValueError("missing or duplicate record_id")
            if not re.fullmatch(r"[0-9a-f]{64}", row["sha256"]):
                raise ValueError("invalid SHA-256")
            if not isinstance(row["source_id"], str) or not row["source_id"]:
                raise ValueError("invalid source_id")
            if not isinstance(row["filename"], str) or not row["filename"] or any(
                sep in row["filename"] for sep in ("/", chr(92))
            ):
                raise ValueError("filename must be a basename")
            if int(row["bytes"]) < 0:
                raise ValueError("invalid byte size")
            normalized = portable_record(row)
            seen.add(rid)
            rows.append(normalized)
        except (KeyError, ValueError, TypeError, OverflowError) as exc:
            errors.append({"index": i, "reason": str(exc)})
    return {
        "status": "FAIL_INVALID_RECORDS" if errors else "METADATA_ONLY_ENGINE_PENDING",
        "source_count": len(records),
        "normalized_count": len(rows),
        "status_counts": dict(Counter(row["catalog_status"] for row in rows)),
        "records": rows,
        "errors": errors,
        "runtime_activation": False,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    if args.out.resolve() == args.source.resolve() or args.out.exists():
        parser.error("choose a new output path; source and existing files are protected")
    report = convert(json.loads(args.source.read_text(encoding="utf-8-sig")))
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("x", encoding="utf-8") as stream:
        json.dump(report, stream, ensure_ascii=False, indent=2)
        stream.write("\n")
    print(json.dumps({k: v for k, v in report.items() if k != "records"}, ensure_ascii=False))
    return 2 if report["errors"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
