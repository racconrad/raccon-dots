import QtQuick

// Asymmetric mosaic of separate windows, each its own size, shape and tilt. A danger tile needs a second tap.
Item {
  id: root
  property string title: ""
  property var choices: []
  property string armed: ""
  property string chosen: ""

  signal closeRequested
  signal actionTriggered(string action)

  // Slots in choice order; the last one is the way out.
  readonly property var slots: [
    { x: 0,   y: 18,  w: 172, h: 128, r: [48, 12, 12, 12], tilt: -1.5 },
    { x: 186, y: 8,   w: 112, h: 84,  r: [12, 30, 12, 30], tilt: 2 },
    { x: 312, y: 0,   w: 116, h: 178, r: [12, 52, 12, 52], tilt: -1 },
    { x: 12,  y: 160, w: 160, h: 112, r: [12, 12, 52, 12], tilt: 1.5 },
    { x: 186, y: 106, w: 112, h: 166, r: [52, 12, 52, 12], tilt: -2 }
  ]
  // Every tile arrives from a different edge of the screen, spinning.
  readonly property var arrivals: [
    { dx: -120, dy: -20, spin: -6 }, { dx: 0, dy: -90, spin: 5 }, { dx: 120, dy: -30, spin: 6 },
    { dx: -100, dy: 90, spin: 4 }, { dx: 40, dy: 110, spin: -6 }
  ]
  readonly property var exit: { "x": 312, "y": 192, "w": 116, "h": 80, "r": [30, 12, 30, 12], "tilt": 2 }

  implicitWidth: 440
  implicitHeight: 290
  width: implicitWidth
  height: implicitHeight

  Sticker { x: 4; y: -6; text: root.title; tone: "paper"; tilt: -3; z: 5 }

  Repeater {
    model: root.choices

    MosaicTile {
      id: tile
      required property var modelData
      required property int index
      readonly property var slot: root.slots[index % root.slots.length]
      x: slot.x; y: slot.y; width: slot.w; height: slot.h
      radii: slot.r; tilt: slot.tilt
      icon: modelData.icon; title: modelData.title; tone: modelData.tone
      danger: modelData.danger
      armed: root.armed === modelData.action
      scatter: root.chosen !== "" && root.chosen !== modelData.action
      PopIn { target: tile; mode: "fly"; delay: 40 + index * 70; from: 0.85; dx: root.arrivals[index % 5].dx; dy: root.arrivals[index % 5].dy; spin: root.arrivals[index % 5].spin }
      onTriggered: {
        const act = modelData.action;
        if (modelData.danger && root.armed !== act) root.armed = act;
        else {
          root.chosen = act;
          root.actionTriggered(act);
        }
      }
    }
  }

  MosaicTile {
    id: exitTile
    x: root.exit.x; y: root.exit.y; width: root.exit.w; height: root.exit.h
    radii: root.exit.r; tilt: root.exit.tilt
    icon: ""; title: "Close"; tone: "paper"
    scatter: root.chosen !== ""
    PopIn { target: exitTile; mode: "fly"; delay: 40 + root.choices.length * 70; from: 0.85; dx: 120; dy: 90; spin: 6 }
    onTriggered: root.closeRequested()
  }
}
