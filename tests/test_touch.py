"""Rotation, touch alignment and the on-screen keyboard, against faked system tools."""
import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

BIN = Path(__file__).resolve().parents[1] / 'modules/hyprland/files/.local/bin'
LAPTOP = {'name': 'eDP-1', 'width': 1920, 'height': 1080, 'refreshRate': 60.0, 'x': 0, 'y': 0, 'scale': 1, 'transform': 0}
HANDHELD = {**LAPTOP, 'width': 800, 'height': 1280}


class TouchTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.log = self.root / 'calls.log'
        (self.root / 'bin').mkdir()
        self.env = {**os.environ, 'PATH': f'{self.root / "bin"}:{os.environ["PATH"]}',
                    'HOME': str(self.root), 'XDG_STATE_HOME': str(self.root / 'state'),
                    'RACCON_IIO': str(self.root / 'iio')}
        (self.root / 'iio/iio:device0').mkdir(parents=True)
        (self.root / 'iio/iio:device0/in_accel_x_raw').touch()

    def fake(self, name, body=''):
        path = self.root / 'bin' / name
        path.write_text(f'#!/bin/sh\necho "{name} $*" >> {self.log}\n{body}\n')
        path.chmod(0o755)

    def hyprland(self, monitor=LAPTOP, touch=True):
        devices = json.dumps({'touch': [{'name': 'panel'}] if touch else []})
        self.fake('hyprctl', f'case "$*" in *devices) echo \'{devices}\';; *monitors*) echo \'{json.dumps([monitor])}\';; *) echo ok;; esac')

    def run_tool(self, tool, *args):
        return subprocess.run([str(BIN / tool), *args], env=self.env, capture_output=True, text=True, timeout=20)

    def calls(self):
        return self.log.read_text() if self.log.exists() else ''

    def test_rotation_moves_screen_and_touch_together(self):
        self.hyprland()
        self.assertEqual(self.run_tool('raccon-rotate', 'next').returncode, 0)
        self.assertIn('scale=1, transform=1', self.calls())
        self.assertIn('touchdevice={transform=1, output="eDP-1"}', self.calls())

    def test_input_is_left_alone_without_a_touch_screen(self):
        self.hyprland(touch=False)
        self.run_tool('raccon-rotate', 'inverted')
        self.assertNotIn('touchdevice', self.calls())

    def test_portrait_handheld_panel_starts_in_landscape(self):
        self.hyprland(HANDHELD)
        self.assertEqual(self.run_tool('raccon-rotate', 'restore').returncode, 0)
        self.assertIn('transform=3', self.calls())

    def test_restore_leaves_an_unrotated_laptop_alone(self):
        self.hyprland()
        self.assertEqual(self.run_tool('raccon-rotate', 'restore').returncode, 0)
        self.assertNotIn('hyprctl eval', self.calls())

    def test_desktop_without_panel_reports_an_error(self):
        self.hyprland({**LAPTOP, 'name': 'DP-1'})
        self.assertNotEqual(self.run_tool('raccon-rotate', 'left').returncode, 0)
        self.assertNotIn('hyprctl eval', self.calls())

    def test_sensor_drives_rotation_unless_locked(self):
        self.hyprland()
        self.fake('monitor-sensor', 'echo "=== Has accelerometer (orientation: normal, tilt: vertical)"\n'
                                    'echo "    Accelerometer orientation changed: right-up"')
        self.run_tool('raccon-rotate', 'auto')
        self.assertEqual((self.root / 'state/raccon/rotation').read_text(), 'right\n')
        self.assertEqual(self.run_tool('raccon-rotate', 'lock').stdout, 'locked\n')
        self.log.unlink()
        self.run_tool('raccon-rotate', 'auto')
        self.assertNotIn('hyprctl eval', self.calls())

    def test_no_sensor_means_no_waiting_process(self):
        (self.root / 'iio/iio:device0/in_accel_x_raw').unlink()
        self.fake('monitor-sensor')
        self.assertEqual(self.run_tool('raccon-rotate', 'auto').returncode, 0)
        self.assertNotIn('monitor-sensor', self.calls())

    def test_keyboard_toggle_hides_a_visible_keyboard(self):
        self.fake('busctl', 'case "$*" in *get-property*) echo "b true";; esac')
        self.fake('gsettings')
        self.assertEqual(self.run_tool('raccon-osk', 'toggle').returncode, 0)
        self.assertIn('SetVisible b false', self.calls())


if __name__ == '__main__':
    unittest.main()
