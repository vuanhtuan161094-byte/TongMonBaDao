"""CHR01 V5 intake for the existing Character Studio. No art synthesis."""
import argparse
import csv
import hashlib
import json
from pathlib import Path

VIEWS = {
    'SE': 'Front-right three-quarter, face and chest visible, facing down-right.',
    'SW': 'Front-left three-quarter, face and chest visible, facing down-left.',
    'NE': 'Rear-right three-quarter, facing away up-right. Back of head, hair and back of outfit dominate. No frontal face.',
    'NW': 'Rear-left three-quarter, facing away up-left. Back of head, hair and back of outfit dominate. No frontal face.'
}
POSES = {
    'Idle': ['rest', 'inhale', 'cloth rises', 'apex', 'exhale', 'settle into rest'],
    'Run': ['left contact', 'left load, right knee drives', 'airborne right reach',
            'right contact', 'right load, left knee drives', 'airborne left reach'],
    'Attack': ['ready', 'coil back', 'staff drawn aside', 'sweep across', 'follow-through', 'recover guard'],
    'Cast': ['prepare', 'concentrate', 'lift free hand', 'summoning sign',
             'raise staff', 'extend palm', 'release', 'recover stance'],
    'Hit': ['recoil off balance', 'regain footing'],
    'Defeat': ['sag', 'knees buckle', 'kneel', 'defeated low pose'],
    'Victory': ['straighten', 'lift chin', 'raise staff proudly', 'confident summoner salute'],
}
CELLS = [(f'{action}{i:02}', action, pose) for action, poses in POSES.items()
         for i, pose in enumerate(poses, 1)]


def atlas(view):
    return f'ATLAS{list(VIEWS).index(view)+1:02}_{view}'


def prompt(view):
    lines = [
        'Use the attached approved CHR01 U Minh Ho Co V5 master as sole visual reference.',
        'Paint ONE square sprite atlas at maximum resolution. Exactly 6 columns x 6 rows, 36 full figures.',
        VIEWS[view] + ' Keep this view in every cell. Draw independently, never mirror another sheet.',
        'Preserve the master: premium Korean MMORPG hand-painted dark Xianxia fantasy chibi, '
        '3–3.5 heads, face, silver hair, fox ears, forehead mark, black and deep crimson costume, '
        'spider lilies, same blood crystal staff, grip side, details and materials.',
        'Lock camera, character scale and ground line. Keep the full silhouette and staff within '
        'each cell with clear green gutters. Distinct knees, lower legs and feet. '
        'Solid RGB(0,255,0) background. No labels, grid, text, shadows, effects or UI.',
        'Progress left to right. Preserve weight shifts and overlapping hair and cloth motion. '
        'No walk. No injuries. These are pose instructions only, never print them:'
    ]
    for row in range(6):
        lines.append(' | '.join(f'{name} {pose}' for name, _, pose in CELLS[row*6:row*6+6]))
    return '\n'.join(lines)+'\n'


def ledger(dest):
    dest.mkdir(parents=True, exist_ok=True)
    with (dest/'frames.csv').open('w', newline='') as f:
        writer = csv.writer(f, lineterminator='\n')
        writer.writerow(['atlas','row','column','clip','frame','pose'])
        for view in VIEWS:
            (dest/(atlas(view)+'.txt')).write_text(prompt(view), encoding='utf8')
            for i, (name, action, pose) in enumerate(CELLS):
                writer.writerow([atlas(view), i//6+1, i%6+1, view+'_'+action, name, pose])


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def extract(src, dest, master_sha):
    import numpy as np
    from PIL import Image
    master = src/'Master_V5.png'
    if master_sha and digest(master) != master_sha:
        raise ValueError('Master_V5.png does not match supplied V5 digest')
    if not master_sha and not (src/'receipt.json').is_file():
        raise ValueError('Missing input provenance')
    sheets = {v: src/(atlas(v)+'.png') for v in VIEWS}
    hashes = {v: digest(path) for v, path in sheets.items()}
    if not master_sha and hashes != json.loads((src/'receipt.json').read_text())['sheets']:
        raise ValueError('Sheet mismatch')
    if len(set(hashes.values())) != 4:
        raise ValueError('Duplicate sheet')
    audit = dict(master_sha256=master_sha, sheets=hashes, status='VISUAL_AUDIT_REQUIRED', frames=[])
    seen = set()
    for view, path in sheets.items():
        im = Image.open(path).convert('RGB')
        if im.width != im.height or im.width < 6:
            raise ValueError(path)
        rgb = np.asarray(im,dtype=int)
        mask = rgb[:,:,1]-np.maximum(rgb[:,:,0],rgb[:,:,2])<125
        def cuts(m):
            result=[0]
            for j in range(1,6):
                c=round(len(m)*j/6)
                result.append(min(range(c-14,c+15),key=lambda i:(m[i],abs(i-c))))
            return result+[len(m)]
        ys=cuts(mask.sum(1))
        folder = dest/atlas(view)
        folder.mkdir(parents=True, exist_ok=False)
        for i, (name, _, _) in enumerate(CELLS):
            y, x = divmod(i, 6)
            xs=cuts(mask[ys[y]:ys[y+1]].sum(0))
            box=[xs[x],ys[y],xs[x+1],ys[y+1]]
            raw = im.crop(box)
            raw.save(folder/(name+'.png'))
            r,g,b = np.asarray(raw, dtype=np.float32).transpose(2,0,1)
            # Keep the source crop and an unscaled key candidate for human inspection.
            peak = np.maximum(r,b)
            alpha = np.clip((125-(g-peak))/105,0,1)
            clean = np.minimum(g,peak+8)
            rgba = np.stack([r,clean,b,255*alpha],axis=2).round().astype('uint8')
            rgba[rgba[:,:,3]==0] = 0
            keyed = Image.fromarray(rgba)
            keyed.save(folder/(name+'.rgba.png'))
            bounds = keyed.getchannel('A').getbbox()
            flags = []
            if not bounds:
                flags.append('empty')
            elif min(bounds[0],bounds[1],raw.width-bounds[2],raw.height-bounds[3])<2:
                flags.append('inspect border or overlap')
            signature = hashlib.sha256(raw.tobytes()).hexdigest()
            if signature in seen:
                flags.append('repeated pixels')
            seen.add(signature)
            audit['frames'].append(dict(atlas=atlas(view), frame=name, box=box,
                bounds=bounds, flags=flags, classification=None, ground_anchor=None))
    (dest/'audit.json').write_text(json.dumps(audit, indent=2)+'\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('output', type=Path)
    parser.add_argument('--source', type=Path)
    parser.add_argument('--master-sha256')
    args = parser.parse_args()
    if args.source and not args.master_sha256:
        parser.error('Supply the verified --master-sha256 for extraction')
    ledger(args.output)
    if args.source:
        extract(args.source, args.output, args.master_sha256)
