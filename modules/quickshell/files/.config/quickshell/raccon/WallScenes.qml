import QtQuick
import Quickshell.Io
import "AsciiFrame.js" as Ascii

// The LIVE tab of the wallpaper wall: one tile per background kind, each animating while the pointer is over it.
Item {
  id: root

  property string current: Theme.liveScene
  property string still: ""
  signal chosen(string scene)

  property var userKinds: []
  readonly property var kinds: builtinKinds.concat(userKinds)
  readonly property var builtinKinds: [
    { id: "", label: "Image or video", note: "The wallpaper you picked" },
    { id: "aurora", label: "Aurora", note: "Drifting palette colours" },
    { id: "stars", label: "Stars", note: "Three layers of twinkling stars" },
    { id: "rain", label: "Rain", note: "Slanted streaks falling" },
    { id: "ascii", label: "ASCII", note: "Text that follows the audio" }
  ]
  Process {
    running: true
    command: ["sh", "-c", "ls -1 ~/.config/raccon/scenes 2>/dev/null"]
    stdout: StdioCollector {
      onStreamFinished: root.userKinds = text.split("\n").filter(f => /^[\w.-]+\.qml$/.test(f))
        .map(f => ({ id: f.slice(0, -4), label: f.slice(0, -4), note: "Your scene" }))
    }
  }

  readonly property real tileWidth: Math.min(380, (width - 80) / 3)
  readonly property real tileHeight: tileWidth * 0.62

  Flow {
    anchors.centerIn: parent
    width: Math.min(parent.width - 80, root.tileWidth * 3 + 48)
    spacing: 24

    Repeater {
      model: root.kinds

      Rectangle {
        id: tile
        required property var modelData
        readonly property bool active: root.current === modelData.id
        readonly property bool hovered: area.containsMouse
        width: root.tileWidth; height: root.tileHeight + 54
        radius: 22
        color: Qt.alpha(Theme.surface_container, 0.92)
        border { width: active ? 3 : 1; color: active ? Theme.primary : Qt.alpha(Theme.outline_variant, 0.8) }
        scale: hovered ? 1.03 : 1
        Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast; easing.type: Easing.OutCubic } }

        Item {
          id: preview
          x: 8; y: 8; width: parent.width - 16; height: root.tileHeight
          clip: true

          Rectangle { anchors.fill: parent; radius: 16; color: Theme.surface }
          Image {
            anchors.fill: parent
            visible: tile.modelData.id === ""
            source: root.still
            fillMode: Image.PreserveAspectCrop
            asynchronous: true; sourceSize.width: 480
          }
          SceneHost {
            anchors.fill: parent
            kind: tile.modelData.id
            running: tile.hovered || tile.active
          }
          Text {
            visible: tile.modelData.id === "ascii"
            anchors.fill: parent
            color: Qt.alpha(Theme.primary, 0.7)
            font { family: Theme.fontMono; pixelSize: 9 }
            property int tick: 0
            Timer { interval: 120; repeat: true; running: tile.hovered; onTriggered: parent.tick++ }
            text: Ascii.frame(Math.floor(width / 5.4), Math.floor(height / 11.5), tick, [])
          }
        }

        Column {
          x: 16; y: root.tileHeight + 14
          width: parent.width - 32
          Text {
            text: tile.modelData.label + (tile.active ? "  ·  in use" : "")
            color: Theme.on_surface; elide: Text.ElideRight; width: parent.width
            font { family: Theme.fontDisplay; pixelSize: 16; weight: 800 }
          }
          Text {
            text: tile.modelData.note
            color: Theme.on_surface_variant; elide: Text.ElideRight; width: parent.width
            font { family: Theme.fontTag; pixelSize: 12 }
          }
        }

        MouseArea {
          id: area
          anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
          onClicked: root.chosen(tile.modelData.id)
        }
      }
    }
  }
}
