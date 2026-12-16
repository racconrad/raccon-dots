import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

BIN = Path(__file__).resolve().parents[1] / 'modules/desktop/files/.local/bin'


class RacconToolTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.log = self.root / 'calls.log'
        (self.root / 'bin').mkdir()
        self.env = {**os.environ, 'PATH': f'{self.root / "bin"}:{os.environ["PATH"]}', 'HOME': str(self.root)}

    def fake(self, name, body=''):
        path = self.root / 'bin' / name
        path.write_text(f'#!/bin/sh\necho "{name} $*" >> {self.log}\n{body}\n')
        path.chmod(0o755)

    def run_tool(self, tool, *args, **env):
        return subprocess.run([str(BIN / tool), *args], env={**self.env, **env}, capture_output=True, text=True)

    def calls(self):
        return self.log.read_text().splitlines() if self.log.exists() else []

    def test_osd_changes_volume_then_reports_level(self):
        self.fake('wpctl', '[ "$1" = get-volume ] && echo "Volume: 0.45 [MUTED]" || true')
        self.fake('qs')
        self.assertEqual(self.run_tool('raccon-osd', 'volume', 'up').returncode, 0)
        self.assertIn('wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+', self.calls())
        self.assertEqual(self.calls()[-1], 'qs -c raccon ipc call extras osd volume 45 true')

    def test_osd_reports_brightness_and_rejects_unknown_actions(self):
        self.fake('brightnessctl', 'case "$*" in *-m) echo "intel_backlight,backlight,48,40%,120";; esac')
        self.fake('qs')
        self.assertEqual(self.run_tool('raccon-osd', 'brightness', 'down').returncode, 0)
        # brightnessctl reads a separate "2" as the operation and changes nothing.
        self.assertIn('brightnessctl -c backlight -n2 set 5%-', self.calls())
        self.assertEqual(self.calls()[-1], 'qs -c raccon ipc call extras osd brightness 40 false')
        self.assertEqual(self.run_tool('raccon-osd', 'volume', 'explode').returncode, 2)

    def test_grab_color_copies_hex_of_first_pixel(self):
        self.fake('slurp', 'echo "1,1 1x1"')
        self.fake('grim', r"printf 'P6\n1 1\n255\n\377\200\000'")
        self.fake('wl-copy')
        self.fake('notify-send')
        self.assertEqual(self.run_tool('raccon-grab', 'color').returncode, 0)
        self.assertIn('wl-copy -- #ff8000', self.calls())

    def test_weather_formats_forecast_and_handles_unknown_city(self):
        geo, api = self.root / 'geo.json', self.root / 'api.json'
        geo.write_text(json.dumps({'results': [{'name': 'Leon', 'latitude': 1, 'longitude': 2}]}))
        api.write_text(json.dumps({'current': {'temperature_2m': 29.6, 'weather_code': 3, 'wind_speed_10m': 7.2}}))
        env = {'RACCON_WEATHER_GEO': geo.as_uri(), 'RACCON_WEATHER_API': api.as_uri()}
        out = json.loads(self.run_tool('raccon-weather', 'leon', **env).stdout)
        self.assertEqual(out, {'city': 'Leon', 'temperature': 30, 'sky': 'Overcast', 'wind': 7})
        geo.write_text('{}')
        self.assertIn('error', json.loads(self.run_tool('raccon-weather', 'x', **env).stdout))

    def test_lyrics_parses_synced_lines(self):
        data = self.root / 'lyrics.json'
        data.write_text(json.dumps({'syncedLyrics': '[01:02.50] second\n[00:01.00][02:00.00] chorus'}))
        self.fake('playerctl', r"printf 'Artist\tSong\tAlbum\t200000000\n'")
        out = json.loads(self.run_tool('raccon-lyrics', RACCON_LYRICS_API=data.as_uri()).stdout)
        self.assertEqual(out['lines'], [[1.0, 'chorus'], [62.5, 'second'], [120.0, 'chorus']])

    def test_sys_stats_has_load_fields(self):
        out = json.loads(self.run_tool('raccon-sys', 'stats').stdout)
        self.assertLessEqual({'cpu', 'memory', 'disk', 'processes'}, set(out))

    def lock_calls(self, verified):
        self.fake('pgrep', 'exit 1')
        self.fake('gtklock')
        self.fake('qs', 'case "$*" in *locked) echo true;; esac')
        config = self.root / '.config/raccon'
        config.mkdir(parents=True, exist_ok=True)
        (config / 'config.json').write_text(json.dumps({'lock_verified': verified}))
        script = BIN.parents[3] / 'gtklock/files/.local/bin/lock'
        env = {**self.env, 'XDG_CACHE_HOME': str(self.root / 'cache')}
        self.log.unlink(missing_ok=True)
        self.assertEqual(subprocess.run([str(script)], env=env).returncode, 0)
        return self.calls()

    def test_lock_keeps_gtklock_until_the_shell_lock_has_unlocked_once(self):
        self.assertIn('gtklock -d', self.lock_calls(False))
        verified = self.lock_calls(True)
        self.assertIn('qs -c raccon ipc call raccon lock', verified)
        self.assertNotIn('gtklock -d', verified)


if __name__ == '__main__':
    unittest.main()
