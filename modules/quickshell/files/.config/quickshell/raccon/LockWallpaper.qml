import QtQuick
import Quickshell
import Quickshell.Io

// The current wallpaper under a light tint. A live scene keeps running; a video plays as the short blurred frame loop
// the lock script cuts from it (a lock surface has no video player); a still drifts slowly.
Item {
  id: root

  required property string fallback
  readonly property string cache: Quickshell.env("HOME") + "/.cache"
  // A video or gif wallpaper contributes the frame that wallpaper-theme saved.
  readonly property string chosen: current.text().trim()
  readonly property bool video: /\.(mp4|webm|mkv|mov|gif)$/i.test(chosen)
  readonly property string path: video ? cache + "/wallpaper-frame.png" : chosen
  readonly property bool scene: Theme.liveScene !== "" && Theme.liveScene !== "ascii"
  readonly property bool moving: Prefs.lockMotion && Theme.animations
  property bool broken: false
  property int frames: 0
  property int at: 0
  property bool front: true
  property bool loading: false

  clip: true

  function frameUrl(n) { return "file://" + root.cache + "/lock-frames/" + String(n).padStart(3, "0") + ".jpg"; }
  function url(file) { return "file://" + file.split("/").map(encodeURIComponent).join("/"); }
  function landed(image) {
    if (!loading || image !== back || image.status !== Image.Ready) return;
    front = !front;
    loading = false;
  }

  FileView { id: current; path: root.cache + "/current-wallpaper"; blockLoading: true; printErrors: false }
  FileView {
    path: root.cache + "/lock-frames/count"
    blockLoading: true; printErrors: false
    onLoaded: root.frames = parseInt(text()) || 0
  }

  Image {
    anchors.fill: parent
    visible: !root.scene
    source: root.url(root.broken || !root.path ? root.fallback : root.path)
    // The saved frame keeps its name when the wallpaper changes.
    cache: false
    asynchronous: true
    fillMode: Image.PreserveAspectCrop
    onStatusChanged: if (status === Image.Error) root.broken = true

    SequentialAnimation on scale {
      running: root.moving && !root.video
      loops: Animation.Infinite
      NumberAnimation { from: 1; to: 1.09; duration: 22000; easing.type: Easing.InOutSine }
      NumberAnimation { from: 1.09; to: 1; duration: 22000; easing.type: Easing.InOutSine }
    }
  }

  // Two images take turns, so a frame is on screen until the next one has been decoded.
  readonly property Image back: root.front ? frameB : frameA
  Image { id: frameA; anchors.fill: parent; z: root.front ? 1 : 0; visible: root.video && root.frames > 1 && !root.scene; cache: false; asynchronous: true; fillMode: Image.PreserveAspectCrop; onStatusChanged: root.landed(frameA) }
  Image { id: frameB; anchors.fill: parent; z: root.front ? 0 : 1; visible: root.video && root.frames > 1 && !root.scene; cache: false; asynchronous: true; fillMode: Image.PreserveAspectCrop; onStatusChanged: root.landed(frameB) }

  Timer {
    interval: 125; repeat: true
    running: root.moving && root.video && root.frames > 1 && !root.scene
    onTriggered: {
      if (root.loading) return;
      root.at = (root.at + 1) % root.frames;
      root.loading = true;
      root.back.source = root.frameUrl(root.at);
    }
  }

  Loader {
    anchors.fill: parent
    active: root.scene
    sourceComponent: SceneHost { kind: Theme.liveScene; running: root.moving && Prefs.ambient }
  }

  // A wash of the palette's surface, like the menus' scrim, so any wallpaper sits behind the block.
  Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.surface, 0.2) }
}
