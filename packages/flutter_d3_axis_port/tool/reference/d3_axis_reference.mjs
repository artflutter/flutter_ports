// Original code, not ported from d3-axis: Node.js reference generator.
//
// Run from the repo root (UTC, so time cases do not depend on the host):
//   TZ=UTC node packages/flutter_d3_axis_port/tool/reference/d3_axis_reference.mjs
// Writes packages/flutter_d3_axis_port/test/port/d3_axis_reference.dart.

import fs from "node:fs";
import {registerHooks} from "node:module";
import path from "node:path";
import {fileURLToPath, pathToFileURL} from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.resolve(here, "../..");
const repo = path.resolve(pkg, "../..");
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
const d3Time = await import(
  pathToFileURL(path.join(repo, "third_party/d3-time/src/index.js")).href
);
const d3Axis = await import(
  pathToFileURL(path.join(repo, "third_party/d3-axis/src/index.js")).href
);

// Minimal pure-JS selection capture for running third_party/d3-axis/src/axis.js
// directly without jsdom.
function runAxis(axisFn) {
  const result = {
    domainPath: "",
    values: [],
    positions: [],
    labels: [],
    tickLineEnd: 0,
    labelCoord: 0,
    textAnchor: "",
  };

  function makeChain(kind) {
    const chain = {
      data(vals) {
        if (kind === "tick") result.values = Array.from(vals);
        return chain;
      },
      order() {
        return chain;
      },
      exit() {
        return {remove() {}};
      },
      enter() {
        return makeChain(kind + ":enter");
      },
      insert() {
        return makeChain(kind + ":insert");
      },
      append(tag) {
        return makeChain(tag);
      },
      select(tag) {
        return makeChain(tag);
      },
      merge() {
        return chain;
      },
      attr(name, value) {
        if (kind === "domain" && name === "d") {
          result.domainPath = String(value);
        } else if (kind === "tick" && name === "transform" && typeof value === "function") {
          result.positions = result.values.map((d) => {
            const tr = value(d);
            const m = /translate\(([^,]+),([^)]+)\)/.exec(tr);
            if (!m) return NaN;
            return m[1] === "0" && m[2] !== "0" ? Number(m[2]) : Number(m[1] !== "0" ? m[1] : m[2]);
          });
        } else if (kind === "line" && (name === "x2" || name === "y2")) {
          result.tickLineEnd = Number(value);
        } else if (kind === "text" && (name === "x" || name === "y")) {
          result.labelCoord = Number(value);
        } else if (kind === "root" && name === "text-anchor") {
          result.textAnchor = String(value);
        }
        return chain;
      },
      text(fn) {
        if (kind === "text" && typeof fn === "function") {
          result.labels = result.values.map((d) => String(fn(d)));
        }
        return chain;
      },
      filter() {
        return makeChain("root");
      },
      each() {
        return chain;
      },
      selectAll(sel) {
        if (sel === ".domain") return makeChain("domain");
        if (sel === ".tick") return makeChain("tick");
        return makeChain(sel);
      },
    };
    return chain;
  }

  // Better position capture directly from transform string using axis orientation:
  axisFn(makeChain("root"));
  return result;
}

// Re-extract exact position along the active axis orientation so (0, 0) works too.
function captureAxis(orient, axisFn) {
  const result = {
    domainPath: "",
    values: [],
    positions: [],
    labels: [],
    tickLineEnd: 0,
    labelCoord: 0,
  };
  const isVertical = orient === "left" || orient === "right";
  function makeChain(kind) {
    const chain = {
      data(vals) {
        if (kind === "tick") result.values = Array.from(vals);
        return chain;
      },
      order: () => chain,
      exit: () => ({remove() {}}),
      enter: () => makeChain(kind + ":enter"),
      insert: () => makeChain(kind + ":insert"),
      append: (tag) => makeChain(tag),
      select: (tag) => makeChain(tag),
      merge: () => chain,
      attr(name, value) {
        if (kind === "domain" && name === "d") {
          result.domainPath = String(value);
        } else if (kind === "tick" && name === "transform" && typeof value === "function") {
          result.positions = result.values.map((d) => {
            const tr = value(d);
            const m = /translate\(([^,]+),([^)]+)\)/.exec(tr);
            return Number(isVertical ? m[2] : m[1]);
          });
        } else if (kind === "line" && (name === "x2" || name === "y2")) {
          result.tickLineEnd = Number(value);
        } else if (kind === "text" && (name === "x" || name === "y")) {
          result.labelCoord = Number(value);
        }
        return chain;
      },
      text(fn) {
        if (kind === "text" && typeof fn === "function") {
          result.labels = result.values.map((d) => String(fn(d)));
        }
        return chain;
      },
      filter: () => makeChain("root"),
      each: () => chain,
      selectAll(sel) {
        if (sel === ".domain") return makeChain("domain");
        if (sel === ".tick") return makeChain("tick");
        return makeChain(sel);
      },
    };
    return chain;
  }
  axisFn(makeChain("root"));
  return result;
}

