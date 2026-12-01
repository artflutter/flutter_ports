// Original code, not ported from d3-force: baseline twin of src/lcg.js.

/// Port of `src/lcg.js` of d3-force 3.0.0.
library;

// https://en.wikipedia.org/wiki/Linear_congruential_generator#Parameters_in_common_use
const int _a = 1664525;
const int _c = 1013904223;
const int _m = 4294967296; // 2^32

/// Returns a new seeded linear congruential generator of values in `[0, 1)`.
///
/// Each generator starts from the seed 1, as upstream: the sequence is the
/// same on each platform. `_a * s + _c` stays below 2^53, so the JavaScript
/// targets compute the same integers as the VM.
double Function() forceLcg() {
  var s = 1;
  return () => (s = (_a * s + _c) % _m) / _m;
}
