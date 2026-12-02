// Original code, not ported from d3-brush: pinned-source DOM reference traces.
// npm install --prefix /tmp/d3-brush-reference d3-brush@3.0.0 jsdom@26.1.0
// Then run `dart format test/port/reference_data.dart` in the package.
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
const {select} = await import(pathToFileURL(path.join(root, 'third_party/d3-selection/src/index.js')));
const {brush, brushX, brushY, brushSelection} = await import(pathToFileURL(path.join(root, 'third_party/d3-brush/src/index.js')));

// A trace is one gesture. A step is [kind, x, y, keys] for a pointer input
// (down, move, up) or [kind, key] for a key input (keydown, keyup of Shift,
// Alt, Space or Meta). keys of a down are the modifiers of the mousedown:
// a Alt, c Control, m Meta, s Shift, _ Space, 2 the secondary button; later
// inputs carry the keys that are down after the key inputs before them.
const traces = [];
const sides = {n:[50,20],s:[50,80],e:[80,50],w:[20,50],nw:[20,20],ne:[80,20],sw:[20,80],se:[80,80],selection:[50,50]};
for (const mode of ['xy','x','y']) {
  for (const [target, down] of Object.entries(sides)) {
    if (mode === 'x' && !['w','e','selection'].includes(target)) continue;
    if (mode === 'y' && !['n','s','selection'].includes(target)) continue;
    for (const delta of [[10,10],[100,100],[-100,-100]]) {
      traces.push({name: `${mode} ${target} ${delta}`, mode, target, initial: mode === 'xy' ? [[20,20],[80,80]] : [20,80],
        steps: [['down', ...down], ['move', down[0] + delta[0], down[1] + delta[1]], ['move', ...down], ['up', ...down]]});
    }
  }
  traces.push({name: `${mode} overlay`, mode, target: 'overlay', initial: null,
    steps: [['down',30,40], ['move',70,80], ['move',-50,140], ['move',50,60], ['up',50,60]]});
}
const box = [[20,20],[80,80]];
const named = (name, target, steps, more = {}) => traces.push({name, mode: 'xy', target, initial: box, steps, ...more});
// Alt and Space mid-drag, inside and beyond the extent.
named('Alt while e is clamped', 'e', [['down',80,50], ['move',150,50], ['keydown','Alt'], ['move',140,50], ['keyup','Alt'], ['move',50,50], ['up',50,50]]);
named('Space while e is clamped', 'e', [['down',80,50], ['move',150,50], ['keydown','Space'], ['move',140,50], ['keyup','Space'], ['move',50,50], ['up',50,50]]);
named('Space beyond e, then back inside', 'e', [['down',80,50], ['move',130,50], ['keydown','Space'], ['move',90,50], ['up',90,50]]);
named('Alt beyond se, then back inside', 'se', [['down',80,80], ['move',120,120], ['keydown','Alt'], ['move',110,110], ['keyup','Alt'], ['move',90,90], ['up',90,90]]);
named('Alt release beyond the extent', 'overlay', [['down',50,50,'a'], ['move',130,60], ['keyup','Alt'], ['move',90,60], ['up',90,60]], {initial: null});
named('Alt down and up inside on nw', 'nw', [['down',20,20], ['move',30,25], ['keydown','Alt'], ['move',35,30], ['keyup','Alt'], ['move',25,40], ['up',25,40]]);
named('Alt mid-drag of a new selection', 'overlay', [['down',30,40], ['move',60,70], ['keydown','Alt'], ['move',70,80], ['keyup','Alt'], ['move',20,20], ['up',20,20]], {initial: null});
named('Space, Alt, Space up with Alt on se', 'se', [['down',80,80], ['move',90,85], ['keydown','Space'], ['move',95,95], ['keydown','Alt'], ['move',99,90], ['keyup','Space'], ['move',85,85], ['keyup','Alt'], ['move',70,70], ['up',70,70]]);
named('Alt, Space, Alt up, Space up on w', 'w', [['down',20,50], ['move',10,50], ['keydown','Alt'], ['move',5,50], ['keydown','Space'], ['move',-20,50], ['keyup','Alt'], ['keyup','Space'], ['move',40,50], ['up',40,50]]);
named('Space and Alt during a drag', 'selection', [['down',50,50], ['move',60,60], ['keydown','Space'], ['move',70,70], ['keydown','Alt'], ['move',120,120], ['keyup','Alt'], ['keyup','Space'], ['move',40,40], ['up',40,40]]);
named('Alt after e crosses w', 'e', [['down',80,50], ['move',10,50], ['keydown','Alt'], ['move',0,50], ['keyup','Alt'], ['move',90,50], ['up',90,50]]);
named('Alt, then Space while e is clamped', 'e', [['down',80,50], ['move',150,50], ['keydown','Alt'], ['keydown','Space'], ['move',140,50], ['keyup','Space'], ['keyup','Alt'], ['move',60,50], ['up',60,50]]);
named('Space after e crosses w', 'e', [['down',80,50], ['move',10,50], ['keydown','Space'], ['move',-30,50], ['keyup','Space'], ['move',50,50], ['up',50,50]]);
named('Space held at the down, then its key repeat', 'e', [['down',80,50,'_'], ['keydown','Space'], ['move',90,50], ['keyup','Space'], ['move',70,50], ['up',70,50]]);
named('Space key repeat', 'e', [['down',80,50], ['move',90,50], ['keydown','Space'], ['keydown','Space'], ['move',95,50], ['keyup','Space'], ['up',95,50]]);
named('Alt at the down on e', 'e', [['down',80,50,'a'], ['move',90,50], ['move',150,50], ['keyup','Alt'], ['move',60,50], ['up',60,50]]);
named('Alt at the down on nw, crossing', 'nw', [['down',20,20,'a'], ['move',60,60], ['move',10,10], ['up',10,10]]);
// Meta.
named('Meta mid-drag', 'e', [['down',80,50], ['move',90,50], ['keydown','Meta'], ['move',95,50], ['keyup','Meta'], ['up',95,50]]);
named('Meta at the down on e', 'e', [['down',80,50,'m'], ['move',90,60], ['up',90,60]]);
named('Meta click on the selection', 'selection', [['down',50,50,'m'], ['up',50,50]]);
// Shift.
named('Shift with a zero first move', 'selection', [['down',50,50,'s'], ['move',50,50], ['move',60,52], ['up',60,52]]);
named('Shift mid-drag', 'selection', [['down',50,50], ['move',60,50], ['keydown','Shift'], ['move',61,60], ['keyup','Shift'], ['up',61,60]]);
named('Shift on an edge handle', 'e', [['down',80,50,'s'], ['move',90,60], ['up',90,60]]);
named('Shift up with no lock on an edge', 'e', [['down',80,50], ['move',90,50], ['keydown','Shift'], ['keyup','Shift'], ['up',90,50]]);
named('Shift and Alt on se', 'se', [['down',80,80,'s'], ['move',90,85], ['keydown','Alt'], ['move',95,90], ['keyup','Shift'], ['move',95,95], ['keyup','Alt'], ['up',95,95]]);
named('Shift lock, then Space on nw', 'nw', [['down',20,20], ['keydown','Shift'], ['move',10,12], ['keydown','Space'], ['move',5,30], ['keyup','Space'], ['keyup','Shift'], ['up',5,30]]);
// Selections larger than the extent.
named('drag a selection wider than the extent', 'selection', [['down',50,50], ['move',60,50], ['move',40,50], ['up',40,50]], {initial: [[-5,20],[105,80]]});
named('drag a selection larger than the extent', 'selection', [['down',50,50], ['move',80,50], ['move',20,70], ['up',20,70]], {initial: [[-20,-30],[120,130]]});
traces.push({name: 'y drag a selection taller than the extent', mode: 'y', target: 'selection', initial: [-10,120],
  steps: [['down',50,50], ['move',50,60], ['move',50,40], ['up',50,40]]});
