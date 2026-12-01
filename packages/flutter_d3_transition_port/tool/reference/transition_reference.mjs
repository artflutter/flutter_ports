// Original code, not ported from d3-transition: the Node.js reference traces.
//
// node tool/reference/transition_reference.mjs (from the package folder)
//
// It runs the pinned d3-transition v3.0.1 sources on plain objects, with a
// deterministic host for d3-timer (performance.now, setTimeout and
// setInterval), and writes test/port/transition_reference.dart: for each
// case, the lifecycle events and the tween values in order, with the time of
// d3-timer `now()` of each one. test/port/reference_test.dart runs the same
// cases on the port and compares the traces exactly.
import {execFileSync} from 'node:child_process';
import {writeFileSync} from 'node:fs';
import {registerHooks} from 'node:module';
import {fileURLToPath} from 'node:url';

const root = new URL('../../../../third_party/', import.meta.url);
const pins = {
  'd3-transition': 'c4c94c421e2ef9e9ffc253fab33ccf99f1434901',
};
if (process.version !== 'v24.22.1' || process.arch !== 'arm64' || process.platform !== 'darwin') {
  throw new Error('D3 ADR 0009 requires Node.js v24.22.1 darwin-arm64');
}
for (const [name, commit] of Object.entries(pins)) {
  const head = execFileSync('git', ['-C', fileURLToPath(new URL(name, root)), 'rev-parse', 'HEAD'], {encoding: 'utf8'}).trim();
  if (head !== commit) throw new Error(`${name} is not at ${commit}`);
}

const modules = ['d3-color', 'd3-dispatch', 'd3-ease', 'd3-interpolate', 'd3-selection', 'd3-timer'];
registerHooks({
  resolve(specifier, context, next) {
    if (modules.includes(specifier)) {
      return {shortCircuit: true, url: new URL(`${specifier}/src/index.js`, root).href};
    }
    return next(specifier, context);
  },
});

// The host of d3-timer, as the FakeClock of the Dart tests: a start time of
// 1000, frames of setTimeout(f, 17), and the callbacks in the order of their
// due time, then of their registration.
let time = 1000;
let sequence = 0;
const jobs = new Map();
function schedule(callback, delay, period = 0) {
  const id = ++sequence;
  jobs.set(id, {id, callback, due: time + Math.max(0, delay || 0), period});
  return id;
}
Object.defineProperty(globalThis, 'performance', {value: {now: () => time}, configurable: true});
globalThis.setTimeout = (callback, delay) => schedule(callback, delay);
globalThis.clearTimeout = id => jobs.delete(id);
globalThis.setInterval = (callback, delay) => schedule(callback, delay, delay);
globalThis.clearInterval = id => jobs.delete(id);
function advance(milliseconds) {
  const end = time + milliseconds;
  for (let budget = 100000; ; --budget) {
    if (budget === 0) throw new Error('host loop');
    let next = null;
    for (const job of jobs.values()) {
      if (job.due <= end && (next === null || job.due < next.due || (job.due === next.due && job.id < next.id))) next = job;
    }
    if (next === null) break;
    time = next.due;
    if (next.period === 0) jobs.delete(next.id);
    else next.due += next.period;
    next.callback();
  }
  time = end;
}

const d3 = {
  ...(await import('d3-selection')),
  ...(await import('d3-timer')),
  ...(await import('d3-ease')),
  ...(await import('d3-interpolate')),
  ...(await import(new URL('d3-transition/src/index.js', root).href)),
};

