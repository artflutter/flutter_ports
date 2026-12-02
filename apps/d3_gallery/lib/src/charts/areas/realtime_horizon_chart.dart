// Original code, not ported from D3: Realtime horizon chart example (@d3/realtime-horizon-chart).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _streamMetricNames = [
  'CPU · Core 0',
  'CPU · Core 1',
  'Memory Bus',
  'NVMe Read',
  'NVMe Write',
  'Net RX (Gbps)',
  'Net TX (Gbps)',
  'GPU Compute',
];

const int _streamWindow = 140;
const double _streamMaxVal = 100;

enum _RealtimeScheme(final String label) {
  blues('Blues'),
  greens('Greens'),
  purples('Purples');

  List<Color> colorsForBands(int bands) {
    final table = switch (this) {
      _RealtimeScheme.blues => schemeBlues,
      _RealtimeScheme.greens => schemeGreens,
      _RealtimeScheme.purples => schemePurples,
    };
    return table[bands + 2]!.toUiColors().sublist(2);
  }
}

List<List<double>> _createInitialSnapshot() {
  final rows = <List<double>>[];
  for (var r = 0; r < _streamMetricNames.length; r++) {
    final rng = math.Random(700 + r * 29);
    var v = 22.0 + (r % 4) * 14.0;
    final list = <double>[];
    for (var i = 0; i < _streamWindow; i++) {
      final wave = 16.0 * math.sin(i * 0.085 + r * 0.9);
      v = (v * 0.86 + (28.0 + wave) * 0.14 + (rng.nextDouble() - 0.46) * 14.0)
          .clamp(2.0, _streamMaxVal);
      list.add(v);
    }
    rows.add(list);
  }
  return rows;
}

final List<List<double>> _staticSnapshot = _createInitialSnapshot();

/// Adds one horizon band of one row to [path] as a plain polygon.
///
/// With straight segments, the band that a clip and a translated `area()`
/// show is the area under `clamp(value * scale - band, 0, 1)`, so the polygon
/// needs no clip and the bands of all rows can share one path per color.
/// [xs] are the x positions, [top] and [rowH] the row box.
void _addHorizonBand(
  Path path,
  List<double> xs,
  List<double> values,
  double scale,
  int band,
  double top,
  double rowH,
) {
  final bottom = top + rowH;
  if (!values.any((v) => v * scale > band)) return;
  path.moveTo(xs.first, bottom);
  var prevX = xs.first;
  var prevF = values.first * scale - band;
  for (var i = 0; i < values.length; i++) {
    final px = xs[i];
    final f = values[i] * scale - band;
    if (i > 0) {
      // Insert the crossings of the levels 0 and 1, in order along x.
      final up = f > prevF;
      for (final level in up ? const [0.0, 1.0] : const [1.0, 0.0]) {
        if ((prevF - level) * (f - level) < 0) {
          final t = (level - prevF) / (f - prevF);
          path.lineTo(prevX + (px - prevX) * t, bottom - level * rowH);
        }
      }
    }
    path.lineTo(px, bottom - f.clamp(0.0, 1.0) * rowH);
    prevX = px;
    prevF = f;
  }
  path
    ..lineTo(xs.last, bottom)
    ..close();
}

/// Lightweight static miniature thumbnail for the Realtime horizon card.
class const RealtimeHorizonThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RealtimeHorizonThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RealtimeThumbnailPainter(
        rowBackground: scheme.surfaceContainerLow,
      ),
    );
  }
}

class _RealtimeThumbnailPainter({required final Color rowBackground})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    const bands = 4;
    const gap = 2.0;
    const rows = 6;
    final colors = _RealtimeScheme.greens.colorsForBands(bands);
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);
    final rowH = (h - gap * (rows - 1)) / rows;

    final x = scaleLinear(
      domain: [0, _streamWindow - 1],
      range: [pad, pad + w],
    );
    final xs = [for (var i = 0; i < _streamWindow; i++) x(i)];
    const scale = bands / _streamMaxVal;

    // One background path and one path per band color for all rows.
    final bgPath = Path();
    final bandPaths = [for (var b = 0; b < bands; b++) Path()];
    for (var r = 0; r < rows; r++) {
      final top = pad + r * (rowH + gap);
      bgPath.addRect(Rect.fromLTWH(pad, top, w, rowH));
      for (var b = 0; b < bands; b++) {
        _addHorizonBand(
          bandPaths[b],
          xs,
          _staticSnapshot[r],
          scale,
          b,
          top,
          rowH,
        );
      }
    }

    canvas.drawPath(bgPath, Paint()..color = rowBackground);
    for (var b = 0; b < bands; b++) {
      canvas.drawPath(bandPaths[b], Paint()..color = colors[b]);
    }
  }

  @override
  bool shouldRepaint(covariant _RealtimeThumbnailPainter oldDelegate) =>
      rowBackground != oldDelegate.rowBackground;
}

