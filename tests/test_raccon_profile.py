import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'modules/desktop/files/.local/bin/raccon-profile'


class ProfileTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        self.bin = root / 'bin'
        self.bin.mkdir()
        self.log = root / 'calls.log'
        for name in ('wallpaper-set', 'wallpaper-scheme', 'display-mode'):
            self.stub(name, f'echo "{name} $*" >> {self.log}')
        self.stub('desktop-power', f'if [ "$1" = status ]; then echo \'{{"source": "balanced"}}\'; '
                                   f'else echo "desktop-power $*" >> {self.log}; fi')
        (root / 'cache').mkdir()
        (root / 'cache/current-wallpaper').write_text('/tmp/wall.png\n')
        (root / 'config/matugen').mkdir(parents=True)
        (root / 'config/matugen/scheme').write_text('scheme-vibrant\n')
        (root / 'state/raccon').mkdir(parents=True)
        (root / 'state/raccon/display-mode').write_text('mirror\n')
        self.env = {**os.environ, 'PATH': f'{self.bin}:{os.environ["PATH"]}', 'XDG_CACHE_HOME': str(root / 'cache'),
                    'XDG_CONFIG_HOME': str(root / 'config'), 'XDG_STATE_HOME': str(root / 'state')}

    def tearDown(self):
        self.tmp.cleanup()

    def stub(self, name, body):
        path = self.bin / name
        path.write_text(f'#!/bin/sh\n{body}\n')
        path.chmod(0o755)

    def run_cli(self, *args):
        return subprocess.run([str(SCRIPT), *args], env=self.env, capture_output=True, text=True)

    def test_save_list_load_delete(self):
        self.assertEqual(self.run_cli('save', 'work').returncode, 0)
        rows = json.loads(self.run_cli('list').stdout)
        self.assertEqual(rows, [{'name': 'work', 'wallpaper': '/tmp/wall.png', 'scheme': 'scheme-vibrant',
                                 'power': 'balanced', 'display': 'mirror'}])
        loaded = self.run_cli('load', 'work')
        self.assertEqual(loaded.returncode, 0)
        calls = self.log.read_text().splitlines()
        self.assertEqual(calls, ['wallpaper-set /tmp/wall.png', 'wallpaper-scheme scheme-vibrant',
                                 'desktop-power set balanced', 'display-mode mirror'])
        self.run_cli('delete', 'work')
        self.assertEqual(json.loads(self.run_cli('list').stdout), [])

    def test_rejects_bad_names(self):
        self.assertNotEqual(self.run_cli('save', '../evil').returncode, 0)
        self.assertNotEqual(self.run_cli('load', 'missing').returncode, 0)

    def test_failed_part_is_reported(self):
        self.run_cli('save', 'p')
        self.stub('display-mode', 'echo boom >&2; exit 3')
        done = self.run_cli('load', 'p')
        self.assertEqual(done.returncode, 1)
        self.assertEqual(json.loads(done.stdout)['display'], 'boom')


if __name__ == '__main__':
    unittest.main()
