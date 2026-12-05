"""Application choices must follow the user, never the author's machine."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / 'modules/hyprland/files/.local/bin/raccon-open'


class RacconOpenTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='raccon-open-')
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.bin = self.home / 'fake'
        self.bin.mkdir()
        for name in ('kitty', 'alacritty', 'chromium', 'thunar', 'xdg-open', 'gtk-launch', 'fuzzel',
                     'makoctl', 'qs', 'my-browser', 'notify-send'):
            self.fake(name, f'echo {name} "$@"')
        self.fake('xdg-settings', 'echo system.desktop')

    def fake(self, name, body):
        path = self.bin / name
        path.write_text(f'#!/bin/sh\n{body}\n')
        path.chmod(0o755)

    def receipt(self, modules=(), **choices):
        (self.home / '.rdot').write_text(json.dumps({'modules': list(modules), 'choices': choices}))

    def override(self, **apps):
        path = self.home / '.config/raccon/apps.json'
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(apps))

    def run_open(self, *args):
        env = {'HOME': str(self.home), 'PATH': f'{self.bin}:/usr/bin:/bin'}
        done = subprocess.run([sys.executable, str(TOOL), *args], env=env, capture_output=True, text=True)
        return done.returncode, done.stdout.strip()

    def test_installer_choices_are_used(self):
        self.receipt(['chromium', 'thunar'], terminal='alacritty', browser='chromium', filemanager='thunar',
                     launcher='fuzzel', notifications='mako')
        self.assertEqual(self.run_open('terminal', '-e', 'btop')[1], 'alacritty -e btop')
        self.assertEqual(self.run_open('browser')[1], 'chromium')
        self.assertEqual(self.run_open('filemanager', '/tmp')[1], 'thunar /tmp')
        self.assertEqual(self.run_open('launcher')[1], 'fuzzel')
        self.assertEqual(self.run_open('notifications')[1], 'makoctl restore')

    def test_unselected_apps_follow_the_system_default(self):
        self.receipt(browser='firefox', filemanager='dolphin')
        self.assertEqual(self.run_open('browser')[1], 'gtk-launch system.desktop')
        self.assertEqual(self.run_open('filemanager')[1], f'xdg-open {self.home}')

    def test_user_file_wins(self):
        self.receipt(['chromium'], browser='chromium')
        self.override(browser='my-browser --private', notifications='raccon-notifications')
        self.assertEqual(self.run_open('browser', 'x')[1], 'my-browser --private x')

    def test_broken_user_file_and_unknown_role(self):
        path = self.home / '.config/raccon/apps.json'
        path.parent.mkdir(parents=True)
        path.write_text('{nope')
        self.assertEqual(self.run_open('terminal')[1], 'kitty')
        self.assertEqual(self.run_open('editor')[0], 2)

    def test_missing_program_is_reported(self):
        self.override(terminal='not-installed-terminal')
        self.assertEqual(self.run_open('terminal')[0], 1)


if __name__ == '__main__':
    unittest.main()
