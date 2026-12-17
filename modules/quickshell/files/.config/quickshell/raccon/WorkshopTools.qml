import QtQuick
import Quickshell
import Quickshell.Io

// The launcher and the capture tools.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2
  readonly property string capture: Quickshell.env("HOME") + "/.local/bin/raccon-capture"
  property string audio: "none"

  Process {
    id: audioProc
    stdout: SplitParser { onRead: line => root.audio = line }
  }
  Component.onCompleted: audioProc.exec([capture, "audio", "get"])

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "LAUNCHER"
      Text {
        width: parent.width; wrapMode: Text.WordWrap
        text: "Super+Space. Type to find apps, open windows and actions. A sum or conversion shows its answer, > runs a command and / or ~ opens a path."
        color: Theme.on_surface; font { family: Theme.fontTag; pixelSize: 13 }
      }
      WorkshopSlider { width: parent.width; label: "Results shown"; from: 3; to: 10; value: Prefs.launcherRows; onMoved: v => Theme.setting("launcher_rows", v) }
      WorkshopSwitch { width: parent.width; label: "Include open windows"; checked: Prefs.launcherWindows; onToggled: on => Theme.setting("launcher_windows", on) }
      WorkshopSwitch { width: parent.width; label: "Offer a web search"; checked: Prefs.launcherWeb; onToggled: on => Theme.setting("launcher_web", on) }
      WorkshopSwitch { width: parent.width; label: "Rank by what you open most"; checked: Prefs.launcherUsage; onToggled: on => Theme.setting("launcher_usage", on) }
    }
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "WEB SEARCH"; tone: "secondary"
      WorkshopChoice {
        width: parent.width; label: "Search engine"
        options: [
          { value: "duckduckgo", text: "DuckDuckGo" }, { value: "google", text: "Google" },
          { value: "brave", text: "Brave" }, { value: "startpage", text: "Startpage" }
        ]
        value: Prefs.launcherEngine
        onPicked: v => Theme.setting("launcher_engine", v)
      }
      Text {
        width: parent.width; wrapMode: Text.WordWrap
        text: "Any other engine: set launcher_engine in ~/.config/raccon/config.json to an https address with %s where the words go."
        color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
      }
    }
    WorkshopCard {
      width: parent.width; title: "SCREEN RECORDING"; tone: "tertiary"
      WorkshopChoice {
        width: parent.width; label: "Record with"
        options: [{ value: "none", text: "No audio" }, { value: "system", text: "Computer audio" }, { value: "mic", text: "Microphone" }]
        value: root.audio
        onPicked: v => audioProc.exec([root.capture, "audio", v])
      }
      Text {
        width: parent.width; wrapMode: Text.WordWrap
        text: "Super+Print starts and stops, Super+Ctrl+Print pauses. Nothing is drawn on a full-screen recording; an area recording shows its frame and controls outside the area."
        color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
      }
    }
  }
}
