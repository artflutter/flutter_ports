// Original code, not ported from d3-timer: standalone typed timer example.
// ignore_for_file: avoid_print

import 'package:flutter_d3_timer_port/d3_timer.dart' as d3;

void main() {
  late d3.D3Timer animation;
  animation = d3.timer((elapsed) {
    if (elapsed >= 1000) animation.stop();
  });
  d3.timeout((elapsed) => print('Finished at $elapsed ms'), 1000);
}
