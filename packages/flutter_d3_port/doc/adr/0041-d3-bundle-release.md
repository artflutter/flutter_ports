# D3 ADR 0041: D3 v7.9.0 umbrella bundle and 0.1.0 release

- Status: accepted (2026-12-01): all 30 D3 module packages (covering all 34 pinned upstream repositories) are ported, published on pub.dev, and verified through both umbrella barrels.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0001](0001-upstream-sources.md), [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0011](0011-interpolate-native-forms.md)

## Context

`d3` v7.9.0 is an umbrella package whose single source file (`src/index.js`) re-exports all 30 D3 modules (`d3-array` through `d3-zoom`). Under D3 ADR 0008, each of the 30 D3 modules has been ported in native, fully statically typed Dart (zero `dynamic`, zero `Object?` escape hatches where generics apply, zero JS runtime) as an independent pub package `flutter_d3_<module>_port`, bundling `internmap` inside `flutter_d3_array_port` and `delaunator` + `robust-predicates` (`orient2d`) inside `flutter_d3_delaunay_port` (34 / 34 pinned upstream repositories complete).

To ship `flutter_d3_port` `0.1.0` on pub.dev, we must finalize the two umbrella libraries, confirm zero ambiguous symbol collisions across all 30 re-exported packages, align dependency constraints with the published versions on pub.dev, port `test/d3-test.js`, and document `test/docs-test.js`.

## Decision

1. **Two clean umbrella barrels (`lib/d3.dart` and `lib/flutter_d3_port.dart`):**
   - `package:flutter_d3_port/d3.dart` is 100% pure Dart (zero `package:flutter` or `dart:ui` imports). It re-exports `lib/src/d3/index.dart` (the port of `d3` v7.9.0 `src/index.js`, exporting all 30 `package:flutter_d3_<module>_port/d3_<module>.dart` pure libraries) plus `d3Version` (`'7.9.0'`) from `lib/src/upstream.dart`. It compiles cleanly for Dart VM, AOT, dart2js, and dart2wasm with no Flutter engine.
   - `package:flutter_d3_port/flutter_d3_port.dart` re-exports `package:flutter_d3_port/d3.dart` and all 30 `package:flutter_d3_<module>_port/flutter_d3_<module>_port.dart` Flutter libraries, exposing every pure API alongside all Flutter `Canvas` painters (`D3AxisPainter`, `D3BrushPainter`, `D3ScenePainter`, `UiPathContext`, `toPath` extensions), `Color`/`Matrix4`/`Curve` adapters (`D3ColorToUi`, `TransformPartsToMatrix4`, `D3EaseCurve`), `Ticker`/`ChangeNotifier` bridges (`FlutterTimerClock`, `ForceSimulationNotifier`, `TransitionVsync`, `TransitionFrameNotifier`), `AssetBundle`/`ui.Image` loaders (`image`, `assetCsv`, `D3AssetBundleFetch`), and interactive gesture widgets (`D3ZoomView`, `D3BrushView`, `D3DragGestureDetector`, `D3SceneView`).
2. **Zero ambiguous symbol collisions:**
   - Static analysis (`dart analyze --fatal-infos`) and `test/specs/d3/d3_test.dart` verify that all 30 pure libraries in `d3.dart` and all 30 Flutter libraries in `flutter_d3_port.dart` re-export together with zero `ambiguous_export` collisions and zero `hide`/`show` disambiguations required.
   - Consumers importing both `package:flutter/material.dart` (or `dart:ui`) and `package:flutter_d3_port/flutter_d3_port.dart` in the same file should prefix the D3 import (`import 'package:flutter_d3_port/flutter_d3_port.dart' as d3;`) to avoid collisions with Flutter's own `Color`, `Path`, `Axis`, and `Curve` symbols, or import individual `flutter_d3_<module>_port` packages directly.
3. **Upstream bundle tests (`test/specs/d3/d3_test.dart` and `test/docs-test.js`):**
   - `third_party/d3/test/d3-test.js` is ported to `packages/flutter_d3_port/test/specs/d3/d3_test.dart`, running 30 module cases (one for every dependency of `third_party/d3/package.json`) verifying every module is exported and callable through both `package:flutter_d3_port/d3.dart` and `package:flutter_d3_port/flutter_d3_port.dart` on VM (including `--experimental-faster-testing`), Chrome JS, and Chrome Wasm.
   - `third_party/d3/test/docs-test.js` is recorded as `n/a: upstream docs site link check` in `doc/parity.md` because it crawls the upstream VitePress markdown documentation site (`third_party/d3/docs/`), which is not ported library code (D3 ADR 0001 item 17).
4. **`0.1.0` release layout and pub.dev constraints:**
   - Remove `publish_to: none` and `"Work in progress."` from `packages/flutter_d3_port/pubspec.yaml`, set `version: 0.1.0`, and align all 30 `flutter_d3_*_port` dependency constraints to the latest published pub.dev versions (`^0.3.1` for `color`, `interpolate`, `scale_chromatic`; `^0.1.2` for `array`, `path`; `^0.1.1` for `format`, `shape`; `^0.1.0` for the remaining 23 packages).
   - Retain only upstream copyright notices in `LICENSE` (`Copyright 2010-2026 Mike Bostock`, ISC) and `REUSE.toml`. Each standalone `flutter_d3_*_port` package carries its own upstream `LICENSE` and `REUSE.toml` notices.
   - Provide a complete `README.md`, `CHANGELOG.md`, and working `example/main.dart` demonstrating multi-module D3 composition.

## Rejected

- Re-exporting only a subset of modules or deferring DOM-layer modules (`d3-selection`, `d3-transition`, `d3-brush`, `d3-drag`, `d3-zoom`, `d3-fetch`): all 30 modules now have complete native Dart + Flutter ports.
- Flattening all 30 modules into a single monolithic package: rejected in D3 ADR 0008; keeping 30 standalone packages allows tree-shaken minimal dependencies when an app only needs a few modules while `flutter_d3_port` provides the complete one-import umbrella experience.
- Using `show`/`hide` allowlists on the umbrella barrel when no collision exists: adds maintenance overhead and risks accidentally hiding newly added exports in minor sub-package releases.

## Consequences

- `packages/flutter_d3_port` completes all 34 / 34 pinned D3 repositories and ships as `flutter_d3_port` `0.1.0` on pub.dev.
- Users can either depend on `flutter_d3_port: ^0.1.0` for the entire D3 v7.9.0 suite or depend on any individual `flutter_d3_<module>_port` package directly.

## Tests

- `packages/flutter_d3_port/test/specs/d3/d3_test.dart`
- `packages/flutter_d3_port/test/port/d3/index_test.dart`
- `packages/flutter_d3_port/test/port/d3/drag_exports_test.dart`
- `packages/flutter_d3_port/test/port/d3/timer_test.dart`
- `packages/flutter_d3_port/test/upstream_test.dart`
