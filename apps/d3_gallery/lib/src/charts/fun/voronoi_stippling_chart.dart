// Original code, not ported from D3: Voronoi Stippling (@mbostock/voronoi-stippling).

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_delaunay_port/flutter_d3_delaunay_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:material_ui/material_ui.dart';

const int _gridSize = 96;
const int _maxAutoIterations = 65;

enum _StippleSubject(final String label) {
  nautilus('Nautilus Spiral'),
  bust('Classic Bust'),
  crescent('Crescent Moon'),
  rose('Rose Petal'),
}

/// Evaluates darkness density in `[0.02, 1.0]` at normalized `(u, v)` in
/// `[0, 1] x [0, 1]`. Higher values attract denser stipples.
double _subjectDensity(_StippleSubject subject, double u, double v) {
  final x = (u - 0.5) * 2.0;
  final y = (v - 0.5) * 2.0;
  final r = math.sqrt(x * x + y * y);
  final theta = math.atan2(y, x);

  switch (subject) {
    case _StippleSubject.nautilus:
      if (r > 0.94 || r < 0.04) return 0.03;
      // Logarithmic spiral ridge + chamber septa.
      final logR = math.log(r + 0.02);
      final spiralPhase = (theta - logR * 3.1) % (math.pi * 2);
      final band = 0.5 + 0.5 * math.cos(spiralPhase);
      final septa = 0.5 + 0.5 * math.cos(theta * 14 - logR * 5.0);
      final envelope = (1.0 - math.pow(r / 0.94, 2.6)).clamp(0.0, 1.0);
      final ridge = math.pow(band, 1.8) * 0.72 + math.pow(septa, 3.0) * 0.28;
      return (0.04 + 0.94 * ridge * (0.28 + 0.72 * envelope)).clamp(0.03, 1.0);

    case _StippleSubject.bust:
      // Sculpted neoclassical silhouette with side chiaroscuro key lighting.
      final head =
          (x * x) / (0.34 * 0.34) + ((y + 0.26) * (y + 0.26)) / (0.43 * 0.43);
      final neck =
          (x * x) / (0.16 * 0.16) + ((y - 0.24) * (y - 0.24)) / (0.22 * 0.22);
      final shoulders =
          (x * x) / (0.78 * 0.78) + ((y - 0.72) * (y - 0.72)) / (0.48 * 0.48);
      final hair =
          (x * x) / (0.39 * 0.39) + ((y + 0.38) * (y + 0.38)) / (0.33 * 0.33);
      final inFigure =
          head < 1.0 || neck < 1.0 || shoulders < 1.0 || hair < 1.0;
      if (!inFigure) return 0.03;
      // Directional shadow from right side + sculpted facial contours.
      final keyShadow = ((x + 0.42) * 0.85 + 0.22).clamp(0.0, 1.0);
      var tone = 0.24 + 0.62 * keyShadow;
      // Hair crown shading.
      if (hair < 1.0 && y < -0.35) {
        final wave = 0.5 + 0.5 * math.sin(x * 16 + y * 10);
        tone = math.max(tone, 0.55 + 0.38 * wave);
      }
      // Subtle brow & cheek contour inside the head.
      if (head < 0.92 && y > -0.36 && y < 0.06) {
        final eyeBand = math.exp(-math.pow((y + 0.24) / 0.065, 2));
        final eyeSockets =
            math.exp(-math.pow((x.abs() - 0.13) / 0.075, 2)) * eyeBand;
        tone = (tone + 0.42 * eyeSockets).clamp(0.0, 1.0);
      }
      // Drapery folds across shoulders.
      if (shoulders < 1.0 && y > 0.32) {
        final fold = 0.5 + 0.5 * math.cos(x * 11 - y * 4);
        tone = (0.30 + 0.55 * keyShadow + 0.22 * fold).clamp(0.0, 1.0);
      }
      return tone.clamp(0.05, 1.0);

    case _StippleSubject.crescent:
      final mainDist = math.sqrt((x + 0.06) * (x + 0.06) + y * y);
      final cutoutDist = math.sqrt(
        (x - 0.24) * (x - 0.24) + (y + 0.06) * (y + 0.06),
      );
      if (mainDist > 0.82) {
        // Soft twilight star halo outside the moon.
        final star =
            math.pow(0.5 + 0.5 * math.sin(x * 23) * math.cos(y * 19), 10) *
            0.35;
        return (0.03 + star).clamp(0.03, 0.4);
      }
      if (cutoutDist < 0.66) return 0.04;
      final edge = ((cutoutDist - 0.66) / 0.18).clamp(0.0, 1.0);
      final crater1 = math.exp(
        -(((x + 0.42) * (x + 0.42) + (y + 0.18) * (y + 0.18)) / 0.025),
      );
      final crater2 = math.exp(
        -(((x + 0.30) * (x + 0.30) + (y - 0.32) * (y - 0.32)) / 0.032),
      );
      final rim = (1.0 - (mainDist / 0.82) * 0.25).clamp(0.4, 1.0);
      return (0.18 + 0.72 * edge * rim + 0.22 * crater1 + 0.18 * crater2).clamp(
        0.04,
        1.0,
      );

    case _StippleSubject.rose:
      if (r > 0.94) return 0.03;
      // 5-petal layered mathematical rhodonea rose.
      final outerPetal = 0.44 + 0.42 * math.cos(5 * theta).abs();
      final innerPetal = 0.24 + 0.28 * math.cos(5 * theta + math.pi / 5).abs();
      var density = 0.03;
      if (r < outerPetal) {
        final frac = (r / outerPetal).clamp(0.0, 1.0);
        density = math.max(density, 0.22 + 0.62 * math.pow(frac, 1.3));
      }
      if (r < innerPetal) {
        final frac = (r / innerPetal).clamp(0.0, 1.0);
        density = math.max(density, 0.42 + 0.54 * (1.0 - frac * 0.6));
      }
      if (r < 0.12) {
        density = 0.96;
      }
      return density.clamp(0.03, 1.0);
  }
}

