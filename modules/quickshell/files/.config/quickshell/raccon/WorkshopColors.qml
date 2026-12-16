import QtQuick

// How the palette is made: source, style and tuning on the left, result and kept palettes on the right.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2
  readonly property string mode: studio.value("mode", "wallpaper")
  readonly property var swatches: studio.info ? studio.info.swatches : ({})
  readonly property var schemes: ["tonal-spot", "vibrant", "expressive", "rainbow", "fruit-salad", "content", "fidelity", "neutral", "monochrome", "smart"]

  PaletteStudio { id: studio }

  Column {
    width: root.half
    spacing: 14

    WorkshopCard {
      width: parent.width; title: "SOURCE"
      WorkshopChoice {
        width: parent.width; label: "Accents come from"
        options: [
          { value: "wallpaper", text: "Wallpaper" }, { value: "pair", text: "Wallpaper pair" }, { value: "style", text: "Matugen style" },
          { value: "color", text: "My colour" }, { value: "duo", text: "Two colours" }, { value: "harmony", text: "Colour wheel" }
        ]
        value: root.mode
        onPicked: v => studio.set("mode", v)
      }
      Column {
        width: parent.width; spacing: 8
        visible: root.mode === "wallpaper"
        Text { text: "Leading colour"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
        Row {
          spacing: 10
          Repeater {
            model: studio.info ? studio.info.candidates : []
            CutButton {
              required property var modelData
              required property int index
              width: 62; height: 34
              Accessible.name: "Wallpaper colour " + (index + 1)
              onClicked: studio.set("lead", index)
              Rectangle {
                anchors { fill: parent; margins: 5 }
                radius: height / 2; color: modelData; antialiasing: true
                border.width: studio.value("lead", 0) === index ? 3 : 0; border.color: Theme.on_surface
              }
            }
          }
        }
        Text { visible: !!studio.info && !studio.info.candidates.length; text: "This wallpaper has no strong colours."; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
      }
      Text {
        width: parent.width; visible: root.mode === "pair"; wrapMode: Text.Wrap
        text: "The two main tones of the wallpaper lead; the third accent is their blend."
        color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
      }
      WorkshopChoice {
        width: parent.width; visible: root.mode === "harmony"; label: "Rule"
        options: [{ value: "complement", text: "Complement" }, { value: "analogous", text: "Analogous" }, { value: "triad", text: "Triad" },
          { value: "split", text: "Split" }, { value: "square", text: "Square" }, { value: "mono", text: "Mono" }]
        value: studio.value("rule", "complement")
        onPicked: v => studio.set("rule", v)
      }
      Text { visible: root.mode === "duo"; text: "First colour"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
      WorkshopPicker {
        width: parent.width; visible: root.mode === "color" || root.mode === "duo" || root.mode === "harmony"
        value: studio.value("color", "#8a5cd6")
        onChosen: hex => studio.set("color", hex)
      }
      Text { visible: root.mode === "duo"; text: "Second colour"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
      WorkshopPicker {
        width: parent.width; visible: root.mode === "duo"
        value: studio.value("color2", "#2fbf9b")
        onChosen: hex => studio.set("color2", hex)
      }
    }

    WorkshopCard {
      width: parent.width; title: "STYLE"; tone: "secondary"
      visible: root.mode !== "wallpaper"
      WorkshopChoice {
        width: parent.width
        options: root.schemes.map(name => ({ value: "scheme-" + name, text: name.replace("-", " ") }))
        value: studio.value("scheme", "scheme-tonal-spot")
        onPicked: v => studio.set("scheme", v)
      }
    }

    WorkshopCard {
      width: parent.width; title: "TUNE"; tone: "tertiary"
      WorkshopSlider { width: parent.width; label: "Colour intensity"; from: 0; to: 150; step: 5; suffix: "%"; value: studio.value("intensity", 100); onMoved: v => studio.set("intensity", v) }
      WorkshopSlider { width: parent.width; label: "Background tint"; from: 0; to: 250; step: 10; suffix: "%"; value: studio.value("tint", 100); onMoved: v => studio.set("tint", v) }
      WorkshopSlider { width: parent.width; label: "Extra contrast"; from: 0; to: 100; step: 5; suffix: "%"; value: studio.value("contrast", 0); onMoved: v => studio.set("contrast", v) }
    }
  }

  Column {
    width: root.half
    spacing: 14

    WorkshopCard {
      width: parent.width; title: studio.changed ? "PREVIEW" : "NOW"
      Row {
        width: parent.width; spacing: 8
        Repeater {
          model: ["primary", "secondary", "tertiary", "background"]
          Rectangle {
            required property string modelData
            required property int index
            width: (parent.width - 24) / 4; height: 74; antialiasing: true
            color: root.swatches[modelData] ?? Theme.surface_container_highest
            border.width: 2; border.color: Theme.outline_variant
            topLeftRadius: index % 2 ? 6 : 26; bottomRightRadius: index % 2 ? 6 : 26
            topRightRadius: index % 2 ? 26 : 6; bottomLeftRadius: index % 2 ? 26 : 6
            Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }
            Accessible.name: modelData + " " + color
          }
        }
      }
      WorkshopSwitch { width: parent.width; label: "Apply as you change"; checked: studio.live; onToggled: on => Theme.setting("colors_live", on) }
      Flow {
        width: parent.width; spacing: 8
        CutButton { visible: !studio.live; text: "Apply"; tone: "primary"; enabled: studio.changed && !studio.busy; onClicked: studio.request("recipe", studio.draft) }
        CutButton { visible: !studio.live; text: "Discard"; enabled: studio.changed; onClicked: studio.discard() }
        CutButton { text: "Defaults"; tone: "tertiary"; enabled: !studio.busy; onClicked: studio.request("recipe", { mode: "wallpaper", lead: 0, intensity: 100, tint: 100, contrast: 0, scheme: "scheme-tonal-spot" }) }
      }
      Text {
        width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText
        text: studio.problem || (studio.busy ? "Mixing..." : studio.info && studio.info.fixed ? "Fixed: " + studio.info.fixed + ". Wallpaper changes keep it." : "Colours follow the wallpaper.")
        color: studio.problem ? Theme.error : Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
      }
    }

    WorkshopPalettes { width: parent.width; studio: studio; swatches: root.swatches }
  }
}
