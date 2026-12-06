import QtQuick

// Palettes that stay put when the wallpaper changes, and their retouching.
WorkshopCard {
  id: root

  required property PaletteStudio studio
  property var swatches: ({})
  property string role: "primary"
  property string mix: ""
  property bool removing: false
  readonly property string fixed: studio.info?.fixed ?? ""

  title: "FIXED PALETTES"; tone: "secondary"
  onFixedChanged: { removing = false; mix = ""; }

  function pin() {
    const wanted = name.text.trim();
    if (!wanted) return;
    studio.request("pin", Object.assign({}, studio.draft, { name: wanted }));
    name.text = "";
  }

  Row {
    width: parent.width; spacing: 8
    WorkshopField { id: name; width: parent.width - pinButton.width - 8; placeholder: "Name this palette"; onAccepted: root.pin() }
    CutButton { id: pinButton; height: 34; text: "Pin"; tone: "primary"; enabled: !root.studio.busy; onClicked: root.pin() }
  }

  Flow {
    width: parent.width; spacing: 6
    visible: !!root.studio.info && root.studio.info.palettes.length > 0
    Repeater {
      model: root.studio.info ? root.studio.info.palettes : []
      CutButton {
        required property string modelData
        height: 32; text: modelData; active: root.fixed === modelData
        onClicked: root.studio.request("use", { name: modelData })
      }
    }
  }

  Column {
    width: parent.width; spacing: 10
    visible: root.fixed !== ""

    WorkshopChoice {
      width: parent.width; label: "Retouch"
      options: [{ value: "primary", text: "Primary" }, { value: "secondary", text: "Secondary" }, { value: "tertiary", text: "Tertiary" }, { value: "background", text: "Background" }]
      value: root.role
      onPicked: v => { root.mix = ""; root.role = v; }
    }
    WorkshopPicker {
      width: parent.width
      value: root.mix || (root.swatches[root.role] ?? "#8a5cd6")
      onChosen: hex => root.mix = hex
    }
    Flow {
      width: parent.width; spacing: 8
      CutButton { text: "Save colour"; tone: "primary"; enabled: root.mix !== "" && !root.studio.busy; onClicked: { root.studio.request("edit", { role: root.role, color: root.mix }); root.mix = ""; } }
      CutButton { text: "Update from wallpaper"; enabled: !root.studio.busy; onClicked: root.studio.request("update", root.studio.draft) }
      CutButton { text: "Unpin"; enabled: !root.studio.busy; onClicked: root.studio.request("unpin", {}) }
      CutButton {
        text: root.removing ? "Really delete?" : "Delete"; tone: "error"; enabled: !root.studio.busy
        onClicked: { if (root.removing) root.studio.request("delete", { name: root.fixed }); root.removing = !root.removing; }
      }
    }
    Text { width: parent.width; wrapMode: Text.Wrap; text: "Update replaces this palette with the preview and drops retouches. Colours too dim to read are adjusted."; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
  }
}
