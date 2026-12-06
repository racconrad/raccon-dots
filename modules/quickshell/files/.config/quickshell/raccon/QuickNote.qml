import QtQuick
import Quickshell
import Quickshell.Io

// Write, press Ctrl+Enter, done: the text is appended to today's file.
Overlay {
  id: root

  title: "QUICK NOTE"
  cardWidth: 520
  property string problem: ""
  // Kept outside this window, so closing it by accident loses nothing.
  property string draft: ""
  signal draftEdited(string text)

  function save() {
    if (!note.text.trim() || writer.running) return;
    root.problem = "";
    writer.stdinEnabled = true;
    writer.running = true;
  }

  Process {
    id: writer
    command: [Quickshell.env("HOME") + "/.local/bin/raccon-note", Prefs.notesDir]
    // The text travels on stdin so it never shows up in the process list.
    onStarted: { write(note.text); stdinEnabled = false; }
    stderr: StdioCollector { id: complaint }
    // The window only closes once the note is on disk.
    onExited: code => { if (code === 0) { root.draftEdited(""); root.closeRequested(); } else root.problem = complaint.text.trim() || "The note could not be saved."; }
  }

  NoteFolder { width: parent.width; visible: Prefs.notesDir === "" }

  Rectangle {
    visible: Prefs.notesDir !== ""
    width: parent.width; height: 180; antialiasing: true
    topLeftRadius: 22; bottomRightRadius: 22; topRightRadius: 6; bottomLeftRadius: 6
    color: Theme.surface_container_highest
    Flickable {
      id: scroll
      anchors { fill: parent; margins: 14 }
      clip: true; contentHeight: note.height
      TextEdit {
        id: note
        width: scroll.width; height: Math.max(implicitHeight, scroll.height)
        wrapMode: TextEdit.Wrap; selectByMouse: true
        color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 15 }
        onVisibleChanged: if (visible) forceActiveFocus()
        Component.onCompleted: {
          text = root.draft;
          cursorPosition = length;
          if (Prefs.notesDir !== "") Qt.callLater(forceActiveFocus);
        }
        onTextChanged: root.draftEdited(text)
        onCursorRectangleChanged: scroll.contentY = Math.max(0, Math.min(cursorRectangle.y, Math.max(scroll.contentY, cursorRectangle.y + cursorRectangle.height - scroll.height)))
        Keys.onPressed: event => {
          if (!(event.modifiers & Qt.ControlModifier) || (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)) return;
          root.save();
          event.accepted = true;
        }
      }
    }
  }

  Text { visible: root.problem !== ""; width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText; text: root.problem; color: Theme.error; font { family: Theme.fontDisplay; pixelSize: 13 } }

  Row {
    visible: Prefs.notesDir !== ""
    spacing: 10
    CutButton { text: "Save"; tone: "primary"; onClicked: root.save() }
    Text { anchors.verticalCenter: parent.verticalCenter; text: "Ctrl+Enter  \u2022  " + Prefs.notesDir; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
  }
}
