// Original code, not ported from D3: flutter_d3_interpolate_port demo.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_d3_color_port/flutter_d3_color_port.dart' as d3;
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart'
    as d3;
import 'package:material_ui/material_ui.dart';

/// Interactive showcase of `flutter_d3_interpolate_port`: smooth van Wijk &
/// Nuij camera flight (`interpolateZoom`), perceptual color space gradient
/// showdown, `quantize`, and 2D affine `interpolateTransform` with skew.
class const InterpolateDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-interpolate` demo page.
  this;

  @override
  State<InterpolateDemoPage> createState() => _InterpolateDemoPageState();
}

class _InterpolateDemoPageState()
    extends State<InterpolateDemoPage>
    with TickerProviderStateMixin {
  // --- 1. interpolateZoom state ---
  static const _landmarks = <(String, d3.ZoomView, Color)>[
    ('Overview', (500, 500, 960), Color(0xFF6366F1)),
    ('Orion Core', (185, 220, 140), Color(0xFFEC4899)),
    ('Cygnus Ring', (810, 240, 170), Color(0xFF06B6D4)),
    ('Lyra Micro', (760, 770, 85), Color(0xFFF59E0B)),
    ('Vela Deep', (215, 760, 110), Color(0xFF10B981)),
    ('Center Hub', (500, 500, 210), Color(0xFF8B5CF6)),
  ];

  static final List<(double, double, double, Color)> _stars = _generateStars();

  // The landmark labels never change: they are laid out once, and again when
  // the fonts change (a web font that loads late).
  late List<TextPainter> _landmarkLabels = _layoutLabels();

  late final AnimationController _zoomAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..addListener(_onZoomTick);

  // The view and the transform t change on each animation tick: only the
  // widgets that read them rebuild.
  final ValueNotifier<d3.ZoomView> _currentView = ValueNotifier(
    _landmarks[0].$2,
  );
  d3.ZoomView Function(double t)? _activeFlight;
  int _selectedLandmark = 0;
  bool _useD3Zoom = true;
  double _rho = math.sqrt2;
  double _lastDurationMs = 0;

  // --- 2. Color interpolation state ---
  static const _colorPairs = <(String, d3.Rgb, d3.Rgb)>[
    ('Red → Green', d3.Rgb(239, 68, 68), d3.Rgb(34, 197, 94)),
    ('Blue → Yellow', d3.Rgb(37, 99, 235), d3.Rgb(250, 204, 21)),
    ('Gray → Steelblue', d3.Rgb(128, 128, 128), d3.Rgb(70, 130, 180)),
    ('Purple → Orange', d3.Rgb(126, 34, 206), d3.Rgb(249, 115, 22)),
    ('Teal → Coral', d3.Rgb(13, 148, 136), d3.Rgb(255, 111, 97)),
  ];

  int _pairIndex = 0;
  double _gamma = 2.2;
  int _quantizeCount = 9;

  // The sampled colors of the gradient bars, for _barsPair and _barsGamma.
  List<(String, List<Color>)>? _bars;
  int _barsPair = -1;
  double _barsGamma = double.nan;

  // --- 3. interpolateTransform state ---
  late final AnimationController _transformAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..addListener(() => _transformT.value = _transformAnim.value);

  final ValueNotifier<double> _transformT = ValueNotifier(0.5);
  bool _transformPlaying = false;
  double _endRotate = 10;
  double _endSkewX = 24;
  double _endScale = 1.25;

  static List<(double, double, double, Color)> _generateStars() {
    final rng = math.Random(42);
    const palette = [
      Color(0xFF94A3B8),
      Color(0xFF60A5FA),
      Color(0xFFF472B6),
      Color(0xFF34D399),
      Color(0xFFFBBF24),
    ];
    return [
      for (var i = 0; i < 200; i++)
        (
          40 + rng.nextDouble() * 920,
          40 + rng.nextDouble() * 920,
          2 + rng.nextDouble() * 5,
          palette[rng.nextInt(palette.length)].withValues(alpha: 0.72),
        ),
    ];
  }

  static List<TextPainter> _layoutLabels() => [
    for (final (name, _, _) in _landmarks)
      TextPainter(
        text: TextSpan(
          text: name,
          style: const TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
  ];

  void _onSystemFontsChange() {
    for (final label in _landmarkLabels) {
      label.dispose();
    }
    setState(() => _landmarkLabels = _layoutLabels());
  }

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onSystemFontsChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible) {
      if (_zoomAnim.isAnimating) _zoomAnim.stop(canceled: false);
      if (_transformAnim.isAnimating) _transformAnim.stop(canceled: false);
    } else if (_transformPlaying && !_transformAnim.isAnimating) {
      _transformAnim.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onSystemFontsChange);
    for (final label in _landmarkLabels) {
      label.dispose();
    }
    _zoomAnim.dispose();
    _transformAnim.dispose();
    _currentView.dispose();
    _transformT.dispose();
    super.dispose();
  }

  void _onZoomTick() {
    final flight = _activeFlight;
    if (flight == null) return;
    _currentView.value = flight(_zoomAnim.value);
  }

  void _flyTo(int index) {
    final target = _landmarks[index].$2;
    final from = _currentView.value;
    if (_useD3Zoom) {
      final zoom = d3.interpolateZoom.rho(_rho)(from, target);
      _activeFlight = zoom.call;
      _lastDurationMs = zoom.duration;
      _zoomAnim.duration = Duration(
        milliseconds: zoom.duration.round().clamp(350, 3200),
      );
    } else {
      final ix = d3.interpolateNumber(from.$1, target.$1);
      final iy = d3.interpolateNumber(from.$2, target.$2);
      final iw = d3.interpolateNumber(from.$3, target.$3);
      _activeFlight = (t) => (ix(t), iy(t), iw(t));
      _lastDurationMs = 900;
      _zoomAnim.duration = const Duration(milliseconds: 900);
    }
    setState(() => _selectedLandmark = index);
    _zoomAnim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Smooth Pan-and-Zoom, Perceptual Blending & 2D Transforms',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Explore van Wijk & Nuij zoom flights, perceptual color '
                  'interpolation (Lab, HCL, Cubehelix, B-splines), and 2D '
                  'affine transform decomposition with skew.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                RepaintBoundary(child: _buildZoomCard(theme)),
                const SizedBox(height: 16),
                RepaintBoundary(child: _buildColorShowdownCard(theme)),
                const SizedBox(height: 16),
                RepaintBoundary(child: _buildTransformCard(theme)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildZoomCard(ThemeData theme) {
    final duration = _lastDurationMs > 0
        ? ' · ${_lastDurationMs.round()} ms'
        : '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Smooth Camera Flight (interpolateZoom)',
                  style: theme.textTheme.titleMedium,
                ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      label: Text('D3 interpolateZoom'),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text('Linear (Matrix4Tween)'),
                    ),
                  ],
                  selected: {_useD3Zoom},
                  onSelectionChanged: (s) =>
                      setState(() => _useD3Zoom = s.first),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Tap distant clusters (for example Orion Core → Lyra Micro). '
              'D3 zooms out while panning and zooms back in automatically.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _landmarks.length; i++)
                  ChoiceChip(
                    label: Text(_landmarks[i].$1),
                    selected: _selectedLandmark == i,
                    onSelected: (_) => _flyTo(i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 250,
                width: double.infinity,
                child: RepaintBoundary(
                  child: ValueListenableBuilder(
                    valueListenable: _currentView,
                    builder: (context, view, _) => CustomPaint(
                      painter: _ZoomMapPainter(
                        view: view,
                        stars: _stars,
                        landmarks: _landmarks,
                        labels: _landmarkLabels,
                        selectedLandmark: _selectedLandmark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Curvature ρ = ${_rho.toStringAsFixed(2)}',
                  style: theme.textTheme.labelMedium,
                ),
                Expanded(
                  child: Slider(
                    value: _rho,
                    min: 0.6,
                    max: 2.8,
                    onChanged: _useD3Zoom
                        ? (v) => setState(() => _rho = v)
                        : null,
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: _currentView,
                  builder: (context, view, _) => Text(
                    'view: (${view.$1.toStringAsFixed(0)}, '
                    '${view.$2.toStringAsFixed(0)}, '
                    'w:${view.$3.toStringAsFixed(0)})'
                    '$duration',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The sampled colors of each gradient bar. Each interpolator is built once,
  /// and the colors are sampled again only when the pair or the gamma changes.
  List<(String, List<Color>)> _gradientBars() {
    if (_bars case final bars?
        when _barsPair == _pairIndex && _barsGamma == _gamma) {
      return bars;
    }
    final (_, start, end) = _colorPairs[_pairIndex];
    final startUi = start.toUiColor();
    final endUi = end.toUiColor();
    final rgb = d3.interpolateRgb.gamma(_gamma)(start, end);
    final hsl = d3.interpolateHsl(start, end);
    final hslLong = d3.interpolateHslLong(start, end);
    final lab = d3.interpolateLab(start, end);
    final hcl = d3.interpolateHcl(start, end);
    final hclLong = d3.interpolateHclLong(start, end);
    final cubehelix = d3.interpolateCubehelix.gamma(_gamma)(start, end);
    final basis = d3.interpolateRgbBasis([
      start,
      const d3.Rgb(250, 204, 21),
      const d3.Rgb(56, 189, 248),
      end,
    ]);
    List<Color> sample(Color Function(double t) f) => [
      for (var i = 0; i < _GradientBarPainter.steps; i++)
        f(i / (_GradientBarPainter.steps - 1)),
    ];
    _barsPair = _pairIndex;
    _barsGamma = _gamma;
    return _bars = [
      (
        'Flutter Color.lerp (sRGB)',
        sample((t) => Color.lerp(startUi, endUi, t)!),
      ),
      (
        'interpolateRgb.gamma(${_gamma.toStringAsFixed(1)})',
        sample((t) => rgb(t).toUiColor()),
      ),
      ('interpolateHsl', sample((t) => hsl(t).toUiColor())),
      ('interpolateHslLong', sample((t) => hslLong(t).toUiColor())),
      ('interpolateLab', sample((t) => lab(t).toUiColor())),
      ('interpolateHcl', sample((t) => hcl(t).toUiColor())),
      ('interpolateHclLong', sample((t) => hclLong(t).toUiColor())),
      (
        'interpolateCubehelix.gamma(${_gamma.toStringAsFixed(1)})',
        sample((t) => cubehelix(t).toUiColor()),
      ),
      (
        'interpolateRgbBasis (4-stop B-spline)',
        sample((t) => basis(t).toUiColor()),
      ),
    ];
  }

  Widget _buildColorShowdownCard(ThemeData theme) {
    final (_, start, end) = _colorPairs[_pairIndex];
    final hclInterp = d3.interpolateHcl(start, end);
    final rows = _gradientBars();

    final quantized = d3.quantize(hclInterp, _quantizeCount);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Color Space Interpolation Showdown',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _colorPairs.length; i++)
                  ChoiceChip(
                    label: Text(_colorPairs[i].$1),
                    selected: _pairIndex == i,
                    onSelected: (_) => setState(() => _pairIndex = i),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Gamma: ${_gamma.toStringAsFixed(1)}'),
                Expanded(
                  child: Slider(
                    value: _gamma,
                    min: 0.5,
                    max: 4,
                    onChanged: (v) => setState(() => _gamma = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final (label, colors) in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 210,
                      child: Text(label, style: theme.textTheme.labelMedium),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 26,
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _GradientBarPainter(colors),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              children: [
                Text(
                  'quantize(interpolateHcl, $_quantizeCount)',
                  style: theme.textTheme.labelMedium,
                ),
                Expanded(
                  child: Slider(
                    value: _quantizeCount.toDouble(),
                    min: 3,
                    max: 16,
                    divisions: 13,
                    onChanged: (v) =>
                        setState(() => _quantizeCount = v.round()),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                for (final c in quantized)
                  Expanded(
                    child: Container(
                      height: 30,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: c.toUiColor(),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransformCard(ThemeData theme) {
    const startParts = d3.TransformParts(-90, -10, 350, -12, 0.85, 0.85);
    final endParts = d3.TransformParts(
      90,
      10,
      _endRotate,
      _endSkewX,
      _endScale,
      _endScale,
    );
    final transform = d3.interpolateTransform(startParts, endParts);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '2D Transform & Skew Animator (interpolateTransform)',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                FilledButton.tonalIcon(
                  icon: Icon(
                    _transformPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(_transformPlaying ? 'Pause' : 'Play'),
                  onPressed: () {
                    if (_transformPlaying) {
                      _transformPlaying = false;
                      _transformAnim.stop();
                    } else {
                      _transformPlaying = true;
                      _transformAnim.repeat(reverse: true);
                    }
                    setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Start angle is 350° and end is ${_endRotate.round()}° — '
              'interpolateTransform takes the shortest angular path and '
              'preserves 2D skewX cleanly into Matrix4 via .toMatrix4().',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: _transformT,
              builder: (context, t, _) {
                final current = transform(t);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 180,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: current.toMatrix4(),
                        child: Container(
                          width: 110,
                          height: 68,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6D28D9), Color(0xFF06B6D4)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'D3 2D',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text('t = ${t.toStringAsFixed(2)}'),
                        Expanded(
                          child: Slider(
                            value: t,
                            onChanged: (v) {
                              _transformT.value = v;
                              if (_transformAnim.isAnimating) {
                                // The button turns back to Play.
                                setState(_transformAnim.stop);
                              }
                            },
                          ),
                        ),
                        Text(
                          'rot ${current.rotate.toStringAsFixed(1)}° · '
                          'skewX ${current.skewX.toStringAsFixed(1)}° · '
                          'scale ${current.scaleX.toStringAsFixed(2)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            Wrap(
              spacing: 16,
              children: [
                SizedBox(
                  width: 240,
                  child: Row(
                    children: [
                      const Text('End rot'),
                      Expanded(
                        child: Slider(
                          value: _endRotate,
                          min: -180,
                          max: 180,
                          onChanged: (v) => setState(() => _endRotate = v),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: Row(
                    children: [
                      const Text('End skewX'),
                      Expanded(
                        child: Slider(
                          value: _endSkewX,
                          min: -45,
                          max: 45,
                          onChanged: (v) => setState(() => _endSkewX = v),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: Row(
                    children: [
                      const Text('End scale'),
                      Expanded(
                        child: Slider(
                          value: _endScale,
                          min: 0.4,
                          max: 1.8,
                          onChanged: (v) => setState(() => _endScale = v),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _ZoomMapPainter({
  required final d3.ZoomView view,
  required final List<(double, double, double, Color)> stars,
  required final List<(String, d3.ZoomView, Color)> landmarks,
  required final List<TextPainter> labels,
  required final int selectedLandmark,
}) extends CustomPainter {
  static final Paint _background = Paint()..color = const Color(0xFF0F172A);
  static final Paint _gridPaint = Paint()
    ..color = const Color(0xFF1E293B)
    ..strokeWidth = 1;
  static final Paint _starPaint = Paint();
  static final Paint _haloPaint = Paint();
  static final Paint _ringPaint = Paint()..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, _background);
    final (cx, cy, w) = view;
    final k = math.min(size.width, size.height) / w;
    double px(double x) => size.width / 2 + (x - cx) * k;
    double py(double y) => size.height / 2 + (y - cy) * k;

    // The 22 grid lines as one point list: one drawRawPoints call, which
    // draws each segment as a drawLine does.
    final grid = Float32List(22 * 4);
    var n = 0;
    for (var g = 0.0; g <= 1000; g += 100) {
      final gx = px(g);
      final gy = py(g);
      grid
        ..[n] = gx
        ..[n + 1] = py(0)
        ..[n + 2] = gx
        ..[n + 3] = py(1000)
        ..[n + 4] = px(0)
        ..[n + 5] = gy
        ..[n + 6] = px(1000)
        ..[n + 7] = gy;
      n += 8;
    }
    canvas.drawRawPoints(PointMode.lines, grid, _gridPaint);

    // The stars in one path for each color: one drawPath per color.
    final starPaths = <Color, Path>{};
    for (final (x, y, r, color) in stars) {
      final p = Offset(px(x), py(y));
      if (p.dx < -10 ||
          p.dx > size.width + 10 ||
          p.dy < -10 ||
          p.dy > size.height + 10) {
        continue;
      }
      final radius = (r * k).clamp(1.2, 12.0);
      (starPaths[color] ??= Path()).addOval(
        Rect.fromCircle(center: p, radius: radius),
      );
    }
    for (final MapEntry(key: color, value: path) in starPaths.entries) {
      canvas.drawPath(path, _starPaint..color = color);
    }

    for (var i = 1; i < landmarks.length; i++) {
      final (_, (lx, ly, lw), color) = landmarks[i];
      final p = Offset(px(lx), py(ly));
      final radius = (lw * 0.34 * k).clamp(8.0, 220.0);
      final selected = i == selectedLandmark;
      canvas
        ..drawCircle(
          p,
          radius,
          _haloPaint..color = color.withValues(alpha: 0.14),
        )
        ..drawCircle(
          p,
          radius,
          _ringPaint
            ..color = color.withValues(alpha: selected ? 0.95 : 0.6)
            ..strokeWidth = selected ? 2.2 : 1.2,
        );
      final tp = labels[i];
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_ZoomMapPainter oldDelegate) =>
      oldDelegate.view != view ||
      oldDelegate.selectedLandmark != selectedLandmark ||
      !identical(oldDelegate.labels, labels);
}

class const _GradientBarPainter(final List<Color> colors)
    extends CustomPainter {
  /// The number of color steps of a bar.
  static const steps = 128;

  // The quads of each color list, for the last size it was painted at. The
  // colors change only with the pair or the gamma.
  static final Expando<(Size, Vertices)> _quads = Expando();
  static final Paint _paint = Paint();

  /// One flat-colored quad for each step, in one [Vertices] object: one draw
  /// call in place of [steps] rects.
  Vertices _buildQuads(Size size) {
    final sw = size.width / steps;
    final positions = Float32List(steps * 8);
    final vertexColors = Int32List(steps * 4);
    final indices = Uint16List(steps * 6);
    for (var i = 0; i < steps; i++) {
      final x0 = i * sw;
      final x1 = x0 + sw + (i == steps - 1 ? 0.6 : 0);
      final p = i * 8;
      positions
        ..[p] = x0
        ..[p + 1] = 0
        ..[p + 2] = x1
        ..[p + 3] = 0
        ..[p + 4] = x1
        ..[p + 5] = size.height
        ..[p + 6] = x0
        ..[p + 7] = size.height;
      final argb = colors[i].toARGB32();
      vertexColors.fillRange(i * 4, i * 4 + 4, argb);
      final v = i * 4;
      indices
        ..[i * 6] = v
        ..[i * 6 + 1] = v + 1
        ..[i * 6 + 2] = v + 2
        ..[i * 6 + 3] = v
        ..[i * 6 + 4] = v + 2
        ..[i * 6 + 5] = v + 3;
    }
    return Vertices.raw(
      VertexMode.triangles,
      positions,
      colors: vertexColors,
      indices: indices,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cached = _quads[colors];
    final Vertices quads;
    if (cached != null && cached.$1 == size) {
      quads = cached.$2;
    } else {
      quads = _buildQuads(size);
      _quads[colors] = (size, quads);
    }
    canvas.drawVertices(quads, BlendMode.dst, _paint);
  }

  @override
  bool shouldRepaint(_GradientBarPainter oldDelegate) =>
      !identical(oldDelegate.colors, colors);
}
