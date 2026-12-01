// Ported from d3-transition v3.0.1 src/index.js (ISC, Mike Bostock).

/// Port of `src/index.js` of d3-transition 3.0.1: the names `transition`,
/// `active` and `interrupt`, with the typed forms of the scheduler.
///
/// Upstream also patches `selection.prototype` (src/selection/index.js). A
/// Dart object has no prototype: `transition`, `transitionFrom` and
/// `interruptAll` take the targets.
library;

export 'package:flutter_d3_transition_port/src/transition/index.dart';
