# d3-polygon 3.0.1 parity

Pin: `be52ab24e723b5b0078e13f51003981839ad8134`. All seven source modules are ported.

| Source | Dart | Status | Upstream cases |
|---|---|---|---:|
| src/area.js | lib/src/area.dart | ported | 5 |
| src/centroid.js | lib/src/centroid.dart | ported | 5 |
| src/contains.js | lib/src/contains.dart | ported | 4 |
| src/cross.js | lib/src/cross.dart | ported | through hull |
| src/hull.js | lib/src/hull.dart | ported | 5 |
| src/index.js | lib/src/index.dart | ported | public API |
| src/length.js | lib/src/length.dart | ported | 4 |

The five upstream test files retain all 23 cases with no skips. Generated Node
references cover 328 point sets, both windings, duplicates, collinearity,
self-intersections and boundary probes. Frozen-baseline twins cover seeded sets
up to 1,024 points. Type assignments pin all five public signatures. Pin tests
check version, manifest, gitlink and workspace ownership of every submodule.
