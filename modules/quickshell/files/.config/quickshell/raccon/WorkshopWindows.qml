import QtQuick

// Hyprland's look. Only the values you move are written; custom.lua still wins.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2

  component Setting: WorkshopSlider {
    property string key: ""
    property real scale_: 1
    width: parent.width
    value: Math.round(WindowLook.get(key) * scale_)
    onMoved: v => WindowLook.set(key, v / scale_)
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "SPACE"
      Setting { key: "gaps_in"; label: "Gap between windows"; to: 30; suffix: " px" }
      Setting { key: "gaps_out"; label: "Gap to the screen edge"; to: 60; suffix: " px" }
      Setting { key: "border"; label: "Border thickness"; to: 10; suffix: " px" }
    }
    WorkshopCard {
      width: parent.width; title: "SHAPE"; tone: "secondary"
      Setting { key: "rounding"; label: "Window corners"; to: 30; suffix: " px" }
      Setting { key: "inactive_opacity"; label: "Unfocused windows"; scale_: 100; from: 50; to: 100; step: 2; suffix: "%" }
    }
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "EFFECTS"; tone: "tertiary"
      WorkshopSwitch { width: parent.width; label: "Blur"; checked: WindowLook.get("blur"); onToggled: on => WindowLook.set("blur", on) }
      Setting { key: "blur_size"; label: "Blur strength"; from: 1; to: 16 }
      WorkshopSwitch { width: parent.width; label: "Window shadows"; checked: WindowLook.get("shadow"); onToggled: on => WindowLook.set("shadow", on) }
      WorkshopChoice {
        width: parent.width; label: "Window animations"
        options: [{ value: 0, text: "Off" }, { value: 0.7, text: "Calm" }, { value: 1, text: "Normal" }, { value: 1.6, text: "Quick" }]
        value: WindowLook.get("anim")
        onPicked: v => WindowLook.set("anim", v)
      }
    }
    CutButton { text: "Reset window look"; tone: "tertiary"; onClicked: { Theme.setting("windows", undefined); WindowLook.apply(); } }
  }
}
