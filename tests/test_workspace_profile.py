import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'modules/hyprland/files/.local/bin/raccon-workspace-profile'


class WorkspaceProfileTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.env = {**os.environ, 'XDG_CONFIG_HOME': self.tmp.name}

    def run_script(self, *args):
        return subprocess.run([sys.executable, str(SCRIPT), *args], env=self.env, capture_output=True, text=True)

    def profiles(self):
        return json.loads(self.run_script('list').stdout)

    def test_set_and_clear_one_workspace(self):
        self.assertEqual(self.run_script('set', '2', '--canvas', 'off').returncode, 0)
        self.assertEqual(self.profiles(), {'2': {'canvas': False, 'wallpaper': ''}})
        self.run_script('clear', '2')
        self.assertEqual(self.profiles(), {})

    def test_missing_wallpaper_is_rejected(self):
        result = self.run_script('set', '1', '--wallpaper', f'{self.tmp.name}/absent.png')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.profiles(), {})


if __name__ == '__main__':
    unittest.main()
