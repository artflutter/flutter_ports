// Original code, not ported from D3: multi-module umbrella package example.

// Example prints computed visualization outputs to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_port/d3.dart';

void main() {
  print('flutter_d3_port tracking D3 v$d3Version');

  // 1. Parse CSV data (d3-dsv) and compute summary stats (d3-array + d3-format)
  final rows = csvParseAs<(String, double)>(
    'month,revenue\nJan,1200\nFeb,1850\nMar,1640\nApr,2420\nMay,2980',
    (row, _, _) => (row['month']!, double.parse(row['revenue']!)),
  );
  final total = sum(rows.map((r) => r.$2));
  final money = format(r'$,.0f');
  print('Rows: ${rows.length}, total revenue: ${money(total)}');

  // 2. Build scales (d3-scale), axis layout (d3-axis), colors
  //    (d3-scale-chromatic + d3-color), and curve geometry (d3-shape + d3-path)
  final x = scaleBand<String>(
    domain: [for (final r in rows) r.$1],
    range: [40, 360],
  )..padding = 0.2;
  final y = scaleLinear(
    domain: [0, max(rows.map((r) => r.$2)) ?? 1],
    range: [200, 20],
  ).nice();

  final yAxis = axisLeft(y.toAxisScale()).ticksCount(5).layout();
  final strokeHex = interpolateViridis(0.75).formatHex();

  final linePath = (line<(String, double)>()
    ..x = ((d, _, _) => (x(d.$1) ?? 0) + x.bandwidth / 2)
    ..y = ((d, _, _) => y(d.$2))
    ..curve = curveMonotoneX)(rows);
  print('Y-axis ticks: ${yAxis.ticks.length}, accent: $strokeHex');
  print('Line SVG path: $linePath');

  // 3. Spherical geographic projection (d3-geo)
  final ortho = geoOrthographic()..rotate = const (-20, -35, 0);
  final projected = ortho(const (2.3522, 48.8566)); // Paris
  print('Paris projected: $projected');

  // 4. Force simulation (d3-force)
  final nodes = [SimulationNode(), SimulationNode(), SimulationNode()];
  final sim = forceSimulation(nodes)
    ..stop()
    ..force('charge', forceManyBody()..strengthConst(-60))
    ..force('center', forceCenter(200, 120))
    ..tick(25);
  print(
    'Force node 0 after 25 ticks: '
    '(${sim.nodes.first.x.toStringAsFixed(1)}, '
    '${sim.nodes.first.y.toStringAsFixed(1)})',
  );

  // 5. Zoom rescaling (d3-zoom) and virtual scene data join (d3-selection)
  final zoomTx = zoomIdentity.translate(20, 0).scale(2);
  final zoomedY = zoomTx.rescaleY(y);
  print('Zoomed Y domain: ${zoomedY.domain}');

  final svgRoot = D3Node.svg();
  final bars = select(svgRoot)
      .selectAll('rect')
      .data<(String, double)>(rows, key: (d, _) => d.$1)
      .join(
        enter: (e) => e
            .append('rect')
            .attrBy('data-month', (_, d, _, _) => d.$1)
            .attrBy(
              'height',
              (_, d, _, _) => (200 - y(d.$2)).toStringAsFixed(1),
            ),
      );
  print('Joined SVG bars: ${bars.size()}');
}
