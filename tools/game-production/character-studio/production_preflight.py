"""Read-only frame ledger and archive checksum audit for the existing R4 Studio.
Adapted from the legacy A1 asset preflight, without its retired actor/rig lab.
A ledger match is not visual approval, Godot import, or runtime acceptance.
"""
import argparse
import hashlib
import json
from pathlib import Path

DIRECTIONS = ("front", "right", "back", "left")
ACTIONS = {"idle": 8, "run": 8, "attack": 8, "cast": 8, "hit": 4, "die": 6}


def audit(folder):
    folder = Path(folder).resolve()
    ledger = json.loads((folder / "production_manifest.json").read_text(encoding="utf-8"))
    project = json.loads((folder / "project.studio.json").read_text(encoding="utf-8"))
    errors = []
    expected = {(direction, action): n for direction in DIRECTIONS for action, n in ACTIONS.items()}
    seen = set()
    imported = approved = 0
    for row in ledger["clips"]:
        key = row["direction"], row["action"]
        if key not in expected or key in seen:
            errors.append("unexpected or duplicate clip: " + str(key))
            continue
        seen.add(key)
        target = expected[key]
        n, ok = row["studio_frames"], row["approved_frames"]
        if row["expected"] != target or not 0 <= ok <= n <= target:
            errors.append("invalid frame counts: " + str(key))
        imported += n
        approved += ok
        direction, action = key
        # R4 uses walk as the internal alias of run.
        clip_id = ("walk" if action == "run" else action) + "_" + direction
        frames = project["clips"].get(clip_id, [])
        if len(frames) != n or any(not frame.get("images", {}).get("body", {}).get("src") for frame in frames):
            errors.append("project body frames differ from ledger: " + clip_id)
    if seen != set(expected) or ledger["target_frames"] != sum(expected.values()):
        errors.append("incomplete target clip ledger")
    if ledger["approved_animated_frames"] != approved:
        errors.append("approved count differs from ledger")
    recovery = ledger.get("recovery", {})
    for prefix in ("original", "batch"):
        name, digest = recovery.get(prefix + "_archive"), recovery.get(prefix + "_sha256")
        if not name or not digest:
            errors.append("archive provenance missing: " + prefix)
            continue
        path = (folder / name).resolve()
        if not path.is_relative_to(folder) or not path.is_file():
            errors.append("archive missing or outside folder: " + prefix)
            continue
        with path.open("rb") as stream:
            actual = hashlib.file_digest(stream, "sha256").hexdigest()
        if actual != digest:
            errors.append("archive SHA-256 mismatch: " + prefix)
    return {"status": "LEDGER_MATCH_UNVERIFIED_ART" if not errors else "FAIL_PREFLIGHT",
            "target_frames": sum(expected.values()), "candidate_frames": imported,
            "approved_frames": approved, "missing_candidate_frames": sum(expected.values()) - imported,
            "runtime_acceptance": "NOT_RUN", "errors": errors}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    args = parser.parse_args()
    try:
        result = audit(args.folder)
    except (OSError, ValueError, KeyError, TypeError) as error:
        result = {"status": "FAIL_PREFLIGHT", "errors": [str(error)]}
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 2 if result["errors"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
