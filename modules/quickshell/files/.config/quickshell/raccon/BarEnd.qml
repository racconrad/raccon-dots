import QtQuick

// The status end of the bar: a row on top and bottom edges, a column on the sides.
Grid {
  id: root

  property string iconFont: "Eva-Icons"
  property bool musicOpen: false
  property bool compact: false
  property bool narrow: false

  columns: Theme.barVertical ? 1 : 32
  spacing: 2
  horizontalItemAlignment: Grid.AlignHCenter
  verticalItemAlignment: Grid.AlignVCenter

  readonly property var pieces: ({
    music: musicPiece, tray: trayPiece, privacy: privacyPiece, hardware: hardwarePiece, system: systemPiece,
    net: netPiece, status: statusPiece, canvas: canvasPiece, awake: awakePiece, night: nightPiece, touch: touchPiece, notify: notifyPiece, clock: clockPiece
  })
  // Meters drop out on small screens. Hiding is decided here, never by a piece's own visible flag: a flag that flips while the piece waits in the pool left it blank once placed.
  readonly property var wanted: BarPieces.visibleOrder.filter(id => !(narrow && (id === "music" || id === "tray")) && !(compact && (id === "net" || id === "night" || id === "awake")))

  // A Grid places its children in child order, so rearranging means handing them over again.
  function arrange() {
    for (const id in pieces) pieces[id].parent = pool;
    for (const id of wanted) pieces[id].parent = root;
  }
  onWantedChanged: arrange()
  Component.onCompleted: arrange()

  // Pieces the user hid wait here, out of sight.
  Item {
    id: pool
    visible: false
    BarMusic { id: musicPiece; iconFont: root.iconFont; cardOpen: root.musicOpen }
    BarTray { id: trayPiece }
    BarPrivacy { id: privacyPiece; iconFont: root.iconFont }
    BarHardware { id: hardwarePiece; iconFont: root.iconFont }
    BarSystem { id: systemPiece; iconFont: root.iconFont }
    BarCanvas { id: canvasPiece; iconFont: root.iconFont }
    BarAwake { id: awakePiece }
    BarNet { id: netPiece; iconFont: root.iconFont }
    BarStatus { id: statusPiece; iconFont: root.iconFont }
    BarNight { id: nightPiece; iconFont: root.iconFont }
    BarTouch { id: touchPiece }
    BarNotify { id: notifyPiece; iconFont: root.iconFont }
    BarClock { id: clockPiece; iconFont: root.iconFont; narrow: root.narrow }
  }
}
