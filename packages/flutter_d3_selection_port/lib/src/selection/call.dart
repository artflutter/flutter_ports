// Ported from d3-selection v3.0.0 src/selection/call.js (ISC, Mike Bostock).

/// Invokes [callback] with [selection] and returns [selection].
///
/// Ported from `selection_call` in `d3-selection/src/selection/call.js:1-6`.
S selectionCall<S>(S selection, void Function(S selection) callback) {
  callback(selection);
  return selection;
}
