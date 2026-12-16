import QtQuick

WorkshopCard {
  title: "WORKSPACES"
  tone: "secondary"

  WorkshopSwitch { width: parent.width; label: "Show workspaces"; checked: Prefs.option("bar_spaces"); onToggled: on => Theme.setting("bar_spaces", on) }
  WorkshopSlider { width: parent.width; label: "How many"; from: 1; to: 10; value: Prefs.barWorkspaces || 5; onMoved: v => Theme.setting("bar_workspaces", v) }
  WorkshopChoice {
    width: parent.width; label: "Tags"
    options: [
      { value: "", text: "Numbers" },
      { value: "I II III IV V VI VII VIII IX X", text: "Roman" },
      { value: "一 二 三 四 五 六 七 八 九 十", text: "Kanji" },
      { value: "• • • • • • • • • •", text: "Dots" }
    ]
    value: String(Theme.settings.workspace_tags ?? "")
    onPicked: tags => Theme.setting("workspace_tags", tags)
  }
  WorkshopField {
    width: parent.width; placeholder: "Your own, in order: web code chat"
    text: String(Theme.settings.workspace_tags ?? "")
    onTextChanged: if (text !== String(Theme.settings.workspace_tags ?? "")) Theme.setting("workspace_tags", text)
  }
  WorkshopSwitch { width: parent.width; label: "Open windows in the middle"; checked: Prefs.barApps; onToggled: on => Theme.setting("bar_apps", on) }
}
