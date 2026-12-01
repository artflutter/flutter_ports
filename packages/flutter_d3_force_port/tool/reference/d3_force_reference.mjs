// Original code, not ported from d3-force: Node.js reference generator.
//
// Run from the repo root with the reference engine (Node.js v24.22.1):
//   node packages/flutter_d3_force_port/tool/reference/d3_force_reference.mjs
// It writes packages/flutter_d3_force_port/test/port/d3_force_reference.dart:
// each case as data (nodes, forces, steps) and, after each tick, alpha and
// the x, y, vx and vy of each node, from the pinned upstream sources.

import fs from "node:fs";
import {registerHooks} from "node:module";
import path from "node:path";
import {fileURLToPath, pathToFileURL} from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.resolve(here, "../..");
const repo = path.resolve(pkg, "../..");
const urls = Object.fromEntries(
  ["d3-dispatch", "d3-quadtree", "d3-timer"].map((name) => [
    name,
    pathToFileURL(path.join(repo, `third_party/${name}/src/index.js`)).href,
  ]),
);
registerHooks({
  resolve(specifier, context, nextResolve) {
    if (urls[specifier]) return {shortCircuit: true, url: urls[specifier]};
    return nextResolve(specifier, context);
  },
});
const d3 = await import(pathToFileURL(path.join(repo, "third_party/d3-force/src/index.js")).href);

// A seeded generator of the start values of the cases (not the simulation).
function seeded(seed) {
  let s = seed >>> 0;
  return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296;
}

const num = (x) => {
  if (x === undefined || x === null || Number.isNaN(x)) return "double.nan";
  if (x === Infinity) return "double.infinity";
  if (x === -Infinity) return "double.negativeInfinity";
  if (Object.is(x, -0)) return "-0.0";
  return String(x);
};
// The text of a number that double.parse reads back exactly.
const text = (x) => (x === undefined || x === null ? "NaN" : Object.is(x, -0) ? "-0" : String(x));
const texts = (a) => a.map(text).join(" ");
const nums = (a) => `parseDoubles('${texts(a)}')`;
const opt = (x) => (x === undefined ? "null" : num(x));
const value = (v) => (Array.isArray(v) ? `RefValues(${nums(v)})` : `RefConst(${num(v)})`);
const optValue = (v) => (v === undefined ? "null" : value(v));
const accessor = (v) => (Array.isArray(v) ? (d, i) => v[i] : +v);

function randomNodes(n, seed, {spread = 200, velocity = false, fixed = 0} = {}) {
  const r = seeded(seed);
  return Array.from({length: n}, (_, i) => {
    const node = {x: (r() - 0.5) * spread, y: (r() - 0.5) * spread};
    if (velocity) (node.vx = r() - 0.5), (node.vy = r() - 0.5);
    if (fixed && i % fixed === 0) (node.fx = node.x), (node.fy = node.y);
    return node;
  });
}

function treeLinks(n, seed, extra = 0) {
  const r = seeded(seed);
  const links = [];
  for (let i = 1; i < n; ++i) links.push([Math.floor(r() * i), i]);
  for (let k = 0; k < extra; ++k) {
    const s = Math.floor(r() * n);
    let t = Math.floor(r() * n);
    if (t === s) t = (t + 1) % n;
    links.push([s, t]);
  }
  return links;
}

function values(n, seed, lo, hi, nanEvery = 0) {
  const r = seeded(seed);
  return Array.from({length: n}, (_, i) => (nanEvery && i % nanEvery === 3 ? NaN : lo + r() * (hi - lo)));
}

const cases = [];
const add = (c) => cases.push({exact: true, sim: {}, steps: [{tick: 20}], ...c});

