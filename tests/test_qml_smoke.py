import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

RACCON = Path(__file__).resolve().parents[1] / 'modules/quickshell/files/.config/quickshell/raccon'

# Creates every surface reachable without a compositor, so a QML that stops loading fails here.
SHELL = '''import QtQuick
import Quickshell

ShellRoot {
  FloatingWindow {
    implicitWidth: 1600; implicitHeight: 900
    Item {
      anchors.fill: parent
      IslandContent {}
      BarContent { width: 1600; height: 64 }
      LockFace {
        anchors.fill: parent
        lock: QtObject { property string message; property string typed; property bool checking; property bool granted; property string background; signal cleared }
      }
      WorkshopBody { id: body; width: 1120; height: 760 }
    }
  }
  Timer {
    interval: 300; running: true; repeat: true
    onTriggered: {
      if (body.section < body.sections.length - 1) body.section++;
      else { console.log("SMOKE done"); Qt.quit(); }
    }
  }
}
'''
# Only QML faults: services such as PipeWire are expected to be missing here.
BROKEN = ('Failed to load', 'ERROR scene', 'TypeError', 'ReferenceError', 'Cannot assign', 'Unable to assign', 'is not a type')


@unittest.skipUnless(shutil.which('qs'), 'quickshell is not installed')
class QmlSmokeTests(unittest.TestCase):
    def test_every_surface_loads(self):
        with tempfile.TemporaryDirectory() as temp:
            config, home, runtime = (Path(temp, name) for name in ('config', 'home', 'runtime'))
            shutil.copytree(RACCON, config)
            (config / 'shell.qml').write_text(SHELL)
            (home / '.config/raccon/widgets').mkdir(parents=True)
            (home / '.config/raccon/config.json').write_text('{"user_widgets": true}')
            (home / '.config/raccon/widgets/smoke.json').write_text('{"command": "echo ok"}')
            runtime.mkdir(mode=0o700)
            # Cut off from any running session: no compositor, session bus or Hyprland socket.
            env = {key: value for key, value in os.environ.items()
                   if key not in ('WAYLAND_DISPLAY', 'DISPLAY', 'DBUS_SESSION_BUS_ADDRESS', 'HYPRLAND_INSTANCE_SIGNATURE')}
            env.update(HOME=str(home), XDG_RUNTIME_DIR=str(runtime), QT_QPA_PLATFORM='offscreen',
                       QT_QUICK_BACKEND='software', NO_COLOR='1')
            run = subprocess.run(['qs', '-p', str(config)], env=env, capture_output=True, text=True, timeout=60)
            output = run.stdout + run.stderr
            self.assertIn('SMOKE done', output)
            self.assertEqual([line for line in output.splitlines() if any(mark in line for mark in BROKEN)], [])


if __name__ == '__main__':
    unittest.main()
