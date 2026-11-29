import importlib.machinery
import importlib.util
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT_PATH = ROOT / "modules/desktop/files/.local/bin/raccon-netspeed"

loader = importlib.machinery.SourceFileLoader("raccon_netspeed", str(SCRIPT_PATH))
spec = importlib.util.spec_from_loader("raccon_netspeed", loader)
netspeed = importlib.util.module_from_spec(spec)
loader.exec_module(netspeed)


class RacconNetSpeedTests(unittest.TestCase):
    def test_get_default_interface_parses_route(self):
        with tempfile.NamedTemporaryFile("w+", delete=True) as tmp:
            tmp.write(
                "Iface\tDestination\tGateway \tFlags\tRefCnt\tUse\tMetric\tMask\t\tMTU\tWindow\tIRTT\n"
                "eth0\t0001A8C0\t00000000\t0001\t0\t0\t100\t00FFFFFF\t0\t0\t0\n"
                "wlan0\t00000000\t0101A8C0\t0003\t0\t0\t600\t00000000\t0\t0\t0\n"
            )
            tmp.flush()
            iface = netspeed.get_default_interface(tmp.name)
            self.assertEqual(iface, "wlan0")

    def test_get_default_interface_none_when_empty(self):
        with tempfile.NamedTemporaryFile("w+", delete=True) as tmp:
            tmp.write("Iface\tDestination\tGateway \tFlags\n")
            tmp.flush()
            iface = netspeed.get_default_interface(tmp.name)
            self.assertIsNone(iface)

    def test_read_net_dev_parses_bytes(self):
        with tempfile.NamedTemporaryFile("w+", delete=True) as tmp:
            tmp.write(
                "Inter-|   Receive                                                |  Transmit\n"
                " face |bytes    packets errs drop fifo frame compressed multicast|bytes    packets errs drop fifo colls carrier compressed\n"
                "    lo: 1000   10    0    0    0     0          0         0 2000   10    0    0    0     0       0          0\n"
                " wlan0: 50000  50    0    0    0     0          0         0 25000  40    0    0    0     0       0          0\n"
            )
            tmp.flush()
            stats = netspeed.read_net_dev(tmp.name)
            self.assertIn("lo", stats)
            self.assertIn("wlan0", stats)
            self.assertEqual(stats["lo"], (1000, 2000))
            self.assertEqual(stats["wlan0"], (50000, 25000))

    def test_calculate_speed_delta(self):
        prev_state = {"iface": "wlan0", "rx": 10000, "tx": 20000, "time": 100.0}
        stats = {"wlan0": (12000, 24000)}
        down, up, iface = netspeed.calculate_speed(prev_state, stats, "wlan0", 102.0)
        self.assertEqual(down, 1000)  # (12000 - 10000) / 2
        self.assertEqual(up, 2000)    # (24000 - 20000) / 2
        self.assertEqual(iface, "wlan0")

    def test_calculate_speed_initial_or_changed_iface(self):
        stats = {"wlan0": (5000, 5000)}
        down, up, iface = netspeed.calculate_speed(None, stats, "wlan0", 100.0)
        self.assertEqual(down, 0)
        self.assertEqual(up, 0)
        self.assertEqual(iface, "wlan0")

        prev_state = {"iface": "eth0", "rx": 1000, "tx": 1000, "time": 100.0}
        down, up, iface = netspeed.calculate_speed(prev_state, stats, "wlan0", 102.0)
        self.assertEqual(down, 0)
        self.assertEqual(up, 0)
        self.assertEqual(iface, "wlan0")


if __name__ == "__main__":
    unittest.main()
