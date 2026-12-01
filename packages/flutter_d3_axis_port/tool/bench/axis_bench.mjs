// Original code, not ported from d3-axis: upstream d3-axis benchmark in Node.js.
// Runs the same 10 workloads against pinned third_party/d3-axis/src/axis.js
// and third_party/d3-scale using a lightweight DOM-free mock selection sink.

import {registerHooks} from "node:module";
import path from "node:path";
import {performance} from "node:perf_hooks";
import {fileURLToPath, pathToFileURL} from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, "../../../..");
const urls = Object.fromEntries(
  [
    "internmap",
    "d3-array",
    "d3-color",
    "d3-format",
    "d3-interpolate",
    "d3-time",
    "d3-time-format",
    "d3-scale",
  ].map((name) => [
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

const d3Scale = await import(
  pathToFileURL(path.join(repo, "third_party/d3-scale/src/index.js")).href
);
const d3Axis = await import(
  pathToFileURL(path.join(repo, "third_party/d3-axis/src/index.js")).href
);

// Lightweight mock selection sink that invokes every upstream axis.js callback
// (domain path string, tick transform positions, line/text attributes, and
// label formatting) without jsdom DOM overhead.
function makeMockSelection() {
  let values = [];
  let sum = 0;
  const noopExit = {remove() {}};
  const domainChain = {
    data() { return domainChain; },
    enter() { return domainChain; },
    insert() { return domainChain; },
    merge() { return domainChain; },
    attr(name, v) {
      if (name === "d") sum += v.length;
      return domainChain;
    },
  };
  const lineChain = {
    attr(name, v) {
      if (typeof v === "number") sum += v;
      return lineChain;
    },
    merge() { return lineChain; },
  };
  const textChain = {
    attr(name, v) {
      if (typeof v === "number") sum += v;
      return textChain;
    },
    merge() { return textChain; },
    text(fn) {
      for (let i = 0; i < values.length; i++) {
        sum += String(fn(values[i])).length;
      }
      return textChain;
    },
  };
  const tickChain = {
    data(v) { values = v; return tickChain; },
    order() { return tickChain; },
    exit() { return noopExit; },
    enter() { return tickChain; },
    append(tag) { return tag === "line" ? lineChain : tag === "text" ? textChain : tickChain; },
    select(tag) { return tag === "line" ? lineChain : tag === "text" ? textChain : tickChain; },
    merge() { return tickChain; },
    attr(name, v) {
      if (name === "transform" && typeof v === "function") {
        for (let i = 0; i < values.length; i++) {
          sum += v(values[i]).length;
        }
      }
      return tickChain;
    },
  };
  const root = {
    selectAll(sel) { return sel === ".domain" ? domainChain : tickChain; },
    filter() { return root; },
    attr() { return root; },
    each() { return root; },
    reset() { sum = 0; },
    value() { return sum; },
  };
  return root;
}

const sel = makeMockSelection();

const linScale = d3Scale.scaleLinear().domain([0, 1000]).range([0, 800]);
const linAxis = d3Axis.axisBottom(linScale).ticks(10);

const logScale = d3Scale.scaleLog().domain([1, 10000]).range([400, 0]);
const logAxis = d3Axis.axisLeft(logScale);

const bandScale = d3Scale
  .scaleBand()
  .domain(Array.from({length: 20}, (_, i) => `Cat${i}`))
  .range([0, 800])
  .padding(0.1);
const bandAxis = d3Axis.axisBottom(bandScale);

const timeScale = d3Scale
  .scaleUtc()
  .domain([new Date(Date.UTC(2024, 0, 1)), new Date(Date.UTC(2025, 0, 1))])
  .range([0, 800]);
const timeAxis = d3Axis.axisBottom(timeScale).ticks(8);

const explicitValues = Array.from({length: 50}, (_, i) => i * 20);
const explicitAxis = d3Axis
  .axisBottom(linScale)
  .tickValues(explicitValues)
  .tickFormat((v) => String(Math.trunc(v)));

const topAxis = d3Axis.axisTop(linScale).ticks(8);
const rightAxis = d3Axis.axisRight(d3Scale.scaleLinear().domain([0, 500]).range([400, 0])).ticks(8);
const bottomAxis = d3Axis.axisBottom(linScale).ticks(8);
const leftAxis = d3Axis.axisLeft(d3Scale.scaleLinear().domain([0, 500]).range([400, 0])).ticks(8);

function runUpstream(axis) {
  sel.reset();
  axis(sel);
  return sel.value();
}

const cases = {
  "linear.layout": [12000, () => runUpstream(linAxis)],
  "log.layout": [4000, () => runUpstream(logAxis)],
  "band.layout": [20000, () => runUpstream(bandAxis)],
  "time.layout": [3000, () => runUpstream(timeAxis)],
  "explicit50.layout": [15000, () => runUpstream(explicitAxis)],
  "linear.positions": [15000, () => runUpstream(linAxis)],
  "band.positions": [20000, () => runUpstream(bandAxis)],
  "linear.drawPath": [15000, () => runUpstream(linAxis)],
  "band.drawPath": [20000, () => runUpstream(bandAxis)],
  "four.axes.frame": [
    4000,
    () =>
      runUpstream(topAxis) +
      runUpstream(rightAxis) +
      runUpstream(bottomAxis) +
      runUpstream(leftAxis),
  ],
};

let sink = 0;
for (const [name, [iterations, fn]] of Object.entries(cases)) {
  const tWarm = performance.now();
  while (performance.now() - tWarm < 150) {
    for (let i = 0; i < 64; i++) sink += fn();
  }
  const samples = [];
  for (let batch = 0; batch < 9; batch++) {
    const t0 = performance.now();
    for (let i = 0; i < iterations; i++) sink += fn();
    const dt = performance.now() - t0;
    samples.push((dt * 1e6) / iterations);
  }
  samples.sort((a, b) => a - b);
  console.log(
    JSON.stringify({
      case: name,
      ns: samples[4],
      min: samples[0],
      max: samples[8],
      sink: Number.isFinite(sink) ? 1 : 0,
    }),
  );
}