add({name: "center", nodes: randomNodes(30, 1), forces: [{name: "center", kind: "center", x: 10, y: -20, strength: 0.8}], steps: [{tick: 5}]});
add({name: "center phyllotaxis", exact: false, nodes: Array.from({length: 40}, () => ({})), forces: [{name: "center", kind: "center"}], steps: [{tick: 5}]});
add({name: "collide constant", nodes: randomNodes(60, 2, {spread: 100}), forces: [{name: "collide", kind: "collide", radius: 6}], steps: [{tick: 30}]});
add({name: "collide accessor", nodes: randomNodes(60, 3, {spread: 100, velocity: true}), forces: [{name: "collide", kind: "collide", radius: values(60, 4, 2, 10), strength: 0.7, iterations: 3}], steps: [{tick: 30}]});
add({
  name: "collide coincident",
  nodes: [...Array.from({length: 10}, () => ({x: 0, y: 0})), ...Array.from({length: 10}, () => ({x: 5, y: 5}))],
  forces: [{name: "collide", kind: "collide", radius: 3}],
  steps: [{tick: 40}],
});
add({
  name: "collide fixed and radius change",
  nodes: randomNodes(30, 5, {spread: 120, fixed: 4}),
  forces: [{name: "collide", kind: "collide", radius: 8}],
  steps: [{tick: 20}, {set: "radius", force: "collide", value: 15}, {tick: 10}],
});
add({name: "link default", nodes: randomNodes(40, 6), forces: [{name: "link", kind: "link", links: treeLinks(40, 7, 10)}], steps: [{tick: 30}]});
add({
  name: "link accessors",
  nodes: randomNodes(40, 8, {velocity: true}),
  forces: [{name: "link", kind: "link", links: treeLinks(40, 9, 15), distance: values(54, 10, 10, 60), strength: 0.5, iterations: 3}],
  steps: [{tick: 30}],
});
add({
  name: "link by id",
  nodes: randomNodes(30, 11),
  forces: [
    {name: "link", kind: "link", byId: true, links: treeLinks(30, 12, 5), strength: values(34, 13, 0.1, 1)},
    {name: "charge", kind: "manyBody"},
  ],
  steps: [{tick: 20}],
});
add({name: "link coincident", nodes: [{x: 1, y: 1}, {x: 1, y: 1}, {x: 3, y: 1}], forces: [{name: "link", kind: "link", links: [[0, 1], [1, 2]]}], steps: [{tick: 10}]});
add({name: "many-body default", nodes: randomNodes(100, 14, {spread: 300}), forces: [{name: "charge", kind: "manyBody"}], steps: [{tick: 30}]});
add({
  name: "many-body parameters",
  nodes: randomNodes(80, 15, {spread: 300, velocity: true}),
  forces: [{name: "charge", kind: "manyBody", strength: values(80, 16, -60, 20), theta: 0.5, distanceMin: 5, distanceMax: 80}],
  steps: [{tick: 30}],
});
add({
  name: "many-body coincident",
  nodes: [...randomNodes(15, 17, {spread: 50}), ...Array.from({length: 8}, () => ({x: 2, y: 3})), {x: 2, y: 3.5}],
  forces: [{name: "charge", kind: "manyBody", strength: -20}],
  steps: [{tick: 20}],
});
add({
  name: "radial",
  nodes: [...randomNodes(49, 18, {spread: 300}), {x: 10, y: -5}],
  forces: [{name: "radial", kind: "radial", radius: values(50, 19, 50, 120, 7), x: 10, y: -5, strength: 0.3}],
  steps: [{tick: 30}],
});
add({
  name: "x and y",
  nodes: randomNodes(50, 20, {spread: 300, velocity: true}),
  forces: [
    {name: "x", kind: "x", x: values(50, 21, -100, 100, 9), strength: values(50, 22, 0.05, 0.5)},
    {name: "y", kind: "y", y: 50, strength: 0.2},
  ],
  steps: [{tick: 30}],
});
add({
  name: "graph",
  nodes: randomNodes(80, 23, {spread: 400}),
  sim: {velocityDecay: 0.3},
  forces: [
    {name: "link", kind: "link", links: treeLinks(80, 24, 30), distance: 20},
    {name: "charge", kind: "manyBody", strength: -40},
    {name: "center", kind: "center", x: 5, y: 5},
    {name: "collide", kind: "collide", radius: 4},
  ],
  steps: [{tick: 30}, {set: "alphaTarget", value: 0.3}, {tick: 30}],
});
add({
  name: "graph phyllotaxis",
  exact: false,
  nodes: Array.from({length: 25}, () => ({})),
  forces: [
    {name: "link", kind: "link", links: treeLinks(25, 25, 5)},
    {name: "charge", kind: "manyBody"},
    {name: "center", kind: "center"},
  ],
  steps: [{tick: 50}],
});
add({
  name: "fixed nodes",
  nodes: randomNodes(40, 26, {spread: 200, fixed: 3}),
  forces: [{name: "charge", kind: "manyBody", strength: -50}, {name: "x", kind: "x"}, {name: "y", kind: "y"}],
  steps: [{tick: 30}],
});
add({
  name: "simulation settings",
  nodes: randomNodes(30, 27, {spread: 100}),
  sim: {alpha: 0.6, alphaMin: 0.01, alphaDecay: 0.05, alphaTarget: 0.2, velocityDecay: 0.2},
  forces: [{name: "charge", kind: "manyBody", strength: -10}, {name: "collide", kind: "collide", radius: 5}],
  steps: [{tick: 15}, {set: "random"}, {set: "strength", force: "charge", value: 15}, {tick: 15}],
});

