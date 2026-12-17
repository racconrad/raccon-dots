import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REC = ROOT / 'modules/desktop/files/.local/bin/raccon-rec'
FAKE = '''#!/usr/bin/env python3
import sys, signal, subprocess, time, os
open(os.environ["FAKELOG"], "a").write(" ".join(sys.argv[1:]) + "\\n")
f = sys.argv[sys.argv.index("-f") + 1]
subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", "-f", "lavfi", "-i",
                "testsrc=d=1:s=64x64:r=5", f])
done = []
signal.signal(signal.SIGINT, lambda *a: done.append(1))
while not done: time.sleep(0.05)
'''


@unittest.skipUnless(shutil.which('ffmpeg'), 'ffmpeg is required')
class RecTests(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        (self.tmp / 'bin').mkdir()
        for name, body in (('wf-recorder', FAKE), ('pactl', '#!/bin/sh\necho sink\n'),
                           ('qs', '#!/bin/sh\nexit 1\n'), ('notify-send', '#!/bin/sh\nexit 0\n')):
            (self.tmp / 'bin' / name).write_text(body)
            (self.tmp / 'bin' / name).chmod(0o755)
        self.env = {**os.environ, 'PATH': f'{self.tmp}/bin:{os.environ["PATH"]}', 'HOME': str(self.tmp),
                    'XDG_RUNTIME_DIR': str(self.tmp / 'run'), 'XDG_STATE_HOME': str(self.tmp / 'state'),
                    'XDG_VIDEOS_DIR': str(self.tmp / 'v'), 'FAKELOG': str(self.tmp / 'log')}
        (self.tmp / 'run').mkdir()

    def tearDown(self):
        subprocess.run([REC, 'stop'], env=self.env, capture_output=True)
        shutil.rmtree(self.tmp, ignore_errors=True)

    def rec(self, *args):
        return subprocess.run([REC, *args], env=self.env, capture_output=True, text=True, timeout=30)

    def test_pause_joins_segments_and_converts(self):
        self.assertEqual(self.rec('status').stdout.strip(), 'idle')
        self.assertEqual(self.rec('audio', 'system').stdout.strip(), 'system')
        self.rec('start', 'screen')
        self.assertTrue(self.rec('status').stdout.startswith('recording'))
        self.rec('pause')
        self.assertTrue(self.rec('status').stdout.startswith('paused'))
        self.rec('resume')
        self.assertEqual(self.rec('stop').returncode, 0)
        self.assertEqual(self.rec('status').stdout.strip(), 'idle')
        log = (self.tmp / 'log').read_text().splitlines()
        self.assertEqual(len(log), 2)
        self.assertTrue(all(line.startswith('--audio=sink.monitor') for line in log))
        video = next((self.tmp / 'v/Recordings').glob('*.mp4'))
        self.assertEqual(self.rec('convert', str(video), 'gif').returncode, 0)
        self.assertGreater(video.with_suffix('.gif').stat().st_size, 0)
        self.assertEqual(self.rec('convert', str(video), 'mp3').returncode, 1)

    def test_stop_without_recording_fails(self):
        self.assertNotEqual(self.rec('stop').returncode, 0)


if __name__ == '__main__':
    unittest.main()
