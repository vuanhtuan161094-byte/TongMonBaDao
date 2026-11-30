#!/usr/bin/env python3
"""Seed the small Godot 4.7.2 global-class registry for the push smoke.

The push smoke needs this generated name-to-path map to run one canonical
Save/Warehouse script without starting the minutes-long full editor scan.
It does not contain imported assets or release evidence. Keep the full
Godot scan in the manually dispatched acceptance workflow.
"""

from __future__ import annotations

import argparse
import hashlib
from pathlib import Path
import re
import shutil
import sys


ROOT = Path(__file__).resolve().parents[2]
PROJECT = ROOT / "godot"
SEED = ROOT / "tools/qa/cache/godot_4_7_2/global_script_class_cache.cfg"
DEFAULT_TARGET = PROJECT / ".godot/global_script_class_cache.cfg"
CLASS_NAME = re.compile(r"^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)\b")


def source_classes() -> dict[str, str]:
    classes: dict[str, str] = {}
    duplicates: set[str] = set()
    for script in PROJECT.rglob("*.gd"):
        relative_parts = script.relative_to(PROJECT).parts
        if ".godot" in relative_parts:
            continue
        if any((parent / "project.godot").is_file()
               for parent in script.parents if parent != PROJECT):
            continue
        try:
            lines = script.read_text(encoding="utf-8").splitlines()
        except UnicodeDecodeError:
            continue
        for line in lines:
            match = CLASS_NAME.match(line)
            if match is None:
                continue
            name = match.group(1)
            if name in classes:
                duplicates.add(name)
            classes[name] = script.relative_to(PROJECT).as_posix()
    if duplicates:
        raise ValueError(f"duplicate class_name declaration(s): {', '.join(sorted(duplicates))}")
    return classes


def registry_classes(path: Path) -> dict[str, str]:
    contents = path.read_text(encoding="utf-8")
    result: dict[str, str] = {}
    for block in re.findall(r"\{([^{}]*)\}", contents, flags=re.DOTALL):
        name = re.search(r'"class":\s*&"([^"]+)"', block)
        resource = re.search(r'"path":\s*"res://([^"]+)"', block)
        if name is None or resource is None:
            continue
        class_name = name.group(1)
        if class_name in result:
            raise ValueError(f"duplicate registry entry for {class_name}")
        result[class_name] = resource.group(1)
    return result


def validate(path: Path, expected: dict[str, str]) -> int:
    recorded = registry_classes(path)
    missing = sorted(set(expected) - set(recorded))
    stale = sorted(set(recorded) - set(expected))
    moved = sorted(
        f"{name}: cache={recorded[name]} source={expected[name]}"
        for name in set(recorded) & set(expected)
        if recorded[name] != expected[name]
    )
    if missing or stale or moved:
        details = []
        if missing:
            details.append(f"missing: {', '.join(missing[:12])}")
        if stale:
            details.append(f"stale: {', '.join(stale[:12])}")
        if moved:
            details.append(f"path mismatch: {'; '.join(moved[:8])}")
        raise ValueError(
            f"{path} does not match source global classes ({'; '.join(details)}). "
            "Run Godot 4.7.2 strict import, then refresh this seed from the generated registry."
        )
    return len(recorded)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--refresh-from-project",
        action="store_true",
        help="refresh the tracked seed from a Godot-generated target after strict scan",
    )
    parser.add_argument(
        "--target",
        type=Path,
        default=DEFAULT_TARGET,
        help="registry path to seed or inspect (used by isolated CI bootstrap checks)",
    )
    args = parser.parse_args()
    target = args.target if args.target.is_absolute() else ROOT / args.target
    try:
        expected = source_classes()
        if args.refresh_from_project:
            count = validate(target, expected)
            if target.resolve() == SEED.resolve():
                raise ValueError("refusing to refresh the seed from itself")
            SEED.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(target, SEED)
            action = "REFRESHED"
            selected = SEED
        else:
            count = validate(SEED, expected)
            if target.parent.is_symlink():
                raise ValueError(f"refusing to write through shared cache symlink: {target.parent}")
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(SEED, target)
            action = "SEEDED"
            selected = target
        digest = hashlib.sha256(selected.read_bytes()).hexdigest()
    except (OSError, ValueError) as error:
        print(f"GODOT_CLASS_REGISTRY FAIL: {error}", file=sys.stderr)
        return 1
    print(
        f"GODOT_CLASS_REGISTRY {action} version=4.7.2 classes={count} "
        f"sha256={digest} path={selected}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
