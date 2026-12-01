// Ported from d3-timer v3.0.1 src/timeout.js (ISC, Mike Bostock).

import 'package:flutter_d3_timer_port/src/timer.dart';

/// Invokes once, passing elapsed time including delay (`src/timeout.js:3-11`).
D3Timer timeout(TimerCallback callback, [double delay = 0, double? time]) {
  final t = D3Timer();
  t.restart(
    (elapsed) {
      t.stop();
      callback(elapsed + delay);
    },
    delay,
    time,
  );
  return t;
}
