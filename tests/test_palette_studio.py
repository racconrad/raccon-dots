"""Palette studio: untouched by default, faithful when asked, and safe with the user's palettes."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'modules/desktop-styles/files/.local/lib'))

from desktop_style import collage, main, studio, studio_run, studio_store  # noqa: E402,F401
from desktop_style.colors import contrast_ratio  # noqa: E402

SOURCE = {'primary': '#b7c4ff', 'secondary': '#c2c5dd', 'tertiary': '#e4bada', 'error': '#ffb4ab',
          'surface': '#121318', 'surface_container': '#1e1f25', 'surface_container_highest': '#34343a',
          'on_surface': '#e3e1e9'}
ACCENTS = ['#3a6ee0', '#d0603a', '#30a060']


class StudioTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='palette ')
        self.addCleanup(temp.cleanup)
        self.ctx = {'HOME': Path(temp.name), 'source_palette': lambda **_: dict(SOURCE)}
        for name, value in (('_wallpaper_accents', list(ACCENTS)), ('_wallpaper_muted', False)):
            patcher = patch.object(collage, name, return_value=value)
            patcher.start()
            self.addCleanup(patcher.stop)

    def readable(self, colors):
        self.assertGreaterEqual(contrast_ratio(colors['surface_container_highest'], colors['on_surface']), 4.5)
        for role in studio.ROLES:
            self.assertGreaterEqual(contrast_ratio(colors['surface_container_highest'], colors[role]), 3)
            self.assertGreaterEqual(contrast_ratio(colors[role], colors['on_' + role]), 4.5)
        self.assertTrue(all(studio.is_hex(v) for v in colors.values()))

    def test_without_choices_the_palette_is_unchanged(self):
        self.assertEqual(studio_run.resolve(SOURCE, self.ctx), collage.palette(SOURCE)[0])
        self.assertFalse(studio_store.path(self.ctx).exists())

    def test_style_mode_follows_the_scheme_colours(self):
        colors = studio.generate(SOURCE, {'mode': 'style'})
        self.assertEqual([colors[r] for r in studio.ROLES], [SOURCE[r] for r in studio.ROLES])
        grey = studio.generate({**SOURCE, 'primary': '#ffffff', 'secondary': '#c6c6c6', 'tertiary': '#e2e2e2'}, {'mode': 'style'})
        self.assertEqual(len({grey['surface'][1:3], grey['surface'][3:5], grey['surface'][5:]}), 1)
        self.readable(grey)

    def test_own_colour_and_leading_wallpaper_colour(self):
        self.assertEqual(studio.generate(SOURCE, {'mode': 'color', 'color': '#ffb000'})['primary'], '#ffb000')
        self.assertNotEqual(studio.generate(SOURCE, {'lead': 1})['primary'], studio.generate(SOURCE, {})['primary'])

    def test_extreme_tuning_and_edits_stay_readable(self):
        for recipe in ({'intensity': 0}, {'intensity': 150, 'tint': 250}, {'contrast': 100}):
            self.readable(studio.generate(SOURCE, recipe))
        base = studio.generate(SOURCE, {})
        for colour in ('#000000', '#ffffff', '#ffff00', '#000080'):
            with self.subTest(colour=colour):
                self.readable(studio.with_edits(base, {role: colour for role in studio.EDITABLE}))

    def test_fixed_palette_ignores_the_wallpaper_until_updated(self):
        studio_run.change('pin', {'name': ' Night  sky '}, self.ctx)
        pinned = studio_run.resolve(SOURCE, self.ctx)
        collage._wallpaper_accents.return_value = ['#e0c020']
        self.assertEqual(studio_run.resolve(SOURCE, self.ctx), pinned)
        studio_run.change('edit', {'role': 'primary', 'color': '#FF8800'}, self.ctx)
        self.assertEqual(studio_run.resolve(SOURCE, self.ctx)['primary'], '#ff8800')
        studio_run.change('update', {}, self.ctx)
        self.assertNotIn(studio_run.resolve(SOURCE, self.ctx)['primary'], ('#ff8800', pinned['primary']))
        self.assertEqual(studio_store.load(self.ctx)['fixed'], 'Night sky')
        studio_run.change('delete', {'name': 'Night sky'}, self.ctx)
        self.assertIsNone(studio_store.load(self.ctx)['fixed'])

    def test_bad_input_never_reaches_the_theme_files(self):
        studio_run.change('pin', {'name': 'a'}, self.ctx)
        for action, argument in (('edit', {'role': 'primary', 'color': 'red; }'}), ('edit', {'role': 'error', 'color': '#000000'}),
                                 ('pin', {'name': 'a'}), ('pin', {'name': '  '}), ('use', {'name': 'zz'})):
            with self.subTest(action=action, argument=argument), self.assertRaises(ValueError):
                studio_run.change(action, argument, self.ctx)
        self.assertEqual(studio.clean({'mode': 'x', 'color': '#12345g', 'tint': float('nan')})['mode'], 'wallpaper')

    def test_saving_reloads_the_compositor_and_previewing_does_not(self):
        calls = []
        ctx = {**self.ctx, 'run': lambda argv, check=True: calls.append(argv)}
        with patch.dict('os.environ', {'HYPRLAND_INSTANCE_SIGNATURE': 'test'}), patch('builtins.print'):
            studio_run.command(['show'], lambda: None, ctx)
            self.assertEqual(calls, [])
            studio_run.command(['pin', '{"name": "a"}'], lambda: None, ctx)
        self.assertEqual(calls, [['hyprctl', 'reload']])

    def test_a_broken_file_is_neither_trusted_nor_overwritten(self):
        target = studio_store.path(self.ctx)
        target.parent.mkdir(parents=True)
        target.write_text('{broken')
        self.assertEqual(studio_run.resolve(SOURCE, self.ctx), collage.palette(SOURCE)[0])
        with self.assertRaises(ValueError):
            studio_run.change('pin', {'name': 'x'}, self.ctx)
        self.assertEqual(target.read_text(), '{broken')


if __name__ == '__main__':
    unittest.main()
