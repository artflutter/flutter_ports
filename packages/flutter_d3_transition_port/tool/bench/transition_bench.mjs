// Original code, not ported from d3-transition: the upstream benchmark cases.
//
// The cases of transition_bench.dart on the pinned d3-transition v3.0.1
// sources, on plain objects. The bare imports `d3-*` resolve to
// third_party/<module>/src/index.js: run_bench.dart gives the resolve hooks
// in Node.js and an import map in a browser. Each case prints one JSON line.

// The real clock of the timing, before the host replaces `performance`.
const realPerformance = globalThis.performance;
const ms = () => realPerformance.now();

// The host of d3-timer that the benchmark drives frame by frame, as _Host of
// the Dart cases: frames of 16 ms, alarms in a list.
let time = 1000;
let frames = [];
const alarms = [];
const host = {now: () => time};
Object.defineProperty(globalThis, 'performance', {value: host, configurable: true});
const fakeFrame = callback => {
  const handle = {callback};
  frames.push(handle);
  return handle;
};
if (typeof window === 'object') window.requestAnimationFrame = fakeFrame;
globalThis.setTimeout = (callback, delay) => {
  if (delay === 17 && typeof window !== 'object') return fakeFrame(callback);
  const alarm = {callback, due: time + Math.max(0, delay || 0)};
  alarms.push(alarm);
  return alarm;
};
globalThis.clearTimeout = handle => { if (handle) handle.callback = null; };
globalThis.setInterval = callback => ({callback: null});
globalThis.clearInterval = () => {};

function frame() {
  time += 16;
  const due = frames;
  frames = [];
  for (const handle of due) {
    const callback = handle.callback;
    handle.callback = null;
    if (callback) callback(time);
  }
  for (let i = 0; i < alarms.length; i++) {
    const alarm = alarms[i];
    if (alarm.due <= time) {
      alarms.splice(i--, 1);
      const callback = alarm.callback;
      alarm.callback = null;
      if (callback) callback();
    }
  }
}

const {selectAll} = await import('d3-selection');
const {easeCubicInOut, easeBounce} = await import('d3-ease');
const {interpolateNumber, interpolateRgb} = await import('d3-interpolate');
const {active, interrupt} = await import('d3-transition');

function run(n) {
  for (let i = 0; i < n; i++) frame();
}

function bench(name, n, frameCount, setup, timeSetup = false, reps = 7) {
  const times = [];
  for (let rep = -2; rep < reps; rep++) {
    const t0 = ms();
    setup(n);
    const t1 = ms();
    run(frameCount);
    const t2 = ms();
    if (rep >= 0) times.push(timeSetup ? t2 - t0 : t2 - t1);
    run(120);
  }
  times.sort((a, b) => a - b);
  const median = times[times.length >> 1];
  console.log(JSON.stringify({
    case: `${name}/${n}`, frames: frameCount,
    ms: +median.toFixed(4), minMs: +times[0].toFixed(4),
  }));
}

const xs = new Float64Array(10000);
const ys = new Float64Array(10000);
const fills = new Array(10000).fill('rgb(0, 0, 0)');
const plains = n => Array.from({length: n}, () => ({x: 0, y: 0}));
let flip = false;

for (const n of [64, 1000, 10000]) {
  bench('create', n, 1, n => {
    selectAll(plains(n)).transition()
      .delay((d, i) => i * 0.5)
      .duration((d, i) => 300 + i % 7)
      .tween('t', function() { return t => { this.x = t; }; });
  }, true);
  bench('run.function', n, 30, n => {
    selectAll(plains(n)).transition().duration(1000).ease(easeCubicInOut)
      .tween('x', function(d, i) { return t => { this.x = i * t; }; });
  });
  bench('run.double', n, 30, n => {
    selectAll(plains(n)).transition().duration(1000)
      .tween('x', function(d, i) {
        const a = this.x, b = i + 1;
        if (a === b) return null;
        const v = interpolateNumber(a, b);
        return t => { this.x = v(t); };
      });
  });
  // Upstream has no flat tween: the closures of attr write the arrays.
  bench('run.buffer', n, 30, n => {
    flip = !flip;
    selectAll(plains(n)).transition().duration(1000)
      .tween('x', (d, i) => {
        const v = interpolateNumber(xs[i], flip ? i + 1 : -i - 1);
        return t => { xs[i] = v(t); };
      })
      .tween('y', (d, i) => {
        const v = interpolateNumber(ys[i], flip ? 2 * i + 1 : -2 * i - 1);
        return t => { ys[i] = v(t); };
      })
      .tween('fill', (d, i) => {
        const v = interpolateRgb(fills[i], flip ? 'steelblue' : 'rgba(165, 42, 42, 0.5)');
        return t => { fills[i] = v(t); };
      });
  });
  bench('interrupt.newer', n, 30, n => {
    const marks = plains(n);
    selectAll(marks).transition().duration(1000).tween('x', function() { return t => { this.x = t; }; });
    run(5);
    selectAll(marks).transition().duration(1000).tween('x', function() { return t => { this.y = t; }; });
  });
  bench('interrupt.call', n, 1, n => {
    const marks = plains(n);
    selectAll(marks).transition().duration(1000).tween('x', function() { return t => { this.x = t; }; });
    run(3);
    for (const m of marks) interrupt(m);
  }, true);
  bench('run.chain', n, 60, n => {
    selectAll(plains(n)).transition().duration(200)
      .tween('x', function() { return t => { this.x = t; }; })
      .transition().ease(easeBounce)
      .tween('y', function() { return t => { this.y = t; }; })
      .transition()
      .tween('x', function() { return t => { this.x = 1 - t; }; });
  });
  const plain = plains(n);
  selectAll(plain).transition().duration(100000);
  run(3);
  const times = [];
  let found = 0;
  for (let rep = -2; rep < 7; rep++) {
    const t0 = ms();
    for (let k = 0; k < 20; k++) {
      for (const target of plain) if (active(target) !== null) found++;
    }
    if (rep >= 0) times.push(ms() - t0);
  }
  times.sort((a, b) => a - b);
  if (found === 0) throw new Error('no active transition');
  console.log(JSON.stringify({
    case: `active.map/${n}`, frames: 0,
    ms: +times[times.length >> 1].toFixed(4), minMs: +times[0].toFixed(4),
  }));
  for (const m of plain) interrupt(m);
  run(3);
}
