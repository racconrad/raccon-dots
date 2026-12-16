"""Setup actions that compile the Rust binaries."""
import sys
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
import install_selection
import install_setup


class RustSetupTests(unittest.TestCase):
    def packages(self, cargo):
        fake = SimpleNamespace(shutil=SimpleNamespace(which=lambda name: cargo))
        return install_selection.packages_for(['desktop'], setup=['raccon'], ctx=fake)

    def test_rust_is_only_requested_without_cargo(self):
        self.assertIn('rust', self.packages(None))
        self.assertNotIn('rust', self.packages('/usr/bin/cargo'))
        self.assertNotIn('cargo', self.packages(None))

    def test_builds_need_cargo_when_packages_are_off(self):
        with patch('shutil.which', lambda name: None):
            with self.assertRaisesRegex(ValueError, 'cargo'):
                install_setup.setup_preflight({'setup': ['raccon'], 'packages': False}, Path('/nowhere'))


if __name__ == '__main__':
    unittest.main()
