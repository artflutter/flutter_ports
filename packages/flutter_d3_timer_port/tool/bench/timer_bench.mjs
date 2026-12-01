// Original code, not ported from d3-timer: matching pinned Node benchmarks.
import {checkPin} from '../reference/host.mjs';
checkPin();
const measure = performance;
globalThis.performance = {now: () => 1000};
globalThis.setTimeout = globalThis.setInterval = () => 1;
globalThis.clearTimeout = globalThis.clearInterval = () => {};
const api = await import('../../../../third_party/d3-timer/src/index.js');
const tasks = [];
let sink = 0;
const callback = elapsed => sink++;
for (let i = 0; i < 1000; i++) tasks.push(api.timer(callback));
const cases = {
  'flush.1000': () => api.timerFlush(),
  'now.cached': () => { if (api.now() === 1000) sink++; },
  'restart': () => tasks[0].restart(callback),
  'stop.restart': () => { tasks[0].stop(); tasks[0].restart(callback); },
};
for (const [name, run] of Object.entries(cases)) {
  const count = name === 'flush.1000' ? 10000 : 1000000;
  for (let i = 0; i < count; i++) run();
  const samples = [];
  for (let batch = 0; batch < 9; batch++) {
    const start = measure.now();
    for (let i = 0; i < count; i++) run();
    samples.push((measure.now() - start) * 1e6 / count);
  }
  samples.sort((a,b) => a-b);
  console.log(JSON.stringify({case: name, ns: samples[4], min: samples[0], max: samples.at(-1), sink}));
}
