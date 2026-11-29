import QtQuick
import QtQuick.Controls as Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
  id: root
  signal closeRequested

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-emoji"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  property bool closing: false
  function dismiss() {
    if (closing) return;
    closing = true;
    closeTimer.start();
  }
  Timer { id: closeTimer; interval: 260; onTriggered: root.closeRequested() }

  readonly property string home: Quickshell.env("HOME")
  readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/raccon"
  readonly property string recentPath: stateDir + "/emoji-recent.json"
  readonly property string dataPath: Qt.resolvedUrl("emoji.json").toString().replace(/^file:\/\//, "")

  property var allItems: []
  property var recentItems: []
  property string currentCategory: "recent"
  property string searchQuery: ""

  readonly property var categories: [
    { id: "recent", name: "Recent", icon: "\uea76" },
    { id: "smileys", name: "Smileys", icon: "\uebab" },
    { id: "people", name: "People", icon: "\ueb4d" },
    { id: "animals", name: "Animals", icon: "\ueaf7" },
    { id: "food", name: "Food", icon: "\ueb9c" },
    { id: "activities", name: "Activities", icon: "\uea01" },
    { id: "travel", name: "Travel", icon: "\uea5c" },
    { id: "objects", name: "Objects", icon: "\ueaa4" },
    { id: "symbols", name: "Symbols", icon: "\ueaf2" }
  ]

  readonly property var frequentChars: ({
    "😀": true, "😂": true, "🤣": true, "😍": true, "🥰": true, "😊": true,
    "😭": true, "🥺": true, "😎": true, "🥳": true, "👍": true, "🙏": true,
    "👏": true, "✌️": true, "💪": true, "❤️": true, "🔥": true, "✨": true,
    "⭐": true, "💯": true, "🎉": true, "🚀": true, "👀": true, "💡": true,
    "✅": true, "🍕": true, "☕": true, "🐱": true, "🐶": true, "⚡": true
  })

  readonly property var filteredItems: {
    const q = searchQuery.trim().toLowerCase();
    if (q.length > 0) {
      return allItems.filter(item => item.name.toLowerCase().includes(q) || item.char === q);
    }
    if (currentCategory === "recent") {
      return recentItems;
    }
    return allItems.filter(item => item.category === currentCategory);
  }

  function pickEmoji(item, shiftKey) {
    Quickshell.execDetached(["wl-copy", item.char]);
    let nextRecent = [item].concat(recentItems.filter(x => x.char !== item.char));
    if (nextRecent.length > 16) nextRecent = nextRecent.slice(0, 16);
    recentItems = nextRecent;
    recentFile.setText(JSON.stringify(nextRecent, null, 2) + "\n");
    if (!shiftKey) root.dismiss();
  }

  FileView {
    id: dataFile
    path: root.dataPath
    onLoaded: {
      try { root.allItems = JSON.parse(text()); } catch (_) { root.allItems = []; }
    }
    onLoadFailed: root.allItems = []
  }

  FileView {
    id: recentFile
    path: root.recentPath
    atomicWrites: true
    onLoaded: {
      try {
        const parsed = JSON.parse(text());
        root.recentItems = Array.isArray(parsed) ? parsed.slice(0, 16) : [];
      } catch (_) {
        root.recentItems = [];
      }
    }
    onLoadFailed: root.recentItems = []
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

  Shortcut { sequence: "Escape"; onActivated: root.dismiss() }
  Shortcut { sequence: "Ctrl+W"; onActivated: root.dismiss() }

  Item {
    id: container
    anchors.centerIn: parent
    width: 660; height: 580
    scale: Math.min(1.15, Math.min(root.width * 0.9 / 660, root.height * 0.85 / 580))
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 220 } }
    PopIn { target: container; delay: 40; from: 0.8 }

    Rectangle {
      x: 8; y: 8; width: parent.width; height: parent.height
      radius: 20
      color: Theme.tone("primary").shadow
    }

    Rectangle {
      id: cardBody
      anchors.fill: parent
      radius: 20
      color: Theme.surface
      border.width: 1
      border.color: Theme.surface_container_highest
      clip: true

      MouseArea { anchors.fill: parent }

      Column {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        MenuSearch {
          id: searchBox
          width: parent.width
          placeholder: "Search emoji & symbols…"
          onEdited: val => { root.searchQuery = val; }
          Component.onCompleted: searchBox.field.forceActiveFocus()
        }

        Item {
          width: parent.width
          height: 38

          Flickable {
            id: chipFlick
            anchors.fill: parent
            contentWidth: chipRow.width
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.HorizontalFlick

            Row {
              id: chipRow
              spacing: 8

              Repeater {
                model: root.categories

                Rectangle {
                  id: chip
                  required property var modelData
                  required property int index
                  readonly property bool active: root.searchQuery.trim().length === 0 && root.currentCategory === modelData.id
                  readonly property bool hov: chipArea.containsMouse
                  readonly property var toneColors: Theme.tone(active ? "primary" : "secondary")
                  height: 34
                  width: chipInnerRow.implicitWidth + 24
                  radius: 17
                  color: active ? toneColors.bg : (hov ? Theme.surface_container_highest : Theme.surface_container_high)
                  border.width: active ? 2 : 0
                  border.color: Theme.primary
                  scale: chipArea.pressed ? 0.94 : (hov ? 1.04 : 1)
                  transformOrigin: Item.Center
                  Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                  Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                  Row {
                    id: chipInnerRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                      anchors.verticalCenter: parent.verticalCenter
                      text: chip.modelData.icon
                      font.family: Theme.iconFont
                      font.pixelSize: 15
                      color: chip.active ? chip.toneColors.fg : Theme.on_surface_variant
                    }
                    Text {
                      anchors.verticalCenter: parent.verticalCenter
                      text: chip.modelData.name
                      font.family: Theme.fontDisplay
                      font.pixelSize: 12
                      font.weight: chip.active ? Font.Bold : Font.Medium
                      color: chip.active ? chip.toneColors.fg : Theme.on_surface
                    }
                  }

                  MouseArea {
                    id: chipArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                      root.currentCategory = chip.modelData.id;
                      if (root.searchQuery.length > 0) {
                        searchBox.text = "";
                        root.searchQuery = "";
                      }
                    }
                  }
                }
              }
            }
          }
        }

        Item {
          width: parent.width
          height: parent.height - y

          Flickable {
            id: gridFlick
            anchors.fill: parent
            clip: true
            contentWidth: width
            contentHeight: emojiFlow.implicitHeight + 10
            boundsBehavior: Flickable.StopAtBounds

            Flow {
              id: emojiFlow
              width: parent.width
              spacing: 8

              Repeater {
                model: root.filteredItems

                Item {
                  id: cellRoot
                  required property var modelData
                  required property int index
                  readonly property bool isFrequent: !!root.frequentChars[modelData.char]
                  width: isFrequent ? 62 : 44
                  height: width

                  Rectangle {
                    id: cellBox
                    anchors.fill: parent
                    radius: cellRoot.isFrequent ? 14 : 10
                    color: cellArea.containsMouse ? Theme.surface_container_highest : Theme.surface_container_high
                    border.width: cellArea.containsMouse ? 1 : 0
                    border.color: Theme.primary
                    scale: cellArea.pressed ? 0.9 : (cellArea.containsMouse ? 1.12 : 1)
                    transformOrigin: Item.Center
                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                    Text {
                      anchors.centerIn: parent
                      text: cellRoot.modelData.char
                      font.family: Theme.fontMono
                      font.pixelSize: cellRoot.isFrequent ? 28 : 20
                    }

                    Controls.ToolTip.visible: cellArea.containsMouse
                    Controls.ToolTip.text: cellRoot.modelData.name
                    Controls.ToolTip.delay: 400

                    MouseArea {
                      id: cellArea
                      anchors.fill: parent
                      hoverEnabled: true
                      cursorShape: Qt.PointingHandCursor
                      onClicked: mouse => root.pickEmoji(cellRoot.modelData, mouse.modifiers & Qt.ShiftModifier)
                    }
                  }
                }
              }
            }

            Text {
              anchors.centerIn: parent
              visible: root.filteredItems.length === 0
              text: root.currentCategory === "recent" && root.searchQuery.length === 0 ? "No recent emoji yet" : "No results found"
              font.family: Theme.fontDisplay
              font.pixelSize: 15
              font.weight: Font.DemiBold
              color: Theme.on_surface_variant
            }
          }
        }
      }
    }
  }
}
