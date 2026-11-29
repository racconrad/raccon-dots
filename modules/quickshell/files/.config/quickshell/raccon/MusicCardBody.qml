import QtQuick
import QtQuick.Effects

// Compact floating music card: the album cover is the background, with a small timer chip,
// a thin progress line and three small round controls.
Item {
  id: card

  property var player
  property real maxX: 0
  property real maxY: 0
  signal closeRequested
  signal dropped

  width: 300; height: 84

  readonly property string art: (card.player && card.player.trackArtUrl) ? card.player.trackArtUrl : ""
  readonly property real length: card.player && card.player.length > 0 ? card.player.length : 0
  readonly property real position: card.player && card.player.position > 0 ? card.player.position : 0
  readonly property real posRatio: length > 0 ? Math.min(1.0, position / length) : 0
  readonly property var chip: Theme.tone("primary")

  function fmt(seconds) {
    const s = Math.max(0, Math.floor(seconds));
    return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
  }

  Rectangle {
    antialiasing: true; x: 4; y: 4; width: card.width; height: card.height
    color: Theme.shadowColor; radius: Theme.radius
  }

  Rectangle {
    id: mask
    anchors.fill: parent; radius: Theme.radius; visible: false
    layer.enabled: true
  }

  Item {
    id: face
    anchors.fill: parent; visible: false; layer.enabled: true

    Rectangle { anchors.fill: parent; color: Theme.surface_container }
    Image {
      anchors.fill: parent; fillMode: Image.PreserveAspectCrop
      source: card.art; asynchronous: true; visible: card.art !== ""
    }
    // Keeps the text readable on any cover.
    Rectangle {
      anchors.fill: parent
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.72) }
        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.30) }
      }
    }
  }

  MultiEffect {
    anchors.fill: parent; source: face
    maskEnabled: true; maskSource: mask
  }

  MouseArea {
    anchors.fill: parent; drag.target: card
    drag.minimumX: 0; drag.maximumX: card.maxX; drag.minimumY: 0; drag.maximumY: card.maxY
    onReleased: card.dropped()
  }

  Column {
    anchors { left: parent.left; leftMargin: 14; top: parent.top; topMargin: 12; right: timerChip.left; rightMargin: 8 }
    spacing: 1
    Text {
      width: parent.width; text: (card.player && card.player.trackTitle) ? card.player.trackTitle : "Nothing playing"
      color: "white"; elide: Text.ElideRight; font { family: Theme.fontDisplay; pixelSize: 17; weight: 800 }
    }
    Text {
      width: parent.width; text: (card.player && card.player.trackArtist) ? card.player.trackArtist : ""
      color: Qt.rgba(1, 1, 1, 0.8); elide: Text.ElideRight; visible: text.length > 0
      font { family: Theme.fontTag; pixelSize: 11; weight: 800 }
    }
  }

  Rectangle {
    id: timerChip
    anchors { right: closeChip.left; rightMargin: 6; top: parent.top; topMargin: 10 }
    height: 20; width: timerText.implicitWidth + 14; radius: height / 2
    color: card.chip.bg
    Text {
      id: timerText; anchors.centerIn: parent
      text: card.fmt(card.position) + (card.length > 0 ? " / " + card.fmt(card.length) : "")
      color: card.chip.fg; font { family: Theme.fontTag; pixelSize: 11; weight: 800 }
    }
  }

  Rectangle {
    id: closeChip
    anchors { right: parent.right; rightMargin: 10; top: parent.top; topMargin: 10 }
    width: 20; height: 20; radius: 10; color: Qt.rgba(1, 1, 1, closeArea.containsMouse ? 0.35 : 0.2)
    Text { anchors.centerIn: parent; text: "󰅖"; color: "white"; font { family: Theme.fontMono; pixelSize: 11 } }
    MouseArea { id: closeArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: card.closeRequested() }
  }

  // Thin progress line; click or wheel to seek.
  Item {
    anchors { left: parent.left; leftMargin: 14; right: controls.left; rightMargin: 10; bottom: parent.bottom; bottomMargin: 14 }
    height: 12
    Rectangle {
      anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
      height: 4; radius: 2; color: Qt.rgba(1, 1, 1, 0.28)
      Rectangle { height: parent.height; radius: 2; color: Theme.primary; width: parent.width * card.posRatio }
    }
    MouseArea {
      anchors.fill: parent
      onWheel: w => { if (card.player && card.player.canSeek) card.player.position += w.angleDelta.y > 0 ? 5 : -5; }
      onClicked: m => {
        if (card.player && card.player.canSeek && card.length > 0) card.player.position = card.length * (m.x / width);
      }
    }
  }

  Row {
    id: controls
    anchors { right: parent.right; rightMargin: 10; bottom: parent.bottom; bottomMargin: 8 }
    spacing: 4

    component Round: Rectangle {
      id: btn
      property string glyph
      property bool primary: false
      signal clicked
      width: 24; height: 24; radius: 12
      color: primary ? card.chip.bg : Qt.rgba(1, 1, 1, area.containsMouse ? 0.35 : 0.2)
      Text { anchors.centerIn: parent; text: btn.glyph; color: btn.primary ? card.chip.fg : "white"; font { family: Theme.fontMono; pixelSize: 13 } }
      MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
    }

    Round { glyph: "󰒮"; onClicked: if (card.player && card.player.canGoPrevious) card.player.previous() }
    Round { glyph: (card.player && card.player.isPlaying) ? "󰏤" : "󰐊"; primary: true; onClicked: if (card.player) card.player.togglePlaying() }
    Round { glyph: "󰒭"; onClicked: if (card.player && card.player.canGoNext) card.player.next() }
  }
}
