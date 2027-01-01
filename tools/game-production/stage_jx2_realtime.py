"""Stage the pinned R1 palette into a disposable private copy of the existing Web project."""
import argparse
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
import re
from tempfile import TemporaryDirectory
from PIL import Image

def checked(path, digest):
    raw = path.read_bytes()
    if sha256(raw).hexdigest() != digest:
        raise ValueError(f"Wrong bytes for {path.name}")
    return raw

def retired_dependencies(project):
    # Keep sockets, props and complete resources. Omit only clip definitions
    # with removed AS48–71 images, plus their transitive preview scenes.
    root = project/"assets/p3/baked_candidates"
    refs = {}
    for path in root.glob("aschar*/**/*"):
        if path.suffix not in (".tscn",".tres"):
            continue
        refs[path.relative_to(project).as_posix()] = set(re.findall(
            r'^\[ext_resource .*?path="res://([^"]+)"',path.read_text(),re.M))
    missing = {ref for deps in refs.values() for ref in deps
               if ref.startswith("assets/p3/baked_candidates/aschar")
               and ref.endswith((".png",".webp")) and not (project/ref).exists()}
    omitted = set()
    while True:
        level = {name for name, deps in refs.items() if deps & (missing | omitted)}
        if level == omitted:
            return sorted(omitted)
        omitted = level

def stage(source, project):
    preset = project / 'export_presets.cfg'
    if project.resolve().is_relative_to(Path(__file__).resolve().parents[2]):
        raise ValueError("Use a separate private export copy outside the checkout")
    script = (project/'src/presentation/p3/jx2_realtime_native_binding.gd').read_text()
    pin = re.search(r'PALETTE_SHA := "([0-9a-f]{64})"', script).group(1)
    png_pins = dict(re.findall(r'"([a-f0-9]{64}\.png)":"([0-9a-f]{64})"', script))
    config = preset.read_text()
    if config.count('include_filter="') != 1 or config.count('custom_features=""') != 1:
        raise ValueError("Expected unmodified Web preset")
    path = source/'native_palette_candidate.json'
    raw = checked(path,pin)
    data = json.loads(raw)
    files = {path.name:raw}
    for row in data['parts']:
        for key,ext in [('mesh_sha256','mesh'),('material_sha256','mtl')]:
            name = 'native/'+row[key]+'.'+ext
            files[name] = checked(source/name,row[key])
        for tx in row['textures']:
            name = tx['path']
            files[name] = checked(source/name,tx['sha256'])
            png = Path(name).with_suffix('.png')
            buf = BytesIO()
            Image.open(BytesIO(files[name])).convert('RGBA').save(buf,'PNG')
            if sha256(buf.getvalue()).hexdigest() != png_pins[png.name]:
                raise ValueError(f"Texture decode mismatch for {name}")
            files[png.as_posix()] = buf.getvalue()
    for clip in data['clips'].values():
        h = clip['source_sha256']
        name = 'native/'+h+'.ani'
        files[name] = checked(source/name,h)
    dest = project/'private_jx2'
    if dest.exists():
        raise FileExistsError(dest)
    with TemporaryDirectory(dir=project.parent) as tmp:
        folder = Path(tmp)/'private_jx2'
        (folder/'native').mkdir(parents=True)
        for name,content in files.items():
            (folder/(name+'.bin')).write_bytes(content)
        folder.rename(dest)
    exclusions = retired_dependencies(project)
    if exclusions:
        config = config.replace('exclude_filter="','exclude_filter="'+','.join(exclusions)+',')
        print("Retired clip resources missing source images", len(exclusions))
    preset.write_text(config.replace('include_filter="','include_filter="private_jx2/*.bin,private_jx2/native/*.bin,').replace('custom_features=""','custom_features="tmb_private_jx2"'))
    print('Private staged files',len(files),'SHA256',pin)

if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source',type=Path)
    parser.add_argument('project',type=Path)
    args=parser.parse_args()
    stage(args.source,args.project)
