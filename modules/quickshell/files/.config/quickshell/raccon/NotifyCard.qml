import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications

// One notification, used both as a popup and as a history row.
Item {
  id: root

  required property var n
  property bool popup: false
  readonly property var colors: Theme.tone(n && n.urgency === NotificationUrgency.Critical ? "error" : "paper")
  // Senders may point at remote files; only local ones are ever loaded.
  readonly property string picture: {
    const source = n ? (n.image || n.appIcon || "") : "";
    if (source.startsWith("/")) return "file://" + source;
    if (source.startsWith("file:") || source.startsWith("image:")) return source;
    return source && !source.includes(":") ? Quickshell.iconPath(source, true) : "";
  }
  readonly property int repeats: n ? (Notify.repeats[n.id] ?? 1) : 1
  function plain(text) { return String(text ?? "").replace(/<[^>]*>/g, ""); }

  implicitWidth: 340
  implicitHeight: layout.implicitHeight + 24

  Panel { anchors.fill: parent; fill: root.colors.bg }

  HoverHandler { id: hover }
  Timer {
    running: root.popup && !hover.hovered
    interval: Notify.popupSeconds * 1000
    onTriggered: Notify.hide(root.n)
  }
  TapHandler {
    onTapped: {
      const action = root.n?.actions.find(a => a.identifier === "default");
      if (action) action.invoke();
      if (root.popup) Notify.hide(root.n);
    }
  }

  ColumnLayout {
    id: layout
    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
    spacing: 8

    RowLayout {
      Layout.fillWidth: true
      spacing: 10

      Image {
        visible: status === Image.Ready
        source: root.picture
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        Layout.preferredWidth: 40; Layout.preferredHeight: 40
        Layout.alignment: Qt.AlignTop
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Text {
          Layout.fillWidth: true
          text: root.plain(root.n?.summary); textFormat: Text.PlainText; elide: Text.ElideRight
          color: root.colors.fg; font { family: Theme.fontDisplay; pixelSize: 15; weight: 800 }
        }
        Text {
          Layout.fillWidth: true
          visible: text.length > 0
          text: root.plain(root.n?.body); textFormat: Text.PlainText
          wrapMode: Text.Wrap; maximumLineCount: root.popup ? 3 : 6; elide: Text.ElideRight
          color: root.colors.fg; font { family: Theme.fontDisplay; pixelSize: 13 }
        }
      }

      Sticker { visible: root.repeats > 1; text: "x" + root.repeats; tone: "secondary"; Layout.alignment: Qt.AlignTop }

      CutButton {
        Layout.alignment: Qt.AlignTop
        icon: "󰅖"
        Accessible.name: "Dismiss notification"
        onClicked: root.n?.dismiss()
      }
    }

    Flow {
      Layout.fillWidth: true
      spacing: 6
      visible: buttons.count > 0
      Repeater {
        id: buttons
        model: root.n ? root.n.actions.filter(a => a.identifier !== "default") : []
        CutButton { required property var modelData; text: modelData.text; tone: "primary"; onClicked: modelData.invoke() }
      }
    }
  }
}
