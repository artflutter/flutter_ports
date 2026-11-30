// Original code, not ported from d3-dispatch: matching upstream benchmark.
import {dispatch} from '../../../../third_party/d3-dispatch/src/index.js';
import {performance} from 'node:perf_hooks';
let sink = 0;
const d = dispatch('tick', 'end');
const listener = value => { sink = (sink + value) & 0x7fffffff; };
for (let i = 0; i < 8; i++) d.on(`tick.${i}`, listener);
d.on('end', listener);
const cases = {
  'call.8': () => d.call('tick', null, 1),
  'apply.8': () => d.apply('tick', null, [1]),
  'get.single': () => { if (d.on('end') != null) sink++; },
  'get.namespace': () => { if (d.on('tick.7') != null) sink++; },
  'replace': () => d.on('tick.7', listener),
  'copy': () => { if (d.copy().on('end') != null) sink++; },
};
for (const [name, fn] of Object.entries(cases)) {
  const warm = performance.now();
  while (performance.now() - warm < 200) for (let i = 0; i < 1000; i++) fn();
  const samples = [], count = 200000;
  for (let batch = 0; batch < 9; batch++) {
    const start = performance.now();
    for (let i = 0; i < count; i++) fn();
    samples.push((performance.now() - start) * 1e6 / count);
  }
  samples.sort((a, b) => a - b);
  console.log(JSON.stringify({case: name, ns: samples[4], min: samples[0], max: samples[8], sink}));
}
