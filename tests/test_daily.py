"""Everyday helpers: the search calculator, warning levels and quick notes."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
RACCON = ROOT / 'modules/quickshell/files/.config/quickshell/raccon'
NOTE = ROOT / 'modules/desktop/files/.local/bin/raccon-note'


def js(name, expression):
    source = (RACCON / name).read_text().replace('.pragma library', '')
    done = subprocess.run(['node', '-e', f'{source}\nconsole.log(JSON.stringify({expression}))'],
                          capture_output=True, text=True, check=True)
    return json.loads(done.stdout)


@unittest.skipUnless(shutil.which('node'), 'node is not installed')
class RuleTests(unittest.TestCase):
    def answer(self, query):
        return js('Calc.js', f'evaluate({json.dumps(query)})')

    def test_sums_follow_precedence(self):
        self.assertEqual(self.answer('12*(3+4)'), '84')
        self.assertEqual(self.answer('2+3*2^3^1'), '26')
        self.assertEqual(self.answer('-2^2 + 10 % 3'), '-3')
        self.assertEqual(self.answer('0,1+0,2'), '0.3')

    def test_conversions(self):
        self.assertEqual(self.answer('10 km to mi'), '6.213711922 mi')
        self.assertEqual(self.answer('212 f to c'), '100 c')
        self.assertEqual(self.answer('1 gb en mb'), '1024 mb')
        self.assertIsNone(self.answer('3 kg to km'))

    def test_ordinary_searches_and_code_are_ignored(self):
        for query in ('firefox', '7zip', '42', '2+', '(1+2', '1/0', 'process.exit(1)', '1;2', '2 2 2', ''):
            with self.subTest(query=query):
                self.assertIsNone(self.answer(query))

    def test_warning_levels(self):
        self.assertEqual(js('AlertRules.js', '[battery(50,true), battery(20,true), battery(9,true), battery(5,false)]'), [0, 1, 2, 0])
        self.assertEqual(js('AlertRules.js', '[disk(60), disk(90), disk(97)]'), [0, 1, 2])


class NoteTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='raccon-note-')
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)

    def note(self, folder, text):
        return subprocess.run([sys.executable, str(NOTE), folder], input=text, text=True,
                              capture_output=True, env={**os.environ, 'HOME': str(self.home)})

    def test_notes_are_appended_to_the_day_file(self):
        self.assertEqual(self.note('~/my notes', 'first').returncode, 0)
        done = self.note('~/my notes', 'second $(true)')
        text = Path(done.stdout.strip()).read_text()
        self.assertLess(text.index('first'), text.index('second $(true)'))

    def test_nothing_is_written_without_a_folder_or_text(self):
        for folder, text in (('', 'x'), ('relative', 'x'), ('~/n', '  \n')):
            self.assertNotEqual(self.note(folder, text).returncode, 0)
        self.assertEqual(list(self.home.iterdir()), [])


if __name__ == '__main__':
    unittest.main()
