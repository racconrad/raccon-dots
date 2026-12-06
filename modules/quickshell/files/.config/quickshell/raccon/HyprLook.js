.pragma library

const RANGES = { gaps_in: [0, 30], gaps_out: [0, 60], border: [0, 10], rounding: [0, 30], blur_size: [1, 16], inactive_opacity: [0.5, 1], anim: [0, 2] };

// Only finite numbers inside their range and real booleans may reach the generated Lua.
function number(values, key) {
  const value = values[key];
  if (typeof value !== "number" || !isFinite(value)) return undefined;
  return Math.max(RANGES[key][0], Math.min(RANGES[key][1], Math.round(value * 100) / 100));
}

function table(pairs) {
  const set = pairs.filter(pair => pair[1] !== undefined);
  return set.length ? "{ " + set.map(pair => pair[0] + " = " + pair[1]).join(", ") + " }" : undefined;
}

function flag(values, key) {
  return typeof values[key] === "boolean" ? values[key] : undefined;
}

function lua(values) {
  const v = values && typeof values === "object" ? values : {};
  const general = table([["gaps_in", number(v, "gaps_in")], ["gaps_out", number(v, "gaps_out")], ["border_size", number(v, "border")]]);
  const decoration = table([
    ["rounding", number(v, "rounding")], ["inactive_opacity", number(v, "inactive_opacity")],
    ["blur", table([["enabled", flag(v, "blur")], ["size", number(v, "blur_size")]])],
    ["shadow", table([["enabled", flag(v, "shadow")]])]
  ]);
  const config = table([["general", general], ["decoration", decoration]]);
  const out = ["-- Written by the Raccon workshop. Your own rules belong in custom.lua, which loads later."];
  if (config) out.push("hl.config(" + config + ")");
  if (number(v, "anim") !== undefined) out.push('require("conf.animations")(' + number(v, "anim") + ")");
  return out.join("\n") + "\n";
}
