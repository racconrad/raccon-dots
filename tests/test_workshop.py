"""Bar pieces keep a sane order whatever the user's settings file holds."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ORDER = Path(__file__).resolve().parents[1] / 'modules/quickshell/files/.config/quickshell/raccon/BarOrder.js'


@unittest.skipUnless(shutil.which('node'), 'node is not installed')
class BarOrderTests(unittest.TestCase):
    def js(self, expression, name='BarOrder.js'):
        source = ORDER.with_name(name).read_text().replace('.pragma library', '')
        done = subprocess.run(['node', '-e', f'{source}\nconsole.log(JSON.stringify({expression}))'],
                              capture_output=True, text=True, check=True)
        return json.loads(done.stdout)

    def test_no_saved_order_keeps_the_default(self):
        self.assertEqual(self.js('normalize(undefined, ["a", "b", "c"])'), ['a', 'b', 'c'])

    def test_junk_is_dropped_and_new_pieces_follow_their_neighbour(self):
        self.assertEqual(self.js('normalize(["c", "a", "a", "zz", 4], ["a", "b", "c", "d"])'), ['c', 'd', 'a', 'b'])
        self.assertEqual(self.js('normalize(["b"], ["a", "b"])'), ['a', 'b'])
        self.assertEqual(self.js('known("clock", ["clock"])'), [])

    def test_move_is_clamped_and_toggle_flips(self):
        self.assertEqual(self.js('move(["a", "b", "c"], "a", 99)'), ['b', 'c', 'a'])
        self.assertEqual(self.js('move(["a", "b", "c"], "c", -5)'), ['c', 'a', 'b'])
        self.assertEqual(self.js('[toggle([], "a"), toggle(["a"], "a")]'), [['a'], []])

    def test_window_look_writes_only_moved_values(self):
        self.assertNotIn('hl.config', self.js('lua({})', 'HyprLook.js'))
        text = self.js('lua({gaps_out: 20, blur: false, anim: 0})', 'HyprLook.js')
        self.assertIn('hl.config({ general = { gaps_out = 20 }, decoration = { blur = { enabled = false } } })', text)
        self.assertIn('require("conf.animations")(0)', text)

    def test_window_look_never_copies_text_into_lua(self):
        hostile = 'lua({rounding: "0 }) os.execute(1)", blur: "yes", border: 999, gaps_in: NaN})'
        text = self.js(hostile, 'HyprLook.js')
        self.assertNotIn('os.execute', text)
        self.assertIn('border_size = 10', text)
        self.assertNotIn('gaps_in', text)
        self.assertNotIn('rounding', text)

    def test_presets_replace_every_look_key(self):
        keys = self.js('Object.keys(patch(PRESETS[0]))', 'LookPresets.js')
        self.assertEqual(keys, self.js('KEYS', 'LookPresets.js'))
        saved = self.js('snapshot({ui_radius: 5, bar_order: ["a"]})', 'LookPresets.js')
        self.assertEqual(saved, {'ui_radius': 5})


if __name__ == '__main__':
    unittest.main()
