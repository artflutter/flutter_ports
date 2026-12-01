// Original code, not ported from d3-drag: unchanged upstream throughput benchmark.
import {harness} from '../reference/upstream_harness.mjs';
let sink = 0;
function measure(name, operations, run) {
  let start = performance.now(), calls = 0;
  while (performance.now() - start < 150) { sink += run(); calls++; }
  const count = Math.max(1, Math.round(calls / (performance.now()-start) * 16));
  const samples = [];
  for (let b=0;b<9;b++) {
    start = performance.now();
    for (let i=0;i<count;i++) sink += run();
    samples.push((performance.now()-start)*1e6/(count*operations));
  }
  samples.sort((a,b)=>a-b);
  console.log(JSON.stringify({case:name,ns:samples[4],min:samples[0],max:samples[8],sink:Number.isFinite(sink)?1:0}));
}
for (const pointers of [1,2,10]) for (const listeners of [1,8]) {
  const h=harness({listeners});
  for(let n=0;n<pointers;n++) h.down(n,0,0);
  measure(`move.${pointers}.listeners.${listeners}`,1024,()=>{
    for(let i=0;i<1024;i++) h.move(i%pointers,i&63,i&31);
    return h.checksum();
  });
}
const h=harness();
measure('lifecycle',128,()=>{
  for(let i=0;i<128;i++){ h.down(1,0,0);h.move(1,10,20);h.up(1,10,20); }
  return h.checksum();
});
