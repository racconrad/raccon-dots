import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'modules/desktop/files/.local/bin/raccon-clip-pins'
PNG = b'\x89PNG\r\n\x1a\n' + b'0' * 16


class ClipPinsTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        (root / 'bin').mkdir()
        self.copied = root / 'copied'
        self.stub('cliphist', 'if [ "$2" = 1 ]; then printf "hello world"; else cat ' + str(root / 'img.png') + '; fi')
        self.stub('wl-copy', f'echo "$@" > {self.copied}.args; cat > {self.copied}')
        (root / 'img.png').write_bytes(PNG)
        self.env = {**os.environ, 'PATH': f'{root / "bin"}:{os.environ["PATH"]}', 'XDG_STATE_HOME': str(root / 'state')}

    def tearDown(self):
        self.tmp.cleanup()

    def stub(self, name, body):
        path = Path(self.tmp.name) / 'bin' / name
        path.write_text(f'#!/bin/sh\n{body}\n')
        path.chmod(0o755)

    def run_cli(self, *args):
        return subprocess.run([str(SCRIPT), *args], env=self.env, capture_output=True)

    def pins(self):
        return json.loads(self.run_cli('list').stdout)

    def test_add_text_and_image_then_copy_and_remove(self):
        self.assertEqual(self.run_cli('add', '1').returncode, 0)
        self.assertEqual(self.run_cli('add', '2').returncode, 0)
        pins = self.pins()
        self.assertEqual([p['kind'] for p in pins], ['image', 'text'])
        self.assertTrue(Path(pins[0]['file']).exists())
        self.run_cli('copy', pins[1]['key'])
        self.assertEqual(self.copied.read_bytes(), b'hello world')
        self.run_cli('copy', pins[0]['key'])
        self.assertIn('image/png', self.copied.with_suffix('.args').read_text())
        self.run_cli('remove', pins[0]['key'])
        self.assertFalse(Path(pins[0]['file']).exists())
        self.assertEqual(len(self.pins()), 1)

    def test_duplicate_pin_moves_to_front_once(self):
        self.run_cli('add', '1')
        self.run_cli('add', '1')
        self.assertEqual(len(self.pins()), 1)

    def test_copy_unknown_key_fails(self):
        self.assertEqual(self.run_cli('copy', 'nope').returncode, 1)


if __name__ == '__main__':
    unittest.main()
