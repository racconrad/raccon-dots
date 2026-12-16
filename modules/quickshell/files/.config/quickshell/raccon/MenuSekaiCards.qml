import QtQuick
import QtQuick.Layouts

// Home mosaic in the bar style: flat rounded tiles, one filled primary tile as the anchor, accent only on hover.
GridLayout {
  id: root

  columns: 4
  columnSpacing: 8
  rowSpacing: 8

  signal browseRequested()
  signal pageRequested(int page)

  // loud: filled with the primary container; big: large type. The right half packs a 2x2 block.
  readonly property var tiles: [
    { page: 1, label: "APPS",      glyph: "\ueaef", accent: "primary",   cols: 2, rows: 2, loud: true, big: true },
    { page: 4, label: "AUDIO",     glyph: "\uebe6", accent: "secondary", cols: 1, rows: 1 },
    { page: 5, label: "WI-FI",     glyph: "\uebea", accent: "tertiary",  cols: 1, rows: 1 },
    { page: 6, label: "BLUETOOTH", glyph: "\uea48", accent: "primary",   cols: 1, rows: 1 },
    { page: 7, label: "CALENDAR",  glyph: "\uea58", accent: "secondary", cols: 1, rows: 1 }
  ]

  Repeater {
    model: root.tiles

    Item {
      id: tile
      required property var modelData
      required property int index

      Layout.columnSpan: modelData.cols
      Layout.rowSpan: modelData.rows
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.preferredHeight: 58 * modelData.rows + 8 * (modelData.rows - 1)
      Layout.preferredWidth: 100 * modelData.cols

      readonly property color accent: Theme[modelData.accent]
      readonly property bool hovered: area.containsMouse && !area.pressed
      readonly property bool filled: modelData.loud === true || hovered
      readonly property bool big: modelData.big === true
      readonly property var tone: Theme.tone(modelData.accent)
      readonly property color ink: filled ? tone.fg : Theme.on_surface

      PopIn { target: tile; mode: "elastic"; delay: 40 + tile.index * 60; from: 0.8 }

      Rectangle {
        id: face
        anchors.fill: parent
        antialiasing: true
        radius: 14
        color: tile.filled ? tile.tone.bg : Theme.surface_container_highest
        scale: area.pressed ? 0.97 : (tile.hovered ? 1.03 : 1)
        Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }
        Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

        // Accent chip: every tile keeps its own colour even at rest.
        Rectangle {
          id: chip
          antialiasing: true
          width: tile.big ? 54 : 36; height: width; radius: width / 2
          anchors { left: parent.left; leftMargin: 12; top: parent.top; topMargin: 9 }
          color: tile.filled ? Qt.alpha(tile.tone.fg, 0.2) : tile.tone.bg
          Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }

          Text {
            id: glyph
            anchors.centerIn: parent
            text: tile.modelData.glyph; color: tile.tone.fg
            font.family: Theme.iconFont; font.pixelSize: tile.big ? 30 : 21

            // A quick wiggle when the pointer arrives.
            SequentialAnimation on rotation {
              id: wiggle
              running: tile.hovered
              NumberAnimation { to: -8; duration: 90; easing.type: Easing.OutQuad }
              NumberAnimation { to: 6; duration: 120; easing.type: Easing.InOutQuad }
              NumberAnimation { to: -3; duration: 110; easing.type: Easing.InOutQuad }
              NumberAnimation { to: 0; duration: 140; easing.type: Easing.OutBack }
            }
          }
        }

        Text {
          anchors {
            left: parent.left; leftMargin: 14
            bottom: parent.bottom; bottomMargin: tile.big ? 12 : 7
          }
          text: tile.modelData.label; color: tile.ink
          font.family: Theme.fontDisplay; font.weight: 800; font.pixelSize: tile.big ? 22 : 13
          font.letterSpacing: 0.6
        }
      }

      MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (tile.modelData.page === 1) root.browseRequested();
          else root.pageRequested(tile.modelData.page);
        }
      }
    }
  }
}
