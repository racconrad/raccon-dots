.pragma library

// A user widget file. Every field but command is optional.
function parse(text) {
  let d;
  try { d = JSON.parse(text); } catch (e) { return { error: "Invalid JSON" }; }
  if (!d || typeof d.command !== "string" || !d.command.trim()) return { error: "\"command\" is required" };
  const str = v => typeof v === "string" ? v : "";
  return {
    error: "", command: d.command,
    interval: typeof d.interval === "number" && d.interval > 0 ? Math.max(1, d.interval) : 0,
    icon: str(d.icon), label: str(d.label), tooltip: str(d.tooltip),
    click: str(d.click), rightClick: str(d.rightClick), middleClick: str(d.middleClick),
    scrollUp: str(d.scrollUp), scrollDown: str(d.scrollDown)
  };
}

// One output line: plain text, or {"text": "...", "tooltip": "..."} as Waybar scripts print it.
function output(line) {
  let text = line.trim(), tooltip = "";
  if (text.startsWith("{")) {
    try {
      const d = JSON.parse(text);
      text = String(d.text ?? "");
      tooltip = String(d.tooltip ?? "");
    } catch (e) {}
  }
  return { text: text.length > 40 ? text.slice(0, 39) + "…" : text, tooltip: tooltip };
}
