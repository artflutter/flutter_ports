// Ported from d3-selection v3.0.0 src/selection/sparse.js (ISC, Mike Bostock).

/// Returns a sparse list of `null` entries matching the length of [update].
///
/// Ported from `sparse` in `d3-selection/src/selection/sparse.js:1-3`.
List<T?> selectionSparse<T>(List<Object?> update) =>
    List<T?>.filled(update.length, null);
