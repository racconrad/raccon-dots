import sys
from pathlib import Path
import unittest
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'modules/power/files/.local/lib'))
from desktop_power import controller, storage

class IdlePowerTests(unittest.TestCase):
    def test_only_unchanged_healthy_ac_uses_long_interval(self):
        with patch.object(storage,'CONFIG',ROOT/'modules/power/files/.config/desktop-power'):
            config=storage.load_config()
        base={'battery':{'plugged':True,'percent':80,'batteries':1},'errors':{},'mode':'balanced','source':'auto'}
        self.assertEqual(controller.poll_interval(config,base,base),15)
        self.assertEqual(controller.poll_interval(config,base,{}),5)
        for battery in ({'plugged':False,'percent':80},{'plugged':None,'percent':80},{'plugged':True,'percent':79}):
            self.assertEqual(controller.poll_interval(config,dict(base,battery=battery),base),5)
        self.assertEqual(controller.poll_interval(config,dict(base,errors={'cpu':'failed'}),base),5)

    def test_coverage_is_not_a_desktop_profile_transition(self):
        with patch.object(storage,'CONFIG',ROOT/'modules/power/files/.config/desktop-power'):
            config=storage.load_config()
        status=controller.build_status(config,{'plugged':True,'percent':80},{},{'mode':'complete'})
        before=controller.fingerprint(config,status)
        status['policy']['animation_factor']=0
        self.assertEqual(controller.fingerprint(config,status),before)
