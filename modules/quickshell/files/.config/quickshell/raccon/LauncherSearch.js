.pragma library
.import "Calc.js" as Calc

// Turns what was typed into ranked rows. Plain data in, plain data out: no shell, no files.
// A row is { kind, title, detail, glyph, entry, argv, danger }. `entry` is a desktop entry, `argv` a command.

const ENGINES = {
  duckduckgo: "https://duckduckgo.com/?q=%s", google: "https://www.google.com/search?q=%s",
  brave: "https://search.brave.com/search?q=%s", startpage: "https://www.startpage.com/do/search?q=%s"
};

function actions(home) {
  const session = id => [home + "/.local/bin/desktop-menu", "session-action", id];
  const ipc = (...rest) => ["qs", "-c", "raccon", "ipc", "call", ...rest];
  return [
    { title: "Lock screen", words: "lock screen", glyph: "󰌾", argv: ipc("raccon", "lock") },
    { title: "Sleep", words: "sleep suspend", glyph: "󰒲", argv: session("suspend") },
    { title: "Log out", words: "log out logout exit", glyph: "󰍃", argv: session("logout"), danger: true },
    { title: "Restart", words: "restart reboot", glyph: "󰜉", argv: session("reboot"), danger: true },
    { title: "Shut down", words: "shut down poweroff", glyph: "󰐥", argv: session("poweroff"), danger: true },
    { title: "Screenshot an area", words: "screenshot capture area", glyph: "󰆞", argv: [home + "/.local/bin/raccon-capture", "shot", "area"] },
    { title: "Record the screen", words: "record recording screen video", glyph: "󰑊", argv: ipc("raccon", "open", "capture") },
    { title: "Wallpapers", words: "wallpaper background", glyph: "󰸉", argv: ipc("raccon", "toggle", "wallpaper") },
    { title: "Emoji", words: "emoji symbols", glyph: "󰞅", argv: ipc("raccon", "toggle", "emoji") },
    { title: "Clipboard history", words: "clipboard paste history", glyph: "󰅍", argv: ipc("raccon", "toggle", "clipboard") },
    { title: "Settings", words: "settings workshop config preferences", glyph: "󰒓", argv: ipc("extras", "open", "workshop") },
    { title: "System monitor", words: "system monitor cpu memory", glyph: "󰍛", argv: ipc("extras", "open", "system") },
    { title: "Quick note", words: "note notes write", glyph: "󰎞", argv: ipc("extras", "open", "note") },
    { title: "About", words: "about version raccon", glyph: "󰋽", argv: ipc("extras", "open", "about") }
  ];
}

// 0 means no match. Whole-word starts beat the middle of a word; shorter names beat longer ones.
function score(text, words) {
  const hay = String(text).toLowerCase();
  let total = 0;
  for (const word of words) {
    const at = hay.indexOf(word);
    if (at < 0) return 0;
    total += at === 0 ? 100 : (hay[at - 1] === " " ? 70 : 30);
  }
  return total - Math.min(hay.length, 40) / 10;
}

function build(query, ctx) {
  const text = String(query).trim();
  const out = [];
  if (text.startsWith(">")) {
    const command = text.slice(1).trim();
    return command ? [{ kind: "Command", title: command, detail: "Run in a shell", glyph: "", argv: ["sh", "-c", command] }] : [];
  }
  if ((text.startsWith("/") || text.startsWith("~")) && ctx.home)
    return [{ kind: "Path", title: text, detail: "Open", glyph: "󰉋", argv: ["xdg-open", text.replace(/^~/, ctx.home)] }];

  const words = text.toLowerCase().split(/\s+/).filter(w => w);
  if (ctx.calculator) {
    const answer = Calc.evaluate(text);
    if (answer !== null && /[\d]/.test(text) && /[-+*/^%]|\s(to|in|a|en)\s/.test(text))
      out.push({ kind: "Answer", title: String(answer), detail: "Press Enter to copy", glyph: "󰃬", argv: ["wl-copy", String(answer)] });
  }
  const ranked = [];
  for (const entry of ctx.apps) {
    if (entry.noDisplay) continue;
    const base = words.length ? score(entry.name + " " + (entry.keywords || []).join(" ") + " " + (entry.genericName || ""), words) : 0;
    const used = ctx.usage[entry.id] || 0;
    if (words.length && base === 0) continue;
    if (!words.length && used === 0) continue;
    ranked.push({ rank: base + Math.min(used, 20) * 2, row: { kind: "App", title: entry.name, detail: entry.genericName || entry.comment || "", glyph: "󰀻", entry: entry } });
  }
  ranked.sort((a, b) => b.rank - a.rank);
  out.push(...ranked.map(r => r.row));
  if (words.length) {
    for (const action of actions(ctx.home)) if (score(action.title + " " + action.words, words) > 0)
      out.push({ kind: "Action", title: action.title, detail: action.danger ? "Press Enter twice" : "", glyph: action.glyph, argv: action.argv, danger: action.danger === true });
    for (const item of ctx.plugins || []) if (score(item.title + " " + item.words, words) > 0)
      out.push({ kind: "Plugin", title: item.title, detail: item.plugin, glyph: item.glyph, argv: item.argv });
    for (const win of ctx.windows) if (score(win.title + " " + win.app, words) > 0)
      out.push({ kind: "Window", title: win.title || win.app, detail: win.app, glyph: "󰖯", argv: ["hyprctl", "dispatch", "focuswindow", "address:" + win.address] });
  }
  if (words.length && ctx.web) {
    const url = (ENGINES[ctx.engine] || ctx.engine || ENGINES.duckduckgo).replace("%s", encodeURIComponent(text));
    const web = { kind: "Web", title: "Search the web for “" + text + "”", detail: "", glyph: "󰖟", argv: ["xdg-open", url] };
    return out.slice(0, ctx.rows - 1).concat([web]);
  }
  return out.slice(0, ctx.rows);
}