/// Live streaming multi-row Realtime horizon chart
/// (`@d3/realtime-horizon-chart`).
class const RealtimeHorizonPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RealtimeHorizonPage].
  this;

  @override
  State<RealtimeHorizonPage> createState() => _RealtimeHorizonPageState();
}

class _RealtimeHorizonPageState()
    extends State<RealtimeHorizonPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Stopwatch _stopwatch = Stopwatch();
  int _lastStepMs = 0;
  int _sampleClock = 0;
  bool _running = true;
  int _bands = 4;
  _RealtimeScheme _scheme = _RealtimeScheme.greens;
  final math.Random _rng = math.Random(1337);
  final List<List<double>> _buffers = [
    for (final row in _staticSnapshot) List<double>.of(row),
  ];
  final ValueNotifier<int> _tickNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..addListener(_onFrame)
          ..repeat();
  }

  void _onFrame() {
    if (!_running) return;
    final nowMs = _stopwatch.elapsedMilliseconds;
    if (nowMs - _lastStepMs < 65) return;
    _lastStepMs = nowMs;
    _sampleClock++;

    for (var r = 0; r < _buffers.length; r++) {
      final row = _buffers[r];
      final prev = row.last;
      final wave =
          22.0 * math.sin(_sampleClock * 0.11 + r * 0.85) +
          12.0 * math.cos(_sampleClock * 0.045 + r * 1.4);
      final burst = _rng.nextDouble() > 0.94 ? 26.0 * _rng.nextDouble() : 0.0;
      final next =
          (prev * 0.72 +
                  (36.0 + wave) * 0.28 +
                  (_rng.nextDouble() - 0.48) * 16.0 +
                  burst)
              .clamp(2.0, _streamMaxVal);
      row
        ..removeAt(0)
        ..add(next);
    }
    _tickNotifier.value = _sampleClock;
  }

  void _toggleRunning() {
    setState(() {
      _running = !_running;
      if (_running) {
        _lastStepMs = _stopwatch.elapsedMilliseconds;
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onFrame)
      ..dispose();
    _stopwatch.stop();
    _tickNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 460,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _toggleRunning,
            icon: Icon(_running ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_running ? 'Pause' : 'Resume'),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bands ($_bands)',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _bands.toDouble(),
                  min: 2,
                  max: 6,
                  divisions: 4,
                  onChanged: (v) => setState(() => _bands = v.round()),
                ),
              ),
            ],
          ),
          Text(
            'Scheme',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final s in _RealtimeScheme.values)
            ChoiceChip(
              label: Text(s.label),
              selected: _scheme == s,
              onSelected: (_) => setState(() => _scheme = s),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int>(
        valueListenable: _tickNotifier,
        builder: (context, tick, _) {
          final cpu0 = _buffers[0].last;
          final netRx = _buffers[5].last;
          final gpu = _buffers[7].last;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _running
                          ? const Color(0xFF16A34A)
                          : colorScheme.outline,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _running ? 'Streaming' : 'Paused',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                'CPU0 ${cpu0.toStringAsFixed(0)}%  ·  '
                'Net RX ${netRx.toStringAsFixed(0)}%  ·  '
                'GPU ${gpu.toStringAsFixed(0)}%  ·  '
                'Tick #$tick',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
      chart: CustomPaint(
        painter: _RealtimeHorizonPainter(
          buffers: _buffers,
          bands: _bands,
          scheme: _scheme,
          tickNotifier: _tickNotifier,
          colorScheme: colorScheme,
        ),
      ),
      notes:
          'Driven by a Flutter AnimationController + ValueNotifier repaint '
          'listener streaming ring buffers into clipped multi-band D3 '
          'area() paths with ColorBrewer sequential schemes.',
    );
  }
}

