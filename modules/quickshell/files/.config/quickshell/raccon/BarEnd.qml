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
  readonly property var wanted: !Prefs.option("bar_status") ? [] : BarPieces.visibleOrder.filter(id => !(narrow && (id === "music" || id === "tray")) && !(compact && (id === "net" || id === "night" || id === "awake")))

  // A Grid places its children in child order, so rearranging means handing them over again.
  function arrange() {
    const all = Object.assign({}, pieces);
    for (let i = 0; i < own.count; i++)
      if (own.itemAt(i)) all[own.itemAt(i).piece] = own.itemAt(i);
    for (const id in all) all[id].parent = pool;
    for (const id of wanted)
      if (all[id]) all[id].parent = root;
  }
  onWantedChanged: arrange()
  Component.onCompleted: arrange()

  // A hidden piece is never created, so it costs nothing. The loader stays to keep a place in the order.
  component Piece: Loader {
    required property string piece
    active: root.wanted.includes(piece)
  }

  Item {
    id: pool
    visible: false
    Piece { id: musicPiece; piece: "music"; sourceComponent: BarMusic { iconFont: root.iconFont; cardOpen: root.musicOpen } }
    Piece { id: trayPiece; piece: "tray"; sourceComponent: BarTray {} }
    Piece { id: privacyPiece; piece: "privacy"; sourceComponent: BarPrivacy { iconFont: root.iconFont } }
    Piece { id: hardwarePiece; piece: "hardware"; sourceComponent: BarHardware { iconFont: root.iconFont } }
    Piece { id: systemPiece; piece: "system"; sourceComponent: BarSystem { iconFont: root.iconFont } }
    Piece { id: canvasPiece; piece: "canvas"; sourceComponent: BarCanvas { iconFont: root.iconFont } }
    Piece { id: awakePiece; piece: "awake"; sourceComponent: BarAwake {} }
    Piece { id: netPiece; piece: "net"; sourceComponent: BarNet { iconFont: root.iconFont } }
    Piece { id: statusPiece; piece: "status"; sourceComponent: BarStatus { iconFont: root.iconFont } }
    Piece { id: nightPiece; piece: "night"; sourceComponent: BarNight { iconFont: root.iconFont } }
    Piece { id: touchPiece; piece: "touch"; sourceComponent: BarTouch {} }
    Piece { id: notifyPiece; piece: "notify"; sourceComponent: BarNotify { iconFont: root.iconFont } }
    Piece { id: clockPiece; piece: "clock"; sourceComponent: BarClock { iconFont: root.iconFont; narrow: root.narrow } }
    Repeater {
      id: own
      model: UserWidgets.ids
      onItemAdded: Qt.callLater(root.arrange)
      Piece {
        required property string modelData
        piece: modelData
        sourceComponent: BarWidget { widgetId: modelData }
      }
    }
  }
}
