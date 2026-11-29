import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Full-screen clipboard history (cliphist) with search, kind filters and pinned entries that survive a wipe.
PanelWindow {
  id: root
  signal closeRequested

  property var history: []
  property var pins: []
  property string filter: "all"
  property string query: ""
  property bool closing: false
  property bool clearArmed: false
  readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/raccon-clip"
  readonly property string pinBin: Quickshell.env("HOME") + "/.local/bin/raccon-clip-pins"

  // Pinned entries first, then history; the filter and the search apply to both.
  readonly property var shown: {
    const q = query.trim().toLowerCase();
    const keep = e => (filter === "image" ? e.image : (filter === "text" ? !e.image : true)) && (!q || (!e.image && e.preview.toLowerCase().includes(q)));
    const pinned = pins.map(p => ({ pin: true, key: p.key, preview: p.preview, image: p.kind === "image", file: p.file ?? "" }));
    const rest = filter === "pinned" ? [] : history;
    return pinned.concat(rest).filter(keep).map((e, i) => Object.assign({ slot: i }, e));
  }

  function dismiss() { if (!closing) { closing = true; closeTimer.start(); } }
  function pick(e) {
    if (e.pin) Quickshell.execDetached([pinBin, "copy", e.key]);
    else Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", String(e.id)]);
    dismiss();
  }
  function togglePin(e) {
    Quickshell.execDetached([pinBin, e.pin ? "remove" : "add", e.pin ? e.key : String(e.id)]);
    reload.start();
  }
  function remove(e) {
    if (e.pin) Quickshell.execDetached([pinBin, "remove", e.key]);
    else Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" | cliphist delete', "sh", e.raw]);
    reload.start();
  }
  function refresh() { lister.running = true; pinner.running = true; }
  function parse(text) {
    return text.split("\n").filter(l => l.length).slice(0, 60).map(raw => {
      const tab = raw.indexOf("\t");
      const body = raw.slice(tab + 1);
      return { raw, id: parseInt(raw.slice(0, tab)), preview: body, image: /^\[\[ binary data .*(png|jpe?g|bmp|webp)/i.test(body) };
    });
  }
  // Size classes keep the mosaic uneven: long text and images get bigger windows.
  function sizeOf(e) {
    if (e.image) return [260, 190];
    const n = e.preview.length;
    return n > 160 ? [330, 170] : (n > 60 ? [250, 130] : [190, 96]);
  }

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-clipboard"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Timer { id: closeTimer; interval: 320; onTriggered: root.closeRequested() }
  Timer { id: reload; interval: 350; onTriggered: root.refresh() }
  Shortcut { sequence: "Escape"; onActivated: { if (root.query) search.text = ""; else root.dismiss(); } }

  Process {
    id: lister
    running: true
    command: ["cliphist", "list"]
    stdout: StdioCollector { onStreamFinished: root.history = root.parse(text) }
  }
  Process {
    id: pinner
    running: true
    command: [root.pinBin, "list"]
    stdout: StdioCollector { onStreamFinished: { try { root.pins = JSON.parse(text); } catch (e) { root.pins = []; } } }
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 360; easing.type: Easing.OutCubic }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

  Item {
    id: stage
    anchors { fill: parent; leftMargin: parent.width * 0.1; rightMargin: parent.width * 0.1 }
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 260 } }

    Row {
      id: bar
      y: 34; spacing: 10
      Sticker { anchors.verticalCenter: parent.verticalCenter; text: "CLIPBOARD"; tone: "paper"; tilt: -3 }

      Rectangle {
        width: 300; height: 38; radius: 19; antialiasing: true
        color: Qt.alpha(Theme.surface_container_high, 0.9)
        border.width: search.activeFocus ? 2 : 0; border.color: Theme.primary
        Text { x: 14; anchors.verticalCenter: parent.verticalCenter; text: ""; color: Theme.on_surface_variant; font.family: Theme.iconFont; font.pixelSize: 17 }
        TextInput {
          id: search
          anchors { fill: parent; leftMargin: 40; rightMargin: 14 }
          verticalAlignment: TextInput.AlignVCenter; clip: true
          color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 15; weight: Font.DemiBold }
          Component.onCompleted: forceActiveFocus()
          onTextChanged: root.query = text
          Text { anchors.verticalCenter: parent.verticalCenter; visible: !search.text; text: "Search text"; color: Theme.on_surface_variant; font: search.font }
        }
      }

      ClipChip { icon: ""; text: "All"; active: root.filter === "all"; onClicked: root.filter = "all" }
      ClipChip { icon: ""; text: "Text"; active: root.filter === "text"; tone: "secondary"; onClicked: root.filter = "text" }
      ClipChip { icon: ""; text: "Images"; active: root.filter === "image"; tone: "tertiary"; onClicked: root.filter = "image" }
      ClipChip { icon: ""; text: "Pinned"; active: root.filter === "pinned"; onClicked: root.filter = "pinned" }
    }

    ClipChip {
      anchors { right: parent.right; top: bar.top }
      icon: ""; tone: "error"; active: root.clearArmed
      text: root.clearArmed ? "Tap again: clear history" : "Clear history"
      onClicked: {
        if (!root.clearArmed) { root.clearArmed = true; return; }
        Quickshell.execDetached(["cliphist", "wipe"]);
        root.clearArmed = false;
        root.history = [];
      }
    }

    Flickable {
      anchors { fill: parent; topMargin: 110; bottomMargin: 40 }
      contentHeight: flow.height + 20
      clip: true

      Flow {
        id: flow
        width: parent.width
        spacing: 20
        Repeater {
          model: root.shown
          ClipTile {
            id: tile
            required property var modelData
            width: root.sizeOf(modelData)[0]; height: root.sizeOf(modelData)[1]
            raw: modelData.raw ?? ""; entryId: modelData.id ?? 0; preview: modelData.preview; slot: modelData.slot
            pinned: modelData.pin === true
            imagePath: modelData.image ? (modelData.pin ? modelData.file : thumb.path) : ""
            PopIn { target: tile; mode: "drop"; delay: Math.min(modelData.slot, 12) * 40; from: 1; dy: -70; spin: [3, -4, 2, -3][modelData.slot % 4] }
            onPicked: root.pick(modelData)
            onPinToggled: root.togglePin(modelData)
            onRemoved: root.remove(modelData)

            Process {
              id: thumb
              property string path: ""
              running: modelData.image && !modelData.pin
              command: ["sh", "-c", 'mkdir -p "$1"; f="$1/$2.png"; [ -s "$f" ] || cliphist decode "$2" > "$f"; printf "%s" "$f"', "sh", root.cacheDir, String(modelData.id)]
              stdout: StdioCollector { onStreamFinished: thumb.path = text }
            }
          }
        }
      }

      Text {
        anchors.centerIn: parent; visible: root.shown.length === 0
        text: root.filter === "pinned" ? "Nothing pinned yet. Hover an entry and press the star." : "Nothing here."
        color: Theme.on_surface_variant; font { family: Theme.fontDisplay; pixelSize: 18; weight: 700 }
      }
    }
  }
}
