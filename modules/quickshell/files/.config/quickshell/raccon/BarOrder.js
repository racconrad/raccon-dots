.pragma library

// The saved order wins; pieces it does not mention (new in an update) follow their default neighbour.
function normalize(saved, defaults) {
  const order = known(saved, defaults);
  defaults.forEach((id, i) => {
    if (!order.includes(id)) order.splice(i === 0 ? 0 : order.indexOf(defaults[i - 1]) + 1, 0, id);
  });
  return order;
}

// A hand-edited file may hold anything: keep only real piece names, once each.
function known(list, defaults) {
  return (Array.isArray(list) ? list : []).filter((id, i, all) => defaults.includes(id) && all.indexOf(id) === i);
}

function move(order, id, to) {
  const next = order.filter(other => other !== id);
  next.splice(Math.max(0, Math.min(to, next.length)), 0, id);
  return next;
}

function toggle(list, id) {
  return list.includes(id) ? list.filter(other => other !== id) : list.concat(id);
}
