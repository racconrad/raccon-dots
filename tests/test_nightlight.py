import json
import os
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'modules/desktop/files/.local/bin/raccon-nightlight'


class NightlightTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        (root / 'bin').mkdir()
        self.log = root / 'calls.log'
        fake = root / 'bin/gammastep'
        fake.write_text(f'#!/bin/sh\necho "$*" >> {self.log}\n'
                        'sleep 30 & trap "kill $!" TERM; wait\n')
        fake.chmod(0o755)
        qs = root / 'bin/qs'
        qs.write_text('#!/bin/sh\n')
        qs.chmod(0o755)
        self.env = {**os.environ, 'PATH': f'{root / "bin"}:{os.environ["PATH"]}',
                    'XDG_STATE_HOME': str(root / 'state'), 'RACCON_NIGHTLIGHT_HOUR': '22'}
        self.addCleanup(self.tmp.cleanup)
        self.addCleanup(self.run_cli, 'off')

    def run_cli(self, *args):
        return subprocess.run([str(SCRIPT), *args], env=self.env, capture_output=True, text=True)

    def status(self):
        return json.loads(self.run_cli('status').stdout)

    def calls(self):
        time.sleep(0.2)
        return self.log.read_text().splitlines() if self.log.exists() else []

    def test_on_runs_one_shot_with_reset(self):
        self.assertEqual(self.run_cli('on').returncode, 0)
        self.assertEqual(self.calls(), ['-P -O 4000'])
        self.assertEqual(self.status(), {'on': True, 'auto': False, 'temp': 4000})

    def test_off_stops_the_process(self):
        self.run_cli('on')
        self.run_cli('off')
        self.assertFalse(self.status()['on'])

    def test_toggle_and_warmer_cooler_clamp(self):
        self.run_cli('toggle')
        self.assertTrue(self.status()['on'])
        for _ in range(20):
            self.run_cli('warmer')
        self.assertEqual(self.status()['temp'], 1000)
        for _ in range(30):
            self.run_cli('cooler')
        self.assertEqual(self.status()['temp'], 6500)

    def test_auto_picks_temperature_by_hour_and_skips_unchanged(self):
        self.run_cli('auto')
        self.run_cli('auto')
        self.assertEqual(self.calls(), ['-P -O 3400'])
        self.assertEqual(self.status(), {'on': True, 'auto': True, 'temp': 3400})
        self.env['RACCON_NIGHTLIGHT_HOUR'] = '12'
        self.run_cli('auto')
        self.assertEqual(self.status(), {'on': False, 'auto': True, 'temp': 6500})

    def test_unknown_command_fails(self):
        self.assertEqual(self.run_cli('bogus').returncode, 2)


if __name__ == '__main__':
    unittest.main()
