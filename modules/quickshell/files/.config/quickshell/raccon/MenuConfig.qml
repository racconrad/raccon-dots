import QtQuick
import QtQuick.Layouts
import Quickshell

// Menu preferences, stored in ~/.config/raccon/config.json through Theme.setting.
Item {
  id: root

  property var desktop: ({})
  readonly property Item initialFocusItem: avatarToggle
  readonly property string home: Quickshell.env("HOME")
  readonly property string systemAvatar: desktop.has_avatar ? (desktop.avatar ?? "") : ""
  readonly property string shownAvatar: Theme.avatarPath || systemAvatar
  readonly property string typed: path.text.trim().replace(/^~(?=\/|$)/, home)

  function url(file) { return file ? "file://" + encodeURI(file).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""; }

  implicitWidth: 302
  implicitHeight: col.implicitHeight

  Column {
    id: col
    anchors { left: parent.left; right: parent.right; top: parent.top }
    spacing: 10

    Sticker { text: "CONFIG"; tone: "tertiary" }

    // Avatar: preview, show or hide.
    RowLayout {
      width: col.width
      spacing: 10

      Item {
        Layout.preferredWidth: 56; Layout.preferredHeight: 56
        opacity: Theme.avatarShown ? 1 : 0.35
        Rectangle {
          x: 4; y: 4; width: 56; height: 56; radius: 18; color: Theme.tertiary_container; antialiasing: true
        }
        Rectangle {
          anchors.fill: parent; radius: 18; antialiasing: true; color: Theme.surface_container_highest
          Image {
            id: preview
            anchors.fill: parent; anchors.margins: 2
            source: root.url(root.shownAvatar)
            sourceSize: Qt.size(112, 112)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }
          Text {
            anchors.centerIn: parent
            visible: preview.status !== Image.Ready
            text: (root.desktop.user ?? "?").charAt(0).toUpperCase()
            color: Theme.on_surface; font.family: Theme.fontDisplay; font.pixelSize: 26; font.weight: 800
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Text { text: "Avatar"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 16; weight: 800 } }
        Text {
          Layout.fillWidth: true
          text: Theme.avatarPath ? "Custom image" : (root.systemAvatar ? "System image" : "No image set")
          color: Theme.on_surface_variant; elide: Text.ElideRight
          font { family: Theme.fontTag; pixelSize: 12 }
        }
      }

      SessionTile {
        id: avatarToggle
        Layout.preferredWidth: 46; Layout.preferredHeight: 46
        iconOnly: true; shape: 1
        icon: Theme.avatarShown ? "󰈈" : "󰈉"
        title: Theme.avatarShown ? "Hide avatar" : "Show avatar"
        tone: Theme.avatarShown ? "primary" : "paper"
        onTriggered: Theme.setting("avatar_shown", !Theme.avatarShown)
      }
    }

    // Music pill in the bar: show or hide.
    RowLayout {
      width: col.width
      spacing: 10

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Text { text: "Music indicator"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 16; weight: 800 } }
        Text {
          text: Theme.musicShown ? "Shown in the bar" : "Hidden from the bar"
          color: Theme.on_surface_variant
          font { family: Theme.fontTag; pixelSize: 12 }
        }
      }

      SessionTile {
        Layout.preferredWidth: 46; Layout.preferredHeight: 46
        iconOnly: true; shape: 1
        icon: Theme.musicShown ? "󰝚" : "󰝛"
        title: Theme.musicShown ? "Hide music indicator" : "Show music indicator"
        tone: Theme.musicShown ? "primary" : "paper"
        onTriggered: Theme.setting("music_shown", !Theme.musicShown)
      }
    }

    // Parallax dots behind the windows, following the canvas camera.
    RowLayout {
      width: col.width
      spacing: 10

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Text { text: "Canvas dots"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 16; weight: 800 } }
        Text {
          text: Theme.canvasDots ? "Dots follow the camera" : "Off"
          color: Theme.on_surface_variant
          font { family: Theme.fontTag; pixelSize: 12 }
        }
      }

      SessionTile {
        Layout.preferredWidth: 46; Layout.preferredHeight: 46
        iconOnly: true; shape: 1
        icon: "󰇘"
        title: Theme.canvasDots ? "Hide canvas dots" : "Show canvas dots"
        tone: Theme.canvasDots ? "primary" : "paper"
        onTriggered: Theme.setting("canvas_dots", !Theme.canvasDots)
      }
    }

    // Avatar image path; only a readable image can be applied.
    RowLayout {
      width: col.width
      spacing: 6

      Rectangle {
        Layout.fillWidth: true; Layout.preferredHeight: 34
        radius: 17; antialiasing: true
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
            text: "Image path, e.g. ~/Pictures/me.png"
            color: Theme.on_surface_variant; font: path.font
          }
          onAccepted: if (probe.status === Image.Ready) Theme.setting("avatar_path", root.typed)
        }
      }

      Image { id: probe; visible: false; asynchronous: true; sourceSize: Qt.size(8, 8); source: root.typed ? root.url(root.typed) : "" }

      MenuButton {
        enabled: probe.status === Image.Ready
        glyph: "󰄬"; hint: probe.status === Image.Error ? "Not a readable image" : "Use this image"
        onClicked: { Theme.setting("avatar_path", root.typed); path.text = ""; }
      }
      MenuButton {
        enabled: Theme.avatarPath.length > 0
        glyph: "󰑓"; hint: "Back to the system avatar"
        onClicked: Theme.setting("avatar_path", "")
      }
    }
  }
}
