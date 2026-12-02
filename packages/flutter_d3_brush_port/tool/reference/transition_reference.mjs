// Original code, not ported from d3-brush: pinned Node traces of animated moves.
// npm install --prefix /tmp/d3-brush-reference d3-brush@3.0.0 jsdom@26.1.0
// Then run `dart format test/port/transition_reference.dart` in the package.
//
// Each run calls brush.move on a d3-transition of the pinned sources, on a
// fake host with the rules of test/support/fake_clock.dart: the time starts at
// 1000, a frame comes 17 ms after its request, and the jobs run in due order,
// a tie in registration order. The host is in place before d3-timer loads.
import {registerHooks, createRequire} from 'node:module';
import {pathToFileURL} from 'node:url';
import {readFileSync, writeFileSync} from 'node:fs';
import path from 'node:path';

if (process.version !== 'v24.22.1' || process.platform !== 'darwin' || process.arch !== 'arm64') {
  throw new Error('References require Node v24.22.1 darwin-arm64');
}
const root = path.resolve(import.meta.dirname, '../../../..');
const dependencies = process.env.BRUSH_NODE_MODULES ?? '/tmp/d3-brush-reference/node_modules';
const require = createRequire(path.join(dependencies, '../package.json'));
registerHooks({resolve(specifier, context, next) {
  if (specifier.startsWith('d3-')) {
    const pinned = path.join(root, 'third_party', specifier, 'src/index.js');
    return next(pathToFileURL(pinned).href, context);
  }
  return next(specifier, context);
}});
const {JSDOM} = require('jsdom');

let time = 1000;
let jobs = [];
const add = (delay, callback, period = 0) => {
  const job = {due: time + (delay > 0 ? delay : 0), callback, period, cancelled: false};
  jobs.push(job);
  return job;
};
Object.defineProperty(globalThis, 'performance', {value: {now: () => time}, configurable: true, writable: true});
globalThis.window = {requestAnimationFrame: (callback) => add(17, callback)};
globalThis.setTimeout = (callback, delay) => add(delay ?? 0, callback);
globalThis.clearTimeout = (job) => { if (job) job.cancelled = true; };
globalThis.setInterval = (callback, delay) => add(delay, callback, delay);
globalThis.clearInterval = (job) => { if (job) job.cancelled = true; };
const log = [];
// A callback that throws ends its job; the run goes on with the next job.
function advance(milliseconds) {
  const end = time + milliseconds;
  for (;;) {
    let next = null;
    for (const job of jobs) if (!job.cancelled && job.due <= end && (next === null || job.due < next.due)) next = job;
    if (next === null) break;
    time = next.due;
    if (next.period === 0) next.cancelled = true; else next.due += next.period;
    try {
      next.callback();
    } catch (error) {
      log.push(`${time} throw ${error.message}`);
    }
    jobs = jobs.filter((job) => !job.cancelled);
  }
  time = end;
}

const {select} = await import(pathToFileURL(path.join(root, 'third_party/d3-selection/src/index.js')));
const {interrupt} = await import(pathToFileURL(path.join(root, 'third_party/d3-transition/src/index.js')));
const {brush, brushX, brushSelection} = await import(pathToFileURL(path.join(root, 'third_party/d3-brush/src/index.js')));