function build(c) {
  const nodes = c.nodes.map((d) => ({...d}));
  const sim = d3.forceSimulation().stop();
  if (c.sim.alpha !== undefined) sim.alpha(c.sim.alpha);
  if (c.sim.alphaMin !== undefined) sim.alphaMin(c.sim.alphaMin);
  if (c.sim.alphaDecay !== undefined) sim.alphaDecay(c.sim.alphaDecay);
  if (c.sim.alphaTarget !== undefined) sim.alphaTarget(c.sim.alphaTarget);
  if (c.sim.velocityDecay !== undefined) sim.velocityDecay(c.sim.velocityDecay);
  sim.nodes(nodes);
  for (const f of c.forces) {
    let force;
    switch (f.kind) {
      case "center":
        force = d3.forceCenter(f.x, f.y);
        if (f.strength !== undefined) force.strength(f.strength);
        break;
      case "collide":
        force = d3.forceCollide(accessor(f.radius));
        if (f.strength !== undefined) force.strength(f.strength);
        if (f.iterations !== undefined) force.iterations(f.iterations);
        break;
      case "link": {
        const links = f.links.map(([s, t]) => (f.byId ? {source: `n${s}`, target: `n${t}`} : {source: nodes[s], target: nodes[t]}));
        force = d3.forceLink(links);
        if (f.byId) force.id((d) => `n${d.index}`);
        if (f.distance !== undefined) force.distance(accessor(f.distance));
        if (f.strength !== undefined) force.strength(accessor(f.strength));
        if (f.iterations !== undefined) force.iterations(f.iterations);
        break;
      }
      case "manyBody":
        force = d3.forceManyBody();
        if (f.strength !== undefined) force.strength(accessor(f.strength));
        if (f.theta !== undefined) force.theta(f.theta);
        if (f.distanceMin !== undefined) force.distanceMin(f.distanceMin);
        if (f.distanceMax !== undefined) force.distanceMax(f.distanceMax);
        break;
      case "radial":
        force = d3.forceRadial(accessor(f.radius), f.x, f.y);
        if (f.strength !== undefined) force.strength(accessor(f.strength));
        break;
      case "x":
        force = d3.forceX(f.x === undefined ? undefined : accessor(f.x));
        if (f.strength !== undefined) force.strength(accessor(f.strength));
        break;
      case "y":
        force = d3.forceY(f.y === undefined ? undefined : accessor(f.y));
        if (f.strength !== undefined) force.strength(accessor(f.strength));
        break;
    }
    sim.force(f.name, force);
  }
  return {sim, nodes};
}

function frame(sim, nodes) {
  const out = [sim.alpha()];
  for (const d of nodes) out.push(d.x, d.y, d.vx, d.vy);
  return out;
}

function run(c) {
  const {sim, nodes} = build(c);
  const frames = [frame(sim, nodes)];
  for (const step of c.steps) {
    if (step.tick !== undefined) {
      for (let k = 0; k < step.tick; ++k) frames.push(frame(sim.tick(), nodes));
    } else if (step.set === "radius") {
      sim.force(step.force).radius(step.value);
    } else if (step.set === "strength") {
      sim.force(step.force).strength(step.value);
    } else if (step.set === "alphaTarget") {
      sim.alphaTarget(step.value);
    } else if (step.set === "random") {
      sim.randomSource(lcgCopy());
    }
  }
  return frames;
}

// A new d3-force lcg: src/lcg.js is not exported by src/index.js.
function lcgCopy() {
  let s = 1;
  return () => (s = (1664525 * s + 1013904223) % 4294967296) / 4294967296;
}

