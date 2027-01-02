import hashlib
import io
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile

import tmb_drive_sync as sync


class DriveTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.cfg = self.root / 'rclone.conf'
        self.cfg.write_text('[tmb]\ntype = drive\nscope = drive.readonly\ntoken = dummy\n')
        self.cfg.chmod(0o600)
        self.row = dict(filename_or_receipt_label='asset.zip', drive_id='abc',
                        bytes=3, sha256=hashlib.sha256(b'abc').hexdigest())

    def fetch(self):
        return sync.fetch(self.row, self.root, self.cfg, self.root/'source')

    @patch.object(sync, 'run_rclone')
    def test_reuse(self, run):
        def copy(cfg, *args):
            self.assertEqual(args[:-1], ('backend','copyid','tmb:','abc'))
            Path(args[-1]).write_bytes(b'abc')
        run.side_effect = copy
        self.assertEqual(self.fetch(), 'VERIFIED')
        self.assertEqual(self.fetch(), 'CACHED')
        target = self.root/'asset.zip'
        target.write_bytes(b'bad')
        with self.assertRaises(ValueError):
            self.fetch()
        self.assertEqual(target.read_bytes(), b'bad')
        run.assert_called_once()

    @patch.object(sync, 'run_rclone')
    def test_corrupt_or_partial(self, run):
        for payload in (b'ab', b'bad'):
            run.side_effect = lambda *args: Path(args[-1]).write_bytes(payload)
            with self.assertRaises(ValueError):
                self.fetch()
            self.assertEqual(list(self.root.iterdir()), [self.cfg])

    @patch.object(sync, 'run_rclone')
    def test_hold_and_path(self, run):
        self.row['sha256'] = None
        self.assertEqual(self.fetch(), 'HOLD')
        self.row['filename_or_receipt_label'] = '../outside'
        with self.assertRaises(ValueError):
            self.fetch()
        run.assert_not_called()

    def test_inner_save(self):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, 'w') as z:
            z.writestr('save.json', b'fake')
        path = self.root/'CI336.zip'
        path.write_bytes(buf.getvalue())
        self.row.update(filename_or_receipt_label=path.name, bytes=path.stat().st_size,
                        sha256=hashlib.sha256(buf.getvalue()).hexdigest())
        with self.assertRaisesRegex(ValueError, 'Canonical Save'):
            self.fetch()

    def test_no_auth(self):
        self.cfg.unlink()
        with self.assertRaisesRegex(ValueError, 'LOGIN_REQUIRED'):
            self.fetch()
