#!/usr/bin/env python3
"""Verify the class registry actually emitted by the pinned 4.8 editor.
Never copy a 4.7.2 seed into the 4.8 import cache.
"""
from pathlib import Path
import importlib.util
import subprocess

root = Path(__file__).resolve().parents[2]
version = subprocess.check_output(["godot", "--headless", "--version"], text=True).strip()
if not version.startswith("4.8.stable.official."):
    raise SystemExit(f"Unexpected editor: {version}")
spec = importlib.util.spec_from_file_location("historical_registry_validator", root / "tools/qa/seed_godot_global_class_registry.py")
if spec is None or spec.loader is None:
    raise SystemExit("Missing registry validator")
validator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(validator)
target = root / "godot/.godot/global_script_class_cache.cfg"
count = validator.validate(target, validator.source_classes())
print(f"GODOT_CLASS_REGISTRY GENERATED_VERIFIED version={version} classes={count}")
