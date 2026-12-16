import QtQuick

// Places the three regions along the chosen edge: workspaces first, open windows next, status last.
Item {
  id: root

  property string iconFont: "Eva-Icons"
  property bool musicOpen: false
  readonly property string edge: Theme.barPosition
  readonly property bool vertical: Theme.barVertical
  readonly property real run: vertical ? height : width
  // Laptop panels at 1366 and handhelds at 1280 drop the meters; portrait tablets also drop the extras.
  readonly property bool compact: run < (vertical ? 1000 : 1500)
  readonly property bool narrow: run < (vertical ? 760 : 1000)
  // The hard shadow sits a few pixels past each pill, so the body stops short of the window end.
  readonly property real length: run - Theme.shadowOffset - 2
  // Cross-axis centres of the two blobs, which sit at a different depth on every edge.
  readonly property real mainCentre: ({ bottom: 37, top: 24, left: 23, right: 36 })[edge]
  readonly property real endCentre: ({ bottom: 32, top: 29, left: 28, right: 31 })[edge]
  readonly property real startRun: vertical ? start.height : start.width
  readonly property real appsRun: !apps.visible ? 0 : vertical ? apps.height : apps.width
  readonly property real endRun: vertical ? status.height : status.width
  readonly property real appsAt: 14 + startRun + (narrow ? 8 : 24)
  readonly property real appsRoom: Math.max(0, run - startRun - endRun - 120)

  BarBody {
    opacity: Prefs.barOpacity
    width: root.length
    height: 64
    x: root.vertical ? 64 : 0
    transformOrigin: Item.TopLeft
    rotation: root.vertical ? 90 : 0
    turned: root.vertical
    flipped: root.edge === "top" || root.edge === "right"
    leftWing: root.startRun + 28
    appsWidth: root.appsRun > 0 ? root.appsRun + 20 : 0
    rightWidth: Prefs.option("bar_status") ? root.endRun + 28 : 0
  }

  BarWorkspaces {
    id: start
    iconFont: root.iconFont
    // A side bar is much shorter than a bottom one, so it lists fewer workspaces sooner.
    count: Prefs.option("bar_spaces") ? (Prefs.barWorkspaces || 5) : 0
    visible: Prefs.option("bar_spaces") || Prefs.option("bar_launcher")
    width: implicitWidth; height: implicitHeight
    x: root.vertical ? root.mainCentre - width / 2 : 14
    y: root.vertical ? 14 : root.mainCentre - height / 2
  }

  BarTaskbar {
    id: apps
    visible: Prefs.barApps
    iconFont: root.iconFont
    width: root.vertical ? implicitWidth : Math.min(implicitWidth, root.appsRoom)
    height: root.vertical ? Math.min(implicitHeight, root.appsRoom) : implicitHeight
    x: root.vertical ? root.mainCentre - width / 2 : root.appsAt
    y: root.vertical ? root.appsAt : root.mainCentre - height / 2
  }

  BarEnd {
    id: status
    iconFont: root.iconFont
    musicOpen: root.musicOpen
    compact: root.compact
    narrow: root.narrow
    x: root.vertical ? root.endCentre - width / 2 : root.length - 14 - width
    y: root.vertical ? root.length - 14 - height : root.endCentre - height / 2
  }
}
