// Benchmark the pinned upstream with the same inputs and batch sizes as Dart.
import * as p from '../../../../third_party/d3-polygon/src/index.js';
const points = Array.from({length:1024}, (_, i) => [(i*7919)%1009, (i*104729)%1013]);
const cases = {
  area: () => p.polygonArea(points),
  centroid: () => p.polygonCentroid(points)[0],
  contains: i => +p.polygonContains(points, [i%1024,501]),
  length: () => p.polygonLength(points),
  hull: () => p.polygonHull(points).length
};
for (const [name, fn] of Object.entries(cases)) {
  const iterations = name === 'hull' ? 1000 : 10000;
  let checksum = 0;
  for (let i=0;i<iterations;i++) checksum += fn(i);
  const samples = [];
  for (let sample=0;sample<7;sample++) {
    const start = performance.now();
    for (let i=0;i<iterations;i++) checksum += fn(i);
    samples.push((performance.now()-start)*1e6/iterations);
  }
  samples.sort((a,b)=>a-b);
  console.log(JSON.stringify({case:name,ns:samples[3],samples,checksum}));
}
