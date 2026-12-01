# d3-timer differences

See [D3 ADR 0030](../../flutter_d3_port/doc/adr/0030-timer-native-forms.md).

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test | Re-check on bump |
|---|---|---|---|---|---|---|
| `adapt-timer-native` | `lib/src/timer.dart`, `interval.dart` | d3-timer `src/timer.js`@v3.0.1:1-110; `src/interval.js`:3-18 | adapt | Statically typed D3Timer, callbacks, TimerClock and cancellable frame/alarm handles; Stopwatch instead of wall time; interval subclass instead of method mutation. Explicit cache validity includes zero. Clock replacement cancels and detaches the old queue. | All upstream tests, Node traces, lifecycle tests | Types, interval restart, cache and clock skew |
| `adapt-timer-exceptions` | `lib/src/timer.dart` timerFlush | d3-timer `src/timer.js`@v3.0.1:56-65 | adapt | finally restores flush guards after callback exceptions, including synchronous flush. | lifecycle_test.dart | Reentrancy and exception scheduling |
| `harness-timer-clock` | `test/*_test.dart` | d3-timer `test/`@v3.0.1 | harness | Fake time replaces sleeps and host monkey-patching. Static callback validation replaces JS runtime type errors; lexical closures replace undefined context. Private-link cleanup is observed through scheduling order. All 42 names retained. | Upstream cases; type_contract_test.dart | Case names, scheduling assertions and host request counts |
