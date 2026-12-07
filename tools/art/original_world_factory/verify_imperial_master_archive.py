#!/usr/bin/env python3
"""Offline integrity check for the preserved CI261 architecture archives.
Usage: python verify_imperial_master_archive.py /path/to/TMB_Imperial_Master_Archive
No network, dependencies, runtime/Save or automatic modifications.
"""
import hashlib
import json
import sys
import zipfile
from pathlib import Path

manifest = json.loads(Path(__file__).with_name("IMPERIAL_MASTER_ARCHIVE.json").read_text(encoding="utf-8"))
root = Path(sys.argv[1])
sha = lambda value: hashlib.sha256(value).hexdigest()
for record in manifest["artifacts"]:
    path = root / record["archive"]
    assert path.stat().st_size == record["bytes"], path
    assert sha(path.read_bytes()) == record["zip_sha256"], path
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None, path
        m = json.loads(z.read("manifest.json"))
        assert m["asset"] == record["asset"], path
        assert m["mesh_objects"] == record["source_mesh_objects"], path
        for name in ("image", "blend"):
            assert m[name + "_sha256"] == record[name + "_sha256"], (path, name)
            assert sha(z.read(m[name])) == record[name + "_sha256"], (path, name)
    print("PASS", record["asset"])
print("ARCHIVE VERIFIED", len(manifest["artifacts"]), "original CI261 assets")
