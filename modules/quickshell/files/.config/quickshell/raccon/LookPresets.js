.pragma library

// Every preset names all look keys, so switching never leaves leftovers from the previous one.
const KEYS = ["ui_radius", "ui_shadow", "ui_motion", "bar_gap", "bar_opacity", "bar_apps", "windows"];

const PRESETS = [
  { name: "Stock", note: "As shipped", values: {} },
  { name: "Soft", note: "Round, airy, calm", values: { ui_radius: 140, ui_shadow: 3, ui_motion: "calm", bar_gap: 14, windows: { gaps_in: 6, gaps_out: 14, rounding: 16, border: 2, blur: true, blur_size: 9, inactive_opacity: 0.94 } } },
  { name: "Sharp", note: "Square and quick", values: { ui_radius: 15, ui_shadow: 6, ui_motion: "snappy", bar_gap: 4, windows: { gaps_in: 2, gaps_out: 4, rounding: 0, border: 3, shadow: false, anim: 1.6 } } },
  { name: "Loud", note: "Thick frames, deep shadows", values: { ui_radius: 100, ui_shadow: 10, bar_gap: 16, windows: { gaps_in: 10, gaps_out: 22, rounding: 8, border: 6, inactive_opacity: 0.9 } } },
  { name: "Focus", note: "Nothing in the way", values: { ui_radius: 70, ui_shadow: 0, ui_motion: "calm", bar_gap: 2, bar_opacity: 70, bar_apps: false, windows: { gaps_in: 0, gaps_out: 0, rounding: 0, border: 1, blur: false, shadow: false, anim: 0 } } }
];

// The look currently on screen, to be kept as the user's own preset.
function snapshot(settings) {
  const values = {};
  for (const key of KEYS)
    if (settings[key] !== undefined) values[key] = JSON.parse(JSON.stringify(settings[key]));
  return values;
}

function patch(preset) {
  const out = {};
  for (const key of KEYS) out[key] = preset.values[key];
  return out;
}
