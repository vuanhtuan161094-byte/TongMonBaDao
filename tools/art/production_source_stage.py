#!/usr/bin/env python3
"""Stage exact offline TMB art sources. Never binds or promotes game assets."""
import argparse
import hashlib
import json
import struct
import zipfile
from pathlib import Path


SLOTS = ('idle', 'walk', 'run', 'attack', 'hit', 'death')


def digest(data):
    return hashlib.sha256(data).hexdigest()


def exact(path, expected):
    data = path.read_bytes()
    if digest(data) != expected:
        raise ValueError(f'SHA256 mismatch: {path.name}')
    return data


def glb(data):
    magic, version, size = struct.unpack_from('<4sII', data)
    if (magic, version, size) != (b'glTF', 2, len(data)):
        raise ValueError('invalid GLB header')
    n, kind = struct.unpack_from('<II', data, 12)
    if kind != 0x4E4F534A or n + 20 > len(data):
        raise ValueError('invalid GLB JSON chunk')
    return json.loads(data[20:20+n]), data[20+n:]


def describe(data, slot_map):
    j, binary = glb(data)
    actions = j.get('animations', [])
    names = [a.get('name') for a in actions]
    if len(names) != len(set(names)):
        raise ValueError('ambiguous animation names')
    clips = {}
    for a in actions:
        duration = max((j['accessors'][s['input']].get('max', [0])[0]
                        for s in a['samplers']), default=0)
        clips[a['name']] = {'duration_s': duration, 'channels': len(a['channels'])}
    for slot, name in slot_map.items():
        if slot not in SLOTS or name not in clips:
            raise ValueError(f'invalid source action: {slot} -> {name}')
    return {'sha256': digest(data), 'binary_chunk_sha256': digest(binary),
            'meshes': len(j.get('meshes', [])), 'skins': len(j.get('skins', [])),
            'joints': [len(s['joints']) for s in j.get('skins', [])],
            'images': len(j.get('images', [])), 'clips': clips,
            'source_slots': {slot: slot_map.get(slot) for slot in SLOTS},
            'missing_slots': [slot for slot in SLOTS if slot not in slot_map],
            'status': 'SOURCE_STAGED_NOT_VISUALLY_ACCEPTED'}


def immutable_write(path, data):
    if path.exists():
        if digest(path.read_bytes()) != digest(data):
            raise ValueError(f'refusing to overwrite {path.name}')
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    if digest(path.read_bytes()) != digest(data):
        raise IOError('write verification failed')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--manifest', type=Path, required=True)
    p.add_argument('--root', type=Path, required=True)
    p.add_argument('--out', type=Path, required=True)
    a = p.parse_args()
    manifest = json.loads(a.manifest.read_text())
    rows = []
    for row in manifest['assets']:
        path = a.root / row['file']
        data = exact(path, row['file_sha256'])
        if 'member' in row:
            import io
            with zipfile.ZipFile(io.BytesIO(data)) as z:
                data = z.read(row['member'])  # CRC verified by zipfile read
        if digest(data) != row['asset_sha256']:
            raise ValueError(f'asset SHA256 mismatch: {row["id"]}')
        record = describe(data, row.get('slots', {}))
        if row['id'] != Path(row['id']).name or not row['id']:
            raise ValueError('invalid asset ID')
        dst = a.out / row['id'] / 'source.glb'
        immutable_write(dst, data)
        record.update({'id': row['id'], 'source': row['file'],
                       'member': row.get('member'), 'stage_path': str(dst.relative_to(a.out))})
        rows.append(record)
    result = {'schema': 'tmb.offline_source_stage.v1', 'assets': rows,
              'blender_rendered': False, 'native_verified': False,
              'runtime_authorized': False}
    immutable_write(a.out / 'source_stage_receipt.json',
                    (json.dumps(result, indent=2, ensure_ascii=False) + '\n').encode())
    print(json.dumps({'assets': len(rows), 'source_slots': sum(sum(x is not None for x in r['source_slots'].values()) for r in rows),
                      'blender_rendered': False, 'native_verified': False}))


if __name__ == '__main__':
    main()
