import QtQuick

// Desktop, lock, alert and profile settings, side by side.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2
  signal leaving

  Column {
    width: root.half; spacing: 14
    WorkshopCard {
      width: parent.width; title: "DESKTOP"
      ConfigDesktop { width: parent.width; onLeaving: root.leaving() }
    }
    WorkshopCard {
      width: parent.width; title: "LOCK SCREEN"; tone: "secondary"
      ConfigLock { width: parent.width }
    }
  }
  Column {
    width: root.half; spacing: 14
    WorkshopCard {
      width: parent.width; title: "ALERTS"; tone: "tertiary"
      ConfigAlerts { width: parent.width }
    }
    WorkshopCard {
      width: parent.width; title: "YOU"
      ConfigUser { width: parent.width }
      ConfigLinks { width: parent.width; onLeaving: root.leaving() }
    }
    WorkshopDiagnostics { width: parent.width }
  }
}