// A step is [kind, ...]: ['move', selection, duration], ['advance', ms],
// ['interrupt'] (d3-transition interrupt of the node), ['down', x, y, target],
// ['pointer', x, y], ['up', x, y], ['throw', message], ['selection'] and
// ['cursor'] (the cursor of the overlay, which names the active handle).
// A hook [type, n, step] runs the step in the listener of the nth event of
// the type. A run with `diverges` names the row of doc/differences.md where
// the port ends the lifecycle that upstream leaves open.
const box = [[0, 0], [20, 20]];
const to = [[20, 20], [40, 40]];
const far = [[50, 50], [60, 60]];
const other = [[70, 70], [80, 80]];
const wide = [[20, 20], [80, 80]];
const gesture = [['down', 90, 10, 'overlay'], ['pointer', 95, 30], ['up', 95, 30]];
const runs = [
  {name: 'eased move', initial: box, steps: [['move', to, 100], ['advance', 200]]},
  {name: 'to null', initial: box, steps: [['move', null, 100], ['advance', 200]]},
  {name: 'from null', initial: null, steps: [['move', to, 100], ['advance', 200]]},
  {name: 'x eased move', mode: 'x', initial: [0, 20], steps: [['move', [20, 40], 100], ['advance', 200]]},
  {name: 'a duration shorter than a frame', initial: box, steps: [['move', to, 10], ['advance', 100]]},
  {name: 'immediate move while running', initial: box, steps: [['move', to, 100], ['advance', 60], ['move', far, 0], ['advance', 200]]},
  {name: 'animated move while running', initial: box, steps: [['move', to, 100], ['advance', 60], ['move', far, 100], ['advance', 200]]},
  {name: 'clear while running', initial: box, steps: [['move', to, 100], ['advance', 60], ['move', null, 100], ['advance', 200]]},
  {name: 'two animated moves at once', initial: box, steps: [['move', to, 100], ['move', far, 100], ['advance', 200]]},
  {name: 'immediate move while scheduled', initial: box, steps: [['move', to, 100], ['move', far, 0], ['advance', 200]]},
  {name: 'pointer down while running', initial: box, steps: [['move', to, 100], ['advance', 40], ...gesture, ['advance', 200]]},
  {name: 'pointer down while scheduled', initial: box, steps: [['move', to, 100], ...gesture, ['advance', 200]]},
  {name: 'animated move during a gesture', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 55, 55], ['move', [[10, 10], [30, 30]], 50], ['advance', 150], ['pointer', 60, 60], ['up', 60, 60], ['advance', 100]]},
  {name: 'gesture ends during the animation', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 55, 55], ['move', [[10, 10], [30, 30]], 100], ['advance', 40], ['up', 60, 60], ['advance', 200]]},
  {name: 'immediate move during a gesture', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 55, 55], ['move', far, 0], ['pointer', 60, 60], ['up', 60, 60]]},
  {name: 'interrupt while running', initial: box, steps: [['move', to, 100], ['advance', 40], ['interrupt'], ['advance', 200]]},
  {name: 'interrupt while scheduled', initial: box, steps: [['move', to, 100], ['interrupt'], ['advance', 200]]},
  {name: 'end listener starts a timed move', initial: box, steps: [['move', to, 100], ['advance', 400]], hooks: [['end', 1, ['move', far, 100]]]},
  {name: 'end listener moves at once', initial: box, steps: [['move', to, 100], ['advance', 200]], hooks: [['end', 1, ['move', far, 0]]]},
  {name: 'interrupt end listener starts a timed move', initial: box, steps: [['move', to, 100], ['advance', 60], ['move', far, 100], ['advance', 300]], hooks: [['end', 1, ['move', other, 100]]]},
  {name: 'interrupt end listener moves at once', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 60], ['move', far, 100], ['advance', 300]], hooks: [['end', 1, ['move', other, 0]]]},
  {name: 'pointer end listener starts a timed move', initial: box, steps: [['move', to, 100], ['advance', 40], ['down', 90, 10, 'overlay'], ['up', 90, 10], ['advance', 300]], hooks: [['end', 1, ['move', far, 100]]]},
  {name: 'brush listener throws mid-way', initial: box, steps: [['move', to, 100], ['advance', 200]], hooks: [['brush', 2, ['throw', 'brush']]]},
  {name: 'brush listener interrupts mid-way', initial: box, steps: [['move', to, 100], ['advance', 200]], hooks: [['brush', 2, ['interrupt']]]},
  {name: 'brush listener moves at once mid-way', initial: box, steps: [['move', to, 100], ['advance', 200]], hooks: [['brush', 2, ['move', far, 0]]]},
  {name: 'nested immediate moves', initial: box, steps: [['move', to, 0], ['move', far, 0]], hooks: [['start', 1, ['move', other, 0]], ['end', 2, ['move', box, 0]]]},
  {name: 'start listener moves at once', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 200], ...gesture], hooks: [['start', 1, ['move', far, 0]]]},
  {name: 'start listener interrupts', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 200], ['selection'], ...gesture], hooks: [['start', 1, ['interrupt']]]},
  {name: 'start listener throws', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 200], ...gesture], hooks: [['start', 1, ['throw', 'start']]]},
  {name: 'brush listener throws at the last tick', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 200], ...gesture], hooks: [['brush', 6, ['throw', 'last']]]},
  {name: 'brush listener interrupts at the last tick', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 200], ...gesture], hooks: [['brush', 6, ['interrupt']]]},
  {name: 'brush listener moves at once at the last tick', diverges: 'adapt-brush-transition', initial: box, steps: [['move', to, 100], ['advance', 200], ...gesture], hooks: [['brush', 6, ['move', far, 0]]]},
  // Listeners that call the pointer handlers, clear or move during a gesture.
  {name: 'end listener begins a gesture', initial: wide, steps: [['down', 80, 50, 'e'], ['pointer', 90, 50], ['up', 90, 50], ['cursor'], ['pointer', 60, 60], ['up', 60, 60], ['cursor']], hooks: [['end', 1, ['down', 50, 50, 'selection']]]},
  {name: 'start listener clears', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 60, 60], ['up', 60, 60], ['selection']], hooks: [['start', 1, ['move', null, 0]]]},
  {name: 'brush listener clears, then the same point', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 60, 60], ['pointer', 60, 60], ['selection'], ['up', 60, 60], ['selection']], hooks: [['brush', 1, ['move', null, 0]]]},
  {name: 'brush listener clears, then back to the start', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 60, 60], ['pointer', 50, 50], ['selection'], ['up', 50, 50], ['selection']], hooks: [['brush', 1, ['move', null, 0]]]},
  {name: 'brush listener clears twice', initial: wide, steps: [['down', 80, 50, 'e'], ['pointer', 90, 50], ['pointer', 95, 50], ['pointer', 85, 50], ['pointer', 90, 50], ['up', 90, 50], ['selection']], hooks: [['brush', 1, ['move', null, 0]], ['brush', 4, ['move', null, 0]]]},
  {name: 'brush listener ends the gesture', initial: wide, steps: [['down', 50, 50, 'selection'], ['pointer', 60, 60], ['pointer', 70, 70], ['up', 70, 70], ['cursor']], hooks: [['brush', 1, ['up', 60, 60]]]},
  {name: 'interrupt end listener moves at once at a handle down', initial: wide, steps: [['move', [[20, 20], [80, 40]], 100], ['advance', 40], ['down', 80, 30, 'e'], ['pointer', 90, 30], ['up', 90, 30], ['selection']], hooks: [['end', 1, ['move', [[0, 0], [50, 50]], 0]]]},
  {name: 'interrupt end listener clears at a handle down', initial: wide, steps: [['move', [[20, 20], [80, 40]], 100], ['advance', 40], ['down', 80, 30, 'e'], ['pointer', 90, 30], ['up', 90, 30], ['selection']], hooks: [['end', 1, ['move', null, 0]]]},
  {name: 'interrupt end listener begins a gesture', initial: wide, steps: [['move', [[20, 20], [80, 40]], 100], ['advance', 40], ['down', 80, 30, 'e'], ['cursor'], ['pointer', 90, 30], ['up', 90, 30], ['selection'], ...gesture], hooks: [['end', 1, ['down', 50, 30, 'selection']]]},
];

