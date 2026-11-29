import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Desktop profiles picker: saved combinations of wallpaper, colour scheme, power mode and display mode.
PanelWindow {
  id: root
  signal closeRequested

  property var profiles: []
  property string armedName: ""
  property bool closing: false
  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/raccon-profile"

  function dismiss() { if (!closing) { closing = true; closeTimer.start(); } }
  function refresh() { lister.running = true; }
  function save(name) {
    if (!/^[A-Za-z0-9_-]{1,32}$/.test(name)) return;
    Quickshell.execDetached([bin, "save", name]);
    refreshTimer.start();
  }
  function remove(name) {
    if (armedName !== name) { armedName = name; return; }
    Quickshell.execDetached([bin, "delete", name]);
    armedName = "";
    refreshTimer.start();
  }

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-profiles"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Timer { id: closeTimer; interval: 320; onTriggered: root.closeRequested() }
  Timer { id: refreshTimer; interval: 400; onTriggered: root.refresh() }
  Shortcut { sequence: "Escape"; onActivated: { if (root.armedName) root.armedName = ""; else root.dismiss(); } }

  Process {
    id: lister
    running: true
    command: [root.bin, "list"]
    stdout: StdioCollector { onStreamFinished: { try { root.profiles = JSON.parse(text); } catch (e) { root.profiles = []; } } }
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

  Flow {
    anchors.centerIn: parent
    width: Math.min(parent.width * 0.8, 1000)
    spacing: 26
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 260 } }

    Repeater {
      model: root.profiles
      ProfileTile {
        id: tile
        required property var modelData
        required property int index
        width: index === 0 ? 300 : 230; height: index === 0 ? 220 : 180
        profile: modelData; slot: index; armed: root.armedName === modelData.name
        PopIn { target: tile; mode: "flip"; delay: index * 80; from: 0.9; spin: 50 }
        onPicked: { Quickshell.execDetached([root.bin, "load", modelData.name]); root.dismiss(); }
        onRemoved: root.remove(modelData.name)
      }
    }

    // Save the current look under a name typed here.
    Item {
      id: saveTile
      width: 250; height: 130
      rotation: 1.5
      PopIn { target: saveTile; mode: "elastic"; delay: root.profiles.length * 80; from: 0.8 }
      Rectangle { x: 6; y: 6; width: parent.width; height: parent.height; radius: 36; topRightRadius: 12; antialiasing: true; color: Theme.tone("primary").shadow }
      Rectangle {
        anchors.fill: parent; radius: 36; topRightRadius: 12; antialiasing: true; color: Theme.tone("primary").bg
        Text {
          x: 20; y: 14; text: "SAVE CURRENT"; color: Theme.tone("primary").fg
          font { family: Theme.fontDisplay; pixelSize: 16; weight: 800; letterSpacing: 1 }
        }
        Rectangle {
          anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 16 }
          height: 38; radius: 19; antialiasing: true; color: Qt.alpha(Theme.surface, 0.5)
          border.width: nameInput.activeFocus ? 2 : 0; border.color: Theme.primary
          TextInput {
            id: nameInput
            anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
            verticalAlignment: TextInput.AlignVCenter; clip: true; maximumLength: 32
            color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 15; weight: Font.DemiBold }
            Component.onCompleted: forceActiveFocus()
            onAccepted: { root.save(text); text = ""; }
            Text {
              anchors.verticalCenter: parent.verticalCenter; visible: !nameInput.text
              text: "Name, then Enter"; color: Theme.on_surface_variant; font: nameInput.font
            }
          }
        }
      }
    }
  }

  Sticker { x: parent.width * 0.1; y: 40; text: "PROFILES"; tone: "paper"; tilt: -3 }
}
