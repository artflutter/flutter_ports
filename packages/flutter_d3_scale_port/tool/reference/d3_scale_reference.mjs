// Original code, not ported from d3-scale: Node.js reference generator.
//
// Run from the repo root (UTC, so the time cases do not depend on the host):
//   TZ=UTC node packages/flutter_d3_scale_port/tool/reference/d3_scale_reference.mjs
// It writes packages/flutter_d3_scale_port/test/port/d3_scale_reference.dart.

import fs from "node:fs";
import {registerHooks} from "node:module";
import path from "node:path";
import {fileURLToPath, pathToFileURL} from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.resolve(here, "../..");
const repo = path.resolve(pkg, "../..");
const urls = Object.fromEntries(
  ["internmap", "d3-array", "d3-color", "d3-format", "d3-interpolate", "d3-time", "d3-time-format"]
    .map((name) => [name, pathToFileURL(path.join(repo, `third_party/${name}/src/index.js`)).href]),
);
registerHooks({
  resolve(specifier, context, nextResolve) {
    if (urls[specifier]) return {shortCircuit: true, url: urls[specifier]};
    return nextResolve(specifier, context);
  },
});
const d3 = await import(pathToFileURL(path.join(repo, "third_party/d3-scale/src/index.js")).href);

const num = (x) => {
  if (x === undefined || x === null) return "double.nan";
  if (Number.isNaN(x)) return "double.nan";
  if (x === Infinity) return "double.infinity";
  if (x === -Infinity) return "double.negativeInfinity";
  if (Object.is(x, -0)) return "-0.0";
  return String(x);
};
const nums = (a) => `<double>[${a.map(num).join(", ")}]`;
const str = (s) =>
  s.includes("$") && !s.includes("'") && !s.includes("\\")
    ? `r'${s}'`
    : `'${s.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\$/g, "\\$")}'`;
const strs = (a) => `<String>[${a.map(str).join(", ")}]`;
const bool = (b) => (b ? "true" : "false");

const inputs = [-50, -1, -0.5, 0, 0.001, 0.3, 1, 2.5, 7, 10, 12.25, 33.3, 50, 66.6, 99, 100, 101, 250, 1000, 1e6];
const invertInputs = [-100, -1, 0, 0.5, 1, 12, 100, 333, 480, 959.5, 960, 2000];
const tickCounts = [1, 2, 5, 10, 20];

// Continuous scales of numbers.
const continuousConfigs = [
  ["linear", 0, [0, 1], [0, 1], false, false],
  ["linear", 0, [0, 100], [0, 960], false, false],
  ["linear", 0, [100, 0], [0, 960], false, false],
  ["linear", 0, [0, 100], [960, 0], true, false],
  ["linear", 0, [-3.7, 12.1], [10, 20], false, true],
  ["linear", 0, [0, 25, 100], [0, 600, 960], false, false],
  ["linear", 0, [100, 50, 0], [0, 480, 960], true, false],
  ["linear", 0, [1e-7, 3.3e-6], [0, 1], false, false],
  ["linear", 0, [123456789, 987654321], [-1, 1], false, false],
  ["pow", 2, [0, 100], [0, 960], false, false],
  ["pow", 0.5, [0, 100], [0, 960], false, false],
  ["pow", 3, [-10, 10], [0, 1], true, false],
  ["pow", 0.25, [0, 50, 100], [0, 600, 960], false, true],
  ["log", 10, [1, 1e6], [0, 960], false, false],
  ["log", 10, [0.001, 1000], [0, 1], true, false],
  ["log", 2, [1, 1024], [0, 960], false, false],
  ["log", Math.E, [1, 100], [0, 960], false, false],
  ["log", 10, [-1e6, -1], [0, 960], false, false],
  ["log", 3, [1, 500], [0, 1], false, true],
  ["symlog", 1, [-1000, 1000], [0, 960], false, false],
  ["symlog", 10, [0, 1e5], [0, 1], false, false],
  ["symlog", 0.5, [-5, 2], [0, 1], true, false],
  ["radial", 0, [0, 100], [0, 480], false, false],
  ["radial", 0, [-10, 10], [-5, 5], true, true],
  ["identity", 0, [0, 1], [0, 1], false, false],
  ["identity", 0, [-7.3, 1234.5], [-7.3, 1234.5], false, false],
];

