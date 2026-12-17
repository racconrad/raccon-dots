import json
import shutil
import subprocess
import unittest
from pathlib import Path

RACCON = Path(__file__).resolve().parents[1] / 'modules/quickshell/files/.config/quickshell/raccon'
HARNESS = '''
const src = require("fs").readFileSync(process.argv[1] + "/PluginRules.js", "utf8").replace(".pragma library", "");
const { parse } = new Function(src + "\\nreturn { parse };")();
console.log(JSON.stringify(parse(process.argv[2])));
'''


@unittest.skipUnless(shutil.which('node'), 'node is required')
class PluginRulesTests(unittest.TestCase):
    def parse(self, manifest):
        text = manifest if isinstance(manifest, str) else json.dumps(manifest)
        out = subprocess.run(['node', '-e', HARNESS, str(RACCON), text], capture_output=True, text=True, check=True)
        return json.loads(out.stdout)

    def test_invalid_json_is_reported_not_thrown(self):
        self.assertIn('error', self.parse('{nope'))
        self.assertIn('error', self.parse('[]'))

    def test_unsafe_names_are_dropped(self):
        result = self.parse({'main': '../Evil.qml', 'visualizers': ['Ok', '../x', 'a/b']})
        self.assertEqual(result['main'], '')
        self.assertEqual(result['visualizers'], ['Ok'])

    def test_launcher_commands_become_argv(self):
        result = self.parse({'launcher': [{'title': 'a', 'command': 'echo hi'}, {'title': 'b', 'command': ['ls', '-l']},
                                          {'title': 'c'}, {'command': 'true'}]})
        self.assertEqual([a['argv'] for a in result['launcher']], [['sh', '-c', 'echo hi'], ['ls', '-l']])

    def test_settings_are_clamped_and_invalid_ones_dropped(self):
        result = self.parse({'settings': [
            {'key': 'n', 'type': 'number', 'from': 1, 'to': 5, 'default': 9}, {'key': 'Bad', 'type': 'switch'},
            {'key': 'c', 'type': 'choice', 'options': []}, {'key': 'c2', 'type': 'choice', 'options': ['a', 'b'], 'default': 'z'}]})
        self.assertEqual([(s['key'], s['default']) for s in result['settings']], [('n', 5), ('c2', 'a')])


if __name__ == '__main__':
    unittest.main()
