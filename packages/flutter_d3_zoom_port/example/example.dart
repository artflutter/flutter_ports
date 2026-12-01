// Original code, not ported from d3-zoom: pure Dart usage example.

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';

void main() {
  final behavior = zoom()
    ..extent = const ((0, 0), (800, 600))
    ..scaleExtent = const (0.5, 16)
    ..translateExtent = const ((-200, -200), (1000, 800))
    ..on('zoom', (event) {
      // Standalone CLI example prints zoom transitions.
      // ignore: avoid_print
      print('${event.type.name}: ${event.transform}');
    })
    ..scaleBy(2, point: const (400, 300))
    ..translateBy(25, -15);

  final xScale = scaleLinear(domain: const [0, 100], range: const [0, 800]);
  final rescaledX = behavior.currentTransform.rescaleX(xScale);
  // Standalone CLI example prints the rescaled domain.
  // ignore: avoid_print
  print('Rescaled X domain: ${rescaledX.domain}');
}
