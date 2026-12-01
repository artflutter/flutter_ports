// Original code, not ported from D3: flutter_d3_contour_port interactive demo.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_contour_port/flutter_d3_contour_port.dart' as d3;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as chromatic;
import 'package:material_ui/material_ui.dart';

enum _ContourMode(final String label) {
  scalar('Scalar Field Contours'),
  density('2D Kernel Density'),
}

enum _TerrainPreset(final String label) {
  volcano('Volcano & Caldera'),
  twinPeaks('Twin Peaks'),
  saddle('Saddle Waves'),
}

enum _ContourPalette(final String label) {
  viridis('Viridis'),
  turbo('Turbo'),
  magma('Magma'),
  plasma('Plasma'),
  ylGnBu('YlGnBu'),
  spectral('Spectral');

  Color sample(double t) {
    final c = t.clamp(0.0, 1.0);
    final rgb = switch (this) {
      _ContourPalette.viridis => chromatic.interpolateViridis(c).rgb(),
      _ContourPalette.turbo => chromatic.interpolateTurbo(c).rgb(),
      _ContourPalette.magma => chromatic.interpolateMagma(c).rgb(),
      _ContourPalette.plasma => chromatic.interpolatePlasma(c).rgb(),
      _ContourPalette.ylGnBu => chromatic.interpolateYlGnBu(c).rgb(),
      _ContourPalette.spectral => chromatic.interpolateSpectral(1.0 - c).rgb(),
    };
    return Color.fromARGB(
      255,
      rgb.r.round().clamp(0, 255),
      rgb.g.round().clamp(0, 255),
      rgb.b.round().clamp(0, 255),
    );
  }
}

