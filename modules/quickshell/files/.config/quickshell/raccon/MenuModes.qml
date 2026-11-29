import QtQuick
import QtQuick.Layouts

// Power modes as one column of labelled rows; the last row applies the selected mode.
Item {
  id: root

  property var modes: []
  property var desktop: ({})
  property string selected: "auto"
  property bool busy: false
  readonly property Item firstAction: applying ? null : modeRows.itemAt(0)
  readonly property bool applying: busy || Boolean(desktop && desktop.applying)
  readonly property bool unchanged: selected === (desktop ? desktop.source : "") && !Boolean(desktop && desktop.has_errors)
  readonly property var current: modes.find(mode => mode.id === selected) ?? null
  signal selectRequested(string mode)
  signal applyRequested

  implicitWidth: 302
  implicitHeight: col.implicitHeight

  Column {
    id: col
    anchors { left: parent.left; right: parent.right; top: parent.top }
    spacing: 10

    Sticker { text: "POWER MODES"; tone: "primary" }

    Column {
      width: col.width
      spacing: 8

      Repeater {
        id: modeRows
        model: root.modes
        SessionTile {
          id: modeTile
          required property var modelData
          required property int index
          PopIn { target: modeTile; mode: "fly"; delay: 30 + index * 50; from: 0.95; dx: -50; spin: 0 }
          width: col.width
          height: 44
          enabled: !root.applying
          opacity: enabled ? 1 : 0.45
          horizontal: true
          selected: root.selected === modelData.id
          shape: index % 3 === 1 ? 1 : (index % 3 === 2 ? 2 : 0)
          iconFont: Theme.iconFont
          icon: ({ auto: "", performance: "", balanced: "", complete: "", working: "" })[modelData.id] ?? ""
          title: modelData.name
          tone: root.selected === modelData.id ? "primary" : (index % 2 ? "secondary" : "tertiary")
          armed: false
          onTriggered: root.selectRequested(modelData.id)
        }
      }

      SessionTile {
        id: applyTile
        PopIn { target: applyTile; mode: "elastic"; delay: 30 + root.modes.length * 50; from: 0.9 }
        width: col.width
        height: 44
        enabled: root.modes.length > 0 && !root.applying && (!root.unchanged || !(root.desktop && root.desktop.ready))
        opacity: enabled ? 1 : 0.45
        horizontal: true
        shape: 3
        iconFont: Theme.iconFont
        icon: root.applying ? "" : (root.unchanged ? "" : "")
        title: root.applying ? "Applying…" : (root.unchanged ? "Active mode" : "Apply mode")
        tone: "paper"
        onTriggered: root.applyRequested()
      }
    }

    Text {
      width: col.width
      text: (root.current ? root.current.name : "") + (root.unchanged ? " · active" : "")
      color: Theme.on_surface_variant
      elide: Text.ElideRight
      font { family: Theme.fontTag; pixelSize: 12; weight: Font.Bold }
    }

    Text {
      width: col.width
      visible: Boolean(root.desktop && root.desktop.has_errors)
      text: "Some settings pending. Apply again."
      color: Theme.error
      wrapMode: Text.WordWrap
      font { family: Theme.fontTag; pixelSize: 12; weight: Font.Bold }
    }
  }
}
