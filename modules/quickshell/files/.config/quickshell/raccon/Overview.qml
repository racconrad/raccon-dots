import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Window overview: one window of the mosaic per workspace, each listing its apps. Click an app to focus it.
PanelWindow {
  id: root
  signal closeRequested

  property var workspaces: []
  property int activeId: 0
  property bool closing: false
  readonly property var shapes: [[44, 12, 12, 12], [12, 40, 12, 40], [12, 12, 44, 12], [40, 12, 40, 12]]

  function dismiss() { if (!closing) { closing = true; closeTimer.start(); } }
  function dispatch(lua) { Quickshell.execDetached(["hyprctl", "dispatch", lua]); dismiss(); }
  function group(text) {
    const byId = {};
    for (const c of JSON.parse(text)) {
      const id = c.workspace.id;
      if (id < 1) continue;
      (byId[id] = byId[id] ?? []).push({ address: c.address, cls: c.class, title: c.title });
    }
    return Object.keys(byId).map(Number).sort((a, b) => a - b).map(id => ({ id, windows: byId[id] }));
  }

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-overview"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Timer { id: closeTimer; interval: 320; onTriggered: root.closeRequested() }
  Shortcut { sequence: "Escape"; onActivated: root.dismiss() }

  Process {
    running: true
    command: ["hyprctl", "-j", "clients"]
    stdout: StdioCollector { onStreamFinished: { try { root.workspaces = root.group(text); } catch (e) { root.workspaces = []; } } }
  }
  Process {
    running: true
    command: ["hyprctl", "-j", "activeworkspace"]
    stdout: StdioCollector { onStreamFinished: { try { root.activeId = JSON.parse(text).id; } catch (e) {} } }
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

  Flow {
    anchors.centerIn: parent
    width: Math.min(parent.width * 0.8, 1100)
    spacing: 24
    opacity: root.closing ? 0 : 1
    scale: root.closing ? 1.08 : 1
    Behavior on opacity { NumberAnimation { duration: 260 } }
    Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.InBack } }

    Repeater {
      model: root.workspaces

      Item {
        id: ws
        required property var modelData
        required property int index
        readonly property bool current: modelData.id === root.activeId
        readonly property var tone: Theme.tone(current ? "primary" : ["secondary", "tertiary", "paper"][index % 3])
        readonly property var radii: root.shapes[index % root.shapes.length]
        width: 250 + 40 * (index % 3)
        height: 74 + 38 * modelData.windows.length
        rotation: [-1.5, 1.2, -0.8, 1.6][index % 4]
        PopIn { target: ws; mode: "fly"; delay: index * 70; from: 0.8; dx: [-160, 160, -160, 160][index % 4]; dy: [-100, -100, 100, 100][index % 4]; spin: [-8, 8, 6, -6][index % 4] }

        Item {
          anchors.fill: parent
          scale: area.pressed ? 0.97 : (area.containsMouse ? 1.03 : 1)
          Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

          Rectangle {
            x: 6; y: 6; width: parent.width; height: parent.height; antialiasing: true; color: ws.tone.shadow
            topLeftRadius: ws.radii[0]; topRightRadius: ws.radii[1]; bottomRightRadius: ws.radii[2]; bottomLeftRadius: ws.radii[3]
          }
          Rectangle {
            anchors.fill: parent; antialiasing: true; color: ws.tone.bg
            topLeftRadius: ws.radii[0]; topRightRadius: ws.radii[1]; bottomRightRadius: ws.radii[2]; bottomLeftRadius: ws.radii[3]

            Text {
              x: 18; y: 8; text: ws.modelData.id; color: ws.tone.fg
              font { family: Theme.fontDisplay; pixelSize: 40; weight: 800 }
            }
            Text {
              anchors { right: parent.right; rightMargin: 18; top: parent.top; topMargin: 18 }
              visible: ws.current; text: "NOW"; color: ws.tone.fg; opacity: 0.8
              font { family: Theme.fontDisplay; pixelSize: 13; weight: 800; letterSpacing: 1 }
            }

            Column {
              anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14; topMargin: 62 }
              spacing: 6
              Repeater {
                model: ws.modelData.windows
                Rectangle {
                  id: chip
                  required property var modelData
                  width: parent.width; height: 32; radius: 16; antialiasing: true
                  color: chipArea.containsMouse ? Qt.alpha(ws.tone.fg, 0.32) : Qt.alpha(ws.tone.fg, 0.14)
                  Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                  Image {
                    id: appIcon
                    x: 8; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20
                    source: Quickshell.iconPath(chip.modelData.cls.toLowerCase(), true)
                    sourceSize: Qt.size(40, 40); asynchronous: true
                  }
                  Text {
                    visible: appIcon.status !== Image.Ready
                    x: 8; width: 20; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignHCenter
                    text: chip.modelData.cls.charAt(0).toUpperCase(); color: ws.tone.fg
                    font { family: Theme.fontDisplay; pixelSize: 15; weight: 800 }
                  }
                  Text {
                    anchors { left: parent.left; leftMargin: 36; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: chip.modelData.title || chip.modelData.cls; elide: Text.ElideRight; color: ws.tone.fg
                    font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.DemiBold }
                  }
                  MouseArea {
                    id: chipArea
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: root.dispatch('hl.dsp.focus({ window = "address:' + chip.modelData.address + '" })')
                  }
                }
              }
            }
          }

          MouseArea {
            id: area
            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; z: -1
            onClicked: root.dispatch('hl.dsp.focus({ workspace = ' + ws.modelData.id + ' })')
          }
        }
      }
    }
  }

  Sticker { x: parent.width * 0.1; y: 40; text: "OVERVIEW"; tone: "paper"; tilt: -3 }
}
