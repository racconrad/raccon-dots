import QtQuick
import QtQuick.Layouts
import Quickshell

Column {
  id: root
  spacing: 6

  property var desktop: ({})
  readonly property string home: Quickshell.env("HOME")
  readonly property string systemAvatar: desktop.has_avatar ? (desktop.avatar ?? "") : ""
  readonly property string typed: path.text.trim().replace(/^~(?=\/|$)/, home)

  function url(file) { return file ? "file://" + encodeURI(file).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""; }

  function glyph(codepoint) { return String.fromCodePoint(codepoint); }

  ConfigRow {
    width: root.width; label: "Avatar"; on: Theme.avatarShown
    state_: Theme.avatarPath ? "Custom image" : (root.systemAvatar ? "System image" : "No image set")
    icon: root.glyph(Theme.avatarShown ? 0xf0208 : 0xf0209)
    onTriggered: Theme.setting("avatar_shown", !Theme.avatarShown)
    ConfigSwitch { on: Theme.avatarShown }
  }

  // Only a readable image can be applied.
  RowLayout {
    width: root.width
    spacing: 6

    Rectangle {
      Layout.fillWidth: true; Layout.preferredHeight: 36
      radius: 18; antialiasing: true
      color: path.activeFocus ? Theme.tone("primary").bg : Theme.surface_container_highest

      TextInput {
        id: path
        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true; selectByMouse: true
        color: Theme.on_surface
        font { family: Theme.fontDisplay; pixelSize: 14; weight: Font.DemiBold }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: !path.text.length && !path.activeFocus
          text: "Avatar image, e.g. ~/Pictures/me.png"
          color: Theme.on_surface_variant; font: path.font
        }
        onAccepted: if (probe.status === Image.Ready) Theme.setting("avatar_path", root.typed)
      }
    }

    Image { id: probe; visible: false; asynchronous: true; sourceSize: Qt.size(8, 8); source: root.typed ? root.url(root.typed) : "" }

    MenuButton {
      enabled: probe.status === Image.Ready
      glyph: root.glyph(0xf012c); hint: probe.status === Image.Error ? "Not a readable image" : "Use this image"
      onClicked: { Theme.setting("avatar_path", root.typed); path.text = ""; }
    }
    MenuButton {
      enabled: Theme.avatarPath.length > 0
      glyph: root.glyph(0xf0450); hint: "Back to the system avatar"
      onClicked: Theme.setting("avatar_path", "")
    }
  }
}
