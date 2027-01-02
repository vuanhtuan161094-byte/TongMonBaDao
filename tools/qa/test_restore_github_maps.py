import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import restore_github_maps as maps


class Recovery(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.cache = Path(folder.name)
        self.key = next(iter(maps.PINS))

    @patch.object(maps.subprocess, 'run')
    def test_offline_missing(self, run):
        with self.assertRaisesRegex(ValueError, 'missing offline'):
            maps.artifact(self.cache, self.key, True)
        run.assert_not_called()

    @patch.object(maps.subprocess, 'run')
    def test_bad_download(self, run):
        with self.assertRaisesRegex(ValueError, 'bad download'):
            maps.artifact(self.cache, self.key, False)
        self.assertEqual(list(self.cache.iterdir()), [])

    def test_reject_corrupt_cache(self):
        path = self.cache / f'{self.key}.zip'
        path.write_bytes(b'corrupt')
        with self.assertRaisesRegex(ValueError, 'bad cache'):
            maps.artifact(self.cache, self.key, False)
        self.assertEqual(path.read_bytes(), b'corrupt')

    def test_existing_project(self):
        with self.assertRaisesRegex(ValueError, 'new output'):
            maps.restore(self.cache, self.cache/'cache')
