"""Restore pinned Imperial + G1 into an isolated HEAD export. Requires Python 3.11 and gh."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import sys

from restore_pinned_artifact import ROOT, REPO, check, extract, sha

PINS = {
    17818700996: '0daab67d508ec030ddde73866f7b494253d328ab6fdae6b4600ca2289cb63928',
    17688393038: '343d8db439691dccc92567ef0595d44255cd18c7a54f0652aab84712cf7c22fc',
    17902106818: '70331cfa264a1685e6d3315355424eb44b3772fee6cfd3af3bd74ae1daaab60b',
    17901183523: 'f4fa906c156d345026bfe56197a1d8fbba74e4cdc3b1085640fe05812717c8c9',
    17901372518: 'f92473c6291d5623e026b81417ff7f584da4df2b986e81fec5dcb4fee8a63b76',
    17900989369: 'cf979fd67ae86254d73bbbc518855ab8363a8e0f4bfe8540d9b1dda7cef0ed1a',
}
PARTS = (17901183523, 17901372518, 17900989369)


def artifact(cache, number, offline):
    path = cache / f'{number}.zip'
    check(not path.is_symlink(), 'symlink in cache')
    if path.exists():
        check(sha(path) == PINS[number], f'bad cache {number}')
        print('Cached', number, flush=True)
        return path
    check(not offline, f'missing offline archive {number}')
    with tempfile.TemporaryDirectory(dir=cache) as tmp:
        download = Path(tmp) / 'download'
        with download.open('xb') as out:
            subprocess.run(['gh', 'api', '--hostname', 'github.com',
                            f'repos/{REPO}/actions/artifacts/{number}/zip'],
                           stdout=out, check=True, timeout=900)
        check(sha(download) == PINS[number], f'bad download {number}')
        os.link(download, path)
    print('Downloaded', number, flush=True)
    return path


def unpack(archive, target):
    with tempfile.TemporaryDirectory(dir=target.parent) as temp:
        return extract(archive, target, Path(temp))


def restore(dest, cache, offline=False, editable=False):
    dest, cache = dest.absolute(), cache.absolute()
    for path in (dest, cache):
        check(not path.resolve().is_relative_to(ROOT) and not path.is_symlink(),
              'use private paths outside repository')
    check(not dest.exists() and not cache.resolve().is_relative_to(dest.resolve()),
          'choose a new output directory outside the cache')
    cache.mkdir(parents=True, exist_ok=True)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as temp:
        work = Path(temp)
        result = work/'result'
        result.mkdir()
        rev = subprocess.check_output(['git','rev-parse','HEAD'], cwd=ROOT, text=True).strip()
        archive = work/'project.zip'
        subprocess.run(['git','archive','--format=zip','-0','-o',str(archive),rev,
                        'godot','source-assets/jx2/r5'], cwd=ROOT, check=True)
        unpack(archive, result)
        maps = result/'godot/art/map01'
        unpack(artifact(cache, 17688393038, offline), work/'outer')
        imperial = work/'outer/Imperial_runtime_exact.zip'
        check(sha(imperial) == '37fa1b77e132eac2dd6ae71b864f421c8dcca54fd1a8789563c2a54084796f7b',
              'imperial mismatch')
        count = unpack(imperial, result)
        g1 = maps/'tsm05_native'
        native = unpack(artifact(cache, 17902106818, offline), g1)
        check(sha(g1/'manifest.json') == '5e1c77cf4c47c639c4d4c0c6930532acccb1a9a8aa243a77067115515997e83e',
              'G1 manifest mismatch')
        unpack(artifact(cache, 17818700996, offline), work/'spatial')
        geometry = work/'spatial/spatial_binding_source.json'
        check(sha(geometry) == 'd43d757419e2f701f276467493243dcd72a301743ef5a4248acc457c10bb268a',
              'G1 geometry mismatch')
        subprocess.run([sys.executable, '-I', ROOT/'tools/art/original_world_factory/stage_tsm05_measured_bindings.py',
                        '--native', g1, '--geometry', geometry], check=True)
        check(sha(g1/"measured_fixture_index.json") == "bb9eac37f10a7cf91ddd8f12121f34241c0740f6de9adb034d5f004294323612",
              "G1 fixture mismatch")
        if editable:
            combined = work/'source.zip'
            with combined.open('xb') as out:
                for i, number in enumerate(PARTS):
                    unpack(artifact(cache, number, offline), work/'parts')
                    with (work/'parts'/f'G1_FINAL_EDITABLE.part{i:02d}').open('rb') as part:
                        shutil.copyfileobj(part, out)
            check(sha(combined) == '360ed258fbf459f0b9d1f6cccf97b54fb4f87dc192096b42bf253c5d6228102f',
                  'G1 archive mismatch')
            unpack(combined, result/'editable')
            check(sha(result/'editable/TSM_G1_FINAL_BEAUTY_CANDIDATE.blend') ==
                  '3495e5c6b39578d3e83ddf09054a459ce4c26457e1bcafc55b40d6ef5729dfe2',
                  'G1 Blender mismatch')
        (result/'REVISION').write_text(rev+'\n')
        result.rename(dest)
        print(f'{rev} Imperial={count} G1={native} editable={editable} G1 activation HOLD')


if __name__ == '__main__':
    os.umask(0o077)
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('dest', type=Path)
    parser.add_argument('--cache', type=Path, default=ROOT.parent/'tmb-map-cache')
    parser.add_argument('--offline', action='store_true')
    parser.add_argument('--editable', action='store_true')
    args = parser.parse_args()
    restore(args.dest, args.cache, args.offline, args.editable)
