import QtQuick

// Where quick notes are written. Empty until the user chooses, so nothing is created on its own.
Column {
  id: root
  spacing: 6

  Text { text: "Notes folder"; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
  Rectangle {
    width: root.width; height: 34; radius: 17; antialiasing: true
    color: Theme.surface_container_highest
    border.width: field.activeFocus ? 2 : 0; border.color: Theme.primary
    TextInput {
      id: field
      anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
      verticalAlignment: TextInput.AlignVCenter
      clip: true; selectByMouse: true; activeFocusOnTab: true
      text: Prefs.notesDir
      color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14 }
      onAccepted: root.save()
      Text { anchors.verticalCenter: parent.verticalCenter; visible: !field.text; text: "For example ~/Documents/notes"; color: Theme.on_surface_variant; font: field.font }
    }
  }
  CutButton { text: "Use this folder"; tone: "primary"; onClicked: root.save() }

  function save() {
    const folder = field.text.trim();
    // Only a full path or one under home: a bare name would land wherever the shell happens to run.
    if (folder === "" || folder.startsWith("/") || folder.startsWith("~/")) Theme.setting("notes_dir", folder || undefined);
  }
}
