"""Fetch only pinned handoff files by Drive ID. No upload or game-side writes."""
import argparse
import configparser
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
HOME = ROOT.parent / 'Integration72'
REGISTRY = 'b7f5105b792d73934fcad834b520ea26dd5ad6e976af31c34209d7e457efe944'
SAVE = '7084602cf021b6b38ab14259bf10c07545844d7f7a03d89df8b406809d069e06'
DEFAULT = [7, 12, 13, 14, *range(24, 34), *range(38, 49)]


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(file):
    return hashlib.file_digest(file, 'sha256').hexdigest()


def read_registry(path):
    raw = path.read_bytes()
    require(hashlib.sha256(raw).hexdigest() == REGISTRY, 'Registry mismatch')
    return json.loads(raw)['files']


def verify(path, row):
    require(not path.is_symlink() and path.is_file(), 'Expected regular file')
    require(path.stat().st_size == row['bytes'], 'Incorrect size')
    with path.open('rb') as f:
        require(digest(f) == row['sha256'], 'Incorrect SHA-256')
    if row['filename_or_receipt_label'] == 'CI336.zip':
        with zipfile.ZipFile(path) as z:
            for entry in z.infolist():
                if entry.is_dir() or entry.file_size > 256 * 1024**2:
                    continue
                with z.open(entry) as f:
                    if digest(f) == SAVE:
                        return
        raise ValueError('Canonical Save missing')


def configured(cfg):
    if not cfg.exists():
        return False
    require(not cfg.is_symlink() and not cfg.stat().st_mode & 0o077, 'Unsafe config permissions')
    config = configparser.ConfigParser(interpolation=None)
    config.read(cfg)
    if 'tmb' not in config:
        return False
    remote = config['tmb']
    require(remote.get('type') == 'drive' and remote.get('scope') == 'drive.readonly',
            'Expected dedicated read-only Drive remote')
    return bool(remote.get('token'))


def run_rclone(cfg, *args, timeout=3600):
    env = {k: v for k, v in os.environ.items() if not k.startswith('RCLONE_')}
    # Config creation can print the entire token. Never forward its output.
    proc = subprocess.run(['rclone', '--config', str(cfg), *args], env=env,
                          stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                          stderr=subprocess.DEVNULL, timeout=timeout)
    require(proc.returncode == 0, 'Rclone failed (exit %d)' % proc.returncode)


def login(cfg):
    if configured(cfg):
        return
    require(os.environ.get('DISPLAY') or os.environ.get('WAYLAND_DISPLAY'),
            'Run login from the Cloud desktop terminal')
    with tempfile.TemporaryDirectory(dir=cfg.parent) as folder:
        temp = Path(folder) / 'drive.conf'
        print('Authorize read-only Google Drive in the desktop browser.', flush=True)
        run_rclone(temp, 'config', 'create', 'tmb', 'drive', 'scope', 'drive.readonly',
                   'config_is_local', 'true', timeout=600)
        temp.chmod(0o600)
        require(configured(temp), 'Authorization incomplete')
        os.replace(temp, cfg)


def fetch(row, cache, cfg, bundled, plan=False):
    name = row['filename_or_receipt_label']
    require(Path(name).name == name and name not in ('', '.', '..'), 'Unsafe name')
    if not row.get('sha256') or not row.get('bytes'):
        return 'HOLD'
    require(re.fullmatch('[A-Za-z0-9_-]+', row['drive_id']), 'Invalid ID')
    target = cache / name
    if target.exists() or target.is_symlink():
        verify(target, row)
        return 'CACHED'
    local = bundled / name
    if plan:
        return 'LOCAL' if local.is_file() else 'NEED'
    require(shutil.disk_usage(cache).free > row['bytes'] + 128 * 1024**2, 'Disk space low')
    with tempfile.TemporaryDirectory(dir=cache) as folder:
        temp = Path(folder) / 'payload'
        if local.is_file():
            shutil.copyfile(local, temp)
        else:
            require(configured(cfg), 'LOGIN_REQUIRED')
            run_rclone(cfg, 'backend', 'copyid', 'tmb:', row['drive_id'], str(temp))
        verify(temp, row)
        temp.chmod(0o600)
        os.link(temp, target)
    return 'VERIFIED'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--registry', type=Path, default=HOME/'private/SOURCE_REGISTRY.json')
    parser.add_argument('--plan', action='store_true')
    parser.add_argument('--login', action='store_true')
    parser.add_argument('--ids', type=int, nargs='+', choices=range(49))
    parser.add_argument('--all-pinned', action='store_true')
    args = parser.parse_args()
    os.umask(0o077)
    rows = read_registry(args.registry)
    cache = HOME/'drive-cache'
    cache.mkdir(mode=0o700, parents=True, exist_ok=True)
    require(not cache.is_symlink() and not cache.stat().st_mode & 0o077
            and not cache.resolve().is_relative_to(ROOT), 'Unsafe cache')
    auth = HOME/'drive-auth'
    auth.mkdir(mode=0o700, exist_ok=True)
    require(not auth.is_symlink() and not auth.stat().st_mode & 0o077
            and not auth.resolve().is_relative_to(ROOT), 'Unsafe auth directory')
    cfg = auth/'rclone.conf'
    if args.login and not args.plan:
        login(cfg)
    ids = range(len(rows)) if args.all_pinned else dict.fromkeys(args.ids or DEFAULT)
    status = 0
    for i in ids:
        try:
            result = fetch(rows[i], cache, cfg, args.registry.parent/'private_source', args.plan)
            print(i, result, flush=True)
            if result == 'HOLD':
                status = max(status, 2)
        except (OSError, ValueError, zipfile.BadZipFile, subprocess.TimeoutExpired) as error:
            print(i, 'LOGIN_REQUIRED' if str(error) == 'LOGIN_REQUIRED' else 'FAILED', flush=True)
            status = 3
    return status


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (OSError, ValueError, configparser.Error, subprocess.TimeoutExpired) as error:
        sys.exit('Drive setup failed: ' + type(error).__name__)