// Each case gets `log(type, index, value)` and returns the milliseconds to
// run. The Dart twin of each case is in test/port/reference_cases.dart.
const nodes = n => Array.from({length: n}, () => ({}));
const cases = {
  stagger(log) {
    d3.selectAll(nodes(4)).transition()
      .delay((d, i) => i * 30)
      .duration(120)
      .on('start', (d, i) => log('start', i))
      .on('end', (d, i) => log('end', i))
      .tween('t', (d, i) => t => log('tick', i, t));
    return 400;
  },
  easeVarying(log) {
    const eases = [d3.easeLinear, d3.easeQuadIn, d3.easeBounceOut, d3.easeBackIn, d3.easeElasticOut, d3.easePolyInOut.exponent(4)];
    d3.selectAll(nodes(eases.length)).transition()
      .duration(100)
      .easeVarying((d, i) => eases[i])
      .tween('t', (d, i) => t => log('tick', i, t));
    return 200;
  },
  durationBy(log) {
    d3.selectAll(nodes(3)).transition()
      .duration((d, i) => i * 40 + 40)
      .on('end', (d, i) => log('end', i))
      .tween('t', (d, i) => t => log('tick', i, t));
    return 300;
  },
  interruptByNewer(log) {
    const s = d3.selectAll(nodes(1));
    s.transition().duration(200)
      .on('start', (d, i) => log('start1', i))
      .on('interrupt', (d, i) => log('interrupt1', i))
      .on('end', (d, i) => log('end1', i))
      .tween('t', (d, i) => t => log('tick1', i, t));
    d3.timeout(() => {
      log('create2', 0);
      s.transition().duration(100)
        .on('start', (d, i) => log('start2', i))
        .on('end', (d, i) => log('end2', i))
        .tween('t', (d, i) => t => log('tick2', i, t));
    }, 60);
    return 400;
  },
  cancelPending(log) {
    const s = d3.selectAll(nodes(2));
    s.transition().delay(100).duration(50)
      .on('start', (d, i) => log('start1', i))
      .on('cancel', (d, i) => log('cancel1', i))
      .tween('t', (d, i) => t => log('tick1', i, t));
    s.transition().duration(50)
      .on('start', (d, i) => log('start2', i))
      .on('end', (d, i) => log('end2', i))
      .tween('t', (d, i) => t => log('tick2', i, t));
    return 300;
  },
  namedChannels(log) {
    const s = d3.selectAll(nodes(1));
    s.transition('x').duration(90)
      .on('end', (d, i) => log('endX', i))
      .tween('t', (d, i) => t => log('x', i, t));
    s.transition('y').delay(20).duration(60).ease(d3.easeSinOut)
      .on('end', (d, i) => log('endY', i))
      .tween('t', (d, i) => t => log('y', i, t));
    return 300;
  },
  chain(log) {
    const t0 = d3.selectAll(nodes(2)).transition()
      .delay((d, i) => i * 10).duration(80).ease(d3.easeLinear)
      .on('end', (d, i) => log('end0', i))
      .tween('t', (d, i) => t => log('tick0', i, t));
    const t1 = t0.transition().duration(60).ease(d3.easeBounce)
      .on('start', (d, i) => log('start1', i))
      .on('end', (d, i) => log('end1', i))
      .tween('t', (d, i) => t => log('tick1', i, t));
    t1.transition().delay(20)
      .on('start', (d, i) => log('start2', i))
      .on('end', (d, i) => log('end2', i))
      .tween('t', (d, i) => t => log('tick2', i, t));
    return 600;
  },
  explicitInterrupt(log) {
    const list = nodes(2);
    const s = d3.selectAll(list);
    s.transition().duration(200)
      .on('interrupt', (d, i) => log('interrupt', i))
      .tween('t', (d, i) => t => log('tick', i, t));
    s.transition('other').duration(150)
      .on('end', (d, i) => log('endOther', i))
      .tween('t', (d, i) => t => log('other', i, t));
    d3.timeout(() => {
      log('interruptCall', 0);
      d3.interrupt(list[0]);
    }, 70);
    return 300;
  },
  sameFrameTakeover(log) {
    const s = d3.selectAll(nodes(1));
    s.transition().duration(80)
      .on('start', (d, i) => log('start1', i))
      .on('interrupt', (d, i) => log('interrupt1', i))
      .tween('t', (d, i) => t => log('tick1', i, t));
    s.transition().duration(80)
      .on('start', (d, i) => log('start2', i))
      .on('end', (d, i) => log('end2', i))
      .tween('t', (d, i) => t => log('tick2', i, t));
    return 200;
  },
  values(log) {
    d3.selectAll(nodes(2)).transition().duration(100).ease(d3.easeBackOut)
      .tween('v', (d, i) => {
        const v = d3.interpolateNumber(10, 90 + i * 10);
        return t => log('value', i, v(t));
      })
      .tween('c', (d, i) => {
        const c = d3.interpolateRgb(i ? 'orange' : 'steelblue', 'brown');
        return t => log('color', i, c(t));
      });
    return 200;
  },
  zeroDuration(log) {
    const s = d3.selectAll(nodes(1));
    const t = s.transition().duration(0).on('end', (d, i) => log('end0', i));
    s.transition().duration(0).on('end', (d, i) => log('end1', i));
    t.transition().duration(0).on('end', (d, i) => log('end2', i));
    return 50;
  },
  longDelay(log) {
    d3.selectAll(nodes(1)).transition().delay(500).duration(50)
      .on('start', (d, i) => log('start', i))
      .on('end', (d, i) => log('end', i))
      .tween('t', (d, i) => t => log('tick', i, t));
    return 700;
  },
};

function dart(value) {
  if (typeof value === 'string') return `'${value}'`;
  if (Number.isInteger(value)) return `${value}.0`;
  return `${value}`;
}

const out = [];
for (const [name, run] of Object.entries(cases)) {
  // Each case starts on a new frame of the host, as each Dart test does.
  advance(1000);
  const start = time;
  const events = [];
  const log = (type, index, value) => {
    const event = [d3.now() - start, type, index];
    if (value !== undefined) event.push(typeof value === 'number' ? value : `${value}`);
    events.push(event);
  };
  advance(run(log));
  out.push(`  '${name}': [\n${events.map(e => `    [${e.map((v, k) => (k === 2 ? `${v}` : dart(v))).join(', ')}],`).join('\n')}\n  ],`);
}

writeFileSync(new URL('../../test/port/transition_reference.dart', import.meta.url), `// Original code, not ported from d3-transition: generated reference traces.
// Generated by tool/reference/transition_reference.mjs from d3-transition
// v3.0.1 in Node.js v24.22.1 darwin-arm64. Do not edit.

/// The events of each case: \`[time - start, type, index, value?]\`.
const Map<String, List<List<Object>>> transitionReference = {
${out.join('\n')}
};
`);
console.log(`wrote ${Object.keys(cases).length} cases`);
