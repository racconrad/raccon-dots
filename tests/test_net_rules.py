import json
import shutil
import subprocess
import unittest
from pathlib import Path

RULES = Path(__file__).resolve().parents[1] / 'modules/quickshell/files/.config/quickshell/raccon/NetRules.js'


@unittest.skipUnless(shutil.which('node'), 'node is not installed')
class NetRulesTests(unittest.TestCase):
    def evaluate(self, expression):
        code = RULES.read_text().replace('.pragma library', '') + f'\nprocess.stdout.write(JSON.stringify({expression}))'
        return json.loads(subprocess.run(['node', '-e', code], capture_output=True, text=True, check=True).stdout)

    def test_speed_units(self):
        self.assertEqual(self.evaluate('[speed(5), speed(1500), speed(250000), speed(2500000)]'),
                         ['5B', '1.5K', '250K', '2.5M'])

    def test_default_interface_and_counters(self):
        route = 'Iface Destination Gateway Flags\\neth0 0001A8C0 00000000 0001\\nwlan0 00000000 0101A8C0 0003'
        dev = ' face |bytes\\n    lo: 1 1 0 0 0 0 0 0 2\\n wlan0: 500 1 0 0 0 0 0 0 250'
        self.assertEqual(self.evaluate(f"defaultInterface('{route}')"), 'wlan0')
        self.assertEqual(self.evaluate(f"counters('{dev}', 'wlan0')"), {'rx': 500, 'tx': 250})
        self.assertIsNone(self.evaluate(f"counters('{dev}', 'eth9')"))


if __name__ == '__main__':
    unittest.main()
