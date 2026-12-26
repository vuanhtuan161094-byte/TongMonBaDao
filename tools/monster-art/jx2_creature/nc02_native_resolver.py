#!/usr/bin/env python3
"""NC02: JX2 path ID and MINA multi-clip directory parser.
Only metadata and structural validation; no game asset bytes.
NC02 executed the same hash formula and consecutive MINA record layout.
The full private audition/export sources and receipts are kept in the owner Drive.
"""
import math
import struct

def path_id(path, signed=False):
    """Hash the encoded Windows resource path, including leading backslash."""
    if isinstance(path, str):
        path = path.encode("gbk")
    h = 0
    for i, c in enumerate(path.lower(), 1):
        if signed and c >= 128:
            c -= 256
        h = (((h + i * c) & 0xffffffff) % 0x8000000b * 0xffffffef) & 0xffffffff
    return h ^ 0x12345678

def mina_directory(data):
    """Return source clip labels, bone names, source key count and matrix spans.
    No claim of engine interpolation or timing unit parity.
    """
    if len(data) < 16 or data[:4] != b"MINA":
        raise ValueError("MINA signature")
    count = struct.unpack_from("<I", data, 8)[0]
    if not 0 < count < 1000:
        raise ValueError("clip count")
    pos = 16
    clips = []
    for _ in range(count):
        if pos + 42 > len(data):
            raise ValueError("truncated clip header")
        label = data[pos:pos+30].split(b"\0")[0]
        nb, nf, interval = struct.unpack_from("<IIf", data, pos+30)
        start = pos + 42 + 30*nb
        end = start + 64*nb*nf
        if not (0 < nb < 2000 and 0 < nf < 10000 and math.isfinite(interval)
                and 0 < interval < 2000 and end + 4 <= len(data)):
            raise ValueError("clip bounds")
        names = [data[pos+42+30*i:pos+72+30*i].split(b"\0")[0] for i in range(nb)]
        clips.append(dict(label=label.decode("gbk", "replace"),
                          bone_names=names, key_count=nf, interval_raw=interval,
                          matrix_start=start, matrix_end=end))
        pos = end + 4
    if pos != len(data) or data[-4:] != b"\xff"*4:
        raise ValueError("MINA termination")
    return clips

def exact_bone_clip(clip, mesh_bone_names):
    """Reject missing or renamed bones; never retarget."""
    a = clip["bone_names"]
    b = list(mesh_bone_names)
    return len(a) == len(set(a)) == len(b) == len(set(b)) and set(a) == set(b)