const flat = (selection) => selection === null ? 'null' : JSON.stringify(selection.flat());
function run({mode = 'xy', initial, steps, hooks = []}) {
  const {window} = new JSDOM('<svg><g></g></svg>');
  const group = select(window.document.querySelector('g'));
  const b = (mode === 'x' ? brushX : brush)().extent([[0, 0], [100, 100]]).touchable(false);
  group.call(b);
  if (initial) group.call(b.move, initial);
  log.length = 0;
  const counts = {start: 0, brush: 0, end: 0};
  const perform = (step) => {
    const [kind] = step;
    if (kind === 'advance') advance(step[1]);
    else if (kind === 'move') {
      if (step[2] > 0) group.transition().duration(step[2]).call(b.move, step[1]);
      else group.call(b.move, step[1]);
    } else if (kind === 'interrupt') interrupt(group.node());
    else if (kind === 'down') {
      const target = step[3] === 'overlay' ? '.overlay' : step[3] === 'selection' ? '.selection' : '.handle--' + step[3];
      group.select(target).node().dispatchEvent(new window.MouseEvent('mousedown', {view: window, bubbles: true, clientX: step[1], clientY: step[2], buttons: 1}));
    } else if (kind === 'pointer' || kind === 'up') {
      window.dispatchEvent(new window.MouseEvent(kind === 'up' ? 'mouseup' : 'mousemove', {view: window, bubbles: true, clientX: step[1], clientY: step[2], buttons: 1}));
    } else if (kind === 'throw') throw new Error(step[1]);
    else if (kind === 'selection') log.push(`${time} selection ${flat(brushSelection(group.node()))}`);
    else if (kind === 'cursor') log.push(`${time} cursor ${group.select('.overlay').attr('cursor')}`);
  };
  b.on('start.ref brush.ref end.ref', (event) => {
    log.push(`${time} ${event.type} ${flat(event.selection)} ${event.mode ?? '-'}`);
    const n = ++counts[event.type];
    for (const [type, nth, step] of hooks) if (type === event.type && nth === n) perform(step);
  });
  for (const step of steps) {
    log.push(`${time} > ${step[0]}`);
    perform(step);
  }
  const result = [...log];
  // Drain the host, then start the next run on a new clock at 1000.
  b.on('.ref', null);
  interrupt(group.node());
  advance(5000);
  window.close();
  time = 1000;
  jobs = [];
  return result;
}