// An extent that does not start at the origin.
named('Alt on e in an offset extent', 'e', [['down',70,50], ['move',150,50], ['keydown','Alt'], ['move',140,50], ['keyup','Alt'], ['move',5,50], ['up',5,50]], {extent: [[10,20],[110,90]], initial: [[30,30],[70,70]]});
named('new selection in an offset extent', 'overlay', [['down',50,50], ['move',0,0], ['move',200,200], ['up',200,200]], {extent: [[10,20],[110,90]], initial: null});
// Axis brushes.
traces.push({name: 'x Alt while e is clamped', mode: 'x', target: 'e', initial: [20,80],
  steps: [['down',80,50], ['move',150,50], ['keydown','Alt'], ['move',140,50], ['keyup','Alt'], ['move',50,50], ['up',50,50]]});
traces.push({name: 'x Space on w', mode: 'x', target: 'w', initial: [20,80],
  steps: [['down',20,50], ['move',-10,50], ['keydown','Space'], ['move',30,50], ['keyup','Space'], ['move',60,50], ['up',60,50]]});
traces.push({name: 'y Alt on n', mode: 'y', target: 'n', initial: [20,80],
  steps: [['down',50,20], ['move',50,-30], ['keydown','Alt'], ['move',50,10], ['keyup','Alt'], ['up',50,10]]});
