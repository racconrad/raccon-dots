import QtQuick

// The bar as one centred capsule, only as long as what it holds.
Item {
  id: root

  property string iconFont: "Eva-Icons"
  property bool musicOpen: false
  // Screen length along the bar's edge; the window itself follows the content.
  property real run: 1920
  readonly property bool vertical: Theme.barVertical

  implicitWidth: vertical ? 64 : pieces.width + 28
  implicitHeight: vertical ? pieces.height + 28 : 64

  Rectangle {
    anchors.centerIn: parent
    width: root.vertical ? 52 : root.width
    height: root.vertical ? root.height : 52
    radius: 26; antialiasing: true
    opacity: Prefs.barOpacity
    color: Theme.tone("paper").bg
    border { width: 2; color: Theme.tertiary }
  }

  Grid {
    id: pieces
    anchors.centerIn: parent
    columns: root.vertical ? 1 : 3
    spacing: 14
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    BarWorkspaces {
      iconFont: root.iconFont
      count: Prefs.option("bar_spaces") ? (Prefs.barWorkspaces || 5) : 0
      visible: Prefs.option("bar_spaces") || Prefs.option("bar_launcher")
      width: implicitWidth; height: implicitHeight
    }
    BarTaskbar {
      visible: Prefs.barApps
      iconFont: root.iconFont
      width: root.vertical ? implicitWidth : Math.min(implicitWidth, root.run * 0.3)
      height: root.vertical ? Math.min(implicitHeight, root.run * 0.3) : implicitHeight
    }
    BarEnd {
      iconFont: root.iconFont
      musicOpen: root.musicOpen
      compact: root.run < 1500
      narrow: root.run < 1000
    }
  }
}
