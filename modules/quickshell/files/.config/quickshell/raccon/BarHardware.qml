import QtQuick

// Live processor history and memory ring in a capsule. A click sprouts the system menu.
Paper {
  id: root

  property string iconFont: "Eva-Icons"

  width: Theme.barVertical ? 34 : content.width + 20
  height: Theme.barVertical ? content.height + 16 : 34
  implicitWidth: width
  implicitHeight: height
  fill: menu.opened ? Theme.tone("primary").bg : Theme.surface_container_highest
  shadowColor: "transparent"
  radius: Math.min(width, height) / 2
  tip: menu.opened ? "" : "Processor " + SysStats.cpu + "% · Memory " + SysStats.mem + "%"

  Grid {
    id: content
    anchors.centerIn: parent
    columns: Theme.barVertical ? 1 : 3
    spacing: Theme.barVertical ? 5 : 8
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    SysSpark {
      visible: Prefs.option("hardware_graph")
      width: Theme.barVertical ? 26 : 42
      height: 20
      count: Theme.barVertical ? 6 : 9
      values: SysStats.history
    }
    Text {
      visible: Prefs.option("hardware_percent")
      width: Theme.barVertical ? 28 : 32
      horizontalAlignment: Text.AlignHCenter
      text: SysStats.cpu + "%"
      color: SysStats.cpu >= 85 ? Theme.error : Theme.on_surface
      font { family: Theme.fontDisplay; pixelSize: Theme.barVertical ? 12 : 15; weight: Font.Black }
    }
    SysRing {
      visible: Prefs.option("hardware_memory")
      width: 24; height: 24; stroke: 4
      fraction: SysStats.mem / 100
      accent: Theme.tertiary
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: menu.opened = !menu.opened
  }

  SysMenu { id: menu; source: root }
}
