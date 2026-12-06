.pragma library

// 0 is fine, 1 deserves a notice, 2 is urgent.
function battery(percent, discharging) {
  if (!discharging) return 0;
  return percent <= 10 ? 2 : percent <= 20 ? 1 : 0;
}

function disk(percent) {
  return percent >= 95 ? 2 : percent >= 90 ? 1 : 0;
}