const forceDart = (f) => {
  switch (f.kind) {
    case "center":
      return `RefCenter(${num(f.x ?? 0)}, ${num(f.y ?? 0)}, strength: ${opt(f.strength)})`;
    case "collide":
      return `RefCollide(${value(f.radius)}, strength: ${opt(f.strength)}, iterations: ${f.iterations ?? "null"})`;
    case "link":
      return `RefLink(<(int, int)>[${f.links.map(([s, t]) => `(${s}, ${t})`).join(", ")}], byId: ${!!f.byId}, distance: ${optValue(f.distance)}, strength: ${optValue(f.strength)}, iterations: ${f.iterations ?? "null"})`;
    case "manyBody":
      return `RefManyBody(strength: ${optValue(f.strength)}, theta: ${opt(f.theta)}, distanceMin: ${opt(f.distanceMin)}, distanceMax: ${opt(f.distanceMax)})`;
    case "radial":
      return `RefRadial(${value(f.radius)}, ${num(f.x ?? 0)}, ${num(f.y ?? 0)}, strength: ${optValue(f.strength)})`;
    case "x":
      return `RefX(${optValue(f.x)}, strength: ${optValue(f.strength)})`;
    case "y":
      return `RefY(${optValue(f.y)}, strength: ${optValue(f.strength)})`;
  }
  throw new Error(f.kind);
};

const stepDart = (s) => {
  if (s.tick !== undefined) return `RefTick(${s.tick})`;
  if (s.set === "radius") return `RefSetRadius('${s.force}', ${num(s.value)})`;
  if (s.set === "strength") return `RefSetStrength('${s.force}', ${num(s.value)})`;
  if (s.set === "alphaTarget") return `RefSetAlphaTarget(${num(s.value)})`;
  if (s.set === "random") return "RefResetRandom()";
  throw new Error(JSON.stringify(s));
};

// A node line: x y vx vy fx fy, with "-" for an undefined fx or fy.
const nodeLine = (d) =>
  `${texts([d.x, d.y, d.vx, d.vy])} ${d.fx === undefined ? "-" : text(d.fx)} ${d.fy === undefined ? "-" : text(d.fy)}`;
const nodesDart = (nodes) => `parseNodes('''\n${nodes.map(nodeLine).join("\n")}\n''')`;

let out = `// Original code, not ported from d3-force: generated reference data.
// GENERATED by tool/reference/d3_force_reference.mjs on Node.js ${process.version} ${process.arch}.
// Do not edit by hand.
// ignore_for_file: lines_longer_than_80_chars, avoid_redundant_argument_values

import 'reference_case.dart';

/// The Node.js version of the reference data.
const String referenceNode = '${process.version} ${process.arch}';

/// The reference cases: each frame is alpha, then x, y, vx and vy of each node.
final List<RefCase> referenceCases = [
`;
for (const c of cases) {
  const frames = run(c);
  const sim = Object.entries(c.sim).map(([k, v]) => `${k}: ${num(v)}`).join(", ");
  out += `  RefCase(
    name: '${c.name}',
    exact: ${c.exact},
    nodes: ${nodesDart(c.nodes)},
    simulation: RefSimulation(${sim}),
    forces: {${c.forces.map((f) => `'${f.name}': ${forceDart(f)}`).join(", ")}},
    steps: [${c.steps.map(stepDart).join(", ")}],
    frames: parseFrames('''
${frames.map(texts).join("\n")}
'''),
  ),
`;
}
out += "];\n";

// simulation.find: random queries on random nodes, with and without radius.
{
  const r = seeded(99);
  const nodes = randomNodes(60, 100, {spread: 200});
  const sim = d3.forceSimulation(nodes.map((d) => ({...d}))).stop();
  const queries = [];
  for (let k = 0; k < 40; ++k) {
    const x = (r() - 0.5) * 240, y = (r() - 0.5) * 240, radius = k % 2 ? r() * 30 : undefined;
    const found = sim.find(x, y, radius);
    queries.push(`(${num(x)}, ${num(y)}, ${opt(radius)}, ${found ? found.index : -1})`);
  }
  out += `
/// The nodes of the find queries.
final List<RefNode> findNodes = ${nodesDart(nodes)};

/// The find queries: x, y, radius and the index of the found node, or -1.
final List<(double, double, double?, int)> findQueries = [
${queries.map((q) => `  ${q},`).join("\n")}
];
`;
}

// The timer-driven run: the number of tick events before end, as step()
// runs them, and the last frame.
{
  const c = cases.find((d) => d.name === "graph");
  const {sim, nodes} = build({...c, sim: {}});
  let ticks = 0;
  do {
    sim.tick();
    ++ticks;
  } while (sim.alpha() >= sim.alphaMin());
  out += `
/// The tick events of the timer-driven run of the case 'graph' with the
/// default simulation settings, before its end event.
const int timerRunTicks = ${ticks};

/// The last frame of the timer-driven run.
final List<double> timerRunFrame = ${nums(frame(sim, nodes))};
`;
}

const file = path.join(pkg, "test/port/d3_force_reference.dart");
fs.writeFileSync(file, out);
console.log(`Wrote ${file}: ${cases.length} cases`);
