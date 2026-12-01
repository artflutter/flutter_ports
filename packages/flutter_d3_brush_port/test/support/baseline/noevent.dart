// Original code, not ported from d3-brush: frozen allocating baseline.

part of 'index.dart';

// DIVERGES(d3-brush): adapt-brush-native, native input disposition.
/// Host input adapter that can suppress default handling and propagation.
abstract interface class BrushEventControl() {
  /// Stops propagation to other handlers.
  void stopImmediatePropagation();

  /// Suppresses the host's default action.
  void preventDefault();
}

/// Stops propagation of a handled brush input.
void brushNoPropagation(BrushEventControl event) =>
    event.stopImmediatePropagation();

/// Suppresses default handling and propagation of a handled brush input.
void brushNoEvent(BrushEventControl event) {
  event
    ..preventDefault()
    ..stopImmediatePropagation();
}
