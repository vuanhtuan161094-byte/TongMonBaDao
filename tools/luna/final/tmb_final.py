#!/usr/bin/env python3
"""TMB final engineering helpers. Read-only search; explicit image output only."""
import argparse
import json
import re
import subprocess
import unicodedata
from pathlib import Path


def norm(s):
    return ''.join(c for c in unicodedata.normalize('NFD', s.casefold().replace('đ', 'd')) if not unicodedata.combining(c))


def terms(s):
    return set(re.findall(r'[\w-]+', norm(s)))


def checkout():
    def git(*args):
        return subprocess.check_output(['git', *args])
    root = Path(git('rev-parse', '--show-toplevel').decode().strip()).resolve()
    paths = git('-C', str(root), 'ls-files', '-z').decode(errors='replace').split('\0')
    return root, [x for x in paths if x], git('-C', str(root), 'rev-parse', 'HEAD').decode().strip()


def active_documents(root, domain=None):
    index = json.loads((root / 'docs/operations/luna/GAMEPLAY_INDEX.json').read_text(encoding='utf-8'))
    docs = set(index['read_first']) | {'docs/operations/luna/GAMEPLAY_INDEX.json'}
    if domain is None:
        docs.update(index.get('execution_documents', []))
    else:
        if domain not in index['domains']:
            raise ValueError('domain must be one of: ' + ', '.join(index['domains']))
        docs.update(index['domains'][domain]['documents'])
    return docs


def eligible(p, history, active=None, roots=None):
    if history:
        return p.startswith(('docs/', 'godot/src/', 'godot/scenes/', 'godot/data/', 'wiki/', '.agents/skills/')) or p in ('AGENTS.md', 'README.md', 'CURRENT_CHECKPOINT.md', 'NEXT_CHAT_HANDOFF.md')
    if p in ('CURRENT_CHECKPOINT.md', 'NEXT_CHAT_HANDOFF.md'):
        return False  # read these explicitly from START, not ranked excerpts
    if p in (active or set()):
        return True
    historical = {'archive', 'outputs', 'qa_evidence', 'labs', 'qa', 'handoffs'}
    if roots is not None and 'tools/qa/' in roots and p.startswith('tools/qa/'):
        historical.remove('qa')
    return p.startswith(roots if roots is not None else ('godot/src/', 'godot/scenes/', 'godot/data/')) and not historical.intersection(p.lower().split('/')) and 'legacy' not in p.lower() and Path(p).suffix.lower() != '.md'


def read(root, p):
    f = root / p
    if f.is_symlink() or not f.is_file() or not f.resolve().is_relative_to(root) or f.stat().st_size > 2_000_000:
        return None
    return f.read_text(encoding='utf-8', errors='replace')


def knowledge(root, paths, query, limit, history=False, domain=None):
    q = terms(query)
    if not q:
        raise ValueError('query must contain words')
    active = None if history and domain is None else active_documents(root, domain)
    roots = None
    if domain is not None:
        index = json.loads((root / 'docs/operations/luna/GAMEPLAY_INDEX.json').read_text(encoding='utf-8'))
        roots = tuple(index['domains'][domain]['roots'])
    hits = []
    for p in paths:
        if roots is not None and p not in active and not p.startswith(roots):
            continue
        if not eligible(p, history, active, roots) or Path(p).suffix.lower() not in ('.md', '.gd', '.tscn', '.json', '.csv', '.py', '.yml', '.yaml', '.cfg', '.tres', '.gdshader', '.cjs', '.mjs'):
            continue
        s = read(root, p)
        if s is None:
            continue
        lines = s.splitlines()
        path_score = len(q & terms(p.replace('/', ' ').replace('_', ' ')))
        matches = []
        for i, line in enumerate(lines):
            score = len(q & terms(line[:2000]))
            if score:
                matches.append((score * 4 + path_score, i))
        for score, i in sorted(matches, key=lambda x: (-x[0], x[1]))[:2]:
            lo, hi = max(0, i-1), min(len(lines), i+2)
            hits.append({'path': p, 'line': i+1, 'score': score, 'excerpt': '\n'.join(f'{j+1}: {lines[j][:350]}' for j in range(lo, hi))})
    return sorted(hits, key=lambda x: (-x['score'], x['path'], x['line']))[:limit]


def graph(root, paths, path):
    if path not in paths or not path.startswith('godot/'):
        raise ValueError('select an exact tracked godot/ file')
    s = read(root, path)
    if s is None:
        raise ValueError('source missing or too large')
    def refs(t):
        return {'godot/' + x for x in re.findall(r'res://([^"\'\s)]+)', t)}
    outgoing = refs(s)
    incoming = []
    for p in paths:
        if p != path and p.startswith(('godot/src/', 'godot/scenes/')) and Path(p).suffix in ('.gd', '.tscn', '.tres'):
            t = read(root, p)
            if t and path in refs(t):
                incoming.append(p)
    return {'source': path, 'extends': re.findall(r'^\s*extends\s+(.+)$', s, re.M), 'outgoing': sorted(outgoing), 'incoming': sorted(incoming), 'untracked_refs': sorted(outgoing - set(paths)), 'note': 'literal res:// links only; not a complete call graph or missing-asset verdict'}


