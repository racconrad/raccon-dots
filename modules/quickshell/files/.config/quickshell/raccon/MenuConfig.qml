import QtQuick

// Menu preferences, one short tab per topic, stored in ~/.config/raccon/config.json through Theme.setting.
// Everything finer (bar order, window looks, colours) lives in the Workshop.
Item {
  id: root

  property var desktop: ({})
  property string section: "bar"
  readonly property Item initialFocusItem: null

  implicitWidth: 358
  // Fixed so the tabs never move when one section is shorter than another.
  implicitHeight: 560

  ConfigChoice {
    id: tabs
    width: parent.width; stretch: true
    options: [{ value: "bar", label: "Bar" }, { value: "desktop", label: "Desktop" }, { value: "lock", label: "Lock" }, { value: "alerts", label: "Alerts" }, { value: "you", label: "You" }]
    current: root.section
    onPicked: value => { root.section = value; page.contentY = 0; }
  }

  Flickable {
    id: page
    anchors { left: parent.left; right: parent.right; top: tabs.bottom; topMargin: 10; bottom: links.top; bottomMargin: 10 }
    contentWidth: width; contentHeight: sections.implicitHeight
    clip: true; boundsBehavior: Flickable.StopAtBounds

    Column {
      id: sections
      width: parent.width

      ConfigBar { width: parent.width; visible: root.section === "bar" }
      ConfigDesktop { width: parent.width; visible: root.section === "desktop" }
      ConfigLock { width: parent.width; visible: root.section === "lock" }
      ConfigAlerts { width: parent.width; visible: root.section === "alerts" }
      ConfigUser { width: parent.width; visible: root.section === "you"; desktop: root.desktop }
    }
  }

  ConfigLinks { id: links; width: parent.width; anchors.bottom: parent.bottom }
}
