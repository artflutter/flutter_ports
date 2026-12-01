// Original code, not ported from d3-zoom: upstream Node.js / browser benchmark.

import { performance } from 'node:perf_hooks';
import { Transform, identity } from '../../../../third_party/d3-zoom/src/transform.js';

// Seeded deterministic PRNG (Mulberry32) matching workload distribution.
function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const rng = mulberry32(42);
const src = new Float64Array(2048);
for (let i = 0; i < src.length; i++) src[i] = (rng() - 0.5) * 1600;
const dst = new Float64Array(2048);

const rngW = mulberry32(101);
const deltas = new Float64Array(1024);
for (let i = 0; i < deltas.length; i++) deltas[i] = (rngW() - 0.5) * 240;

function defaultConstrain(transform, extent, translateExtent) {
  const dx0 = transform.invertX(extent[0][0]) - translateExtent[0][0];
  const dx1 = transform.invertX(extent[1][0]) - translateExtent[1][0];
  const dy0 = transform.invertY(extent[0][1]) - translateExtent[0][1];
  const dy1 = transform.invertY(extent[1][1]) - translateExtent[1][1];
  return transform.translate(
    dx1 > dx0 ? (dx0 + dx1) / 2 : Math.min(0, dx0) || Math.max(0, dx1),
    dy1 > dy0 ? (dy0 + dy1) / 2 : Math.min(0, dy0) || Math.max(0, dy1)
  );
}

// Minimal linear scale with copy/domain/range/invert matching d3-scale for rescaleX.
function makeLinearScale(d0, d1, r0, r1) {
  let domain = [d0, d1];
  const range = [r0, r1];
  const s = {
    domain(d) {
      if (!arguments.length) return domain.slice();
      domain = [+d[0], +d[1]];
      return s;
    },
    range() {
      return range.slice();
    },
    invert(y) {
      return domain[0] + ((y - range[0]) / (range[1] - range[0])) * (domain[1] - domain[0]);
    },
    copy() {
      return makeLinearScale(domain[0], domain[1], range[0], range[1]);
    },
  };
  return s;
}

const t = new Transform(2.35, -142.5, 88.25);
const extent = [[0, 0], [800, 600]];
const scaleExtent = [0.5, 16];
const translateExtent = [[-200, -150], [1000, 750]];
const unboundedExtent = [[-Infinity, -Infinity], [Infinity, Infinity]];
const xScale = makeLinearScale(0, 100, 0, 800);

