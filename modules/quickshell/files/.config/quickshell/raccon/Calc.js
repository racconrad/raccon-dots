.pragma library

// Sums and unit conversions typed in the search box. A small parser: nothing typed is ever evaluated as code.
const UNITS = {
  length: { mm: 0.001, cm: 0.01, m: 1, km: 1000, in: 0.0254, ft: 0.3048, yd: 0.9144, mi: 1609.344 },
  mass: { mg: 0.000001, g: 0.001, kg: 1, oz: 0.028349523125, lb: 0.45359237 },
  data: { kb: 1024, mb: 1048576, gb: 1073741824, tb: 1099511627776 }
};

function format(value) {
  return isFinite(value) ? String(Number(value.toPrecision(10))) : null;
}

function temperature(value, from, to) {
  const celsius = from === "f" ? (value - 32) * 5 / 9 : from === "k" ? value - 273.15 : value;
  return to === "f" ? celsius * 9 / 5 + 32 : to === "k" ? celsius + 273.15 : celsius;
}

function convert(text) {
  const match = /^(-?\d+(?:\.\d+)?)\s*°?([a-z]+)\s+(?:to|in|a|en)\s+°?([a-z]+)$/.exec(text);
  if (!match) return null;
  const [, amount, from, to] = match;
  const degrees = ["c", "f", "k"];
  let value = null;
  if (degrees.includes(from) && degrees.includes(to)) value = temperature(Number(amount), from, to);
  for (const kind in UNITS)
    if (UNITS[kind][from] && UNITS[kind][to]) value = Number(amount) * UNITS[kind][from] / UNITS[kind][to];
  return value === null ? null : (format(value) === null ? null : format(value) + " " + to);
}

function sum(text) {
  const tokens = text.match(/\d+(?:\.\d+)?|[-+*\/%^()]|\S/g) || [];
  if (tokens.length < 3 || tokens.some(t => !/^(\d|[-+*\/%^()])/.test(t))) return null;
  let at = 0;
  let bad = false;
  const next = () => tokens[at++];
  const peek = () => tokens[at];
  function atom() {
    const token = next();
    if (token === "-") return -power();
    if (token === "(") {
      const inner = expression();
      if (next() !== ")") bad = true;
      return inner;
    }
    if (!/^\d/.test(token || "")) bad = true;
    return Number(token);
  }
  function power() {
    const base = atom();
    if (peek() !== "^") return base;
    next();
    return Math.pow(base, power());
  }
  function term() {
    let value = power();
    while (["*", "/", "%"].includes(peek())) {
      const op = next();
      const other = power();
      value = op === "*" ? value * other : op === "/" ? value / other : value % other;
    }
    return value;
  }
  function expression() {
    let value = term();
    while (peek() === "+" || peek() === "-") value = next() === "+" ? value + term() : value - term();
    return value;
  }
  const result = expression();
  return bad || at !== tokens.length ? null : format(result);
}

function evaluate(query) {
  const text = String(query).trim().toLowerCase().replace(/,/g, ".");
  if (!text || text.length > 120) return null;
  return convert(text) ?? sum(text);
}