// The filter, keyModifiers and a click.
named('Control is filtered', 'selection', [['down',50,50,'c'], ['move',60,60], ['up',60,60]]);
named('the secondary button is filtered', 'selection', [['down',50,50,'2'], ['move',60,60], ['up',60,60]]);
named('keyModifiers off', 'e', [['down',80,50,'ams'], ['move',90,60], ['keydown','Space'], ['move',95,60], ['keyup','Space'], ['up',95,60]], {keyModifiers: false});
named('a click on the overlay clears', 'overlay', [['down',10,10], ['up',10,10]]);
// A brush listener that snaps the selection with brush.move.
named('snap, then Alt', 'e', [['down',80,50], ['move',93,50], ['keydown','Alt'], ['move',97,50], ['keyup','Alt'], ['move',84,50], ['up',84,50]], {snap: true});

const keyCodes = {Shift: 16, Alt: 18, Space: 32, Meta: 91};
const keyFlags = {Shift: 's', Alt: 'a', Space: '_', Meta: 'm'};
const record = (selection) => selection === null ? null : selection.flat();
function run(trace) {
  const {window} = new JSDOM('<svg><g></g></svg>', {pretendToBeVisual: true});
  const group = select(window.document.querySelector('g'));
  const extent = trace.extent ?? [[0,0],[100,100]];
  const b = ({xy: brush, x: brushX, y: brushY}[trace.mode])().extent(extent).touchable(false).keyModifiers(trace.keyModifiers ?? true);
  group.call(b);
  if (trace.initial) group.call(b.move, trace.initial);
  const dispatched = [];
  const events = [];
  b.on('start.ref brush.ref end.ref', (e) => {
    const source = dispatched.indexOf(e.sourceEvent);
    events.push([e.type, e.mode ?? null, record(e.selection), source < 0 ? null : source]);
  });
  if (trace.snap) {
    b.on('brush.snap', (e) => {
      if (!e.sourceEvent) return;
      group.call(b.move, e.selection.map((p) => p.map((v) => Math.floor(v / 10) * 10)));
    });
  }
  const target = group.select(trace.target === 'overlay' ? '.overlay' : trace.target === 'selection' ? '.selection' : '.handle--' + trace.target).node();
  let keys = '';
  const steps = [];
  for (const step of trace.steps) {
    const [kind] = step;
    let event, x = 0, y = 0;
    if (kind === 'keydown' || kind === 'keyup') {
      const key = step[1];
      keys = kind === 'keydown' ? (keys.includes(keyFlags[key]) ? keys : keys + keyFlags[key]) : keys.replace(keyFlags[key], '');
      event = new window.KeyboardEvent(kind, {key: key === 'Space' ? ' ' : key, keyCode: keyCodes[key], bubbles: true,
        altKey: keys.includes('a'), ctrlKey: keys.includes('c'), metaKey: keys.includes('m'), shiftKey: keys.includes('s')});
    } else {
      [, x, y] = step;
      if (kind === 'down') keys = step[3] ?? '';
      event = new window.MouseEvent({down: 'mousedown', move: 'mousemove', up: 'mouseup'}[kind], {view: window, bubbles: true, clientX: x, clientY: y,
        buttons: 1, button: keys.includes('2') ? 2 : 0,
        altKey: keys.includes('a'), ctrlKey: keys.includes('c'), metaKey: keys.includes('m'), shiftKey: keys.includes('s')});
    }
    dispatched.push(event);
    (kind === 'down' ? target : window).dispatchEvent(event);
    steps.push([kind, x, y, keys, record(brushSelection(group.node()))]);
  }
  window.close();
  return {steps, events, extent: extent.flat()};
}

