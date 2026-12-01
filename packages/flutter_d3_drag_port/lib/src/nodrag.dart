// Ported from d3-drag v3.0.0 src/nodrag.js (ISC, Mike Bostock).

// DIVERGES(d3-drag): adapt-drag-native, host lock replaces DOM selection.
/// Host-owned native selection lock and one-shot click suppression.
final class DragLock() {
  /// Creates an unlocked host state.
  this;

  /// Whether native text selection or HTML-style dragging is locked.
  bool get disabled => _disabled;
  bool _disabled = false;
  bool _suppressClick = false;

  /// Consumes suppression for the click belonging to the completed gesture.
  bool consumeClick() {
    final result = _suppressClick;
    _suppressClick = false;
    return result;
  }
}

/// Locks host selection and clears suppression from a previous gesture.
void dragDisable(DragLock lock) {
  lock
    .._disabled = true
    .._suppressClick = false;
}

/// Unlocks host selection, optionally suppressing the next associated click.
void dragEnable(DragLock lock, {bool noClick = false}) {
  lock
    .._disabled = false
    .._suppressClick = noClick;
}
