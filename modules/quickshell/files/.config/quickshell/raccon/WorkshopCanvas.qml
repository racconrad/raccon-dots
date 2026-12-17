import QtQuick
import Quickshell

// The infinite canvas: the marks behind the windows, the minimap and the alignment help.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "MARKS"
      WorkshopSwitch { width: parent.width; label: "Show marks behind the windows"; checked: Theme.canvasDots; onToggled: on => Theme.setting("canvas_dots", on) }
      WorkshopChoice {
        width: parent.width; label: "Shape"
        options: [{ value: "dots", text: "Dots" }, { value: "crosses", text: "Crosses" }, { value: "lines", text: "Lines" }]
        value: Prefs.canvasStyle
        onPicked: v => Theme.setting("canvas_style", v)
      }
      WorkshopChoice {
        width: parent.width; label: "Line type"
        options: [{ value: "solid", text: "Solid" }, { value: "dashed", text: "Dashed" }, { value: "dotted", text: "Dotted" }]
        value: Prefs.canvasDash
        onPicked: v => Theme.setting("canvas_dash", v)
      }
    }
    WorkshopCard {
      width: parent.width; title: "SPACE"; tone: "secondary"
      WorkshopSlider { width: parent.width; label: "Spacing"; from: 32; to: 160; step: 8; value: Prefs.canvasCell; suffix: " px"; onMoved: v => Theme.setting("canvas_cell", v) }
      WorkshopSlider { width: parent.width; label: "Weight"; from: 1; to: 4; value: Prefs.canvasWeight; onMoved: v => Theme.setting("canvas_weight", v) }
      WorkshopSlider { width: parent.width; label: "Strength"; from: 20; to: 100; step: 5; value: Math.round(Prefs.canvasOpacity * 100); suffix: "%"; onMoved: v => Theme.setting("canvas_opacity", v) }
    }
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "MAP"; tone: "tertiary"
      WorkshopChoice {
        width: parent.width; label: "Show"
        options: [{ value: "fade", text: "While moving" }, { value: "always", text: "Always" }, { value: "off", text: "Never" }]
        value: Prefs.canvasMap
        onPicked: v => Theme.setting("canvas_map", v)
      }
      WorkshopChoice {
        width: parent.width; label: "Size"
        options: [{ value: "compact", text: "Compact" }, { value: "normal", text: "Normal" }]
        value: Prefs.canvasMapCompact ? "compact" : "normal"
        onPicked: v => Theme.setting("canvas_map_size", v)
      }
      WorkshopChoice {
        width: parent.width; label: "Frame"
        options: [{ value: "fixed", text: "Fixed" }, { value: "follow", text: "Follows the view" }]
        value: Prefs.canvasMapFixed ? "fixed" : "follow"
        onPicked: v => Theme.setting("canvas_map_frame", v)
      }
    }
    WorkshopCard {
      width: parent.width; title: "ALIGNMENT"
      Text {
        width: parent.width; wrapMode: Text.WordWrap
        text: "Moving a window with Super+Alt+Shift+arrows lines it up with its neighbours. Super+Ctrl+Alt+A does it on demand; Super+Ctrl+Alt+R, C and G tidy the windows on screen as a row, a column or a grid. Snap distance, gap and grid size are the snap, gap and grid keys of ~/.config/hypr-canvas/config (restart the daemon to apply)."
        color: Theme.on_surface; font { family: Theme.fontTag; pixelSize: 13 }
      }
    }
  }
}