class _RealtimeHorizonPainter({
  required final List<List<double>> buffers,
  required final int bands,
  required final _RealtimeScheme scheme,
  required final ValueNotifier<int> tickNotifier,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: tickNotifier);

  @override
  void paint(Canvas canvas, Size size) {
    const marginX = 16.0;
    const marginY = 16.0;
    const rowGap = 4.0;

    final plotWidth = math.max<double>(40, size.width - marginX * 2);
    final plotHeight = math.max<double>(40, size.height - marginY * 2);
    final rowCount = buffers.length;
    final rowH = (plotHeight - rowGap * (rowCount - 1)) / rowCount;

    final colors = scheme.colorsForBands(bands);
    final x = scaleLinear(
      domain: [0, _streamWindow - 1],
      range: [0, plotWidth],
    );
    final y = scaleLinear(
      domain: [0, _streamMaxVal],
      range: [rowH, rowH - bands * rowH],
    );
    final edge = _EdgeRecorder();
    final lineGen = line<double>()
      ..x = ((_, i, _) => x(i))
      ..y = ((v, _, _) => y(v))
      ..curve = curveMonotoneX
      ..context = edge;

    final bgPaint = Paint()
      ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.92);
    final bandPaint = Paint()..style = PaintingStyle.fill;

    // One fill for each band color over all the rows: the band of a row is
    // its area curve shifted down by the band and cut at the row edges. One
    // fill per color renders faster on the web than a clipped fill per row
    // and band. The curve comes as flat points from the line generator, so a
    // tick builds the bands with no path measure.
    final bandPaths = [for (var b = 0; b < bands; b++) Path()];
    for (var r = 0; r < rowCount; r++) {
      final top = marginY + r * (rowH + rowGap);
      canvas.drawRect(Rect.fromLTWH(marginX, top, plotWidth, rowH), bgPaint);
      edge.points.clear();
      lineGen(buffers[r]);
      final points = edge.points;
      if (points.length < 4) continue;
      for (var b = 0; b < bands; b++) {
        final shift = b * rowH;
        final polygon = <Offset>[];
        var visible = false;
        for (var k = 0; k < points.length; k += 2) {
          final x1 = points[k];
          final y1 = points[k + 1] + shift;
          if (k > 0) {
            // The crossings of the row edges between two points.
            final x0 = points[k - 2];
            final y0 = points[k - 1] + shift;
            for (final cut in [0.0, rowH]) {
              if ((y0 - cut) * (y1 - cut) < 0) {
                final t = (cut - y0) / (y1 - y0);
                polygon.add(Offset(marginX + x0 + t * (x1 - x0), top + cut));
              }
            }
          }
          if (y1 < rowH) visible = true;
          polygon.add(Offset(marginX + x1, top + y1.clamp(0.0, rowH)));
        }
        if (!visible) continue;
        polygon
          ..add(Offset(marginX + points[points.length - 2], top + rowH))
          ..add(Offset(marginX + points[0], top + rowH));
        bandPaths[b].addPolygon(polygon, true);
      }
    }
    for (var b = 0; b < bands; b++) {
      bandPaint.color = colors[b];
      canvas.drawPath(bandPaths[b], bandPaint);
    }

    for (var r = 0; r < rowCount; r++) {
      final top = marginY + r * (rowH + rowGap);
      final row = buffers[r];
      canvas
        ..save()
        ..translate(marginX, top)
        ..clipRect(Rect.fromLTWH(0, 0, plotWidth, rowH));

      final labelPainter = TextPainter(
        text: TextSpan(
          text: _streamMetricNames[r],
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.88),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                color: colorScheme.surfaceContainerLowest.withValues(
                  alpha: 0.85,
                ),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(canvas, Offset(8, (rowH - labelPainter.height) * 0.5));

      final valPainter = TextPainter(
        text: TextSpan(
          text: '${row.last.toStringAsFixed(0)}%',
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.9),
            fontSize: 11,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w700,
            shadows: [
              Shadow(
                color: colorScheme.surfaceContainerLowest.withValues(
                  alpha: 0.9,
                ),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valPainter.paint(
        canvas,
        Offset(
          plotWidth - valPainter.width - 8,
          (rowH - valPainter.height) * 0.5,
        ),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _RealtimeHorizonPainter oldDelegate) =>
      bands != oldDelegate.bands ||
      scheme != oldDelegate.scheme ||
      colorScheme != oldDelegate.colorScheme;
}

/// Records the points of a line, with each cubic curve cut into straight
/// pieces of about 1 px.
final class _EdgeRecorder() implements d3p.CanvasPath {
  /// The recorded points, as x, y pairs.
  final List<double> points = <double>[];

  double _x = 0;
  double _y = 0;

  @override
  void moveTo(double x, double y) => lineTo(x, y);

  @override
  void lineTo(double x, double y) {
    points
      ..add(x)
      ..add(y);
    _x = x;
    _y = y;
  }

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) {
    final x0 = _x;
    final y0 = _y;
    final reach =
        math.sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0)) +
        math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1)) +
        math.sqrt((x - x2) * (x - x2) + (y - y2) * (y - y2));
    final steps = math.max(1, reach.ceil());
    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final u = 1 - t;
      final a = u * u * u;
      final b = 3 * u * u * t;
      final c = 3 * u * t * t;
      final d = t * t * t;
      lineTo(
        a * x0 + b * x1 + c * x2 + d * x,
        a * y0 + b * y1 + c * y2 + d * y,
      );
    }
  }

  // A monotone line streams moves, lines and cubic curves only.

  @override
  void closePath() {}

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) =>
      throw UnsupportedError('quadraticCurveTo');

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) =>
      throw UnsupportedError('arcTo');

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) => throw UnsupportedError('arc');

  @override
  void rect(double x, double y, double w, double h) =>
      throw UnsupportedError('rect');
}
