import json
import shutil
import subprocess
import unittest
from pathlib import Path

RACCON = Path(__file__).resolve().parents[1] / 'modules/quickshell/files/.config/quickshell/raccon'
HARNESS = '''
const fs = require("fs");
const read = name => fs.readFileSync(process.argv[1] + "/" + name, "utf8").replace(".pragma library", "").replace(/^\\.import.*$/m, "");
const { build } = new Function(read("Calc.js") + "\\nconst Calc = { evaluate };\\n" + read("LauncherSearch.js") + "\\nreturn { build };")();
const ctx = JSON.parse(process.argv[3]);
console.log(JSON.stringify(build(process.argv[2], ctx).map(r => r.kind + ":" + r.title)));
'''
CTX = {
    'apps': [{'id': 'firefox', 'name': 'Firefox', 'keywords': ['browser']}, {'id': 'foot', 'name': 'Foot'},
             {'id': 'hidden', 'name': 'Hidden', 'noDisplay': True}, {'id': 'files', 'name': 'Files'}],
    'usage': {'files': 5}, 'windows': [{'title': 'notes', 'app': 'foot', 'address': '0x1'}],
    'home': '/home/x', 'calculator': True, 'web': True, 'engine': 'duckduckgo', 'rows': 7,
}


@unittest.skipUnless(shutil.which('node'), 'node is required')
class LauncherSearchTests(unittest.TestCase):
    def search(self, query, **extra):
        out = subprocess.run(['node', '-e', HARNESS, str(RACCON), query, json.dumps({**CTX, **extra})],
                             capture_output=True, text=True, check=True).stdout
        return json.loads(out)

    def test_empty_query_lists_used_apps_only(self):
        self.assertEqual(self.search(''), ['App:Files'])

    def test_apps_match_keywords_and_hidden_ones_never_show(self):
        self.assertEqual(self.search('browser')[0], 'App:Firefox')
        self.assertNotIn('App:Hidden', self.search('hidden'))

    def test_sums_conversions_commands_and_paths(self):
        self.assertEqual(self.search('2+2')[0], 'Answer:4')
        self.assertEqual(self.search('>ls -la'), ['Command:ls -la'])
        self.assertEqual(self.search('~/Docs'), ['Path:~/Docs'])

    def test_web_row_stays_last_and_can_be_switched_off(self):
        self.assertTrue(self.search('zzz')[-1].startswith('Web:'))
        self.assertEqual(self.search('zzz', web=False), [])
        self.assertTrue(self.search('foot', rows=3)[-1].startswith('Web:'))


if __name__ == '__main__':
    unittest.main()
