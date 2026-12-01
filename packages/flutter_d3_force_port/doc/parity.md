# d3-force 3.0.0 parity

| Upstream source | Dart source | Status |
|---|---|---|
| src/center.js | lib/src/center.dart | ported |
| src/collide.js | lib/src/collide.dart | ported |
| src/constant.js | lib/src/constant.dart | ported |
| src/index.js | lib/src/index.dart | ported |
| src/jiggle.js | lib/src/jiggle.dart | ported |
| src/lcg.js | lib/src/lcg.dart | ported |
| src/link.js | lib/src/link.dart | ported |
| src/manyBody.js | lib/src/manyBody.dart | ported |
| src/radial.js | lib/src/radial.dart | ported |
| src/simulation.js | lib/src/simulation.dart | ported |
| src/x.js | lib/src/x.dart | ported |
| src/y.js | lib/src/y.dart | ported |

The five upstream spec files keep their names and their 16 cases: center (2),
collide (4), find (2), simulation (2) and x (6). Each case passes on the VM, in
Chrome with JavaScript and in Chrome with WebAssembly. The Node.js reference
cases cover all seven forces tick by tick. The rows of differences.md give the
typed forms and the flat quadtree.
