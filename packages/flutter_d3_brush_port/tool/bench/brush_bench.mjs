// Original code, not ported from d3-brush: JavaScript kernels with the inputs
// and the timing rules of suite.dart and bench_runner.dart.
//
// resize.pointer runs the move() arithmetic of d3-brush v3.0.0 src/brush.js
// (lines 432-490) for one mouse pointer on the se handle, without redraw()
// and without emit (no DOM, no BrushEvent, no dispatch). Upstream always
// redraws and emits; the Dart workload without listeners emits nothing.
// hitTest.grid and filter.random.2400 are JavaScript transcriptions of
// BrushBehavior.hitTest and BrushBehavior.filterInto of the port: upstream
// has neither (the browser hit-tests the SVG rects of the brush).

// The suite inputs: see resizeCoordinate, randomCoordinates and hitGrid.
const resizeCoordinate = (i) => 30 + i % 64;
function randomCoordinates(length) {
  const values = new Float64Array(length);
  let state = 42;
  for (let i = 0; i < length; i++) {
    state = (state * 1664525 + 1013904223) % 4294967296;
    values[i] = state / 4294967296 * 100;
  }
  return values;
}
const hitX = new Float64Array(1024), hitY = new Float64Array(1024);
for (let i = 0; i < 1024; i++) {
  hitX[i] = -10 + (i % 32) * 3.875;
  hitY[i] = -10 + Math.floor(i / 32) * 3.875;
}

function resizeKernel() {
  const MODE_DRAG = {name: "drag"}, MODE_SPACE = {name: "space"},
      MODE_HANDLE = {name: "handle"}, MODE_CENTER = {name: "center"};
  const flipX = {w: "e", nw: "ne", sw: "se", e: "w", ne: "nw", se: "sw"};
  const flipY = {n: "s", nw: "sw", ne: "se", s: "n", sw: "nw", se: "ne"};
  const max = Math.max, min = Math.min;
  // The state of started() after a press on the se handle at (80, 80).
  const state = {extent: [[0, 0], [100, 100]], selection: [[20, 20], [80, 80]]};
  let type = "se", mode = MODE_HANDLE, signX = 1, signY = 1;
  const extent = state.extent;
  let selection = state.selection,
      W = extent[0][0], w0, w1,
      N = extent[0][1], n0, n1,
      E = extent[1][0], e0, e1,
      S = extent[1][1], s0, s1,
      dx = 0,
      dy = 0,
      lockX,
      lockY;
  const point = [80, 80];
  point.point0 = point.slice();
  const points = [point];
  w0 = selection[0][0];
  n0 = selection[0][1];
  e0 = selection[1][0];
  s0 = selection[1][1];
  w1 = w0;
  n1 = n0;
  e1 = e0;
  s1 = s0;

  function move() {
    const point = points[0], point0 = point.point0;
    var t;

    dx = point[0] - point0[0];
    dy = point[1] - point0[1];

    switch (mode) {
      case MODE_SPACE:
      case MODE_DRAG: {
        if (signX) dx = max(W - w0, min(E - e0, dx)), w1 = w0 + dx, e1 = e0 + dx;
        if (signY) dy = max(N - n0, min(S - s0, dy)), n1 = n0 + dy, s1 = s0 + dy;
        break;
      }
      case MODE_HANDLE: {
        if (points[1]) {
          if (signX) w1 = max(W, min(E, points[0][0])), e1 = max(W, min(E, points[1][0])), signX = 1;
          if (signY) n1 = max(N, min(S, points[0][1])), s1 = max(N, min(S, points[1][1])), signY = 1;
        } else {
          if (signX < 0) dx = max(W - w0, min(E - w0, dx)), w1 = w0 + dx, e1 = e0;
          else if (signX > 0) dx = max(W - e0, min(E - e0, dx)), w1 = w0, e1 = e0 + dx;
          if (signY < 0) dy = max(N - n0, min(S - n0, dy)), n1 = n0 + dy, s1 = s0;
          else if (signY > 0) dy = max(N - s0, min(S - s0, dy)), n1 = n0, s1 = s0 + dy;
        }
        break;
      }
      case MODE_CENTER: {
        if (signX) w1 = max(W, min(E, w0 - dx * signX)), e1 = max(W, min(E, e0 + dx * signX));
        if (signY) n1 = max(N, min(S, n0 - dy * signY)), s1 = max(N, min(S, s0 + dy * signY));
        break;
      }
    }

    if (e1 < w1) {
      signX *= -1;
      t = w0, w0 = e0, e0 = t;
      t = w1, w1 = e1, e1 = t;
      if (type in flipX) type = flipX[type]; // Upstream also sets the cursor.
    }

    if (s1 < n1) {
      signY *= -1;
      t = n0, n0 = s0, s0 = t;
      t = n1, n1 = s1, s1 = t;
      if (type in flipY) type = flipY[type]; // Upstream also sets the cursor.
    }

    if (state.selection) selection = state.selection; // May be set by brush.move!
    if (lockX) w1 = selection[0][0], e1 = selection[1][0];
    if (lockY) n1 = selection[0][1], s1 = selection[1][1];

    if (selection[0][0] !== w1
        || selection[0][1] !== n1
        || selection[1][0] !== e1
        || selection[1][1] !== s1) {
      state.selection = [[w1, n1], [e1, s1]];
      // Upstream: redraw.call(that); emit.brush(event, mode.name);
    }
  }

  return () => {
    let sum = 0;
    for (let i = 0; i < 1024; i++) {
      const x = resizeCoordinate(i);
      point[0] = x;
      point[1] = x;
      move();
      sum += state.selection[1][0];
    }
    return sum;
  };
}