function makeContinuous([kind, param, domain, range, clamp, round]) {
  let s;
  switch (kind) {
    case "linear": s = d3.scaleLinear(); break;
    case "pow": s = d3.scalePow().exponent(param); break;
    case "log": s = d3.scaleLog().base(param); break;
    case "symlog": s = d3.scaleSymlog().constant(param); break;
    case "radial": s = d3.scaleRadial(); break;
    case "identity": return d3.scaleIdentity(domain);
  }
  s.domain(domain);
  if (round) s.rangeRound(range); else s.range(range);
  if (kind !== "identity") s.clamp(clamp);
  return s;
}

const continuousOut = continuousConfigs.map((config) => {
  const [kind, param, domain, range, clamp, round] = config;
  const s = makeContinuous(config);
  const ticks = tickCounts.map((c) => s.ticks(c));
  const t10 = s.ticks(10);
  const formats = t10.map(s.tickFormat(10));
  const nice = s.copy().nice().domain();
  return `  (kind: ${str(kind)}, param: ${num(param)}, domain: ${nums(domain)}, range: ${nums(range)}, clamp: ${bool(clamp)}, round: ${bool(round)}, outputs: ${nums(inputs.map((x) => s(x)))}, inverts: ${nums(invertInputs.map((y) => s.invert(y)))}, ticks: <List<double>>[${ticks.map(nums).join(", ")}], formats: ${strs(formats)}, nice: ${nums(nice)}),`;
});

// UTC time scales.
const t0 = Date.UTC(2011, 0, 1, 12, 34, 56, 789);
const spans = [1500, 45 * 1000, 3600 * 1000, 26 * 3600 * 1000, 9 * 86400 * 1000, 45 * 86400 * 1000, 400 * 86400 * 1000, 12 * 365 * 86400 * 1000];
const timeOut = spans.map((span) => {
  const s = d3.scaleUtc().domain([new Date(t0), new Date(t0 + span)]).range([0, 960]);
  const timeInputs = [-0.25, 0, 0.1, 0.5, 0.77, 1, 1.5].map((f) => Math.round(t0 + f * span));
  const outputs = timeInputs.map((t) => s(new Date(t)));
  const inverts = invertInputs.map((y) => +s.invert(y));
  const ticks = tickCounts.map((c) => s.ticks(c).map(Number));
  const formats = s.ticks(10).map(s.tickFormat());
  const nice = s.copy().nice().domain().map(Number);
  return `  (span: ${span}, inputs: <int>[${timeInputs.join(", ")}], outputs: ${nums(outputs)}, inverts: <int>[${inverts.join(", ")}], ticks: <List<int>>[${ticks.map((a) => `<int>[${a.join(", ")}]`).join(", ")}], formats: ${strs(formats)}, nice: <int>[${nice.join(", ")}]),`;
});

