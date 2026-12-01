## 0.1.2

- Complete the port of `internmap` v2.0.3 (`src/index.js`, `test/InternMap-test.js`,
  `test/InternSet-test.js`, and `internmapVersion`):
  - Add typed `InternValue<I>` interface (`valueOf()`) and static convenience constructors
    `InternMap.dates`, `InternMap.ofValues`, `InternMap.identity`, `InternSet.dates`,
    `InternSet.ofValues`, and `InternSet.identity`.
  - Optimize `InternMap` and `InternSet` to a single backing map with single `_key(k)` evaluation
    on `[]`, `[]=`, `containsKey`, `remove`, `putIfAbsent`, `update`, `add`, `contains`, `lookup`,
    and zero `_key(k)` evaluations on iteration (`keys`, `values`, `entries`, `forEach`, `toSet`,
    `updateAll`, `containsValue`, `removeWhere`, `retainWhere`), plus full nullable key/element
    support.
  - Add full upstream test suite (`InternMap_test.dart`, `InternSet_test.dart`) and Node.js
    reference parity checks against upstream `internmap` v2.0.3.

## 0.1.1

- `LICENSE`: keep only the upstream copyright notice.

## 0.1.0

- Initial release: native, fully statically typed pure-Dart port of `d3-array` v3.2.4
  (`min`, `max`, `extent`, `least`, `greatest`, `sum`, `fsum`, `fcumsum`, `Adder`, `cumsum`,
  `mean`, `median`, `quantile`, `quantileSorted`, `quantileIndex`, `variance`, `deviation`,
  `mode`, `count`, `bisector`, `bisect`, `bisectLeft`, `bisectRight`, `bisectCenter`,
  `quickselect`, `ticks`, `tickIncrement`, `tickStep`, `nice`, `range`, `bin`,
  `thresholdSturges`, `thresholdScott`, `thresholdFreedmanDiaconis`, typed multi-level
  `group`/`rollup`/`index`/`flatGroup`/`flatRollup`/`groupSort`, `InternMap`/`InternSet`,
  `blur`/`blur2`/`blurImage`, `cross`, `pairs`, `merge`, `permute`, `shuffle`/`shuffler`,
  `transpose`, `zip`, `sort`, `rank`, `ascending`, `descending`, `every`, `some`, `filter`,
  `map`, `reduce`, `reverse`, `union`, `intersection`, `difference`, `disjoint`, `subset`,
  and `superset`).