/// Interactive showcase of `flutter_d3_contour_port`: live switcher between
/// **Scalar Field Contours** over synthetic topographic peaks/volcano grids
/// (with `smooth` toggle and threshold-count slider) and **2D Kernel Density**
/// (`contourDensity`) over seeded multi-cluster scatter points (with live
/// `bandwidth`, `cellSize`, and `thresholds` sliders), rendered directly to
/// Flutter `Canvas` with `flutter_d3_scale_chromatic_port` palettes.
class const ContourDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-contour` demo page.
  this;

  @override
  State<ContourDemoPage> createState() => _ContourDemoPageState();
}

class _ContourDemoPageState() extends State<ContourDemoPage> {
  static const int _gridW = 64;
  static const int _gridH = 44;
  static const double _densityW = 480;
  static const double _densityH = 300;
  static const List<int> _cellSizes = <int>[2, 4, 8, 16];

  _ContourMode _mode = _ContourMode.scalar;
  _TerrainPreset _terrain = _TerrainPreset.volcano;
  _ContourPalette _palette = _ContourPalette.viridis;

  // Scalar field controls.
  bool _smooth = true;
  int _scalarThresholds = 12;
  bool _showIsolines = true;

  // 2D kernel density controls.
  double _bandwidth = 22;
  int _cellSizeIndex = 1; // 4
  int _densityThresholds = 12;
  bool _showPoints = true;
  int _clusterSeed = 7;

  late Float64List _scalarGrid = _generateTerrain(_terrain);
  late List<(double, double)> _points = _generateClusters(_clusterSeed);

  /// The paths of the canvas, kept between paints.
  final _ContourPaths _paths = _ContourPaths();

  static Float64List _generateTerrain(_TerrainPreset preset) {
    final out = Float64List(_gridW * _gridH);
    for (var y = 0; y < _gridH; ++y) {
      final ny = y / (_gridH - 1);
      for (var x = 0; x < _gridW; ++x) {
        final nx = x / (_gridW - 1);
        final double v;
        switch (preset) {
          case _TerrainPreset.volcano:
            final dx1 = (nx - 0.52) / 0.25;
            final dy1 = (ny - 0.52) / 0.27;
            final dxC = (nx - 0.51) / 0.085;
            final dyC = (ny - 0.50) / 0.095;
            final dx2 = (nx - 0.24) / 0.16;
            final dy2 = (ny - 0.34) / 0.17;
            v =
                185.0 * math.exp(-(dx1 * dx1 + dy1 * dy1)) -
                105.0 * math.exp(-(dxC * dxC + dyC * dyC)) +
                110.0 * math.exp(-(dx2 * dx2 + dy2 * dy2)) +
                12.0 * math.sin(nx * 10.0) * math.cos(ny * 8.0) +
                25.0;
          case _TerrainPreset.twinPeaks:
            final dx1 = (nx - 0.31) / 0.17;
            final dy1 = (ny - 0.44) / 0.20;
            final dx2 = (nx - 0.70) / 0.19;
            final dy2 = (ny - 0.56) / 0.21;
            final dx3 = (nx - 0.50) / 0.32;
            final dy3 = (ny - 0.50) / 0.30;
            v =
                150.0 * math.exp(-(dx1 * dx1 + dy1 * dy1)) +
                165.0 * math.exp(-(dx2 * dx2 + dy2 * dy2)) +
                35.0 * math.exp(-(dx3 * dx3 + dy3 * dy3));
          case _TerrainPreset.saddle:
            final sx = (nx - 0.5) * 4.4;
            final sy = (ny - 0.5) * 3.4;
            v =
                60.0 +
                32.0 * math.sin(sx + sy) * math.cos(sx - sy) +
                24.0 * math.exp(-(sx * sx + sy * sy) * 0.28);
        }
        out[y * _gridW + x] = v;
      }
    }
    return out;
  }

  static List<(double, double)> _generateClusters(int seed) {
    final rng = math.Random(seed * 9973 + 41);
    double gaussian() {
      final u1 = math.max(1e-9, rng.nextDouble());
      final u2 = rng.nextDouble();
      return math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2);
    }

    const clusters = <(double, double, double, double, int)>[
      (135, 118, 34, 28, 150),
      (332, 185, 42, 34, 170),
      (255, 86, 26, 22, 100),
    ];
    final out = <(double, double)>[];
    for (final (cx, cy, sx, sy, count) in clusters) {
      for (var i = 0; i < count; ++i) {
        final px = (cx + gaussian() * sx).clamp(16.0, _densityW - 16.0);
        final py = (cy + gaussian() * sy).clamp(16.0, _densityH - 16.0);
        out.add((px, py));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final sw = Stopwatch()..start();
    final List<d3.ContourMultiPolygon> computedContours;
    var peakDensity = 0.0;
    final cellSize = _cellSizes[_cellSizeIndex];

    if (_mode == _ContourMode.scalar) {
      computedContours = d3.contours(
        size: (_gridW, _gridH),
        smooth: _smooth,
        thresholdsCount: _scalarThresholds,
      )(_scalarGrid);
    } else {
      final estimator = d3.contourDensityPoints(
        size: (_densityW, _densityH),
        bandwidth: _bandwidth,
        cellSize: cellSize,
        thresholdsCount: _densityThresholds,
      );
      computedContours = estimator(_points);
      peakDensity = estimator.contours(_points).max;
    }
    sw.stop();

    final elapsedUs = sw.elapsedMicroseconds;
    final elapsedLabel = elapsedUs >= 1000
        ? '${(elapsedUs / 1000).toStringAsFixed(2)} ms'
        : '$elapsedUs µs';

    var polygonCount = 0;
    var holeCount = 0;
    var vertexCount = 0;
    for (final mp in computedContours) {
      polygonCount += mp.coordinates.length;
      for (final poly in mp.coordinates) {
        if (poly.length > 1) holeCount += poly.length - 1;
        for (final ring in poly) {
          vertexCount += ring.length;
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Marching-Squares Contours & 2D Kernel Density',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pure Dart, fully statically typed port of d3-contour '
          'v${d3.d3ContourVersion}: zero dynamic, zero JS runtime — flat-array '
          'marching squares, smoothLinear interpolation, hole assignment, and '
          'blur2-backed 2D kernel density rendered directly to Flutter Canvas.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        RepaintBoundary(
          child: Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<_ContourMode>(
                        segments: [
                          for (final m in _ContourMode.values)
                            ButtonSegment<_ContourMode>(
                              value: m,
                              label: Text(m.label),
                            ),
                        ],
                        selected: <_ContourMode>{_mode},
                        onSelectionChanged: (s) =>
                            setState(() => _mode = s.first),
                      ),
                      if (_mode == _ContourMode.density)
                        FilledButton.tonalIcon(
                          onPressed: () {
                            setState(() {
                              _clusterSeed += 1;
                              _points = _generateClusters(_clusterSeed);
                            });
                          },
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Resample'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Palette picker (d3-scale-chromatic).
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final pal in _ContourPalette.values)
                        ChoiceChip(
                          label: Text(pal.label),
                          selected: _palette == pal,
                          onSelected: (_) => setState(() => _palette = pal),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_mode == _ContourMode.scalar) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in _TerrainPreset.values)
                          FilterChip(
                            label: Text(preset.label),
                            selected: _terrain == preset,
                            onSelected: (_) => setState(() {
                              _terrain = preset;
                              _scalarGrid = _generateTerrain(preset);
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text('Thresholds: $_scalarThresholds'),
                        ),
                        Expanded(
                          child: Slider(
                            value: _scalarThresholds.toDouble(),
                            min: 4,
                            max: 24,
                            divisions: 20,
                            label: '$_scalarThresholds',
                            onChanged: (v) =>
                                setState(() => _scalarThresholds = v.round()),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('smoothLinear'),
                            const SizedBox(width: 8),
                            Switch(
                              value: _smooth,
                              onChanged: (v) => setState(() => _smooth = v),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Isoline strokes'),
                            const SizedBox(width: 8),
                            Switch(
                              value: _showIsolines,
                              onChanged: (v) =>
                                  setState(() => _showIsolines = v),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text('Bandwidth: ${_bandwidth.round()}'),
                        ),
                        Expanded(
                          child: Slider(
                            value: _bandwidth,
                            min: 6,
                            max: 48,
                            divisions: 42,
                            label: '${_bandwidth.round()}',
                            onChanged: (v) => setState(() => _bandwidth = v),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text('Cell size: $cellSize px'),
                        ),
                        Expanded(
                          child: Slider(
                            value: _cellSizeIndex.toDouble(),
                            max: (_cellSizes.length - 1).toDouble(),
                            divisions: _cellSizes.length - 1,
                            label: '$cellSize',
                            onChanged: (v) =>
                                setState(() => _cellSizeIndex = v.round()),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text('Thresholds: $_densityThresholds'),
                        ),
                        Expanded(
                          child: Slider(
                            value: _densityThresholds.toDouble(),
                            min: 4,
                            max: 24,
                            divisions: 20,
                            label: '$_densityThresholds',
                            onChanged: (v) =>
                                setState(() => _densityThresholds = v.round()),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Scatter points'),
                            const SizedBox(width: 8),
                            Switch(
                              value: _showPoints,
                              onChanged: (v) => setState(() => _showPoints = v),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Isoline strokes'),
                            const SizedBox(width: 8),
                            Switch(
                              value: _showIsolines,
                              onChanged: (v) =>
                                  setState(() => _showIsolines = v),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 360,
                      width: double.infinity,
                      color: _palette.sample(0),
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _ContourCanvasPainter(
                            contours: computedContours,
                            domainW: _mode == _ContourMode.scalar
                                ? _gridW.toDouble()
                                : _densityW,
                            domainH: _mode == _ContourMode.scalar
                                ? _gridH.toDouble()
                                : _densityH,
                            palette: _palette,
                            showIsolines: _showIsolines,
                            points: _mode == _ContourMode.density && _showPoints
                                ? _points
                                : const <(double, double)>[],
                            paths: _paths,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _StatChip('Levels', '${computedContours.length}', cs),
                      _StatChip('Polygons', '$polygonCount', cs),
                      _StatChip('Holes', '$holeCount', cs),
                      _StatChip('Vertices', '$vertexCount', cs),
                      if (_mode == _ContourMode.density)
                        _StatChip(
                          'Peak density',
                          peakDensity.toStringAsExponential(2),
                          cs,
                        ),
                      _StatChip('Compute', elapsedLabel, cs),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class const _StatChip(
  final String label,
  final String value,
  final ColorScheme cs,
) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ContourCanvasPainter({
  required final List<d3.ContourMultiPolygon> contours,
  required final double domainW,
  required final double domainH,
  required final _ContourPalette palette,
  required final bool showIsolines,
  required final List<(double, double)> points,
  required final _ContourPaths paths,
}) extends CustomPainter {
  static final Paint _strokePaint = Paint()
    ..color = Colors.black.withValues(alpha: 0.24);
  static final Paint _dotBg = Paint()
    ..color = Colors.black.withValues(alpha: 0.45);
  static final Paint _dotFg = Paint()
    ..color = Colors.white.withValues(alpha: 0.88);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    paths.update(
      contours: contours,
      domainW: domainW,
      domainH: domainH,
      sx: size.width / domainW,
      sy: size.height / domainH,
      showIsolines: showIsolines,
      points: points,
    );
    final count = contours.length;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final (idx, path) in paths.fills) {
      final t = count <= 1 ? 1.0 : (idx + 1) / count;
      fillPaint.color = palette.sample(t);
      canvas.drawPath(path, fillPaint);
    }
    for (final strokes in paths.strokes) {
      canvas.drawPath(strokes, _strokePaint);
    }
    for (final (halos, cores) in paths.dots) {
      canvas
        ..drawPath(halos, _dotBg)
        ..drawPath(cores, _dotFg);
    }
  }

  @override
  bool shouldRepaint(covariant _ContourCanvasPainter oldDelegate) =>
      oldDelegate.contours != contours ||
      oldDelegate.palette != palette ||
      oldDelegate.showIsolines != showIsolines ||
      oldDelegate.points != points;
}

/// The paths of the contour canvas, built once for each set of inputs and
/// kept in the state, so that each paint draws the same Path objects: Skia
/// keeps the triangles of a fill path between frames. The isolines and the
/// dots are filled shapes too, as a stroke or a point call pays its geometry
/// on each frame.
class _ContourPaths() {
  static const double _strokeWidth = 0.85;
  static const double _miterLimit = 4;
  static const double _haloRadius = 2.4;
  static const double _coreRadius = 1.5;

  /// The dots are drawn in batches of dots that are apart: each dot goes to
  /// the batch after the last batch of an earlier dot that it overlaps, so a
  /// later dot still covers an earlier one, and each batch is one fill path
  /// for the halos and one for the cores.
  static const double _dotApart = 2 * _haloRadius + 1.5;

  List<d3.ContourMultiPolygon>? _contours;
  List<(double, double)>? _points;
  double _sx = 0;
  double _sy = 0;
  bool _showIsolines = false;
  double _domainW = 0;
  double _domainH = 0;

  /// The fill path of each level with polygons, with its level index.
  final List<(int, Path)> fills = <(int, Path)>[];

  /// The isolines of all levels as fill paths of thin quads, each path with
  /// at most [_strokePointsPerPath] points.
  final List<Path> strokes = <Path>[];

  /// The point limit of one isoline path. Impeller on the web (`wimp`) draws
  /// a path of more than 65535 vertices with lines between far points, as
  /// its vertex indices wrap at 16 bits: a dense density chart has about
  /// 140000 isoline points.
  static const int _strokePointsPerPath = 16384;

  /// The point count of the last path of [strokes].
  int _strokePoints = 0;

  /// The halo path and the core path of each batch of dots.
  final List<(Path, Path)> dots = <(Path, Path)>[];

  void update({
    required List<d3.ContourMultiPolygon> contours,
    required double domainW,
    required double domainH,
    required double sx,
    required double sy,
    required bool showIsolines,
    required List<(double, double)> points,
  }) {
    if (identical(contours, _contours) &&
        identical(points, _points) &&
        sx == _sx &&
        sy == _sy &&
        showIsolines == _showIsolines &&
        domainW == _domainW &&
        domainH == _domainH) {
      return;
    }
    _contours = contours;
    _points = points;
    _sx = sx;
    _sy = sy;
    _showIsolines = showIsolines;
    _domainW = domainW;
    _domainH = domainH;
    _buildFills();
    _buildDots();
  }

  void _buildFills() {
    final contours = _contours!;
    final sx = _sx;
    final sy = _sy;
    fills.clear();
    // The isolines of all levels go into a few paths, drawn after the fills.
    // The isolines of two levels do not cross, so a later fill covered no
    // earlier isoline inside the domain. On the domain border, a later fill
    // covered the inner half of the earlier strokes, so only the first level
    // strokes the border: the later levels add their rings without the
    // border segments.
    strokes.clear();
    _strokePoints = 0;
    final showIsolines = _showIsolines;
    var firstLevel = true;
    for (var idx = 0; idx < contours.length; ++idx) {
      final mp = contours[idx];
      if (mp.coordinates.isEmpty) continue;
      final path = Path()..fillType = PathFillType.evenOdd;
      for (final poly in mp.coordinates) {
        for (final ring in poly) {
          if (ring.isEmpty) continue;
          path.moveTo(ring[0].$1 * sx, ring[0].$2 * sy);
          for (var i = 1; i < ring.length; ++i) {
            path.lineTo(ring[i].$1 * sx, ring[i].$2 * sy);
          }
          path.close();
          if (showIsolines) {
            if (firstLevel) {
              _addStroke([
                for (final p in ring) Offset(p.$1 * sx, p.$2 * sy),
              ], closed: true);
            } else {
              _addInnerSegments(ring);
            }
          }
        }
      }
      fills.add((idx, path));
      firstLevel = false;
    }
  }

  /// The isoline path for a shape of [points] more points: the last path of
  /// [strokes], or a new path when the last one has no room.
  Path _strokePath(int points) {
    if (strokes.isEmpty || _strokePoints + points > _strokePointsPerPath) {
      strokes.add(Path());
      _strokePoints = 0;
    }
    _strokePoints += points;
    return strokes.last;
  }

  void _buildDots() {
    dots.clear();
    final points = _points!;
    if (points.isEmpty) return;
    final n = points.length;
    final xs = Float64List(n);
    final ys = Float64List(n);
    final batch = Int32List(n);
    var batches = 0;
    const apart2 = _dotApart * _dotApart;
    for (var i = 0; i < n; ++i) {
      final (px, py) = points[i];
      final x = px * _sx;
      final y = py * _sy;
      xs[i] = x;
      ys[i] = y;
      var b = 0;
      for (var j = 0; j < i; ++j) {
        if (batch[j] < b) continue;
        final dx = xs[j] - x;
        final dy = ys[j] - y;
        if (dx * dx + dy * dy < apart2) b = batch[j] + 1;
      }
      batch[i] = b;
      if (b + 1 > batches) batches = b + 1;
    }
    for (var b = 0; b < batches; ++b) {
      dots.add((Path(), Path()));
    }
    for (var i = 0; i < n; ++i) {
      final c = Offset(xs[i], ys[i]);
      final (halos, cores) = dots[batch[i]];
      halos.addOval(Rect.fromCircle(center: c, radius: _haloRadius));
      cores.addOval(Rect.fromCircle(center: c, radius: _coreRadius));
    }
  }

  bool _onBorder((double, double) a, (double, double) b) =>
      (a.$1 == 0 && b.$1 == 0) ||
      (a.$1 == _domainW && b.$1 == _domainW) ||
      (a.$2 == 0 && b.$2 == 0) ||
      (a.$2 == _domainH && b.$2 == _domainH);

  /// Adds the stroke of [ring] to [strokes] without its segments on the
  /// domain border: a closed ring when it has none, else one open run for
  /// each stretch between them.
  void _addInnerSegments(List<(double, double)> ring) {
    final n = ring.length;
    if (n == 0) return;
    Offset at((double, double) p) => Offset(p.$1 * _sx, p.$2 * _sy);
    // Segment i joins point i and point (i + 1) % n.
    var firstBorder = -1;
    for (var i = 0; i < n; ++i) {
      if (_onBorder(ring[i], ring[(i + 1) % n])) {
        firstBorder = i;
        break;
      }
    }
    if (firstBorder < 0) {
      _addStroke([for (final p in ring) at(p)], closed: true);
      return;
    }
    var run = <Offset>[];
    for (var k = 1; k <= n; ++k) {
      final i = (firstBorder + k) % n;
      final a = ring[i];
      final b = ring[(i + 1) % n];
      if (_onBorder(a, b)) {
        _addStroke(run, closed: false);
        run = <Offset>[];
        continue;
      }
      if (a == b) continue;
      if (run.isEmpty) run.add(at(a));
      run.add(at(b));
    }
    _addStroke(run, closed: false);
  }

  /// Adds the stroke of the polyline [input] to [strokes] as filled shapes:
  /// a quad for each segment and a miter (or a bevel past the miter limit)
  /// at each join, all with the same winding, so the nonzero fill gives
  /// their union, as the stroke of one path does. An open polyline has butt
  /// ends. One polyline goes into one path: its quads and joins overlap.
  void _addStroke(List<Offset> input, {required bool closed}) {
    final pts = <Offset>[];
    for (final p in input) {
      if (pts.isEmpty || pts.last != p) pts.add(p);
    }
    if (closed && pts.length > 1 && pts.first == pts.last) pts.removeLast();
    final m = pts.length;
    if (m < 2) return;
    const h = _strokeWidth / 2;
    final segs = closed ? m : m - 1;
    // At most 4 points for each quad and each join.
    final out = _strokePath(8 * m);
    // The unit normal of each segment, times h.
    final nx = Float64List(segs);
    final ny = Float64List(segs);
    for (var i = 0; i < segs; ++i) {
      final a = pts[i];
      final b = pts[(i + 1) % m];
      final dx = b.dx - a.dx;
      final dy = b.dy - a.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      nx[i] = -dy / len * h;
      ny[i] = dx / len * h;
      // a + n, b + n, b - n, a - n: the same winding for each direction.
      out
        ..moveTo(a.dx + nx[i], a.dy + ny[i])
        ..lineTo(b.dx + nx[i], b.dy + ny[i])
        ..lineTo(b.dx - nx[i], b.dy - ny[i])
        ..lineTo(a.dx - nx[i], a.dy - ny[i])
        ..close();
    }
    final firstJoin = closed ? 0 : 1;
    final lastJoin = closed ? m - 1 : m - 2;
    for (var j = firstJoin; j <= lastJoin; ++j) {
      final s1 = (j - 1 + segs) % segs;
      final s2 = j % segs;
      final p = pts[j];
      final n1x = nx[s1];
      final n1y = ny[s1];
      final n2x = nx[s2];
      final n2y = ny[s2];
      // The turn: the outer side of the join is away from it.
      final cross = n1x * n2y - n1y * n2x;
      if (cross.abs() < 1e-12) continue;
      final side = cross > 0 ? -1.0 : 1.0;
      final ax = p.dx + side * n1x;
      final ay = p.dy + side * n1y;
      final bx = p.dx + side * n2x;
      final by = p.dy + side * n2y;
      final mx = n1x + n2x;
      final my = n1y + n2y;
      final m2 = mx * mx + my * my;
      final xs = <double>[p.dx, ax];
      final ys = <double>[p.dy, ay];
      // The miter length over the width is 2h / |n1 + n2|.
      if (m2 * _miterLimit * _miterLimit >= 4 * h * h) {
        final k = 2 * h * h / m2;
        xs.add(p.dx + side * mx * k);
        ys.add(p.dy + side * my * k);
      }
      xs.add(bx);
      ys.add(by);
      var area = 0.0;
      for (var i = 0; i < xs.length; ++i) {
        final i2 = (i + 1) % xs.length;
        area += xs[i] * ys[i2] - xs[i2] * ys[i];
      }
      if (area > 0) {
        out.moveTo(xs[0], ys[0]);
        for (var i = xs.length - 1; i > 0; --i) {
          out.lineTo(xs[i], ys[i]);
        }
      } else {
        out.moveTo(xs[0], ys[0]);
        for (var i = 1; i < xs.length; ++i) {
          out.lineTo(xs[i], ys[i]);
        }
      }
      out.close();
    }
  }
}