Float64List _buildDensityGrid(_StippleSubject subject) {
  final grid = Float64List(_gridSize * _gridSize);
  for (var gy = 0; gy < _gridSize; gy++) {
    final v = (gy + 0.5) / _gridSize;
    final row = gy * _gridSize;
    for (var gx = 0; gx < _gridSize; gx++) {
      final u = (gx + 0.5) / _gridSize;
      grid[row + gx] = _subjectDensity(subject, u, v);
    }
  }
  return grid;
}

List<(double, double)> _seedStipples(
  Float64List grid,
  int count, {
  double seed = 0.1337,
}) {
  final rng = randomLcg(seed);
  final points = <(double, double)>[];
  var guard = 0;
  while (points.length < count && guard < count * 40) {
    guard++;
    final x = rng() * _gridSize;
    final y = rng() * _gridSize;
    final gx = x.floor().clamp(0, _gridSize - 1);
    final gy = y.floor().clamp(0, _gridSize - 1);
    final w = grid[gy * _gridSize + gx];
    if (rng() < w) {
      points.add((x, y));
    }
  }
  while (points.length < count) {
    points.add((rng() * _gridSize, rng() * _gridSize));
  }
  return points;
}

/// Runs one weighted Lloyd's relaxation step in `[0, _gridSize]^2` and returns
/// `(updatedPoints, meanDisplacement)`.
(List<(double, double)>, double) _lloydStep(
  List<(double, double)> points,
  Float64List grid,
) {
  final n = points.length;
  final delaunay = Delaunay.from(points);
  final sumX = Float64List(n);
  final sumY = Float64List(n);
  final sumW = Float64List(n);

  var cell = 0;
  for (var gy = 0; gy < _gridSize; gy++) {
    final py = gy + 0.5;
    final row = gy * _gridSize;
    for (var gx = 0; gx < _gridSize; gx++) {
      final px = gx + 0.5;
      cell = delaunay.find(px, py, cell);
      if (cell >= 0 && cell < n) {
        final w = grid[row + gx];
        sumX[cell] += px * w;
        sumY[cell] += py * w;
        sumW[cell] += w;
      }
    }
  }

  final next = List<(double, double)>.filled(n, (0, 0));
  var totalDisp = 0.0;
  const relax = 0.85;
  for (var i = 0; i < n; i++) {
    final (ox, oy) = points[i];
    final w = sumW[i];
    if (w > 1e-6) {
      final cx = sumX[i] / w;
      final cy = sumY[i] / w;
      final nx = (ox + (cx - ox) * relax).clamp(0.5, _gridSize - 0.5);
      final ny = (oy + (cy - oy) * relax).clamp(0.5, _gridSize - 0.5);
      next[i] = (nx, ny);
      final dx = nx - ox;
      final dy = ny - oy;
      totalDisp += math.sqrt(dx * dx + dy * dy);
    } else {
      next[i] = (ox, oy);
    }
  }
  return (next, totalDisp / math.max(1, n));
}

final List<(double, double)> _thumbStipples = () {
  final grid = _buildDensityGrid(_StippleSubject.nautilus);
  var pts = _seedStipples(grid, 280, seed: 0.2718);
  for (var i = 0; i < 6; i++) {
    final (next, _) = _lloydStep(pts, grid);
    pts = next;
  }
  return pts;
}();

/// Static miniature thumbnail for the Voronoi Stippling gallery card.
class const VoronoiStipplingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VoronoiStipplingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StipplingPainter(
        points: _thumbStipples,
        showMesh: false,
        colorScheme: Theme.of(context).colorScheme,
        compact: true,
      ),
    );
  }
}

/// Interactive weighted Lloyd's relaxation Voronoi stippling
/// (`@mbostock/voronoi-stippling`).
class const VoronoiStipplingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VoronoiStipplingPage].
  this;

  @override
  State<VoronoiStipplingPage> createState() => _VoronoiStipplingPageState();
}