const factoryByOrient = {
  top: d3Axis.axisTop,
  right: d3Axis.axisRight,
  bottom: d3Axis.axisBottom,
  left: d3Axis.axisLeft,
};

const fmtNum = (x) => {
  if (Number.isNaN(x)) return "double.nan";
  if (x === Infinity) return "double.infinity";
  if (x === -Infinity) return "double.negativeInfinity";
  if (Object.is(x, -0)) return "-0.0";
  return String(x);
};
const fmtNums = (a) => `<double>[${a.map(fmtNum).join(", ")}]`;
const fmtStr = (s) =>
  s.includes("$") && !s.includes("'") && !s.includes("\\")
    ? `r'${s}'`
    : `'${s.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\$/g, "\\$")}'`;
const fmtStrs = (a) => `<String>[${a.map(fmtStr).join(", ")}]`;

const cases = [];

function addCase(name, orient, scale, configure) {
  const a = factoryByOrient[orient](scale);
  if (configure) configure(a);
  const res = captureAxis(orient, a);
  cases.push({name, orient, ...res});
}

// 1. All 4 orientations on linear scale
for (const orient of ["top", "right", "bottom", "left"]) {
  addCase(
    `linear_${orient}_default`,
    orient,
    d3Scale.scaleLinear().domain([0, 100]).range([0, 400]),
  );
  addCase(
    `linear_${orient}_no_outer`,
    orient,
    d3Scale.scaleLinear().domain([-50, 50]).range([400, 0]),
    (a) => a.ticks(5).tickSizeInner(8).tickSizeOuter(0).tickPadding(4).offset(0),
  );
}

// 2. Negative tickSizeInner (gridline style), custom offset, tickValues, specifier
addCase(
  "linear_bottom_negative_inner",
  "bottom",
  d3Scale.scaleLinear().domain([0, 10]).range([0, 500]),
  (a) => a.ticks(5, ".1f").tickSizeInner(-200).tickSizeOuter(0).tickPadding(6),
);
addCase(
  "linear_left_explicit_values",
  "left",
  d3Scale.scaleLinear().domain([0, 100]).range([300, 0]),
  (a) => a.tickValues([0, 25, 50, 75, 100]).ticks(5, "%").offset(0.5),
);
addCase(
  "linear_top_polylinear_range",
  "top",
  d3Scale.scaleLinear().domain([0, 50, 100]).range([0, 150, 400]),
  (a) => a.ticks(4),
);

// 3. Log, Pow, Sqrt, Symlog, Identity, Radial
addCase(
  "log_bottom_default",
  "bottom",
  d3Scale.scaleLog().domain([1, 1000]).range([0, 300]),
);
addCase(
  "log_left_count5",
  "left",
  d3Scale.scaleLog().domain([1, 10000]).range([400, 0]),
  (a) => a.ticks(5, ".0e"),
);
addCase(
  "pow_bottom_exp2",
  "bottom",
  d3Scale.scalePow().exponent(2).domain([0, 10]).range([0, 400]),
  (a) => a.ticks(5),
);
addCase(
  "sqrt_right",
  "right",
  d3Scale.scaleSqrt().domain([0, 100]).range([0, 200]),
  (a) => a.ticks(5),
);
addCase(
  "symlog_bottom",
  "bottom",
  d3Scale.scaleSymlog().domain([-100, 100]).range([0, 400]),
  (a) => a.ticks(6),
);
addCase(
  "identity_bottom",
  "bottom",
  d3Scale.scaleIdentity().domain([0, 500]),
  (a) => a.ticks(5),
);
addCase(
  "radial_right",
  "right",
  d3Scale.scaleRadial().domain([0, 100]).range([10, 200]),
  (a) => a.ticks(4),
);

