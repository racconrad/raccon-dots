import QtQuick
import Quickshell
import Quickshell.Io

// Talks to `desktop-style colors`. The draft is only previewed until an action saves it.
Item {
  id: root

  property var info: null
  property var draft: ({})
  property string problem: ""
  property var queue: []
  readonly property bool busy: worker.running
  readonly property bool live: Theme.settings.colors_live !== false
  property string sentDraft: ""
  readonly property bool changed: Object.keys(draft).length > 0

  function value(key, fallback) {
    if (draft[key] !== undefined) return draft[key];
    if (!info) return fallback;
    return key === "scheme" ? info.scheme : info.recipe[key];
  }
  function set(key, wanted) {
    draft = Object.assign({}, draft, { [key]: wanted });
    debounce.restart();
  }
  function discard() { draft = ({}); request("show", {}); }

  function request(action, argument) {
    // Only the newest preview or recipe matters; other saving actions are never dropped.
    const kept = action === "show" || action === "recipe" ? queue.filter(item => item.action !== action) : queue;
    queue = kept.concat([{ action: action, argument: argument }]);
    advance();
  }
  function advance() {
    if (worker.running || !queue.length) return;
    const next = queue[0];
    queue = queue.slice(1);
    worker.action = next.action;
    sentDraft = JSON.stringify(draft);
    worker.command = ["sh", "-c", 'exec "$HOME/.local/bin/desktop-style" colors "$@"', "sh", next.action, JSON.stringify(next.argument)];
    worker.running = true;
  }

  Timer { id: debounce; interval: root.live ? 600 : 300; onTriggered: root.request(root.live ? "recipe" : "show", root.draft) }

  Process {
    id: worker
    property string action: "show"
    stdout: StdioCollector { id: out; waitForEnd: true }
    stderr: StdioCollector { id: err; waitForEnd: true }
    onExited: code => {
      if (code === 0) {
        try {
          root.info = JSON.parse(out.text.trim().split("\n").pop());
          root.problem = "";
          // A change made while this ran is still waiting to be sent.
          if (action !== "show" && JSON.stringify(root.draft) === root.sentDraft) root.draft = ({});
        } catch (_) { root.problem = "The style engine answered with something unreadable."; }
      } else root.problem = code === 127 ? "Install the desktop-styles module to use the colour studio." : err.text.trim().split("\n").pop();
      Qt.callLater(root.advance);
    }
  }

  Component.onCompleted: request("show", {})
}
