#!/usr/bin/env python3
"""Verify the recovered ZIPs and stage original art bytes, never into live res://art."""
import argparse, hashlib, json, shutil, stat, zipfile
from pathlib import Path, PurePosixPath

EXPECTED = {
    'grand': ('AT09_grand_premium_sect.zip', 18405663, '0a2e7513e70ca11d4cb2003fe07a60640d5971f8aac9e73a172303326df14939'),
    'living': ('AT09_total_living_sect_visual.zip', 24541588, '20eaba81546b33f5aac185cc61380b1b947b31200744d045ae67155a0fc47906'),
    'maton': ('MaTon_Premium_2D_Animation_R1.zip', 36695905, 'f83aa36b796659f20796dc709fffab696d42785c845898af07f9091999a9600b'),
}
BASE = '576a0173ab48bce5374044cc2868838193b91c21'

def digest(data):
    return hashlib.sha256(data).hexdigest()

def require(ok, reason):
    if not ok:
        raise ValueError(reason)

def read_zip(path, key):
    name, size, sha = EXPECTED[key]
    raw = path.read_bytes()
    require(len(raw) == size and digest(raw) == sha, 'ZIP identity mismatch: ' + name)
    files = {}
    with zipfile.ZipFile(path) as z:
        require(z.testzip() is None, 'CRC failure: ' + name)
        for item in z.infolist():
            n = item.filename
            p = PurePosixPath(n)
            require(not p.is_absolute() and '..' not in p.parts and '\\' not in n and ':' not in n and not stat.S_ISLNK(item.external_attr >> 16), 'Unsafe path: ' + n)
            if item.is_dir():
                continue
            require(n not in files, 'Duplicate member: ' + n)
            files[n] = z.read(item)
    return files

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    for key in EXPECTED:
        ap.add_argument('--' + key, type=Path, required=True)
    ap.add_argument('--out', type=Path, required=True, help='Fresh isolated offline staging directory outside the game repository')
    args = ap.parse_args()
    out = args.out.resolve()
    require(not out.exists(), 'Output already exists; refusing overwrite')
    # The candidate output must not be placed inside a Godot project or a Git checkout.
    require(not any((p / 'project.godot').exists() or (p / '.git').exists() for p in (out, *out.parents)), 'Use an isolated staging directory')
    groups = {k: read_zip(getattr(args, k), k) for k in EXPECTED}
    g, l = groups['grand'], groups['living']
    gp, lp = 'AT09_grand_premium_sect/', 'AT09_total_living_sect_visual/'
    gr, lr = json.loads(g[gp+'qa/report.json']), json.loads(l[lp+'qa/report.json'])
    selected = {'grand': set(), 'living': set()}
    landmarks = []
    for name, raw in g.items():
        if name.startswith(gp+'original_assets/') and name.endswith('/manifest.json'):
            selected['grand'].add(name)
            for rec in json.loads(raw)['records']:
                sprite = name.rsplit('/',1)[0]+'/'+rec['sprite']
                require(digest(g[sprite]) == rec['sha256'], 'Landmark hash: '+sprite)
                selected['grand'].add(sprite)
                landmarks.append({'path': sprite, 'sha256': rec['sha256'], 'asset': rec['asset'], 'rotation': rec['rotation'], 'anchor_2x': rec['anchor_2x'], 'bounds_min': rec['bounds_min'], 'bounds_max': rec['bounds_max']})
    require(len(landmarks) == 24 and len({(x['asset'],x['rotation']) for x in landmarks}) == 24, 'Expected 24 landmark rotations')
    for asset, sha in gr['original_blend_sha256'].items():
        names = [n for n in g if n.endswith('/'+asset+'.blend')]
        require(len(names) == 1 and digest(g[names[0]]) == sha, 'Blend hash: '+asset)
        selected['grand'].add(names[0])
    require(len(gr['original_blend_sha256']) == 6, 'Expected six original Blender sources')
    sites = []
    for s in lr['sites']:
        for key in ('sprite','depth'):
            name = lp+s[key]
            require(digest(l[name]) == s[key+'_sha256'], 'Site hash: '+name)
            selected['living'].add(name)
        sites.append({k:s[k] for k in ('id','origin','plot','sprite','depth','anchor_2x','sprite_sha256','depth_sha256','work_slots','storage_slots')})
    require(len(sites) == 15 and len({s['id'] for s in sites}) == 15, 'Expected 15 site pairs')
    # Recover the actual modular Blender bake, not only flattened site previews.
    assembly_path = lp+'qa/at09_original_manifest.json'
    assembly = json.loads(l[assembly_path])
    selected['living'].add(assembly_path)
    modules = []
    for rec in lr['replacement_manifest'] + lr['extra_manifest']:
        row = {k: rec[k] for k in ('id','rotation','source','source_sha256','anchor_2x','projection','target_min','target_max','opaque_depth_coverage','sprite_sha256','depth_sha256')}
        for key in ('sprite','depth'):
            matches = [n for n in l if n.endswith('/'+rec[key]) and n.startswith((lp+'hybrid_assets/',lp+'polish_assets/'))]
            require(len(matches) == 1, 'Ambiguous module member: '+rec[key])
            path = matches[0]
            require(digest(l[path]) == rec[key+'_sha256'], 'Module hash: '+path)
            selected['living'].add(path)
            selected['living'].add(path.rsplit('/',1)[0]+'/manifest.json')
            row[key] = path
        modules.append(row)
    require(len(modules) == 88 and len({(x['id'],x['rotation']) for x in modules}) == 88, 'Expected 22 modules in four directions')
    recovered_ids = {x['id'] for x in modules}
    required_ids = {i['module'] for s in assembly['sites'] for i in s['instances']}
    missing_modules = sorted(required_ids-recovered_ids)
    require(len(required_ids) == 53 and len(missing_modules) == 34, 'Original module inventory changed')
    # The original assembly includes source-space placements, not MAP01 collision authority.
    for group, prefix, names in [('grand',gp,('README.md','CREDITS_inherited.txt','compose_world.py','finalize_package.py','qa/report.json','qa/world_layouts.json')),('living',lp,('README.md','CREDITS.txt','qa/report.json','qa/source_credits.json','compose_living.py','living_motion.py','render_courier_cached.py','finalize_qa.py'))]:
        for n in names:
            selected[group].add(prefix+n)
    for n in l:
        if n.startswith(lp+'renders/') and n.endswith('.gif'):
            selected['living'].add(n)
    for n in g:
        if n.startswith(gp+'renders/') and n.endswith('.jpg'):
            selected['grand'].add(n)
    receipt = {'schema':'tmb.premium-world.stage.v1','runtime_base':BASE,'activation':False,'public_binary_upload':False,'status':'STAGED_LOCAL_ONLY_RIGHTS_AND_RUNTIME_HOLD','archives':{k:{'filename':EXPECTED[k][0],'bytes':EXPECTED[k][1],'sha256':EXPECTED[k][2],'members':[{'path':n,'bytes':len(raw),'sha256':digest(raw)} for n,raw in sorted(fs.items())]} for k,fs in groups.items()},'landmarks':landmarks,'sites':sites,'modules':modules,'original_assembly_path':assembly_path,'missing_base_modules':missing_modules,'staged':{k:sorted(v) for k,v in selected.items()}}
    # Stage only after every hash and path check succeeds. Never edit source archives.
    out.mkdir(parents=True)
    try:
        for key, names in selected.items():
            for n in sorted(names):
                target=out/n
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes(groups[key][n])
                require(digest(target.read_bytes()) == digest(groups[key][n]), 'Copy hash: '+n)
        (out/'receipt.json').write_text(json.dumps(receipt,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    except Exception:
        shutil.rmtree(out)
        raise
    print('PASS: 3 exact ZIPs,',sum(len(fs) for fs in groups.values()),'members, 24 landmark rotations, 6 blends, 15 site/depth pairs, 88 modular sprite/depth pairs; 34 base module IDs absent; runtime inactive')

if __name__ == '__main__':
    main()