// 4. UTC Time scale (count, interval, specifier)
addCase(
  "utc_bottom_count",
  "bottom",
  d3Scale
    .scaleUtc()
    .domain([new Date(Date.UTC(2024, 0, 1)), new Date(Date.UTC(2024, 6, 1))])
    .range([0, 600]),
  (a) => a.ticks(6),
);
addCase(
  "utc_bottom_interval",
  "bottom",
  d3Scale
    .scaleUtc()
    .domain([new Date(Date.UTC(2024, 0, 1)), new Date(Date.UTC(2024, 11, 31))])
    .range([0, 600]),
  (a) => a.ticks(d3Time.utcMonth.every(2), "%b %Y"),
);

// 5. Band scale (unrounded, rounded, zero offset, large offset, vertical)
addCase(
  "band_bottom_default",
  "bottom",
  d3Scale.scaleBand().domain(["A", "B", "C", "D"]).range([0, 400]).padding(0.1),
);
addCase(
  "band_bottom_round",
  "bottom",
  d3Scale
    .scaleBand()
    .domain(["Mon", "Tue", "Wed", "Thu", "Fri"])
    .rangeRound([0, 353])
    .padding(0.15),
);
addCase(
  "band_bottom_offset0",
  "bottom",
  d3Scale.scaleBand().domain(["A", "B", "C"]).range([0, 300]).padding(0.2),
  (a) => a.offset(0),
);
addCase(
  "band_left_reversed",
  "left",
  d3Scale.scaleBand().domain(["Q1", "Q2", "Q3", "Q4"]).range([240, 0]).padding(0.2),
);
addCase(
  "band_narrow_large_offset",
  "bottom",
  d3Scale.scaleBand().domain(["a", "b", "c"]).range([0, 2]),
  (a) => a.offset(2),
);

// 6. Point scale (bandwidth == 0)
addCase(
  "point_bottom_default",
  "bottom",
  d3Scale.scalePoint().domain(["Jan", "Feb", "Mar", "Apr"]).range([0, 300]).padding(0.5),
);
addCase(
  "point_top_round_offset0",
  "top",
  d3Scale.scalePoint().domain(["X", "Y", "Z"]).rangeRound([0, 200]),
  (a) => a.offset(0),
);

// 7. Ordinal scale with numeric range
addCase(
  "ordinal_bottom",
  "bottom",
  d3Scale.scaleOrdinal().domain(["low", "mid", "high"]).range([20, 140, 260]),
);

const lines = [
  "// Original code, not ported from d3-axis: generated Node.js reference data.",
  "//",
  "// Generated by tool/reference/d3_axis_reference.mjs against third_party/d3-axis.",
  "",
  "/// One reference case captured directly from upstream `d3-axis` v3.0.0.",
  "final class const AxisReferenceCase({",
  "  /// Case identifier.",
  "  required final String name,",
  "",
  "  /// Expected SVG domain path string.",
  "  required final String domainPath,",
  "",
  "  /// Expected projected tick positions.",
  "  required final List<double> positions,",
  "",
  "  /// Expected formatted tick labels.",
  "  required final List<String> labels,",
  "",
  "  /// Expected signed inner tick line endpoint (`direction * tickSizeInner`).",
  "  required final double tickLineEnd,",
  "",
  "  /// Expected signed label coordinate (`direction * spacing`).",
  "  required final double labelCoord,",
  "}) {",
  "  /// Creates a reference case.",
  "  this;",
  "}",
  "",
  "/// Reference cases captured from upstream `d3-axis` v3.0.0 in Node.js.",
  "const List<AxisReferenceCase> axisReferenceCases = <AxisReferenceCase>[",
];

for (const c of cases) {
  lines.push("  AxisReferenceCase(");
  lines.push(`    name: ${fmtStr(c.name)},`);
  lines.push(`    domainPath: ${fmtStr(c.domainPath)},`);
  lines.push(`    positions: ${fmtNums(c.positions)},`);
  lines.push(`    labels: ${fmtStrs(c.labels)},`);
  lines.push(`    tickLineEnd: ${fmtNum(c.tickLineEnd)},`);
  lines.push(`    labelCoord: ${fmtNum(c.labelCoord)},`);
  lines.push("  ),");
}
lines.push("];");
lines.push("");

const outPath = path.join(pkg, "test/port/d3_axis_reference.dart");
fs.mkdirSync(path.dirname(outPath), {recursive: true});
fs.writeFileSync(outPath, lines.join("\n"));
console.log(`Wrote ${cases.length} reference cases to ${outPath}`);
