// Original code, not ported from d3-ease: the matching upstream benchmark.
// The cases of ease_bench.dart on the pinned upstream source, with the same
// warmup, batches and sweeps as bench_runner.dart.
import * as d3 from '../../../../third_party/d3-ease/src/index.js';
import {performance} from 'node:perf_hooks';
const ts = new Float64Array(1024);
for (let i = 0; i < 1024; i++) ts[i] = i / 1023;
const polyIn25 = d3.easePolyIn.exponent(2.5), polyOut4 = d3.easePolyOut.exponent(4);
const cases = {
  'linear': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeLinear(tt[i]); return s; },
  'quad.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeQuadInOut(tt[i]); return s; },
  'cubic.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeCubicInOut(tt[i]); return s; },
  'poly.in.3': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easePolyIn(tt[i]); return s; },
  'poly.inOut.3': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easePolyInOut(tt[i]); return s; },
  'poly.in.2.5': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += polyIn25(tt[i]); return s; },
  'poly.out.4': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += polyOut4(tt[i]); return s; },
  'sin.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeSinInOut(tt[i]); return s; },
  'exp.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeExpInOut(tt[i]); return s; },
  'circle.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeCircleInOut(tt[i]); return s; },
  'bounce.out': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeBounceOut(tt[i]); return s; },
  'bounce.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeBounceInOut(tt[i]); return s; },
  'back.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeBackInOut(tt[i]); return s; },
  'elastic.out': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeElasticOut(tt[i]); return s; },
  'elastic.inOut': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeElasticInOut(tt[i]); return s; },
  'create.poly': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easePolyIn.exponent(2 + (i & 3))(tt[i]); return s; },
  'create.elastic': tt => { let s = 0; for (let i = 0; i < tt.length; i++) s += d3.easeElasticOut.amplitude(1.2).period(0.3 + (i & 3) * 0.05)(tt[i]); return s; },
};
let sink = 0;
for (const [name, run] of Object.entries(cases)) {
  const warm = performance.now();
  while (performance.now() - warm < 200) sink += run(ts);
  const samples = [], sweeps = 2000;
  for (let batch = 0; batch < 9; batch++) {
    const start = performance.now();
    for (let i = 0; i < sweeps; i++) sink += run(ts);
    samples.push((performance.now() - start) * 1e6 / (sweeps * ts.length));
  }
  samples.sort((a, b) => a - b);
  console.log(JSON.stringify({case: name, ns: samples[4], min: samples[0], max: samples[8], sink: Number.isFinite(sink) ? 1 : 0}));
}
