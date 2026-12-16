.pragma library

function speed(bytes) {
  const b = Math.max(0, Math.floor(bytes));
  if (b < 1000) return b + "B";
  const unit = b < 1000000 ? "K" : "M";
  const value = b / (unit === "K" ? 1000 : 1000000);
  return value.toFixed(value >= 100 ? 0 : 1) + unit;
}

// Interface behind the default gateway, from /proc/net/route.
function defaultInterface(route) {
  for (const line of route.split("\n")) {
    const f = line.trim().split(/\s+/);
    if (f.length >= 4 && f[1] === "00000000" && (parseInt(f[3], 16) & 2)) return f[0];
  }
  return "";
}

// Received and sent byte counters of one interface, from /proc/net/dev.
function counters(dev, iface) {
  for (const line of dev.split("\n")) {
    const at = line.indexOf(":");
    if (at < 0 || line.slice(0, at).trim() !== iface) continue;
    const f = line.slice(at + 1).trim().split(/\s+/).map(Number);
    return { rx: f[0], tx: f[8] };
  }
  return null;
}
