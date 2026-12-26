"""Private-input static KSword3D decoder; no asset payload or native-parity claim.
R4 scope: 1 material, 1 UV track, static geometry only. MINA/emitter unresolved.
Use inside existing Studio V2 source recovery; no registry/gameplay changes.
"""
import argparse
import json
import math
import struct
from pathlib import Path

def path_uid(path: bytes) -> int:
    v = 0
    for i, b in enumerate(path.lower(), 1):
        if b >= 128:
            b -= 256
        v = ((((v + i*b) & 0xffffffff) % 0x8000000b) * 0xffffffef) & 0xffffffff
    return v ^ 0x12345678

def decode_mesh(b: bytes) -> dict:
    if len(b) < 0x114 or b[:8] != b'KSword3D' or b[84:88] != b'HSEM' or struct.unpack_from('<I', b, 88)[0] != len(b):
        raise ValueError('mesh header')
    mat, n, f, uvn = struct.unpack_from('<4I', b, 0x8c)
    po, no, _, uo, _, _, fo, tail = struct.unpack_from('<8I', b, 0x9c)
    if mat != 1 or uvn != 1 or not 0 < n < 100000 or not 0 < f < 100000:
        raise ValueError('unsupported layout')
    if not (po >= 0x114 and po+n*12+4 == no and no+n*12+4 == uo and uo+n*12+4 == fo and fo+f*12+4 == tail and tail <= len(b)):
        raise ValueError('unsupported offsets')
    def triples(off, count, fmt):
        return list(struct.iter_unpack(fmt, b[off:off+count*12]))
    vertices, normals, uv = (triples(off,n,'<3f') for off in (po,no,uo))
    faces = triples(fo,f,'<3I')
    if not all(math.isfinite(x) for a in (vertices,normals,uv) for row in a for x in row):
        raise ValueError('nonfinite geometry')
    if not all(x<n for row in faces for x in row):
        raise ValueError('face index out of bounds')
    return dict(vertices=vertices,normals=normals,uv=uv,faces=faces,parity='STATIC_LAYOUT_CANDIDATE')

def main():
    p=argparse.ArgumentParser()
    p.add_argument('mesh',type=Path)
    p.add_argument('output',type=Path)
    args=p.parse_args()
    args.output.write_text(json.dumps(decode_mesh(args.mesh.read_bytes()),allow_nan=False),encoding='utf-8')

if __name__ == '__main__':
    main()
