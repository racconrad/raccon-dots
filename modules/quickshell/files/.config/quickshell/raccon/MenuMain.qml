import QtQuick
import QtQuick.Layouts
import Quickshell
import "Calc.js" as Calc

Item {
  id: root

  property var desktop: ({})
  property var catalogue: ({})
  property bool editing: false
  property int page: 0
  property string query: ""
  property string error: ""
  property alias searchBar: search
  property alias searchField: search.field
  readonly property bool ascii: desktop.ascii ?? false
  readonly property var results: {
    const words = search.words(query);
    const entries = catalogue.search ?? [];
    return words.length ? entries.filter(app => words.every(word => (app.search ?? "").includes(word))) : entries;
  }

  readonly property string answer: Prefs.calculator ? (Calc.evaluate(query) ?? "") : ""
  function copyAnswer() {
    Quickshell.execDetached(["wl-copy", "--", root.answer]);
    root.closeRequested();
  }

  signal editRequested(); signal closeRequested(); signal pageRequested(int page)
  signal searchEdited(string text); signal activated(var app); signal commandRequested(var args)

  width: 468; height: 416

  // Deploy: the panel rises into place. Offset and fade only, never a scale, so text is not stretched mid-animation.
  property real unfold: Theme.animations ? 0 : 1
  opacity: Math.min(1, unfold * 3)
  // Grows out of the bar corner it opens from; uniform, so text stays undistorted.
  transform: Scale { origin.x: 0; origin.y: root.height; xScale: 0.88 + 0.12 * root.unfold; yScale: xScale }

  function tileAt(index) { return home.tileAt(index); }
  function focusFirst() {
    if (page === 1) return apps.focusResult(0);
    const tile = home.favorites.map((_, index) => tileAt(index)).find(button => button && button.enabled);
    if (!tile) return false;
    tile.forceActiveFocus(Qt.TabFocusReason);
    return true;
  }

  Component.onCompleted: if (Theme.animations) unfoldAnim.start()
  NumberAnimation { id: unfoldAnim; target: root; property: "unfold"; to: 1; duration: 460; easing.type: Easing.OutBack; easing.overshoot: 1.5 }

  readonly property real sheetW: root.width - 10
  readonly property real sheetH: root.height - 10

  Panel {
    id: frontSheet
    width: root.sheetW; height: root.sheetH

    ColumnLayout {
      id: content
      anchors.fill: parent; anchors.margins: 12; spacing: 6

      MenuHeader {
        Layout.fillWidth: true
        title: root.ascii ? "[ " + (root.desktop.user ?? "") + " ]" : (root.desktop.user ?? "")
        avatar: Theme.avatarPath || (root.desktop.has_avatar ? (root.desktop.avatar ?? "") : "")
        avatarShown: Theme.avatarShown; initial: (root.desktop.user ?? "?").charAt(0).toUpperCase()
        canEdit: root.page === 0; editing: root.editing
        onEditRequested: root.editRequested(); onCloseRequested: root.closeRequested()
        onPageRequested: p => root.pageRequested(p)
      }

      MenuSearch {
        id: search
        Layout.fillWidth: true; field.objectName: "menuAppSearch"
        text: root.query; ascii: root.ascii
        onEdited: value => { root.searchEdited(value); apps.resetPosition(); }
        onAccepted: {
          if (root.answer) root.copyAnswer();
          else if (root.results.length) root.activated(root.results[0]);
          else if (root.page !== 1) root.pageRequested(1);
        }
      }

      MenuCalc {
        Layout.fillWidth: true; visible: root.answer !== ""
        result: root.answer; onCopied: root.copyAnswer()
      }
      Item { Layout.fillHeight: true; visible: root.answer !== "" }

      MenuHome {
        id: home
        Layout.fillWidth: true; Layout.fillHeight: true
        visible: root.page !== 1 && root.answer === ""; editing: root.editing; catalogue: root.catalogue
        onActivated: app => root.activated(app); onCommandRequested: args => root.commandRequested(args)
        onBrowseRequested: root.pageRequested(1); onPageRequested: p => root.pageRequested(p)
      }

      MenuApps {
        id: apps
        Layout.fillWidth: true; Layout.fillHeight: true
        visible: root.page === 1 && root.answer === ""; results: root.results; editing: root.editing; canAdd: home.canAdd
        onActivated: app => root.activated(app); onCommandRequested: args => root.commandRequested(args)
      }

      Text {
        Layout.fillWidth: true; visible: root.error.length > 0
        text: root.error; textFormat: Text.PlainText; wrapMode: Text.Wrap
        color: Theme.error; font.family: Theme.fontDisplay; font.pixelSize: 12
      }

    }
  }
}
