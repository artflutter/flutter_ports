// Original code, not ported from d3-scale: upstream benchmark (Node.js and
// browsers).
//
// The 25 workloads of tool/bench/d3_scale_bench.dart on upstream d3-scale
// v4.0.2. Under Node.js (from the repo root):
//   node packages/flutter_d3_scale_port/tool/bench/d3_scale_bench.mjs --target=node
// In a browser, import this module with an import map of the d3-* names
// (each to third_party/<name>/src/index.js) and call runBenchmarks(d3).

const isNode = typeof process !== "undefined" && !!process.versions?.node;

const letters = "abcdefghijklmnopqrstuvwxyz".split("");
const N = 10000;
let sink = 0;

export function runBenchmarks(d3, {
  target = "node",
  filter = "",
  batches = 9,
  batchMs = 60,
  warmMs = 300,
  onLine = (line) => console.log(line),
  now = () => performance.now(),
} = {}) {
  const xs = Array.from({length: N}, (_, i) => (i * 7919 % N) / 100);
  const ys = xs.map((x) => x * 9.6);
  const logXs = Array.from({length: N}, (_, i) => 1 + (i * 7919 % N) * 99.99);
  const signedXs = Array.from({length: N}, (_, i) => ((i * 7919 % N) - 5000) / 5);
  const t0 = Date.UTC(2000, 0, 1);
  const dates = Array.from({length: N}, (_, i) => new Date(t0 + (i * 7919 % N) * 3153600));
  const keys = Array.from({length: N}, (_, i) => letters[i * 7919 % 26]);
  const samples = Array.from({length: 1000}, (_, j) => (j * 7919 % 1000) / 10);

  const linear = d3.scaleLinear([0, 100], [0, 960]);
  const clamped = d3.scaleLinear([10, 90], [0, 960]).clamp(true);
  const rounded = d3.scaleLinear().domain([0, 100]).rangeRound([0, 960]);
  const poly = d3.scaleLinear([0, 50, 100], [0, 600, 960]);
  const pow2 = d3.scalePow([0, 100], [0, 960]).exponent(2);
  const sqrt = d3.scaleSqrt([0, 100], [0, 960]);
  const log = d3.scaleLog([1, 1e6], [0, 960]);
  const symlog = d3.scaleSymlog([-1000, 1000], [0, 960]);
  const radial = d3.scaleRadial([0, 100], [0, 480]);
  const utc = d3.scaleUtc([new Date(Date.UTC(2000, 0, 1)), new Date(Date.UTC(2001, 0, 1))], [0, 960]);
  const sequential = d3.scaleSequential([0, 100], (t) => t * 2 + 1);
  const diverging = d3.scaleDiverging([0, 30, 100], (t) => t * 2 + 1);
  const quantize = d3.scaleQuantize([0, 100], [0, 1, 2, 3, 4, 5, 6, 7, 8]);
  const quantile = d3.scaleQuantile(samples, [0, 1, 2, 3]);
  const threshold = d3.scaleThreshold([20, 40, 60, 80], [0, 1, 2, 3, 4]);
  const ordinal = d3.scaleOrdinal(letters, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);
  const band = d3.scaleBand(letters, [0, 960]).padding(0.1);
  const point = d3.scalePoint(letters, [0, 960]);
  const tickScales = Array.from({length: 16}, (_, k) => d3.scaleLinear().domain([k * 0.37, 1 + k * 13.1]));
  const logTickScales = Array.from({length: 16}, (_, k) => d3.scaleLog().domain([1 + k, 1000 * (k + 1)]));
  const utcTickScales = Array.from({length: 16}, (_, k) => d3.scaleUtc().domain([
    new Date(t0),
    new Date(t0 + 3600000 * (1 + k * k * 97)),
  ]));

  const loop = (f, input) => (n) => {
    let s = 0;
    for (let i = 0; i < n; i++) for (let j = 0; j < N; j++) s += f(input[j]);
    sink += s;
  };

  const cases = {
    "linear.call_10000": loop(linear, xs),
    "linear.invert_10000": loop(linear.invert, ys),
    "linear.clamp_10000": loop(clamped, xs),
    "linear.round_10000": loop(rounded, xs),
    "linear.poly_10000": loop(poly, xs),
    "pow.call_10000": loop(pow2, xs),
    "sqrt.call_10000": loop(sqrt, xs),
    "log.call_10000": loop(log, logXs),
    "symlog.call_10000": loop(symlog, signedXs),
    "radial.call_10000": loop(radial, xs),
    "utc.call_10000": loop(utc, dates),
    "utc.invert_10000": (n) => {
      let s = 0;
      for (let i = 0; i < n; i++) for (let j = 0; j < N; j++) s += +utc.invert(ys[j]);
      sink += s;
    },
    "sequential.call_10000": loop(sequential, xs),
    "diverging.call_10000": loop(diverging, xs),
    "quantize.call_10000": loop(quantize, xs),
    "quantile.call_10000": loop(quantile, xs),
    "threshold.call_10000": loop(threshold, xs),
    "ordinal.call_10000": loop(ordinal, keys),
    "band.call_10000": loop(band, keys),
    "point.call_10000": loop(point, keys),
    "linear.ticks_1000": (n) => {
      let s = 0;
      for (let i = 0; i < n; i++) for (let k = 0; k < 1000; k++) s += tickScales[k & 15].ticks().length;
      sink += s;
    },
    "linear.tickFormat_1000": (n) => {
      let s = 0;
      for (let i = 0; i < n; i++) for (let k = 0; k < 1000; k++) s += tickScales[k & 15].tickFormat()(k).length;
      sink += s;
    },
    "linear.nice_1000": (n) => {
      let s = 0;
      for (let i = 0; i < n; i++) for (let k = 0; k < 1000; k++) s += d3.scaleLinear().domain([k * 0.37, 100 + k * 1.3]).nice().domain()[1];
      sink += s;
    },
    "log.ticks_1000": (n) => {
      let s = 0;
      for (let i = 0; i < n; i++) for (let k = 0; k < 1000; k++) s += logTickScales[k & 15].ticks().length;
      sink += s;
    },
    "utc.ticks_1000": (n) => {
      let s = 0;
      for (let i = 0; i < n; i++) for (let k = 0; k < 1000; k++) s += utcTickScales[k & 15].ticks().length;
      sink += s;
    },
  };

  const lines = [];
  for (const [name, run] of Object.entries(cases)) {
    if (filter && !name.includes(filter)) continue;
    let iterations = 1;
    const warmStart = now();
    while (now() - warmStart < warmMs) {
      const t = now();
      run(iterations);
      if (now() - t < batchMs / 4) iterations *= 2;
    }
    const samplesNs = [];
    for (let b = 0; b < batches; b++) {
      const t = now();
      run(iterations);
      samplesNs.push(((now() - t) * 1e6) / iterations);
    }
    samplesNs.sort((a, b) => a - b);
    const line = `BENCH ${JSON.stringify({
      target,
      baseline: false,
      case: name,
      ns_per_op: Math.round(samplesNs[samplesNs.length >> 1]),
      iterations,
      batches,
    })}`;
    lines.push(line);
    onLine(line);
  }
  if (sink === 0.5) onLine("");
  return lines;
}

if (isNode) {
  const {registerHooks} = await import("node:module");
  const path = await import("node:path");
  const {fileURLToPath, pathToFileURL} = await import("node:url");
  const here = path.dirname(fileURLToPath(import.meta.url));
  const repo = path.resolve(here, "../../../..");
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
  const args = process.argv.slice(2);
  const opt = (name, fallback) => {
    const a = args.find((x) => x.startsWith(`--${name}=`));
    return a ? a.slice(name.length + 3) : fallback;
  };
  runBenchmarks(d3, {target: opt("target", "node"), filter: opt("filter", "")});
}
