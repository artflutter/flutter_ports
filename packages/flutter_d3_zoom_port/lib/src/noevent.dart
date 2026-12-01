// Ported from d3-zoom v3.0.0 src/noevent.js (ISC, Mike Bostock).

part of 'index.dart';

/// Optional event-control hooks for external pointer or wheel events
/// (`src/noevent.js`).
// DIVERGES(d3-zoom): adapt-zoom-dom-free, typed event control interface.
abstract interface class ZoomEventControl() {
  /// Prevents the default action of the underlying input event.
  void preventDefault();

  /// Stops immediate propagation of the underlying input event.
  void stopImmediatePropagation();
}

/// noevent.js:1 `nopropagation(event)`.
void _noPropagation(Object? event) {
  if (event is ZoomEventControl) {
    event.stopImmediatePropagation();
  }
}

/// noevent.js:5 default export `noevent(event)`.
void _noEvent(Object? event) {
  if (event is ZoomEventControl) {
    event
      ..preventDefault()
      ..stopImmediatePropagation();
  }
}
