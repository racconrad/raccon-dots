import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
  id: root

  property alias wallpaperHandler: backend.wallpaperHandler
  property alias audioPage: body.audioPage
  property alias wifiPage: body.wifiPage
  property alias bluetoothPage: body.bluetoothPage
  property alias calendarPage: body.calendarPage
  property alias timerPage: body.timerPage
  readonly property alias page: body.page
  signal closeRequested()

  function openPage(index) { body.openPage(index); }

  // Full-screen and transparent so a click anywhere outside the menu dismisses it.
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-menu"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  MouseArea {
    id: outside
    anchors.fill: parent
    acceptedButtons: Qt.AllButtons
    onPressed: mouse => {
      const hit = item => item.contains(item.mapFromItem(outside, mouse.x, mouse.y));
      if (!hit(body.mainRegion) && !hit(body.sideRegion)) root.closeRequested();
    }
  }

  MenuBackend {
    id: backend
    onDismissRequested: root.closeRequested()
  }

  MenuBody {
    id: body
    width: implicitWidth; height: implicitHeight
    // 80 clears the bar plus its margin on whichever edge it sits.
    x: Theme.barPosition === "right" ? root.width - width - 80 : (Theme.barPosition === "left" ? 80 : 16)
    y: Theme.barPosition === "top" ? 80 : root.height - height - (Theme.barPosition === "bottom" ? 74 : 16)
    catalogue: backend.catalogue
    desktop: backend.desktop
    modes: backend.modes
    shortcuts: backend.shortcuts
    busy: backend.busy
    error: backend.error
    onCommandRequested: args => backend.dispatch(args)
    onCloseRequested: root.closeRequested()
  }
}