// The hit regions: the rectangles of the overlay, of the selection and of
// each handle, in document order, for a handleSize. The handles reach past
// the extent at its borders, and a selection can lie outside it.
const hits = [];
for (const [mode, handleSize, selection] of [
  ['xy', 0, [[20,20],[80,80]]], ['xy', 6, [[20,20],[80,80]]], ['xy', 20, [[20,20],[80,80]]],
  ['xy', 20, [[40,40],[45,45]]], ['x', 20, [20,80]], ['y', 0, [20,80]], ['y', 20, [40,44]],
  ['xy', 20, [[0,0],[100,100]]], ['xy', 0, [[0,0],[100,100]]], ['xy', 10, [[-30,60],[40,130]]],
  ['x', 20, [0,100]], ['x', 10, [-20,30]], ['y', 10, [60,115]],
]) {
  const {window} = new JSDOM('<svg><g></g></svg>', {pretendToBeVisual: true});
  const group = select(window.document.querySelector('g'));
  const b = ({xy: brush, x: brushX, y: brushY}[mode])().extent([[0,0],[100,100]]).touchable(false).handleSize(handleSize);
  group.call(b).call(b.move, selection);
  const rects = [];
  group.selectAll('.overlay,.selection,.handle').each(function(d) {
    rects.push([d.type, ...['x', 'y', 'width', 'height'].map((a) => +this.getAttribute(a))]);
  });
  hits.push({mode, handleSize, selection: selection.flat(), rects});
  window.close();
}

const dart = (v) => v === null ? 'null' : Array.isArray(v) ? '[' + v.map(dart).join(', ') + ']' : typeof v === 'string' ? `'${v}'` : String(v);
const tuple = (v) => '(' + v.map(dart).join(', ') + ')';
let output = '// Original code, not ported from d3-brush: generated pinned Node traces.\n';
output += '// Node v24.22.1, darwin-arm64. Regenerate with tool/reference/generate_reference.mjs.\n';
output += "import 'package:flutter_d3_brush_port/d3_brush.dart';\n\n";
output += '/// An input: kind (down, move, up, keydown, keyup), x, y, the keys down\n';
output += '/// after it (a Alt, c Control, m Meta, s Shift, _ Space, 2 the secondary\n';
output += '/// button) and the selection after it.\n';
output += 'typedef BrushStep = (String, double, double, String, List<double>?);\n\n';
output += '/// An event: type, mode, selection and the index of its source input.\n';
output += 'typedef BrushTraceEvent = (String, String?, List<double>?, int?);\n\n';
output += '/// A gesture of the pinned d3-brush in jsdom.\n';
output += 'typedef BrushReference = ({String name, BrushMode mode, List<double> extent, List<double>? initial, String target, bool keyModifiers, bool snap, List<BrushStep> steps, List<BrushTraceEvent> events});\n\n';
output += 'const brushReferences = <BrushReference>[\n';
for (const trace of traces) {
  const {steps, events, extent} = run(trace);
  output += `(name: ${dart(trace.name)}, mode: BrushMode.${trace.mode}, extent: ${dart(extent)}, initial: ${dart(trace.initial === null ? null : trace.initial.flat())}, target: ${dart(trace.target)}, keyModifiers: ${trace.keyModifiers ?? true}, snap: ${trace.snap ?? false}, `;
  output += `steps: [${steps.map(tuple).join(', ')}], events: [${events.map(tuple).join(', ')}]),\n`;
}
output += '];\n\n';
output += '/// The overlay, selection and handle rectangles (type, x, y, width, height)\n';
output += '/// that upstream draws, in document order, on the extent [0, 0, 100, 100].\n';
output += 'typedef BrushHitReference = ({BrushMode mode, double handleSize, List<double> selection, List<(String, double, double, double, double)> rects});\n\n';
output += 'const brushHitReferences = <BrushHitReference>[\n';
for (const hit of hits) {
  output += `(mode: BrushMode.${hit.mode}, handleSize: ${hit.handleSize}, selection: ${dart(hit.selection)}, rects: [${hit.rects.map(tuple).join(', ')}]),\n`;
}
output += '];\n\n';
// Shift pressed after movement must choose the next incremental motion's axis.
{
  const shift = run(traces.find((t) => t.name === 'Shift mid-drag')).steps;
  output += `const shiftMidDragReference = <List<double>>${dart([shift[2][4], shift[3][4], shift[4][4]])};\n`;
}
writeFileSync(path.join(root, 'packages/flutter_d3_brush_port/test/port/reference_data.dart'), output);
console.log(`Generated ${traces.length} traces and ${hits.length} hit regions from pinned d3-brush ${JSON.parse(readFileSync(path.join(root, 'third_party/d3-brush/package.json'))).version}`);
