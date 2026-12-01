// Generate typed Dart references from the pinned JavaScript, never at runtime.
import * as p from '../../../../third_party/d3-polygon/src/index.js';
import {writeFileSync} from 'node:fs';
const number = x => Number.isNaN(x) ? 'double.nan' : x === Infinity ? 'double.infinity' : x === -Infinity ? 'double.negativeInfinity' : Object.is(x,-0) ? '-0.0' : Number.isInteger(x) && Math.abs(x)<1e21 ? `${x}.0` : `${x}`;
const point = p => `(${p.map(number).join(', ')})`;
const points = ps => ps === null ? 'null' : `<PolygonPoint>[${ps.map(point).join(', ')}]`;
const cases = [
  [[0,0]], [[0,0],[1,1]], [[0,0],[1,1],[2,2]],
  [[1,1],[1,1],[1,1]], [[0,2],[0,0],[0,1],[0,1]],
  [[0,0],[0,10],[4,10],[4,4],[10,4],[10,0]],
  [[0,0],[10,10],[0,10],[10,0]],
  [[-0,0],[0,-0],[1,0],[1,1],[0,1]],
];
let state=42;
const random=()=>{state=(Math.imul(state,1664525)+1013904223)>>>0;return state/4294967296;};
for (let c=0;c<160;c++) {
  const ps=Array.from({length:3+c%61},()=>[Math.floor(random()*41)-20,Math.floor(random()*41)-20]);
  cases.push(ps,ps.toReversed());
}
let out = `// Original code, not ported from d3-polygon: generated Node reference values.\nimport 'package:flutter_d3_polygon_port/d3_polygon.dart';\n\n`;
out += '/// Inputs and outputs from d3-polygon 3.0.1.\nconst polygonReferences = <(List<PolygonPoint>, double, PolygonPoint, List<PolygonPoint>?, double, List<(PolygonPoint, bool)>)>[\n';
for (const ps of cases) {
  const probes=[[0,0],[1,1],[0.5,0.5],[21,21],...ps.slice(0,3)];
  out += `(${points(ps)}, ${number(p.polygonArea(ps))}, ${point(p.polygonCentroid(ps))}, ${points(p.polygonHull(ps))}, ${number(p.polygonLength(ps))}, [${probes.map(q=>`(${point(q)}, ${p.polygonContains(ps,q)})`).join(', ')}]),\n`;
}
out += '];\n';
writeFileSync(new URL('../../test/port/polygon_reference.dart',import.meta.url),out);
