// Original code, not ported from d3-scale: pure library of the package.

/// d3-scale 4.0.2 in native, fully statically typed Dart with no Flutter
/// import (ADR 0011, D3 ADR 0027).
///
/// Exports every library of the port without `show`/`hide` combinators so it
/// compiles for the Dart VM, AOT, JavaScript, and WebAssembly. The modules of
/// d3-scale are the parts of `src/index.dart`.
library;

export 'package:flutter_d3_scale_port/src/index.dart';
export 'package:flutter_d3_scale_port/src/upstream.dart';
