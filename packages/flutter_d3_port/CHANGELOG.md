## 0.1.0

- First public release of the `flutter_d3_port` umbrella package tracking **D3 v7.9.0**, completing
  all 30 D3 modules across all 34 pinned upstream repositories (`d3`, all 30 `d3-*` modules,
  `internmap`, `delaunator`, and `robust-predicates`).
- Pure Dart barrel (`package:flutter_d3_port/d3.dart`) and Flutter barrel
  (`package:flutter_d3_port/flutter_d3_port.dart`) cleanly re-export all 30 standalone
  `flutter_d3_*_port` packages with zero ambiguous symbol collisions (D3 ADR 0041).
- Ports upstream `test/d3-test.js` (`test/specs/d3/d3_test.dart`) verifying all 30 modules through
  both barrels on Dart VM, Chrome JS, and Chrome Wasm.
- Aligns all 30 sub-package dependency constraints with their latest published pub.dev versions and
  adds a multi-module `example/main.dart`.

## 0.0.2

- Re-exports `flutter_d3_color_port`, the port of d3-color 3.1.0 (D3 ADR 0008).
- Re-exports `flutter_d3_interpolate_port`, the port of d3-interpolate 3.0.1 (D3 ADRs 0008 and
  0011).
- Re-exports `flutter_d3_scale_chromatic_port`, the port of d3-scale-chromatic 3.1.0 (D3 ADRs 0008
  and 0012).
- Re-exports `flutter_d3_path_port`, the port of d3-path 3.1.0 (D3 ADRs 0008 and 0014).

## 0.0.1

- Initial scaffold. Tracks D3 7.9.0. The package has no ported code.