// The fields that BrushBehavior.hitTest and filterInto read.
const XY = 0, X = 1, Y = 2;
const brush = {
  mode: XY,
  extent: {x0: 0, y0: 0, x1: 100, y1: 100},
  handleSize: 6,
  present: true,
  x0: 20, y0: 20, x1: 80, y1: 80,
};
// The indexes of the BrushHandle values.
const NONE = 0, OVERLAY = 1, SELECTION = 2, HN = 3, HS = 4, HE = 5, HW = 6,
    HNW = 7, HNE = 8, HSW = 9, HSE = 10;

function hitTest(b, x, y) {
  const extent = b.extent;
  if (!Number.isFinite(x) || !Number.isFinite(y) || x < extent.x0 || x > extent.x1
      || y < extent.y0 || y > extent.y1) {
    return NONE;
  }
  if (b.present) {
    const h = b.handleSize / 2;
    const w = b.mode !== Y && Math.abs(x - b.x0) <= h;
    const e = b.mode !== Y && Math.abs(x - b.x1) <= h;
    const n = b.mode !== X && Math.abs(y - b.y0) <= h;
    const s = b.mode !== X && Math.abs(y - b.y1) <= h;
    if (s && e) return HSE;
    if (s && w) return HSW;
    if (n && e) return HNE;
    if (n && w) return HNW;
    if (x >= b.x0 - h && x <= b.x1 + h) {
      if (s) return HS;
      if (n) return HN;
    }
    if (y >= b.y0 - h && y <= b.y1 + h) {
      if (e) return HE;
      if (w) return HW;
    }
    if (x >= b.x0 && x <= b.x1 && y >= b.y0 && y <= b.y1) return SELECTION;
  }
  return OVERLAY;
}

function filterInto(b, points, mask) {
  if (points.length % 2 !== 0 || mask.length < points.length / 2) {
    throw new RangeError("Expected pairs and one output byte per point");
  }
  let count = 0;
  const useX = b.mode !== Y, useY = b.mode !== X;
  const a = b.x0, c = b.x1, bb = b.y0, d = b.y1;
  for (let i = 0, j = 0; i < points.length; i += 2, j++) {
    const selected = b.present
        && (!useX || points[i] >= a && points[i] <= c)
        && (!useY || points[i + 1] >= bb && points[i + 1] <= d);
    mask[j] = selected ? 1 : 0;
    if (selected) count++;
  }
  return count;
}

const points = randomCoordinates(4800);
const mask = new Uint8Array(2400);
const cases = {
  'resize.pointer': [1024, resizeKernel()],
  'hitTest.grid': [1024, () => {
    let sum = 0;
    for (let i = 0; i < hitX.length; i++) sum += hitTest(brush, hitX[i], hitY[i]);
    return sum;
  }],
  'filter.random.2400': [2400, () => filterInto(brush, points, mask)],
};

// The rules of bench_runner.dart, on performance.now() in milliseconds.
const warmUpMs = 300, minBatchMs = 50, minBatchSteps = 200, batches = 9;
function clockStepMs() {
  const steps = [];
  for (let k = 0; k < 5; k++) {
    const t0 = performance.now();
    let t1 = t0;
    while (t1 === t0) t1 = performance.now();
    let t2 = t1;
    while (t2 === t1) t2 = performance.now();
    steps.push(t2 - t1);
  }
  steps.sort((a, b) => a - b);
  return steps[2];
}
let sink = 0;
function time(calls, run) {
  const start = performance.now();
  for (let i = 0; i < calls; i++) sink += run();
  return performance.now() - start;
}
const step = clockStepMs();
const minMs = Math.max(minBatchMs, minBatchSteps * step);
for (const [name, [ops, run]] of Object.entries(cases)) {
  const check = run();
  const warm = performance.now();
  while (performance.now() - warm < warmUpMs) sink += run();
  let calls = 1;
  while (time(calls, run) < minMs) calls *= 2;
  const ms = [];
  for (let b = 0; b < batches; b++) ms.push(time(calls, run));
  ms.sort((a, b) => a - b);
  const ns = (t) => t * 1e6 / (calls * ops);
  const steps = Math.floor(ms[0] / step);
  console.log(JSON.stringify({
    case: name,
    ns: ns(ms[batches >> 1]),
    min: ns(ms[0]),
    max: ns(ms[batches - 1]),
    check,
    calls,
    batchMs: ms[batches >> 1],
    clockStepUs: step * 1000,
    steps,
    valid: steps * 2 >= minBatchSteps,
    sink: Number.isFinite(sink) ? 1 : 0,
  }));
}
