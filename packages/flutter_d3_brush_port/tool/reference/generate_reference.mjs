// Original code, not ported from d3-brush: pinned-source DOM reference traces.
// npm install --prefix /tmp/d3-brush-reference d3-brush@3.0.0 jsdom@26.1.0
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
const cases = [];
const handles = {n:[50,20],s:[50,80],e:[80,50],w:[20,50],nw:[20,20],ne:[80,20],sw:[20,80],se:[80,80],selection:[50,50]};
for (const mode of ['xy','x','y']) {
  for (const [handle, down] of Object.entries(handles)) {
    if (mode === 'x' && !['w','e','selection'].includes(handle)) continue;
    if (mode === 'y' && !['n','s','selection'].includes(handle)) continue;
    for (const delta of [[10,10],[100,100],[-100,-100]]) {
      cases.push({mode, handle, down, moves:[[down[0]+delta[0],down[1]+delta[1]],down], initial:mode==='xy'?[[20,20],[80,80]]:[20,80]});
    }
  }
  cases.push({mode,handle:'overlay',down:[30,40],moves:[[70,80],[-50,140],[50,60]],initial:null});
}
const dart = (v) => v === null ? 'null' : Array.isArray(v) ? '['+v.map(dart).join(', ')+']' : String(v);
let output = '// Original code, not ported from d3-brush: generated pinned Node traces.\n';
output += '// Node v24.22.1, darwin-arm64. Regenerate with tool/reference/generate_reference.mjs.\n';
output += "import 'package:flutter_d3_brush_port/d3_brush.dart';\n";
output += 'typedef BrushReference = ({BrushMode mode, List<double>? initial, List<double> down, List<List<double>> moves, List<List<double>?> selections, List<String> events});\n';
output += 'const brushReferences = <BrushReference>[\n';
for (const c of cases) {
  const {window} = new JSDOM('<svg><g></g></svg>', {pretendToBeVisual:true});
  const group = select(window.document.querySelector('g'));
  const b = ({xy:brush,x:brushX,y:brushY}[c.mode])().extent([[0,0],[100,100]]).touchable(false);
  group.call(b);
  if (c.initial) group.call(b.move,c.initial);
  const events=[];
  b.on('start.ref brush.ref end.ref',e=>events.push(e.type));
  const fire = (target,type,p) => target.dispatchEvent(new window.MouseEvent(type,{view:window,bubbles:true,clientX:p[0],clientY:p[1],buttons:1}));
  const target=group.select(c.handle==='overlay'?'.overlay':c.handle==='selection'?'.selection':'.handle--'+c.handle).node();
  fire(target,'mousedown',c.down);
  const selections=[];
  for(const p of c.moves) {
    fire(window,'mousemove',p);
    selections.push(brushSelection(group.node())?.flat()??null);
  }
  fire(window,'mouseup',c.moves.at(-1));
  selections.push(brushSelection(group.node())?.flat()??null);
  output += `(mode: BrushMode.${c.mode}, initial: ${dart(c.initial?.flat()??null)}, down: ${dart(c.down)}, moves: ${dart(c.moves)}, selections: ${dart(selections)}, events: [${events.map(e=>"'"+e+"'").join(',')}]),\n`;
  window.close();
}
output += '];\n';
// Shift pressed after movement must choose the next incremental motion's axis.
{
  const {window} = new JSDOM('<svg><g></g></svg>', {pretendToBeVisual:true});
  const group = select(window.document.querySelector('g'));
  const b = brush().extent([[0,0],[100,100]]).touchable(false);
  group.call(b).call(b.move, [[20,20],[80,80]]);
  const mouse = (target,type,x,y) => target.dispatchEvent(new window.MouseEvent(type,{view:window,bubbles:true,clientX:x,clientY:y,buttons:1}));
  mouse(group.select('.selection').node(),'mousedown',50,50);
  mouse(window,'mousemove',60,50);
  window.dispatchEvent(new window.KeyboardEvent('keydown',{key:'Shift',keyCode:16,shiftKey:true,bubbles:true}));
  const values=[brushSelection(group.node()).flat()];
  mouse(window,'mousemove',61,60);
  values.push(brushSelection(group.node()).flat());
  window.dispatchEvent(new window.KeyboardEvent('keyup',{key:'Shift',keyCode:16,bubbles:true}));
  values.push(brushSelection(group.node()).flat());
  mouse(window,'mouseup',61,60);
  output += `const shiftMidDragReference = <List<double>>${dart(values)};\n`;
  window.close();
}
writeFileSync(path.join(root,'packages/flutter_d3_brush_port/test/port/reference_data.dart'),output);
console.log(`Generated ${cases.length + 1} traces from pinned d3-brush ${JSON.parse(readFileSync(path.join(root,'third_party/d3-brush/package.json'))).version}`);