class _VoronoiStipplingPageState()
    extends State<VoronoiStipplingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..addListener(_onTick);

  _StippleSubject _subject = _StippleSubject.nautilus;
  int _stippleCount = 800;
  bool _showMesh = false;
  bool _playing = true;
  int _frameSkip = 0;

  late Float64List _grid = _buildDensityGrid(_subject);
  late List<(double, double)> _points = _seedStipples(_grid, _stippleCount);
  int _iteration = 0;
  double _lastDelta = 0;
  final ValueNotifier<int> _paintVersion = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  void _onTick() {
    if (!_playing) return;
    _frameSkip++;
    if (_frameSkip % 2 != 0) return;
    _runSingleStep();
    if (_iteration >= _maxAutoIterations) {
      setState(() => _playing = false);
      _controller.stop();
    }
  }

  void _runSingleStep() {
    final (next, delta) = _lloydStep(_points, _grid);
    _points = next;
    _iteration++;
    _lastDelta = delta;
    _paintVersion.value++;
  }

  void _reset({
    _StippleSubject? subject,
    int? count,
    bool startPlaying = true,
  }) {
    final nextSubject = subject ?? _subject;
    final nextCount = count ?? _stippleCount;
    setState(() {
      if (subject != null) {
        _subject = nextSubject;
        _grid = _buildDensityGrid(nextSubject);
      }
      _stippleCount = nextCount;
      _points = _seedStipples(_grid, nextCount);
      _iteration = 0;
      _lastDelta = 0;
      _playing = startPlaying;
    });
    _paintVersion.value++;
    if (startPlaying) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      if (_iteration >= _maxAutoIterations) {
        _reset();
      } else {
        _controller.repeat();
      }
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _paintVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          FilledButton.tonalIcon(
            onPressed: () {
              if (_playing) {
                setState(() => _playing = false);
                _controller.stop();
              }
              _runSingleStep();
            },
            icon: const Icon(Icons.skip_next, size: 18),
            label: const Text('Step +1'),
          ),
          OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Reset'),
          ),
          const SizedBox(width: 4),
          for (final subj in _StippleSubject.values)
            ChoiceChip(
              label: Text(subj.label),
              selected: _subject == subj,
              onSelected: (_) => _reset(subject: subj),
            ),
          const SizedBox(width: 4),
          for (final count in const [400, 800, 1400])
            ChoiceChip(
              label: Text('$count pts'),
              selected: _stippleCount == count,
              onSelected: (_) => _reset(count: count),
            ),
          FilterChip(
            label: const Text('Voronoi mesh'),
            selected: _showMesh,
            onSelected: (v) {
              setState(() => _showMesh = v);
              _paintVersion.value++;
            },
          ),
        ],
      ),
      readout: ValueListenableBuilder<int>(
        valueListenable: _paintVersion,
        builder: (context, _, _) => Wrap(
          spacing: 14,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${_subject.label} · $_stippleCount stipples',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Lloyd iteration $_iteration / $_maxAutoIterations',
              style: theme.textTheme.labelMedium?.copyWith(
                fontFamily: 'monospace',
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              _iteration == 0
                  ? 'Initial rejection sample'
                  : 'Δ = ${_lastDelta.toStringAsFixed(3)} grid px',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      chart: CustomPaint(
        painter: _StipplingPainter(
          points: _points,
          showMesh: _showMesh,
          colorScheme: scheme,
          compact: false,
          repaint: _paintVersion,
        ),
      ),
      notes:
          'Weighted Lloyd relaxation computed with flutter_d3_delaunay_port '
          '(Delaunay.from, Delaunay.find, voronoi, VoronoiUiPath.toUiPath) '
          'and flutter_d3_random_port (randomLcg). Each iteration moves '
          'stipples toward the density-weighted centroid of their Voronoi '
          'cell.',
    );
  }
}

class _StipplingPainter({
  required final List<(double, double)> points,
  required final bool showMesh,
  required final ColorScheme colorScheme,
  required final bool compact,
  final Listenable? repaint,
}) extends CustomPainter {
  this : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 6.0 : 18.0;
    final side = math.max<double>(
      20,
      math.min(size.width, size.height) - pad * 2,
    );
    final ox = (size.width - side) * 0.5;
    final oy = (size.height - side) * 0.5;
    final scale = side / _gridSize;

    if (showMesh && !compact && points.length >= 3) {
      final scaled = [
        for (final (gx, gy) in points) (ox + gx * scale, oy + gy * scale),
      ];
      final voronoi = Delaunay.from(scaled)
          .voronoi((ox, oy, ox + side, oy + side));
      canvas.drawPath(
        voronoi.toUiPath(),
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }

    final dotRadius = compact
        ? 1.15
        : points.length >= 1200
        ? 1.55
        : points.length >= 700
        ? 1.95
        : 2.45;
    final dotPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.88)
      ..style = PaintingStyle.fill;

    for (final (gx, gy) in points) {
      canvas.drawCircle(
        Offset(ox + gx * scale, oy + gy * scale),
        dotRadius,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StipplingPainter oldDelegate) =>
      points != oldDelegate.points ||
      showMesh != oldDelegate.showMesh ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}
