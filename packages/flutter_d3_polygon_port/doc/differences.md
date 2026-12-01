# Differences from d3-polygon 3.0.1

Native forms are specified by [D3 ADR 0033](../../flutter_d3_port/doc/adr/0033-polygon-native-forms.md).

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test | Re-check on bump |
|---|---|---|---|---|---|---|
| `adapt-polygon-typed-hull` | `lib/src/hull.dart` polygonHull | d3-polygon `src/hull.js`@v3.0.1:1-49 | adapt | Stable merge sort of Int32List indexes into Float64List coordinates; reuse scratch for the upper chain and reverse cross comparisons for the lower chain. No flipped tuples. Finite coordinates and stable duplicate ordering. | hull_test; reference_test; faster_forms_test | Compare order and measure all targets. |
| `adapt-polygon-scalar-loops` | `lib/src/area.dart`, `centroid.dart` | d3-polygon `src/area.js`@v3.0.1:1-15; `src/centroid.js`@v3.0.1:1-23 | adapt | Scalar double coordinates replace carried point tuples with identical arithmetic order. | reference_test; faster_forms_test | Re-run twins and benchmarks. |
| `adapt-polygon-sqrt` | `lib/src/length.dart` polygonLength | d3-polygon `src/length.js`@v3.0.1:21 | adapt | Native sqrt sum with scaled extreme-magnitude fallback replaces Math.hypot. Last bits may differ. | reference_test | Check finite extremes and relative tolerance. |
| `adapt-polygon-records` | public functions | d3-polygon `src/area.js`, `centroid.js`, `contains.js`, `cross.js`, `hull.js`, `length.js`@v3.0.1 | adapt | Native double records replace array coordinates and coercion. Empty containment/length throw RangeError instead of TypeError. Cross helper is polygonCross to avoid bundle collisions. | reference_test | Recheck signatures and invalid inputs. |