// Sequential and diverging scales with the identity interpolator.
const seqConfigs = [
  ["sequential", 0, [0, 100], false],
  ["sequential", 0, [100, -20], true],
  ["sequentialLog", 10, [1, 1000], false],
  ["sequentialPow", 2, [0, 10], true],
  ["sequentialSqrt", 0.5, [0, 100], false],
  ["sequentialSymlog", 1, [-100, 100], false],
  ["diverging", 0, [0, 30, 100], false],
  ["diverging", 0, [100, 50, -100], true],
  ["divergingLog", 10, [0.1, 1, 100], false],
  ["divergingPow", 2, [-10, 0, 5], false],
  ["divergingSqrt", 0.5, [0, 25, 100], true],
  ["divergingSymlog", 1, [-1000, 0, 10], false],
];
const identity = (t) => t;
function makeSeq([kind, param, domain, clamp]) {
  let s;
  switch (kind) {
    case "sequential": s = d3.scaleSequential(identity); break;
    case "sequentialLog": s = d3.scaleSequentialLog(identity).base(param); break;
    case "sequentialPow": s = d3.scaleSequentialPow(identity).exponent(param); break;
    case "sequentialSqrt": s = d3.scaleSequentialSqrt(identity); break;
    case "sequentialSymlog": s = d3.scaleSequentialSymlog(identity).constant(param); break;
    case "diverging": s = d3.scaleDiverging(identity); break;
    case "divergingLog": s = d3.scaleDivergingLog(identity).base(param); break;
    case "divergingPow": s = d3.scaleDivergingPow(identity).exponent(param); break;
    case "divergingSqrt": s = d3.scaleDivergingSqrt(identity); break;
    case "divergingSymlog": s = d3.scaleDivergingSymlog(identity).constant(param); break;
  }
  return s.domain(domain).clamp(clamp);
}
const seqOut = seqConfigs.map((config) => {
  const [kind, param, domain, clamp] = config;
  const s = makeSeq(config);
  return `  (kind: ${str(kind)}, param: ${num(param)}, domain: ${nums(domain)}, clamp: ${bool(clamp)}, outputs: ${nums(inputs.map((x) => s(x)))}, ticks: ${nums(s.ticks(10))}),`;
});

// Quantize, quantile and threshold scales of index ranges.
const quantizeConfigs = [[[0, 1], 2], [[0, 100], 9], [[100, -20], 5], [[-3.3, 7.7], 7]];
const quantizeOut = quantizeConfigs.map(([domain, k]) => {
  const range = Array.from({length: k}, (_, i) => i);
  const s = d3.scaleQuantize(domain, range);
  return `  (domain: ${nums(domain)}, k: ${k}, outputs: ${nums(inputs.map((x) => s(x)))}, thresholds: ${nums(s.thresholds())}, extents: <List<double>>[${range.map((r) => nums(s.invertExtent(r))).join(", ")}]),`;
});
const sample = Array.from({length: 97}, (_, j) => ((j * 7919) % 1000) / 7 - 20);
const quantileConfigs = [[sample, 4], [sample, 7], [[3, 6, 7, 8, 8, 10, 13, 15, 16, 20], 4], [[1, 2], 3]];
const quantileOut = quantileConfigs.map(([domain, k]) => {
  const range = Array.from({length: k}, (_, i) => i);
  const s = d3.scaleQuantile(domain, range);
  return `  (domain: ${nums(domain)}, k: ${k}, outputs: ${nums(inputs.map((x) => s(x)))}, quantiles: ${nums(s.quantiles())}, extents: <List<double>>[${range.map((r) => nums(s.invertExtent(r))).join(", ")}]),`;
});
const thresholdConfigs = [[0.5], [20, 40, 60, 80], [-1, 0, 1, 7.5, 99.9]];
const thresholdOut = thresholdConfigs.map((domain) => {
  const range = Array.from({length: domain.length + 1}, (_, i) => i);
  const s = d3.scaleThreshold(domain, range);
  return `  (domain: ${nums(domain)}, outputs: ${nums(inputs.map((x) => s(x)))}),`;
});

// Band and point scales.
const bandConfigs = [
  [5, [0, 960], 0, 0, 0.5, false],
  [26, [0, 960], 0.1, 0.1, 0.5, false],
  [7, [960, 0], 0.3, 0.6, 0.2, false],
  [12, [10, 503], 0.25, 1.5, 1, true],
  [3, [0, 100], 1, 0, 0.5, false],
  [1, [0, 100], 0.5, 0.5, 0.5, true],
  [0, [0, 100], 0.2, 0.2, 0.5, false],
];
const bandOut = bandConfigs.map(([n, range, inner, outer, align, round]) => {
  const domain = Array.from({length: n}, (_, i) => `k${i}`);
  const s = d3.scaleBand(domain, range).paddingInner(inner).paddingOuter(outer).align(align).round(round);
  const p = d3.scalePoint(domain, range).padding(outer).align(align).round(round);
  return `  (n: ${n}, range: ${nums(range)}, inner: ${num(inner)}, outer: ${num(outer)}, align: ${num(align)}, round: ${bool(round)}, bandwidth: ${num(s.bandwidth())}, step: ${num(s.step())}, outputs: ${nums(domain.map((d) => s(d)))}, pointStep: ${num(p.step())}, pointOutputs: ${nums(domain.map((d) => p(d)))}),`;
});

