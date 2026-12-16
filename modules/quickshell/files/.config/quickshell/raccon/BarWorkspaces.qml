import QtQuick
import Quickshell
import Quickshell.Hyprland

Item {
  id: root
  property string iconFont: "Eva-Icons"
  property int count: 9

  readonly property int currentWs: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

  implicitWidth: Theme.barVertical ? 38 : wsRow.implicitWidth + 4
  implicitHeight: Theme.barVertical ? wsRow.implicitHeight + 4 : 38

  WheelHandler {
    onWheel: (event) => Hyprland.dispatch("hl.dsp.focus({ workspace = '" + (event.angleDelta.y > 0 ? "e-1" : "e+1") + "' })")
  }

  // One capsule holds the workspaces; the launcher stays outside it.
  Rectangle {
    readonly property real skip: Prefs.option("bar_launcher") ? launcherBtn.width + wsRow.spacing : 0
    x: Theme.barVertical ? 2 : skip
    y: Theme.barVertical ? skip : 2
    width: Theme.barVertical ? 34 : wsRow.width - x + 4
    height: Theme.barVertical ? wsRow.height - y + 4 : 34
    radius: 17
    color: Theme.surface_container_highest
  }

  Grid {
    id: wsRow
    columns: Theme.barVertical ? 1 : 32
    spacing: 5
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
    x: Theme.barVertical ? (root.width - width) / 2 : 0
    y: Theme.barVertical ? 0 : (root.height - height) / 2

    CutButton {
      id: launcherBtn
      visible: Prefs.option("bar_launcher")
      width: 34
      height: 34
      icon: "\ueb31"
      iconFont: root.iconFont
      tone: "primary"
      radius: 17
      shadowColor: "transparent"
      outline: "transparent"
      onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/desktop-menu"])
    }

    Repeater {
      model: root.count
      delegate: Item {
        id: wsItem
        required property int index
        readonly property int wsId: index + 1 + Math.max(0, Math.min(root.currentWs, 9) - root.count)
        readonly property bool active: root.currentWs === wsId
        readonly property bool hasWindows: {
          const wsList = (Hyprland.workspaces && Hyprland.workspaces.values) ? Hyprland.workspaces.values : [];
          const ws = wsList.find(w => w && w.id === wsId);
          return Boolean(ws && ws.toplevels && ws.toplevels.values && ws.toplevels.values.length > 0);
        }
        readonly property var colors: active ? Theme.tone("primary") : Theme.tone("paper")

        width: Theme.barVertical || active ? 34 : 28
        height: !Theme.barVertical || active ? 34 : 28

        onActiveChanged: {
          if (active && Theme.animations) {
            stampAnim.restart();
            wsBurst.fire(width / 2, height / 2);
          }
        }

        SequentialAnimation {
          id: stampAnim
          PropertyAction { target: wsItem; property: "scale"; value: 1.15 }
          NumberAnimation { target: wsItem; property: "scale"; to: 1.0; duration: Theme.motionBase; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
        }

        Burst {
          id: wsBurst
          color: colors.fg
          count: 8
          z: 20
        }

        Paper {
          id: wsPaper
          width: parent.width
          height: parent.height
          implicitWidth: width
          implicitHeight: height
          fill: active ? Theme.primary : colors.bg
          ink: Theme.ink
          shadowColor: "transparent"
          border: 0
          shadowOffset: 4
          radius: Math.min(width, height) / 2
          bare: !active
          lifted: active || wsHover.containsMouse
          tilt: 0

          Behavior on tilt { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutQuad } }
          Behavior on width { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }

          Text {
            anchors.centerIn: parent
            text: String(wsId)
            font.family: Theme.fontDisplay
            font.pixelSize: active ? 15 : 12
            font.bold: true
            color: active ? Theme.surface : Theme.on_surface
          }

          Spark {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 2
            size: 10
            color: Theme.tone("secondary").fg
            visible: hasWindows && !active
            spin: 0
          }

          MouseArea {
            id: wsHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsId + " })")
          }
        }
      }
    }
  }
}
