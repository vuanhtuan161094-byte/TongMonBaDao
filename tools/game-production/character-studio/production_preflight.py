"""Read-only frame ledger and archive checksum audit for the existing R4 Studio.
Adapted from the legacy A1 asset preflight, without its retired actor/rig lab.
A ledger match is not visual approval, Godot import, or runtime acceptance.
"""
import argparse
import base64
import hashlib
import json
from pathlib import Path

DIRECTIONS = ("front", "right", "back", "left")
ACTIONS = {"idle": 8, "run": 8, "attack": 8, "cast": 8, "hit": 4, "die": 6}
PAINTED_PROFILE = "as48-painted-112-v1"
PAINTED_ACTIONS = {"idle": 4, "run": 6, "attack": 6, "cast": 6, "hit": 2, "die": 4}
MASTER_SHA = "528a63414a9560a738fc700c3a533c705481b5e73fd59151e0f292b004f7dfb7"
REFERENCE_SHA = "005109f91c991a748cf448f32b0cef1df5a6e2ccd8df81eedada18404db905b9"


def png_digest(data_url):
    prefix = "data:image/png;base64,"
    if not isinstance(data_url, str) or not data_url.startswith(prefix):
        raise ValueError("expected embedded PNG")
    return hashlib.sha256(base64.b64decode(data_url[len(prefix):], validate=True)).hexdigest()


def audit(folder):
    folder = Path(folder).resolve()
    ledger = json.loads((folder / "production_manifest.json").read_text(encoding="utf-8"))
    project = json.loads((folder / "project.studio.json").read_text(encoding="utf-8"))
    errors = []
    profile = project.get("art_profile")
    painted = profile == PAINTED_PROFILE
    if profile != ledger.get("art_profile") or profile not in (None, PAINTED_PROFILE):
        errors.append("unknown or mismatched art profile")
    actions = PAINTED_ACTIONS if painted else ACTIONS
    if painted:
        master = project.get("master_source", {})
        ref = project.get("master_poses", {}).get("idle_front", {})
        if project.get("size") != 1254 or master.get("sha256") != MASTER_SHA or png_digest(master.get("data_url")) != MASTER_SHA:
            errors.append("AS48 master identity mismatch")
        if png_digest(ref.get("images", {}).get("body", {}).get("src")) != REFERENCE_SHA:
            errors.append("AS48 registered reference mismatch")
    expected = {(direction, action): n for direction in DIRECTIONS for action, n in actions.items()}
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
        # R4 internal aliases. Do not silently ignore a populated legacy key.
        canonical = {"run": "walk", "die": "downed"}.get(action, action)
        clip_id = canonical + "_" + direction
        legacy_id = action + "_" + direction
        frames = project["clips"].get(clip_id, [])
        if legacy_id != clip_id and project["clips"].get(legacy_id):
            if frames:
                errors.append("conflicting animation aliases: " + clip_id)
            else:
                frames = project["clips"][legacy_id]
        if painted and frames and len(frames) == 1 and clip_id == "idle_front" and frames[0] == project.get("master_poses", {}).get(clip_id) and frames[0].get("review", {}).get("pose") == "static_master_only":
            frames = []  # A single static master is never an authored animation cel.
        if len(frames) != n or any(not frame.get("images", {}).get("body", {}).get("src") for frame in frames):
            errors.append("project body frames differ from ledger: " + clip_id)
        if painted and any(not frame.get("source", {}).get("sha256") or frame["source"]["sha256"] not in project.get("motion_sources", {}) for frame in frames):
            errors.append("painted animation source missing: " + clip_id)
    if seen != set(expected) or ledger["target_frames"] != sum(expected.values()):
        errors.append("incomplete target clip ledger")
    if ledger["approved_animated_frames"] != approved:
        errors.append("approved count differs from ledger")
    recovery = ledger.get("recovery", {})
    for prefix in (() if painted else ("original", "batch")):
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
