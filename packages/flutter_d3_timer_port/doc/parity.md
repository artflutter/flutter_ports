# d3-timer 3.0.1 parity

| Upstream source | Dart source | Status |
|---|---|---|
| src/index.js | lib/src/index.dart | ported |
| src/timer.js | lib/src/timer.dart | ported |
| src/timeout.js | lib/src/timeout.dart | ported |
| src/interval.js | lib/src/interval.dart | ported |

All five upstream spec files are mapped by name: timer (23), timeout (6),
interval (8), now (2), timerFlush (3): 42 cases. They run with deterministic
frame and alarm scheduling. Callback validation and context assertions use
native Dart forms documented in differences.md.
