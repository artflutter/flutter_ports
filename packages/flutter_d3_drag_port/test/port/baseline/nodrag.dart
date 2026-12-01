// Original code, not ported from d3-drag: frozen first Dart implementation.
// Keep explicit steps in the validation and frozen baseline.
// ignore_for_file: cascade_invocations

/// Host-owned native selection lock and one-shot click suppression.
final class DragLock() {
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
  lock._disabled = true;
  lock._suppressClick = false;
}

/// Unlocks host selection, optionally suppressing the next associated click.
void dragEnable(DragLock lock, {bool noClick = false}) {
  lock._disabled = false;
  lock._suppressClick = noClick;
}