// The top-level tickFormat.
const tickFormatConfigs = [
  [0, 1, 10, null], [0, 1, 20, null], [-100, 100, 10, null], [0, 1e6, 10, "$s"], [0, 1e6, 100, "$s"],
  [0, 9, 10, ""], [0, 9, 100, "e"], [0, 9, 100, "g"], [0, 9, 100, "r"], [0.19, 0.21, 10, "+%"],
  [0, 0.9, 10, "p"], [1e-9, 5e-9, 10, "s"], [-1e12, 3e12, 7, ",.2~s"], [0, NaN, 10, null],
];
const tickFormatOut = tickFormatConfigs.map(([start, stop, count, spec]) => {
  const values = d3.scaleLinear().domain([start, Number.isNaN(stop) ? 1 : stop]).ticks(count);
  const f = d3.tickFormat(start, stop, count, spec ?? undefined);
  return `  (start: ${num(start)}, stop: ${num(stop)}, count: ${count}, specifier: ${spec === null ? "null" : str(spec)}, values: ${nums(values)}, formats: ${strs(values.map(f))}),`;
});

const out = `// Original code, not ported from d3-scale: Node.js reference vectors.
// Generated by tool/reference/d3_scale_reference.mjs for d3-scale v4.0.2.
// Do not edit.

// The generated lists are long and keep -0.0 / scientific double literals.
// ignore_for_file: lines_longer_than_80_chars, prefer_int_literals

/// The inputs of the continuous, sequential, diverging and discretizing cases.
const List<double> refInputs = ${nums(inputs)};

/// The inputs of \`invert\`.
const List<double> refInvertInputs = ${nums(invertInputs)};

/// The tick counts of the \`ticks\` lists.
const List<int> refTickCounts = <int>[${tickCounts.join(", ")}];

/// The continuous scales of numbers.
const List<({String kind, double param, List<double> domain, List<double> range, bool clamp, bool round, List<double> outputs, List<double> inverts, List<List<double>> ticks, List<String> formats, List<double> nice})> refContinuous = [
${continuousOut.join("\n")}
];

/// The UTC time scales from 2011-01-01T12:34:56.789Z over \`span\` ms to [0, 960].
const List<({int span, List<int> inputs, List<double> outputs, List<int> inverts, List<List<int>> ticks, List<String> formats, List<int> nice})> refUtc = [
${timeOut.join("\n")}
];

/// The sequential and diverging scales with the identity interpolator.
const List<({String kind, double param, List<double> domain, bool clamp, List<double> outputs, List<double> ticks})> refSequential = [
${seqOut.join("\n")}
];

/// The quantize scales of the range [0, k).
const List<({List<double> domain, int k, List<double> outputs, List<double> thresholds, List<List<double>> extents})> refQuantize = [
${quantizeOut.join("\n")}
];

/// The quantile scales of the range [0, k).
const List<({List<double> domain, int k, List<double> outputs, List<double> quantiles, List<List<double>> extents})> refQuantile = [
${quantileOut.join("\n")}
];

/// The threshold scales of the range [0, domain.length].
const List<({List<double> domain, List<double> outputs})> refThreshold = [
${thresholdOut.join("\n")}
];

/// The band and point scales of the domain k0, k1, ...
const List<({int n, List<double> range, double inner, double outer, double align, bool round, double bandwidth, double step, List<double> outputs, double pointStep, List<double> pointOutputs})> refBand = [
${bandOut.join("\n")}
];

/// The top-level tickFormat applied to the linear ticks of [start, stop].
const List<({double start, double stop, int count, String? specifier, List<double> values, List<String> formats})> refTickFormat = [
${tickFormatOut.join("\n")}
];
`;

fs.writeFileSync(path.join(pkg, "test/port/d3_scale_reference.dart"), out);
console.log("wrote test/port/d3_scale_reference.dart");
