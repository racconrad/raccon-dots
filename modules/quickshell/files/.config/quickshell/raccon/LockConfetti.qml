import QtQuick

// Small cut-outs drifting up over the wallpaper. Whole-number speeds keep the loop seamless.
Item {
  id: root

  property real phase: 0
  property int pieces: 18
  readonly property real u: Math.min(width, height)
  readonly property var tints: [Theme.primary, Theme.secondary, Theme.tertiary, Theme.on_surface]

  function frac(v) { return v - Math.floor(v); }

  Repeater {
    model: root.pieces
    Item {
      id: bit
      required property int index
      readonly property real seed: root.frac(index * 0.754877)
      readonly property color tint: root.tints[index % 4]
      readonly property int kind: index % 3
      width: root.u * (0.012 + (index % 5) * 0.006); height: width
      x: root.frac(index * 0.618034) * root.width + Math.sin((root.phase * (3 + index % 3) + seed) * 2 * Math.PI) * width * 2
      y: root.frac(seed - root.phase * (2 + index % 4)) * (root.height + height * 4) - height * 2
      rotation: root.phase * 360 * (3 + index % 5) * (index % 2 ? 1 : -1)
      opacity: 0.7

      Rectangle {
        anchors.fill: parent
        visible: bit.kind < 2
        radius: bit.index % 4 === 0 ? width / 2 : width * 0.15
        color: bit.kind === 0 ? bit.tint : "transparent"
        border.width: bit.kind === 1 ? 3 : 0; border.color: bit.tint
      }
      Repeater {
        model: bit.kind === 2 ? 2 : 0
        Rectangle { required property int index; anchors.centerIn: parent; width: bit.width * 1.2; height: width * 0.3; radius: 2; rotation: index * 90; color: bit.tint }
      }
    }
  }
}
