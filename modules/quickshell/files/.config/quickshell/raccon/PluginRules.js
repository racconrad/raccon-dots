.pragma library

// A plugin is a folder with a plugin.json. Everything read from it is checked here, so the shell only
// ever sees plain, bounded values.
//   { "name": "Notes", "description": "...", "main": "Main.qml", "visualizers": ["Ribbon"],
//     "launcher": [{ "title": "Open notes", "words": "notes todo", "glyph": "󰎞", "command": "xdg-open ~/notes" }],
//     "settings": [{ "key": "greeting", "label": "Greeting", "type": "choice", "options": ["hi", "yo"], "default": "hi" }] }

const NAME = /^[\w.-]+$/;
const SETTING = /^[a-z][a-z0-9_]{0,23}$/;

function text(value, limit) {
  return typeof value === "string" ? value.slice(0, limit) : "";
}

function command(value) {
  if (typeof value === "string" && value.trim() !== "") return ["sh", "-c", value];
  if (Array.isArray(value) && value.length > 0 && value.every(part => typeof part === "string")) return value;
  return null;
}

function setting(raw) {
  if (!raw || !SETTING.test(raw.key) || !["switch", "choice", "number"].includes(raw.type)) return null;
  const out = { key: raw.key, label: text(raw.label, 60) || raw.key, type: raw.type };
  if (raw.type === "switch") out.default = raw.default === true;
  if (raw.type === "choice") {
    out.options = (Array.isArray(raw.options) ? raw.options : []).filter(o => typeof o === "string").slice(0, 12);
    if (out.options.length === 0) return null;
    out.default = out.options.includes(raw.default) ? raw.default : out.options[0];
  }
  if (raw.type === "number") {
    out.from = Number.isFinite(raw.from) ? raw.from : 0;
    out.to = Number.isFinite(raw.to) && raw.to > out.from ? raw.to : out.from + 100;
    out.default = Number.isFinite(raw.default) ? Math.max(out.from, Math.min(out.to, raw.default)) : out.from;
  }
  return out;
}

function parse(source) {
  let raw;
  try { raw = JSON.parse(source); } catch (e) { return { error: "plugin.json is not valid JSON" }; }
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return { error: "plugin.json must be an object" };
  const list = (value, check) => (Array.isArray(value) ? value : []).filter(check).slice(0, 24);
  return {
    name: text(raw.name, 40),
    description: text(raw.description, 200),
    main: typeof raw.main === "string" && NAME.test(raw.main) && raw.main.endsWith(".qml") ? raw.main : "",
    visualizers: list(raw.visualizers, v => typeof v === "string" && NAME.test(v)),
    launcher: list(raw.launcher, a => a && text(a.title, 60) && command(a.command))
      .map(a => ({ title: text(a.title, 60), words: text(a.words, 120), glyph: text(a.glyph, 4) || "󰐱", argv: command(a.command) })),
    settings: list(raw.settings, () => true).map(setting).filter(s => s !== null)
  };
}

// Where a plugin's setting lives in config.json.
function settingKey(id, key) { return "plugin_" + id.replace(/[^\w]/g, "_") + "_" + key; }
