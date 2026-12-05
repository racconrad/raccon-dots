import QtQuick
import Quickshell
import Quickshell.Io

// The current wallpaper, sharp and slowly drifting under a light tint.
Item {
  id: root

  required property string fallback
  readonly property string cache: Quickshell.env("HOME") + "/.cache"
  // A video or gif wallpaper contributes the frame that wallpaper-theme saved.
  readonly property string chosen: current.text().trim()
  readonly property string path: /\.(mp4|webm|mkv|mov|gif)$/i.test(chosen) ? cache + "/wallpaper-frame.png" : chosen
  property bool broken: false

  clip: true

  FileView { id: current; path: root.cache + "/current-wallpaper"; blockLoading: true; printErrors: false }

  Image {
    anchors.fill: parent
    source: "file://" + (root.broken || !root.path ? root.fallback : root.path).split("/").map(encodeURIComponent).join("/")
    // The saved frame keeps its name when the wallpaper changes.
    cache: false
    asynchronous: true
    fillMode: Image.PreserveAspectCrop
    onStatusChanged: if (status === Image.Error) root.broken = true

    SequentialAnimation on scale {
      running: Theme.animations
      loops: Animation.Infinite
      NumberAnimation { from: 1; to: 1.09; duration: 22000; easing.type: Easing.InOutSine }
      NumberAnimation { from: 1.09; to: 1; duration: 22000; easing.type: Easing.InOutSine }
    }
  }

  // A wash of the palette's surface, like the menus' scrim, so any wallpaper sits behind the tiles.
  Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.surface, 0.2) }
}
