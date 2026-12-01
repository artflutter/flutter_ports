// Original code, not ported from D3: cross-tab d3-timer clock coordinator.

import 'package:flutter_d3_timer_port/d3_timer.dart' as d3timer;

/// Coordinates exclusive ownership of the global `d3-timer` clock across
/// `IndexedStack` tabs in `apps/d3_demo`.
///
/// Because `IndexedStack` notifies its children in index order when switching
/// tabs, moving from a higher-index clock tab (for example Zoom #24 or
/// Transition #28) to a lower-index clock tab (for example Timer #19 or Force
/// #21) activates the new tab *before* deactivating the previous tab in the
/// same frame. Tracking ownership prevents a deactivating tab from cancelling
/// the newly active tab's timers or leaking another tab's inactive clock as the
/// fallback clock.
abstract final class DemoTimerClockCoordinator._() {
  static d3timer.TimerClock? _owner;
  static d3timer.TimerClock? _fallbackClock;

  /// Installs [clock] and claims global clock ownership for [clock].
  static void activate(d3timer.TimerClock clock) {
    final previous = d3timer.setTimerClock(clock);
    if (_owner == null) {
      _fallbackClock = previous;
    }
    _owner = clock;
  }

  /// Claims global clock ownership for a clock (such as
  /// `TransitionVsync.clock`) whose [install] callback installs it.
  static void activateCustom(
    d3timer.TimerClock clock,
    void Function() install,
  ) {
    if (_owner == null) {
      // Capture the pre-tab clock before [install] replaces it.
      final probe = d3timer.AsyncTimerClock();
      _fallbackClock = d3timer.setTimerClock(probe);
    }
    _owner = clock;
    install();
  }

  /// Releases ownership for [clock]. If [clock] is still the active owner,
  /// restores the original pre-tab clock (or a fresh [d3timer.AsyncTimerClock])
  /// and cancels any lingering timers. Otherwise leaves the current owner's
  /// clock untouched.
  static void deactivate(
    d3timer.TimerClock clock, {
    void Function()? onDeactivate,
  }) {
    final wasOwner = identical(_owner, clock);
    onDeactivate?.call();
    if (!wasOwner) return;
    _owner = null;
    final fallback = _fallbackClock ?? d3timer.AsyncTimerClock();
    _fallbackClock = null;
    d3timer.setTimerClock(fallback);
  }
}
