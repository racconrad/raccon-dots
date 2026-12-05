import QtQuick

// The status end of the bar: a row on top and bottom edges, a column on the sides.
Grid {
  id: root

  property string iconFont: "Eva-Icons"
  property bool musicOpen: false
  property bool compact: false
  property bool narrow: false

  columns: Theme.barVertical ? 1 : 32
  spacing: 3
  horizontalItemAlignment: Grid.AlignHCenter
  verticalItemAlignment: Grid.AlignVCenter

  Grid {
    visible: !root.narrow
    columns: root.columns
    spacing: 3
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
    BarMusic { iconFont: root.iconFont; cardOpen: root.musicOpen }
    BarTray {}
  }
  BarPrivacy { iconFont: root.iconFont }
  BarHardware { iconFont: root.iconFont; visible: !root.compact }
  BarSystem { iconFont: root.iconFont; batteryOnly: root.narrow }
  BarNet { iconFont: root.iconFont; visible: !root.compact }
  BarStatus { iconFont: root.iconFont }
  BarNight { iconFont: root.iconFont; visible: !root.compact }
  BarTouch {}
  BarNotify { iconFont: root.iconFont }
  BarClock { iconFont: root.iconFont; narrow: root.narrow }
}
