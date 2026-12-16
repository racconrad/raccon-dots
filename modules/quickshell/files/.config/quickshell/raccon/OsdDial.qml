import QtQuick

// A paper disc ringed by 20 rays, one per 5% key step. A label replaces the number for modes.
Item {
  id: root

  property string glyph
  property int percent: 0
  property bool muted: false
  property string label: ""
  property color accent: Theme.primary

  readonly property int lit: muted ? 0 : Math.round(percent / 5)
  property int previous: 0

  implicitWidth: 196; implicitHeight: 196

  function pop() { popIn.restart(); }

  // The disc leans the way the level moved, then settles.
  onPercentChanged: {
    disc.rotation = percent > previous ? 12 : -12;
    previous = percent;
    settle.restart();
  }
  NumberAnimation { id: settle; target: disc; property: "rotation"; to: 0; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 3 }
  NumberAnimation { id: popIn; target: root; property: "scale"; from: 0.55; to: 1; duration: Theme.motionSlap; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }

  Repeater {
    model: 20

    Item {
      id: spoke
      required property int index
      readonly property bool on: index < root.lit
      anchors.centerIn: parent
      rotation: index * 18

      Rectangle {
        x: -width / 2
        y: -66 - height
        width: 9
        height: spoke.on ? 26 : 9
        radius: width / 2; antialiasing: true
        color: spoke.on ? root.accent : Qt.alpha(Theme.on_surface_variant, 0.45)
        Behavior on height { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutBack; easing.overshoot: 4 } }
        Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }
      }
    }
  }

  Item {
    id: disc
    anchors.centerIn: parent
    width: 118; height: 118

    Rectangle { x: Theme.shadowOffset; y: Theme.shadowOffset; width: parent.width; height: parent.height; radius: width / 2; antialiasing: true; color: Theme.shadowColor }
    Rectangle { anchors.fill: parent; radius: width / 2; antialiasing: true; color: Theme.surface_container; border { width: 4; color: root.muted ? Theme.error : root.accent } }

    Column {
      anchors.centerIn: parent
      spacing: root.label ? 2 : -4
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.glyph
        color: root.muted ? Theme.error : root.accent
        font { family: Theme.fontMono; pixelSize: root.label ? 38 : 26 }
      }
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label || (root.muted ? "OFF" : root.percent)
        color: Theme.on_surface
        font { family: Theme.fontDisplay; pixelSize: root.label ? 22 : 40; weight: Font.Black }
      }
    }
  }
}
