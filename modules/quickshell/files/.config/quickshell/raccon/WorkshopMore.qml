import QtQuick

Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2
  signal leaving

  WorkshopCard {
    width: root.half; title: "DESKTOP"
    MenuConfigToggles { width: parent.width; barRow: false; onOpening: root.leaving() }
  }
  WorkshopCard {
    width: root.half; title: "WEATHER"; tone: "secondary"
    SysWeather { width: parent.width }
  }
}
