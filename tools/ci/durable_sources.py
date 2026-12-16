"""Stage immutable archives from private Drive; no Actions fallback."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import stat
import tempfile
import urllib.request
import zipfile


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        raise RuntimeError('Unexpected redirect from Drive API')


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def check(path, size, sha):
    if path.stat().st_size != size or digest(path) != sha:
        raise RuntimeError('Immutable source size or SHA-256 mismatch')


def fetch_part(part, dest, token):
    file_id = part['id']
    if not re.fullmatch(r'[A-Za-z0-9_-]+', file_id):
        raise RuntimeError('Invalid Drive file identifier')
    req = urllib.request.Request(
        'https://www.googleapis.com/drive/v3/files/' + file_id + '?alt=media&supportsAllDrives=true',
        headers={'Authorization': 'Bearer ' + token, 'Accept-Encoding': 'identity'})
    try:
        with urllib.request.build_opener(NoRedirect).open(req, timeout=120) as response, dest.open('wb') as out:
            remaining = part['bytes']
            while True:
                chunk = response.read(1024 * 1024)
                if not chunk:
                    break
                remaining -= len(chunk)
                if remaining < 0:
                    raise RuntimeError('Drive part exceeds expected size')
                out.write(chunk)
    except Exception as exc:
        raise RuntimeError('Private Drive download failed: ' + type(exc).__name__) from None
    check(dest, part['bytes'], part['sha256'])


def extract_verified(archive, destination, temp):
    extracted = temp / 'extracted'
    extracted.mkdir()
    with zipfile.ZipFile(archive) as z:
        names = set()
        for item in z.infolist():
            name = item.filename
            p = PurePosixPath(name)
            mode = (item.external_attr >> 16) & 0xffff
            if (not name or '\\' in name or ':' in name or p.is_absolute() or '..' in p.parts
                    or str(p) in names or stat.S_ISLNK(mode)):
                raise RuntimeError('Unsafe or duplicate ZIP entry')
            names.add(str(p))
        if z.testzip() is not None:
            raise RuntimeError('ZIP CRC failure')
        z.extractall(extracted)
    destination.mkdir(parents=True, exist_ok=True)
    if destination.is_symlink() or any(p.is_symlink() for p in destination.rglob('*')):
        raise RuntimeError('Symlink in staging destination')
    shutil.copytree(extracted, destination, dirs_exist_ok=True)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('key')
    p.add_argument('destination', type=Path)
    p.add_argument('--local-root', type=Path, help='Explicit offline test only; never use in CI')
    p.add_argument('--lock', type=Path, default=Path(__file__).with_name('durable_sources.lock.json'))
    args = p.parse_args()
    locked = json.loads(args.lock.read_text())[args.key]
    with tempfile.TemporaryDirectory(prefix='tmb-source-') as tmp:
        temp = Path(tmp)
        archive = temp / 'source.zip'
        if args.local_root:
            shutil.copyfile(args.local_root / locked['file'], archive)
        else:
            token = os.environ['TMB_DRIVE_ACCESS_TOKEN']
            parts = json.loads(os.environ['TMB_DURABLE_SOURCE_MAP'])[args.key]
            if not parts or sum(part['bytes'] for part in parts) != locked['bytes']:
                raise RuntimeError('Missing or invalid immutable Drive part map')
            with archive.open('wb') as out:
                for index, part in enumerate(parts):
                    piece = temp / ('part-' + str(index))
                    fetch_part(part, piece, token)
                    with piece.open('rb') as source:
                        shutil.copyfileobj(source, out)
                    piece.unlink()
        check(archive, locked['bytes'], locked['sha256'])
        if locked.get('raw'):
            with zipfile.ZipFile(archive) as z:
                if z.testzip() is not None:
                    raise RuntimeError('ZIP CRC failure')
            args.destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(archive, args.destination)
        else:
            extract_verified(archive, args.destination, temp)
    print('DURABLE_SOURCE_PASS ' + args.key + ' ' + locked['sha256'])


if __name__ == '__main__':
    main()
