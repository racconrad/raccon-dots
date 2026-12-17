import QtQuick

// The mosaic itself: section tiles on the left, the open section on its own slab.
Item {
  id: root

  signal closeRequested
  property int section: 0
  readonly property var sections: [
    { name: "Looks", icon: 0xf056e, tone: "primary" }, { name: "Bar", icon: 0xf10a9, tone: "secondary" },
    { name: "Windows", icon: 0xf05b2, tone: "tertiary" }, { name: "Style", icon: 0xf03d8, tone: "primary" }, { name: "Colors", icon: 0xf0266, tone: "tertiary" },
    { name: "Apps", icon: 0xf003b, tone: "secondary" }, { name: "Daily", icon: 0xf00ed, tone: "primary" },
    { name: "Widgets", icon: 0xf0431, tone: "secondary" }, { name: "Music", icon: 0xf075a, tone: "tertiary" }, { name: "Tools", icon: 0xf0493, tone: "secondary" }, { name: "Plugins", icon: 0xf0431, tone: "primary" }, { name: "Canvas", icon: 0xf01d8, tone: "secondary" }, { name: "System", icon: 0xf08bb, tone: "primary" },
    { name: "More", icon: 0xf01d9, tone: "tertiary" }
  ]

  implicitWidth: 1120
  implicitHeight: 760

  Column {
    id: rail
    y: 6
    spacing: 8
    Repeater {
      model: root.sections
      MosaicTile {
        required property var modelData
        required property int index
        readonly property bool open: root.section === index
        x: open ? 12 : 0
        Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
        width: 168; height: Math.min(94, (root.height - 8 * root.sections.length) / root.sections.length)
        title: modelData.name
        icon: String.fromCodePoint(modelData.icon); iconFont: Theme.fontMono
        tone: open ? modelData.tone : "paper"
        radii: index % 2 ? [8, 28, 8, 28] : [28, 8, 28, 8]
        tilt: open ? -1.5 : 0
        onTriggered: root.section = index
      }
    }
  }

  Item {
    x: 200; width: root.width - x - 8; height: root.height - 8

    Panel { anchors.fill: parent }
    Halftone { anchors { right: parent.right; top: parent.top; margins: 12 } width: 190; height: 52; color: Theme.primary_container; spacing: 9; dot: 2 }

    Text {
      x: 22; y: 12
      text: root.sections[root.section].name.toUpperCase()
      color: Theme.on_surface
      font { family: Theme.fontDisplay; pixelSize: 36; weight: 900; italic: true }
    }
    CutButton {
      anchors { right: parent.right; top: parent.top; margins: 14 }
      width: 40; height: 36
      icon: String.fromCodePoint(0xf0156)
      Accessible.name: "Close"
      onClicked: root.closeRequested()
    }

    Flickable {
      id: scroll
      anchors { fill: parent; margins: 18; topMargin: 70 }
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      contentHeight: page.item ? page.item.implicitHeight + 8 : 0
      Loader {
        id: page
        width: scroll.width
        sourceComponent: [looks, bar, windows, style, colors, apps, daily, widgets, music, tools, plugins, canvas, system, more][root.section]
        onLoaded: {
          scroll.contentY = 0;
          if (Theme.animations) enter.restart();
        }
      }
      ParallelAnimation {
        id: enter
        NumberAnimation { target: page; property: "opacity"; from: 0; to: 1; duration: 220; easing.type: Easing.OutQuad }
        NumberAnimation { target: page; property: "x"; from: 32; to: 0; duration: 340; easing.type: Easing.OutCubic }
      }
    }
  }

  Component { id: looks; WorkshopLooks { width: page.width } }
  Component { id: bar; WorkshopBar { width: page.width } }
  Component { id: windows; WorkshopWindows { width: page.width } }
  Component { id: style; WorkshopStyle { width: page.width; onLeaving: root.closeRequested() } }
  Component { id: colors; WorkshopColors { width: page.width } }
  Component { id: apps; WorkshopApps { width: page.width } }
  Component { id: daily; WorkshopDaily { width: page.width } }
  Component { id: widgets; WorkshopWidgets { width: page.width } }
  Component { id: music; WorkshopMusic { width: page.width } }
  Component { id: tools; WorkshopTools { width: page.width } }
  Component { id: plugins; WorkshopPlugins { width: page.width } }
  Component { id: canvas; WorkshopCanvas { width: page.width } }
  Component { id: system; WorkshopSystem { width: page.width; onLeaving: root.closeRequested() } }
  Component { id: more; WorkshopMore { width: page.width; onLeaving: root.closeRequested() } }
}
