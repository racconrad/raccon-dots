import QtQuick

// One row per bar piece. Rows are never rebuilt: they slide to their place and keep focus.
Item {
  id: root

  readonly property int step: 36
  implicitHeight: BarPieces.defaults.length * step

  Repeater {
    model: BarPieces.defaults
    Item {
      id: row
      required property string modelData
      readonly property int slot: BarPieces.order.indexOf(modelData)
      readonly property bool shown: !BarPieces.hidden.includes(modelData)
      property real dragged: 0

      width: root.width; height: root.step
      y: slot * root.step
      z: drag.active ? 1 : 0
      Behavior on y { NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic } }
      transform: Translate { y: drag.active ? row.dragged : 0 }

      Keys.onPressed: event => {
        if (!(event.modifiers & Qt.ShiftModifier)) return;
        if (event.key !== Qt.Key_Up && event.key !== Qt.Key_Down) return;
        BarPieces.move(row.modelData, row.slot + (event.key === Qt.Key_Up ? -1 : 1));
        event.accepted = true;
      }

      Rectangle {
        anchors { fill: parent; bottomMargin: 4 }
        antialiasing: true
        topLeftRadius: 14; bottomRightRadius: 14; topRightRadius: 5; bottomLeftRadius: 5
        color: drag.active ? Theme.tone("primary").bg : Theme.surface_container_highest

        Item {
          anchors { fill: parent; rightMargin: controls.width + 8 }
          opacity: row.shown ? 1 : 0.45
          Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: BarPieces.glyph(row.modelData); color: drag.active ? Theme.tone("primary").fg : Theme.on_surface; font { family: Theme.fontMono; pixelSize: 15 } }
          Text { x: 40; anchors.verticalCenter: parent.verticalCenter; text: BarPieces.catalog[row.modelData].label; color: drag.active ? Theme.tone("primary").fg : Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
          HoverHandler { cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor }
          DragHandler {
            id: drag
            target: null
            xAxis.enabled: false
            onActiveTranslationChanged: if (active) row.dragged = activeTranslation.y
            onActiveChanged: {
              if (active) { row.dragged = 0; return; }
              BarPieces.move(row.modelData, row.slot + Math.round(row.dragged / root.step));
            }
          }
        }

        Row {
          id: controls
          anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
          spacing: 4
          CutButton { width: 32; height: 28; icon: String.fromCodePoint(0xf0143); enabled: row.slot > 0; Accessible.name: "Move up"; onClicked: BarPieces.move(row.modelData, row.slot - 1) }
          CutButton { width: 32; height: 28; icon: String.fromCodePoint(0xf0140); enabled: row.slot < BarPieces.defaults.length - 1; Accessible.name: "Move down"; onClicked: BarPieces.move(row.modelData, row.slot + 1) }
          CutButton { width: 32; height: 28; icon: String.fromCodePoint(row.shown ? 0xf0208 : 0xf0209); active: row.shown; Accessible.name: row.shown ? "Hide" : "Show"; onClicked: BarPieces.toggle(row.modelData) }
        }
      }
    }
  }
}
