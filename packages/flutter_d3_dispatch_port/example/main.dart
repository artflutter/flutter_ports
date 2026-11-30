// Original code, not ported from d3-dispatch: typed event bus example.
// Keep the sequence of copy and dispatch operations explicit.
// ignore_for_file: cascade_invocations
// ignore_for_file: avoid_print

import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';

void main() {
  final bus = dispatch<({int frame, double progress})>(['tick', 'end'])
      .on(
        'tick.ui',
        (event) => print('Frame ${event.frame}: ${event.progress}'),
      )
      .on('end.logger', (event) => print('Finished at ${event.frame}'));
  bus.call('tick', (frame: 1, progress: 0.5));
  final isolated = bus.copy()..onRemove('.ui');
  isolated.apply('end', (frame: 2, progress: 1));
  bus.call('tick', (frame: 2, progress: 1));
}
