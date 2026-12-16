import QtQuick
import QtQuick.Layouts

ColumnLayout {
  id: root

  required property var app
  required property int index
  property bool editing: false
  property alias launchButton: launch
  signal activated(var app)
  signal commandRequested(var args)

  spacing: 4

  // Favourite app: flat tile, the tone colour appears on hover
  Item {
    id: tileBox
    Layout.fillWidth: true
    Layout.minimumHeight: 70
    Layout.preferredHeight: 72

    PopIn { target: tileBox; mode: "fly"; delay: 200 + root.index * 50; from: 0.9; dy: 30; spin: 0 }

    Rectangle {
      id: card
      anchors.fill: parent
      antialiasing: true
      radius: 14
      color: launch.hovered ? Theme.toneAt(root.index).bg : Theme.surface_container_highest
      scale: launch.down ? 0.97 : (launch.hovered ? 1.03 : 1)
      Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }
      Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

      // Accent underline that stretches when the pointer arrives.
      Rectangle {
        antialiasing: true
        height: 4; radius: 2
        width: launch.hovered ? parent.width - 28 : 16
        anchors { bottom: parent.bottom; bottomMargin: 4; horizontalCenter: parent.horizontalCenter }
        color: Theme[["primary", "secondary", "tertiary"][root.index % 3]]
        Behavior on width { enabled: Theme.animations; NumberAnimation { duration: 280; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }
      }

      MenuButton {
        id: launch
        anchors.fill: parent
        objectName: "menuHomeTile" + root.index
        enabled: root.app.available !== false
        artwork: root.app
        glyph: ({ browser: "󰖟", files: "󰉋", terminal: "󰆍" })[root.app.value] ?? "󰀻"
        glyphSize: 34
        iconAlignment: Qt.AlignHCenter
        text: root.app.name
        hint: root.app.name + (enabled ? "" : " · Not installed")
        stacked: true
        font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.Medium }
        fill: "transparent"
        ink: launch.hovered ? Theme.toneAt(root.index).fg : Theme.on_surface
        onClicked: root.activated(root.app)
      }
    }
  }

  RowLayout {
    visible: root.editing
    Layout.fillWidth: true
    spacing: 2

    Repeater {
      model: [
        { glyph: "󰅁", hint: "Move earlier", allowed: root.app.can_move_previous, args: ["move", root.app.ref, "previous"] },
        { glyph: "󰍴", hint: "Remove from Home", allowed: true, args: ["remove", root.app.ref] },
        { glyph: "󰅂", hint: "Move later", allowed: root.app.can_move_next, args: ["move", root.app.ref, "next"] }
      ]
      MenuButton {
        required property var modelData
        Layout.fillWidth: true
        enabled: modelData.allowed === true
        glyph: modelData.glyph
        hint: modelData.hint
        glyphSize: 14
        iconAlignment: Qt.AlignHCenter
        onClicked: root.commandRequested(["favorite", ...modelData.args])
      }
    }
  }
}