const cases = {
  'apply.batch.1024': [
    1024,
    () => {
      for (let i = 0; i < 2048; i += 2) {
        const p = t.apply([src[i], src[i + 1]]);
        dst[i] = p[0];
        dst[i + 1] = p[1];
      }
      return dst[0] + dst[2047];
    },
  ],
  'invert.batch.1024': [
    1024,
    () => {
      for (let i = 0; i < 2048; i += 2) {
        const p = t.invert([src[i], src[i + 1]]);
        dst[i] = p[0];
        dst[i + 1] = p[1];
      }
      return dst[0] + dst[2047];
    },
  ],
  'apply.scalar': [
    1024,
    () => {
      let acc = 0;
      for (let i = 0; i < 2048; i += 2) {
        acc += t.applyX(src[i]) + t.applyY(src[i + 1]);
      }
      return acc;
    },
  ],
  'invert.scalar': [
    1024,
    () => {
      let acc = 0;
      for (let i = 0; i < 2048; i += 2) {
        acc += t.invertX(src[i]) + t.invertY(src[i + 1]);
      }
      return acc;
    },
  ],
  'scale.translate': [
    1024,
    () => {
      let cur = identity;
      for (let i = 0; i < 1024; i++) {
        cur = cur.scale(1.0005).translate(0.5, -0.25);
      }
      return cur.k + cur.x + cur.y;
    },
  ],
  'constrain.bounded': [
    1024,
    () => {
      let acc = 0;
      for (let i = 0; i < 1024; i++) {
        const c = defaultConstrain(
          new Transform(2.5, -400 + i * 0.8, 300 - i * 0.6),
          extent,
          translateExtent
        );
        acc += c.x + c.y;
      }
      return acc;
    },
  ],
  'constrain.unbounded': [
    1024,
    () => {
      let acc = 0;
      for (let i = 0; i < 1024; i++) {
        const c = defaultConstrain(
          new Transform(2.5, -400 + i * 0.8, 300 - i * 0.6),
          extent,
          unboundedExtent
        );
        acc += c.x + c.y;
      }
      return acc;
    },
  ],
  'rescaleX.linear': [
    256,
    () => {
      let acc = 0;
      for (let i = 0; i < 256; i++) {
        const rx = new Transform(1.5 + i * 0.01, -i * 1.2, 0).rescaleX(xScale);
        const d = rx.domain();
        acc += d[0] + d[1];
      }
      return acc;
    },
  ],
  'rescaleX.into': [
    256,
    () => {
      let acc = 0;
      for (let i = 0; i < 256; i++) {
        const rx = new Transform(1.5 + i * 0.01, -i * 1.2, 0).rescaleX(xScale);
        const d = rx.domain();
        acc += d[0] + d[1];
      }
      return acc;
    },
  ],
  'gesture.wheel': [
    1024,
    () => {
      let cur = identity;
      const p0 = [400, 300];
      for (let i = 0; i < 1024; i++) {
        const delta = -deltas[i] * 0.002;
        const k = Math.max(scaleExtent[0], Math.min(scaleExtent[1], cur.k * Math.pow(2, delta)));
        const p1 = cur.invert(p0);
        const scaled = k === cur.k ? cur : new Transform(k, cur.x, cur.y);
        const x = p0[0] - p1[0] * scaled.k;
        const y = p0[1] - p1[1] * scaled.k;
        const tr = x === scaled.x && y === scaled.y ? scaled : new Transform(scaled.k, x, y);
        cur = defaultConstrain(tr, extent, translateExtent);
      }
      return cur.k + cur.x + cur.y;
    },
  ],
  'gesture.pinch': [
    1024,
    () => {
      let cur = identity;
      const l0 = cur.invert([200, 300]);
      const l1 = cur.invert([600, 300]);
      for (let i = 0; i < 1024; i++) {
        const d = (i & 63) * 2;
        const p0 = [200 - d, 300 + d * 0.2];
        const p1 = [600 + d, 300 - d * 0.2];
        const dpx = p1[0] - p0[0];
        const dpy = p1[1] - p0[1];
        const dp = dpx * dpx + dpy * dpy;
        const dlx = l1[0] - l0[0];
        const dly = l1[1] - l0[1];
        const dl = dlx * dlx + dly * dly;
        const k = Math.max(scaleExtent[0], Math.min(scaleExtent[1], Math.sqrt(dp / dl)));
        const scaled = k === cur.k ? cur : new Transform(k, cur.x, cur.y);
        const mp0 = (p0[0] + p1[0]) / 2;
        const mp1 = (p0[1] + p1[1]) / 2;
        const ml0 = (l0[0] + l1[0]) / 2;
        const ml1 = (l0[1] + l1[1]) / 2;
        const x = mp0 - ml0 * scaled.k;
        const y = mp1 - ml1 * scaled.k;
        const tr = x === scaled.x && y === scaled.y ? scaled : new Transform(scaled.k, x, y);
        cur = defaultConstrain(tr, extent, translateExtent);
      }
      return cur.k + cur.x + cur.y;
    },
  ],
};

let sink = 0;
for (const [name, [opsPerCall, run]] of Object.entries(cases)) {
  const tWarm0 = performance.now();
  let warmCalls = 0;
  while (performance.now() - tWarm0 < 150) {
    sink += run();
    warmCalls++;
  }
  const warmMs = Math.max(1, performance.now() - tWarm0);
  const batchCalls = Math.max(1, Math.round((warmCalls / warmMs) * 16));
  const samples = [];
  for (let b = 0; b < 9; b++) {
    const t0 = performance.now();
    for (let i = 0; i < batchCalls; i++) sink += run();
    const dt = performance.now() - t0;
    samples.push((dt * 1e6) / (batchCalls * opsPerCall));
  }
  samples.sort((a, b) => a - b);
  console.log(
    JSON.stringify({
      case: name,
      ns: samples[4],
      min: samples[0],
      max: samples[8],
      sink: Number.isFinite(sink) ? 1 : 0,
    })
  );
}
