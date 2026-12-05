"""Defaults and tools must work beyond the one laptop the dots grew on."""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from install_render import render

HYPR = ROOT / 'modules/hyprland/files/.config/hypr'
DISPLAY_MODE = ROOT / 'modules/hyprland/files/.local/bin/display-mode'
OSD = ROOT / 'modules/desktop/files/.local/bin/raccon-osd'


class DeviceCompatTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.log = self.root / 'calls.log'
        (self.root / 'bin').mkdir()
        self.env = {**os.environ, 'PATH': f'{self.root / "bin"}:{os.environ["PATH"]}',
                    'HOME': str(self.root), 'XDG_STATE_HOME': str(self.root / 'state')}

    def fake(self, name, body=''):
        path = self.root / 'bin' / name
        path.write_text(f'#!/bin/sh\necho "{name} $*" >> {self.log}\n{body}\n')
        path.chmod(0o755)

    def run_tool(self, tool, *args):
        return subprocess.run([str(tool), *args], env=self.env, capture_output=True, text=True)

    def monitors(self, *outputs):
        self.fake('hyprctl', f"[ \"$1\" = eval ] && echo ok || echo '{json.dumps(list(outputs))}'")
        self.fake('notify-send')

    def test_desktop_with_two_monitors_can_project(self):
        self.monitors({'name': 'HDMI-A-1', 'scale': 1.5}, {'name': 'DP-1', 'scale': 1.25})
        self.assertEqual(self.run_tool(DISPLAY_MODE, 'extend-left').returncode, 0)
        rules = self.log.read_text()
        self.assertIn('output="DP-1", position="0x0", scale=1.25', rules)
        self.assertIn('position="auto-left", scale=1.5', rules)

    def test_desktop_main_screen_returns_when_the_other_is_unplugged(self):
        (self.root / 'state/raccon').mkdir(parents=True)
        (self.root / 'state/raccon/display-mode').write_text('external\n')
        self.monitors({'name': 'DP-1', 'scale': 0})
        self.assertEqual(self.run_tool(DISPLAY_MODE, '--restore').returncode, 0)
        self.assertIn('output="DP-1", position="0x0", scale=1, mirror="", disabled=false', self.log.read_text())

    def test_brightness_uses_ddc_without_a_backlight(self):
        self.fake('brightnessctl', 'exit 1')
        self.fake('ddcutil', '[ "$1" = getvcp ] && echo "VCP 10 C 30 60" || true')
        self.fake('qs')
        self.assertEqual(self.run_tool(OSD, 'brightness', 'up').returncode, 0)
        calls = self.log.read_text()
        self.assertIn('ddcutil setvcp 10 + 5', calls)
        self.assertIn('extras osd brightness 50 false', calls)

    def test_shipped_defaults_force_no_particular_hardware(self):
        for name in ('custom.lua', 'conf/monitors.lua'):
            active = [line for line in (HYPR / name).read_text().splitlines() if not line.lstrip().startswith('--')]
            self.assertNotIn('HDMI-A-1', '\n'.join(active))
        self.assertNotIn('altgr-intl', (HYPR / 'conf/input.lua').read_text())

    @unittest.skipUnless(shutil.which('lua'), 'lua is not installed')
    def test_keyboard_layout_follows_the_system(self):
        script = '''
        io.open = function(path)
          if path ~= "/etc/vconsole.conf" then return nil end
          return { close = function() end, lines = function()
            local rows, i = { 'KEYMAP=es', 'XKBLAYOUT="latam"', 'XKBVARIANT=deadtilde' }, 0
            return function() i = i + 1; return rows[i] end
          end }
        end
        hl = { gesture = function() end, config = function(c)
          if c.input then print(c.input.kb_layout, c.input.kb_variant, c.input.kb_options) end
        end }
        dofile(arg[1])
        '''
        harness = self.root / 'harness.lua'
        harness.write_text(script)
        result = subprocess.run(['lua', str(harness), str(HYPR / 'conf/input.lua')], capture_output=True, text=True)
        self.assertEqual(result.stdout.split(), ['latam', 'deadtilde'], result.stderr)

    def test_existing_personal_overrides_survive_a_reinstall(self):
        relative = '.config/hypr/custom.lua'
        mine = self.root / relative
        mine.parent.mkdir(parents=True)
        mine.write_text('-- mine\n')
        self.assertEqual(render(relative, b'-- shipped\n', self.root, [], {'terminal': 'kitty'}), b'-- mine\n')


if __name__ == '__main__':
    unittest.main()
