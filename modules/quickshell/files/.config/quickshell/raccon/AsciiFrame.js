.pragma library

const SHADES = " .:-=+*#%@";

function noise(x, y) {
  let h = (Math.imul(x, 374761393) + Math.imul(y, 668265263)) >>> 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177) >>> 0;
  return (h ^ (h >>> 16)) >>> 0;
}

// One screen of text: slowly falling dust with the audio spectrum rising from the bottom edge.
// levels holds values between 0 and 1, one per frequency band.
function frame(cols, rows, tick, levels) {
  const tallest = Math.floor(rows * 0.4);
  const out = [];
  for (let y = 0; y < rows; y++) {
    let line = "";
    for (let x = 0; x < cols; x++) {
      const level = levels.length ? levels[Math.floor(x * levels.length / cols)] : 0;
      const height = Math.round(level * tallest);
      const fromBottom = rows - 1 - y;
      if (fromBottom < height) {
        line += SHADES[Math.max(1, Math.round((1 - fromBottom / height) * (SHADES.length - 1)))];
        continue;
      }
      const speed = 1 + noise(x, 7) % 3;
      const dust = noise(x, y - Math.floor(tick * speed / 8)) % 181;
      line += dust === 0 ? "." : dust === 1 ? "'" : " ";
    }
    out.push(line);
  }
  return out.join("\n");
}
