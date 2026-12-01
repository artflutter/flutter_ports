// Ported from d3-drag v3.0.0 src/noevent.js (ISC, Mike Bostock).

// DIVERGES(d3-drag): adapt-drag-native, typed event-control adapter.
/// Optional host event suppression, independent of a browser DOM.
abstract interface class DragEventControl() {
  /// Prevents the host's default action.
  void preventDefault();

  /// Stops propagation to other host handlers.
  void stopImmediatePropagation();
}

/// Stops propagation without cancelling the default action.
void dragNoPropagation(DragEventControl? event) =>
    event?.stopImmediatePropagation();

/// Cancels both the default action and propagation.
void dragNoEvent(DragEventControl? event) {
  event?.preventDefault();
  event?.stopImmediatePropagation();
}
