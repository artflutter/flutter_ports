# flutter_d3_selection_port

A fully statically typed, native Dart and Flutter port of
[d3-selection](https://github.com/d3/d3-selection) `3.0.0` (ISC) with **zero D3
runtime dependencies**.

- **100% pure Dart core (`package:flutter_d3_selection_port/d3_selection.dart`)**:
  zero Flutter imports and zero HTML DOM — lightweight retained-mode virtual
  scene tree (`D3Node`), zero-`RegExp` CSS selector matching (`selector`,
  `selectorAll`, `matcher`), XML/SVG namespaces (`namespace`, `namespaces`),
  scoped `D3Local<T>`, namespaced node events (`on`, `off`, `getOn`, `dispatch`,
  `dispatchBy`), typed `(double x, double y)` `pointer`/`pointers`/`sourceEvent`,
  and the full keyed/indexed D3 data-join engine (`D3Selection<D>`,
  `D3DataJoin<D>`, `D3EnterSelection<D>`, `D3EnterNode<D>` with `select`,
  `selectAll`, `filter`, `data`, `enter`, `exit`, `join`, `merge`, `sort`,
  `order`, `raise`, `lower`, `append`, `insert`, `remove`, `clone`, `attr`,
  `style`, `classed`, `text`, `datum`, `each`, `call`).
- **Native Flutter `Canvas` integration
  (`package:flutter_d3_selection_port/flutter_d3_selection_port.dart`)**:
  `D3ScenePainter`, `D3SceneRenderCache`, `D3SceneView`, and `hitTestD3Scene`
  render `D3Node` trees (`svg`, `g`, `rect`, `circle`, `line`, `path`, `text`)
  directly onto Flutter's `Canvas` with per-node revision caching and zero
  widget rebuilds on scene updates or hover hit-testing.
- **Zero `dynamic`, zero JS runtime**: compiles natively across Dart VM, AOT,
  Flutter macOS/iOS/Android, Chrome/Firefox/Safari JS, and WebAssembly.

## Quick start

### Pure Dart (`d3_selection.dart`)

```dart
import 'package:flutter_d3_selection_port/d3_selection.dart';

void main() {
  final svg = D3Node.svg()
    ..setAttribute('width', '400')
    ..setAttribute('height', '120');

  final join = select<void>(svg)
      .selectAll<String>('rect')
      .data<String>(const ['A', 'B', 'C'], key: (d, _) => d)
      .join(
        enter: (e) => e
            .append('rect')
            .classed('enter', true)
            .attr('fill', '#2e7d32'),
        update: (u) => u.classed('enter', false).attr('fill', '#1565c0'),
        exit: (x) => x.remove(),
      )
      .attrBy('x', (_, _, i, _) => '${20 + i * 40}')
      .attr('y', '20')
      .attr('width', '30')
      .attr('height', '60');

  print(join.size()); // 3
}
```

### Flutter (`flutter_d3_selection_port.dart`)

Render a `D3Node` scene tree directly on Flutter's `Canvas` inside a
`RepaintBoundary` driven by a `ChangeNotifier` repaint listenable:

```dart
D3SceneView(
  root: sceneRoot,
  repaint: sceneNotifier,
  cache: renderCache,
  onNodeHover: (node, localPosition) {
    // Update a narrow ValueNotifier without calling setState.
  },
  onNodeTap: (node, localPosition) {
    // Inspect node.tag, node.id, node.classes, node.datum, node.attributes.
  },
);
```

## Performance summary

Measured on 2026-12-01 (median **nanoseconds per operation**, lower is better;
**baseline → optimized** across 9 batches after 150 ms warmup). Full
methodology, per-case tables, and raw JSON archives live in
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_selection_port/doc/performance.md).

| Target | `selector.tag.100` | `selector.class.100` | `data.keyed.200` | `order.sorted.200` | `gup.cycle.100` |
|---|---:|---:|---:|---:|---:|
| Node.js upstream (`d3-selection` 3.0.0) | 1462 | 5900 | 20062 | 15190 | 50650 |
| macOS CLI AOT | 106146 → 1194 | 121222 → 1168 | 23381 → 15119 | 1004 → 838 | 99179 → 36031 |
| macOS CLI dart2js (Node) | 28620 → 571 | 30630 → 890 | 29443 → 22813 | 731 → 616 | 68186 → 35068 |
| macOS CLI dart2wasm (Node) | 151413 → 872 | 140088 → 1121 | 25242 → 18284 | 606 → 1286 | 175589 → 40084 |
| macOS Flutter `--release` | 90436 → 995 | 119955 → 959 | 20556 → 12984 | 853 → 769 | 123015 → 27701 |
| iOS Flutter `--release` (iPhone) | 45169 → 581 | 65683 → 553 | 12759 → 7424 | 454 → 451 | 65805 → 15493 |
| Android Flutter `--release` (Pixel 8a) | 86761 → 969 | 111868 → 1139 | 23204 → 12733 | 913 → 729 | 124573 → 30671 |
| Chrome desktop JS | 14218 → 338 | 15437 → 496 | 13457 → 12121 | 535 → 461 | 34216 → 19472 |
| Chrome desktop Wasm | 75000 → 424 | 76081 → 744 | 14205 → 7836 | 488 → 369 | 91374 → 15547 |
| Firefox desktop JS | 141304 → 1562 | 87912 → 2899 | 116667 → 73826 | 2418 → 1218 | 191781 → 145038 |
| Firefox desktop Wasm | 279070 → 2783 | 340000 → 4660 | 69519 → 45576 | 1605 → 2170 | 633333 → 117647 |
| Safari desktop JS | 25316 → 383 | 21053 → 721 | 32823 → 31185 | 472 → 464 | 36496 → 23411 |
| Safari desktop Wasm | 73529 → 979 | 80000 → 1262 | 17483 → 11161 | 310 → 398 | 94675 → 21038 |
| Chrome Android JS (Pixel 8a) | 33170 → 637 | 33843 → 1066 | 25232 → 21705 | 838 → 884 | 76271 → 40143 |
| Chrome Android Wasm (Pixel 8a) | 141053 → 689 | 141441 → 1341 | 22924 → 13276 | 578 → 544 | 175892 → 26348 |
| Firefox Android JS (Pixel 8a) | 56122 → 945 | 56391 → 2143 | 69307 → 49505 | 1897 → 803 | 174419 → 73620 |
| Firefox Android Wasm (Pixel 8a) | 238095 → 1803 | 235294 → 2777 | 50360 → 27132 | 807 → 1320 | 319149 → 95238 |

## Design & parity

- Architecture decision: [D3 ADR 0040](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/adr/0040-selection-native-forms.md)
- Documented port differences: [doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_selection_port/doc/differences.md)
- License: ISC (`Copyright 2010-2021 Mike Bostock`).
