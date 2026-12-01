// Original code, not ported from d3-force: baseline twin of src/jiggle.js.

/// Port of `src/jiggle.js` of d3-force 3.0.0.
library;

/// Returns a tiny random offset in `[-0.5e-6, 0.5e-6)` from [random].
///
/// The forces add it to a zero distance, so that two coincident nodes get a
/// direction.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double forceJiggle(double Function() random) => (random() - 0.5) * 1e-6;
