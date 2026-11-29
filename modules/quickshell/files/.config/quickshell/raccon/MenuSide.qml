import QtQuick

Item {
  id: root

  property int page: 0
  property string selected: "auto"
  property string confirmation: ""
  property bool busy: false
  property var desktop: ({})
  property var modes: []
  property var shortcuts: []
  property Component audioPage: Item {}
  property Component wifiPage: Item {}
  property Component bluetoothPage: Item {}
  property Component calendarPage: Item {}
  property Component timerPage: Item {}
  property int renderedPage: 0

  signal backRequested()
  signal selectRequested(string mode)
  signal applyRequested()
  signal confirmRequested(string action)
  signal commandRequested(var args)

  readonly property int panelWidth: 340
  readonly property Item loadedItem: load.item as Item
  readonly property real contentHeight: Math.max(0, loadedItem ? loadedItem.implicitHeight : 0)
  readonly property MenuShortcuts keyboardPage: load.item as MenuShortcuts
  readonly property MenuSearch shortcutSearch: page === 8 ? (keyboardPage ? keyboardPage.searchBar : null) : null
  readonly property Item focusItem: {
    if (page === 8)
      return shortcutSearch ? shortcutSearch.field : null;
    if (page === 2)
      return (load.item as MenuModes) ? (load.item as MenuModes).firstAction : null;
    if (page === 3)
      return (load.item as MenuSession) ? (load.item as MenuSession).firstAction : null;
    return page >= 4 ? externalFocus(loadedItem) : null;
  }

  width: page >= 2 && contentHeight > 0 ? panelWidth : 0
  // Pages report their own height.
  height: Math.min(520, contentHeight + 38)
  visible: (page >= 2 && contentHeight > 0) || width > 0
  enabled: page >= 2
  clip: true

  onPageChanged: {
    if (page >= 2)
      renderedPage = page;
    else if (width === 0)
      renderedPage = 0;
  }
  Component.onCompleted: if (page >= 2) renderedPage = page
  onWidthChanged: if (width === 0 && page < 2) renderedPage = 0

  Behavior on width {
    enabled: Theme.animations
    NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic }
  }

  function externalFocus(item) { return item ? item.initialFocusItem : null; }
  function focusFirstShortcut() { return page === 8 && (keyboardPage ? keyboardPage.focusFirst() : false); }
  function focusFirstAction() { if (page === 3) { const s = load.item as MenuSession; if (s) s.restoreFocus(); } }
  function clearShortcutQuery() { return page === 8 && (keyboardPage ? keyboardPage.clearQuery() : false); }

  readonly property real sheetW: root.panelWidth - 14
  readonly property real sheetH: root.height - 14

  Panel {
    id: sheet
    width: root.sheetW
    height: root.sheetH

    Loader {
      id: load
      x: 14; y: 14
      width: parent.width - 28; height: parent.height - 28
      sourceComponent: [null, null, power, session, root.audioPage, root.wifiPage, root.bluetoothPage,
        root.calendarPage, keys, root.timerPage, config][root.renderedPage] ?? null
      onLoaded: fadeIn.restart()
      // The page slides in from the left edge of the panel and settles with a bounce.
      ParallelAnimation {
        id: fadeIn
        NumberAnimation { target: load; property: "opacity"; from: 0; to: 1; duration: 200; easing.type: Easing.OutQuad }
        NumberAnimation { target: load; property: "x"; from: -36; to: 14; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.5 }
      }
    }
  }

  Component {
    id: power
    MenuModes {
      desktop: root.desktop
      modes: root.modes
      busy: root.busy
      selected: root.selected
      onSelectRequested: mode => root.selectRequested(mode)
      onApplyRequested: root.applyRequested()
    }
  }
  Component {
    id: session
    MenuSession {
      confirmation: root.confirmation
      busy: root.busy
      onBackRequested: root.backRequested()
      onConfirmRequested: action => root.confirmRequested(action)
      onCommandRequested: args => root.commandRequested(args)
    }
  }
  Component {
    id: config
    MenuConfig { desktop: root.desktop }
  }
  Component {
    id: keys
    MenuShortcuts { sections: root.shortcuts; ascii: root.desktop.ascii ?? false }
  }
}