const dart = (v) => v === null || v === undefined ? 'null' : Array.isArray(v) ? '[' + v.map(dart).join(', ') + ']' : typeof v === 'string' ? `'${v}'` : String(v);
const step = (s) => {
  const [kind] = s;
  if (kind === 'move') return `('move', ${dart([s[2]])}, ${dart(s[1] === null ? null : s[1].flat())})`;
  if (kind === 'advance') return `('advance', ${dart([s[1]])}, null)`;
  if (kind === 'down' || kind === 'pointer' || kind === 'up') return `('${kind}', ${dart([s[1], s[2]])}, null)`;
  if (kind === 'throw') return `('throw ${s[1]}', <double>[], null)`;
  return `('${kind}', <double>[], null)`;
};
let output = '// Original code, not ported from d3-brush: generated pinned Node traces.\n';
output += '// Node v24.22.1, darwin-arm64. Regenerate with tool/reference/transition_reference.mjs.\n';
output += '// The lines of a log are the texts of the traces; they stay whole.\n';
output += '// ignore_for_file: lines_longer_than_80_chars\n';
output += "import 'package:flutter_d3_brush_port/d3_brush.dart';\n\n";
output += '/// A step: kind (move, advance, interrupt, down, pointer, up, selection,\n';
output += '/// cursor, `throw <message>`), its numbers (the duration of a move, the\n';
output += '/// milliseconds of an advance, the point of a pointer input) and the\n';
output += '/// selection of a move.\n';
output += 'typedef TransitionStep = (String, List<double>, List<double>?);\n\n';
output += '/// A listener runs the step at the nth event of the type.\n';
output += 'typedef TransitionHook = (String, int, TransitionStep);\n\n';
output += '/// A run of brush.move on a d3-transition of the pinned sources, on the\n';
output += '/// fake clock: each line is `<time> <type> <selection> <mode>` for an\n';
output += '/// event, `<time> > <kind>` before a step, `<time> throw <message>`,\n';
output += '/// `<time> selection <selection>` and `<time> cursor <overlay cursor>`.\n';
output += '/// The `diverges` of a run names the row of doc/differences.md where the\n';
output += '/// port differs.\n';
output += 'typedef TransitionReference = ({String name, BrushMode mode, List<double>? initial, List<TransitionStep> steps, List<TransitionHook> hooks, String? diverges, List<String> log});\n\n';
output += 'const transitionReferences = <TransitionReference>[\n';
for (const r of runs) {
  const lines = run(r);
  output += `(name: ${dart(r.name)}, mode: BrushMode.${r.mode ?? 'xy'}, initial: ${dart(r.initial === null ? null : r.initial.flat())}, `;
  output += `steps: [${r.steps.map(step).join(', ')}], hooks: [${(r.hooks ?? []).map(([type, n, s]) => `('${type}', ${n}, ${step(s)})`).join(', ')}], `;
  output += `diverges: ${dart(r.diverges ?? null)}, log: ${dart(lines)}),\n`;
}
output += '];\n';
writeFileSync(path.join(root, 'packages/flutter_d3_brush_port/test/port/transition_reference.dart'), output);
const version = (name) => JSON.parse(readFileSync(path.join(root, 'third_party', name, 'package.json'))).version;
console.log(`Generated ${runs.length} runs from pinned d3-brush ${version('d3-brush')} and d3-transition ${version('d3-transition')}`);
process.exit(0);
