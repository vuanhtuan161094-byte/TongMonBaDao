#!/usr/bin/env python3
"""NC01 private source intake: reconstruct original PAKs without touching masters.
This is not a decoder or render acceptance. Run with locally available private
parts and their SHA256SUMS.txt. No network, no registry, no asset publication.
"""
import argparse
import hashlib
import re
import tempfile
from pathlib import Path

COUNTS = {"image.pak": 3, "Update_c.pak": 4}

def restore(source, output, name, count, digest):
    parts = sorted(source.glob(name + ".part*.bin"))
    expected = [source / f"{name}.part{i:02d}.bin" for i in range(1, count + 1)]
    if parts != expected:
        raise ValueError(f"{name}: missing or unexpected parts")
    target = output / name
    if target.exists():
        raise FileExistsError(target)
    h = hashlib.sha256()
    tmp = None
    try:
        with tempfile.NamedTemporaryFile(dir=output, delete=False) as dst:
            tmp = Path(dst.name)
            for part in parts:
                with part.open("rb") as src:
                    while block := src.read(1024 * 1024):
                        h.update(block)
                        dst.write(block)
        if h.hexdigest() != digest.lower():
            raise ValueError(f"{name}: SHA256 mismatch")
        # Atomic no-overwrite publication inside the private output directory.
        target.hardlink_to(tmp)
        return {"name": name, "bytes": target.stat().st_size, "sha256": h.hexdigest()}
    finally:
        if tmp is not None:
            tmp.unlink(missing_ok=True)

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source", type=Path)
    p.add_argument("output", type=Path)
    a = p.parse_args()
    source, output = a.source.resolve(), a.output.resolve()
    if source == output or source in output.parents or output in source.parents:
        p.error("source and output must be separate directory trees")
    sums = {}
    for line in (source / "SHA256SUMS.txt").read_text().splitlines():
        if not line.strip():
            continue
        digest, name = line.split(maxsplit=1)
        name = name.lstrip("*")
        if name in sums or not re.fullmatch(r"[0-9a-fA-F]{64}", digest):
            raise ValueError("Invalid or duplicate checksum")
        sums[name] = digest
    if set(sums) != set(COUNTS):
        raise ValueError("Checksum list does not match expected archives")
    output.mkdir(parents=True, exist_ok=True)
    for name, count in COUNTS.items():
        print(restore(source, output, name, count, sums[name]))
    print("ARCHIVE_INTEGRITY_ONLY; native animation/render not tested")

if __name__ == "__main__":
    main()
