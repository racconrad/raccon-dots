import QtQuick

// A live miniature screen: the bar sits on its real edge with the visible pieces in order.
Item {
  id: root
  readonly property bool vertical: Theme.barVertical
  readonly property string edge: Theme.barPosition
  readonly property real inset: 6 + Prefs.barGap / 2

  implicitHeight: 128
  enabled: false
  Accessible.ignored: true

  Rectangle {
    anchors.fill: parent
    radius: 12; antialiasing: true
    color: Theme.surface_container_highest
    border { width: 2; color: Theme.outline_variant }
  }

  Rectangle {
    id: bar
    readonly property real pad: 8
    width: root.vertical ? 30 : Math.min(root.width - 24, grid.width + 2 * pad)
    height: root.vertical ? Math.min(root.height - 24, grid.height + 2 * pad) : 30
    x: root.edge === "left" ? root.inset : root.edge === "right" ? root.width - width - root.inset : (root.width - width) / 2
    y: root.edge === "top" ? root.inset : root.edge === "bottom" ? root.height - height - root.inset : (root.height - height) / 2
    radius: 14; antialiasing: true
    color: Qt.alpha(Theme.tone("paper").bg, 0.3 + 0.7 * Prefs.barOpacity)
    border { width: 2; color: Theme.tertiary }
    clip: true
    Behavior on x { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }
    Behavior on y { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }

    Grid {
      id: grid
      anchors.centerIn: parent
      spacing: 8
      // A Grid wraps at four columns unless told otherwise.
      columns: root.vertical ? 1 : 32
      Repeater {
        model: Prefs.option("bar_status") ? BarPieces.visibleOrder : []
        Text {
          required property string modelData
          text: BarPieces.glyph(modelData)
          color: Theme.on_surface
          font { family: Theme.fontMono; pixelSize: 16 }
        }
      }
    }
  }
}