def load_image(p):
    try:
        from PIL import Image
    except ImportError as e:
        raise RuntimeError('visual commands require Pillow; use existing environment or authorized installation') from e
    with Image.open(p) as im:
        if im.width * im.height > 30_000_000:
            raise ValueError('image exceeds 30 megapixels')
        rgba = im.convert('RGBA')
    bg = Image.new('RGBA', rgba.size, (36, 36, 36, 255))
    return Image.alpha_composite(bg, rgba).convert('RGB')


def fingerprint(im):
    pix = list(im.convert('L').resize((9, 8)).getdata())
    return sum((pix[y*9+x] > pix[y*9+x+1]) << (y*8+x) for y in range(8) for x in range(8))


def similar(target, root, paths, limit, query='', max_scan=400):
    f = fingerprint(load_image(target))
    candidates = [p for p in paths if p.startswith(('godot/art/', 'godot/assets/', 'source_art/')) and Path(p).suffix.lower() in ('.png', '.jpg', '.jpeg', '.webp') and norm(query) in norm(p)]
    rows, errors = [], 0
    for p in sorted(candidates)[:max_scan]:
        try:
            image_path = root / p
            if image_path.is_symlink() or not image_path.resolve().is_relative_to(root):
                continue
            im = load_image(image_path)
            rows.append({'path': p, 'distance': bin(f ^ fingerprint(im)).count('1'), 'size': list(im.size)})
        except (OSError, ValueError):
            errors += 1
    return {'candidates': len(candidates), 'attempted': min(len(candidates), max_scan), 'decoded': len(rows), 'errors': errors, 'rows': sorted(rows, key=lambda x: (x['distance'], x['path']))[:limit], 'note': 'dHash matches coarse appearance only, not semantic identity, licensing or art approval'}


def compare(before, after, output=None):
    from PIL import Image, ImageChops, ImageDraw, ImageStat
    a, b = load_image(before), load_image(after)
    if a.size != b.size:
        raise ValueError('images differ in size; recapture same viewport')
    d = ImageChops.difference(a, b)
    mask = d.convert('L').point(lambda x: 255 if x > 12 else 0)
    result = {'size': list(a.size), 'changed_luma_gt12_fraction': mask.histogram()[255] / (a.width*a.height), 'mean_abs_rgb': ImageStat.Stat(d).mean, 'note': 'pixel change is NOT aesthetic score; match camera, scene, save and frame phase'}
    if output:
        out = Path(output)
        if out.exists():
            raise FileExistsError('output exists; choose new filename')
        panel = Image.new('RGB', (a.width*2, a.height*2+48), '#222222')
        panel.paste(a, (0, 24)); panel.paste(b, (a.width, 24)); panel.paste(d, (0, a.height+48))
        draw = ImageDraw.Draw(panel)
        for pos, label in [((8, 5), 'BEFORE'), ((a.width+8, 5), 'AFTER'), ((8, a.height+29), 'ABSOLUTE RGB DIFFERENCE')]:
            draw.text(pos, label, fill='white')
        panel.save(out, format='PNG')
        result['review_sheet'] = str(out)
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest='cmd', required=True)
    q = sub.add_parser('knowledge'); q.add_argument('query'); q.add_argument('--history', action='store_true'); q.add_argument('--domain', help='Select the affected module from GAMEPLAY_INDEX'); q.add_argument('--limit', type=int, default=12)
    q = sub.add_parser('graph'); q.add_argument('path')
    q = sub.add_parser('similar'); q.add_argument('target'); q.add_argument('--query', default=''); q.add_argument('--limit', type=int, default=12); q.add_argument('--max-scan', type=int, default=400)
    q = sub.add_parser('compare'); q.add_argument('before'); q.add_argument('after'); q.add_argument('--output', help='new PNG path outside tracked game tree')
    a = p.parse_args()
    if not 1 <= getattr(a, 'limit', 1) <= 100 or not 1 <= getattr(a, 'max_scan', 1) <= 2000:
        p.error('limit 1..100; max-scan 1..2000')
    if a.cmd == 'compare':
        result = compare(a.before, a.after, a.output)
    else:
        root, paths, head = checkout()
        if a.cmd == 'knowledge':
            result = {'rows': knowledge(root, paths, a.query, a.limit, a.history, a.domain), 'domain': a.domain, 'note': 'lexical evidence leads; verify owner authority, current checkpoint and source'}
        elif a.cmd == 'graph':
            result = graph(root, paths, a.path)
        else:
            result = similar(a.target, root, paths, a.limit, a.query, a.max_scan)
        result['head'] = head
        result['source'] = 'tracked working tree; local changes possible'
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
