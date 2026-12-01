// Ported from d3-selection v3.0.0 src/array.js (ISC, Mike Bostock).

/// Returns a list copy of [x] (or a new empty list when [x] is `null`).
///
/// Ported from `array` in `d3-selection/src/array.js:7-9`.
List<T> d3Array<T>(Iterable<T>? x) =>
    x == null ? <T>[] : (x is List<T> ? List<T>.of(x) : x.toList());
