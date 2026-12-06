import QtQuick

// Mix a colour with three sliders or type it; `chosen` fires only when the user changes it.
Column {
  id: root

  property string value: "#8a5cd6"
  signal chosen(string hex)

  property real hue: 0
  property real sat: 0
  property real light: 0
  readonly property string mixed: Qt.hsla(hue / 360, sat / 100, light / 100, 1).toString()

  function load(hex) {
    const colour = Qt.color(hex);
    hue = Math.round(Math.max(0, colour.hslHue) * 360);
    sat = Math.round(colour.hslSaturation * 100);
    light = Math.round(colour.hslLightness * 100);
  }
  function typed() {
    const text = field.text.trim();
    if (!/^#[0-9a-fA-F]{6}$/.test(text)) return;
    load(text);
    chosen(text.toLowerCase());
  }

  // Reloading our own colour would round the sliders away from where the user left them.
  onValueChanged: if (value.toLowerCase() !== mixed) load(value)
  Component.onCompleted: load(value)
  spacing: 6

  Row {
    spacing: 10
    Rectangle { width: 54; height: 34; antialiasing: true; topLeftRadius: 16; bottomRightRadius: 16; topRightRadius: 4; bottomLeftRadius: 4; color: root.value; border.width: 2; border.color: Theme.outline }
    WorkshopField { id: field; width: root.width - 64; text: root.value; placeholder: "#rrggbb"; onAccepted: root.typed() }
  }
  WorkshopSlider { width: root.width; label: "Hue"; from: 0; to: 360; step: 2; value: root.hue; onMoved: v => { root.hue = v; root.chosen(root.mixed); } }
  WorkshopSlider { width: root.width; label: "Saturation"; from: 0; to: 100; suffix: "%"; value: root.sat; onMoved: v => { root.sat = v; root.chosen(root.mixed); } }
  WorkshopSlider { width: root.width; label: "Lightness"; from: 0; to: 100; suffix: "%"; value: root.light; onMoved: v => { root.light = v; root.chosen(root.mixed); } }
}
