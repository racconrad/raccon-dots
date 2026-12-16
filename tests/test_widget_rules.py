import json
import shutil
import subprocess
import unittest
from pathlib import Path

RULES = Path(__file__).resolve().parents[1] / 'modules/quickshell/files/.config/quickshell/raccon/WidgetRules.js'


@unittest.skipUnless(shutil.which('node'), 'node is not installed')
class WidgetRulesTests(unittest.TestCase):
    def call(self, function, argument):
        code = RULES.read_text().replace('.pragma library', '') + f'\nprocess.stdout.write(JSON.stringify({function}({json.dumps(argument)})))'
        return json.loads(subprocess.run(['node', '-e', code], capture_output=True, text=True, check=True).stdout)

    def test_only_a_command_is_required(self):
        widget = self.call('parse', '{"command": "date", "interval": 0.2, "click": 7}')
        self.assertEqual((widget['error'], widget['interval'], widget['click']), ('', 1, ''))
        self.assertIn('command', self.call('parse', '{"icon": "x"}')['error'])
        self.assertIn('JSON', self.call('parse', '{')['error'])

    def test_output_is_text_or_waybar_json_and_bounded(self):
        self.assertEqual(self.call('output', ' 42 \n'), {'text': '42', 'tooltip': ''})
        self.assertEqual(self.call('output', '{"text": "a", "tooltip": "b"}'), {'text': 'a', 'tooltip': 'b'})
        self.assertEqual(len(self.call('output', 'x' * 90)['text']), 40)


if __name__ == '__main__':
    unittest.main()
