// Original code, not ported from D3: Epicyclic Gearing (@d3/epicyclic-gearing).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const int _annulusTeeth = 80;
const int _planetTeeth = 32;
const int _sunTeeth = 16;
const List<double> _planetMountAngles = [
  -math.pi / 2,
  math.pi / 6,
  5 * math.pi / 6,
];

enum _ReferenceFrame(final String label, final String subtitle) {
  annulus('Annulus', 'Outer ring fixed · carrier & sun revolve'),
  planet('Planet', 'Carrier fixed · gears spin in place'),
  sun('Sun', 'Center sun fixed · ring & planets orbit'),
}

/// Builds an involute-style gear [Path] centered at the origin.
///
/// Matches Mike Bostock's `@d3/epicyclic-gearing` geometry: a tooth center
/// lies at angle `0` on external gears (`annulus == false`) and an inward
/// tooth center lies at angle `0` on the internal ring gear
/// (`annulus == true`).
Path _buildGearPath({
  required int teeth,
  required double pitchRadius,
  required double toothDepth,
  bool annulus = false,
}) {
  final n = teeth;
  final r2 = pitchRadius.abs();
  final r0 = r2 - toothDepth;
  final r1 = r2 + toothDepth;
  final r3 = annulus ? r1 + toothDepth * 2.1 : math.max<double>(4, r0 * 0.34);

  final da = math.pi / n;
  // Offset so angle 0 is centered on a tooth crest for clean planetary meshing.
  var a0 = -da * 0.5;
  final path = Path()..fillType = PathFillType.evenOdd;

  if (annulus) {
    // Outer circular boundary of the annulus ring.
    path.addOval(Rect.fromCircle(center: Offset.zero, radius: r3));
  }

  // Inner (for annulus) or outer (for sun/planet) involute-trapezoidal teeth.
  final innerR = annulus ? r1 : r0;
  final outerR = annulus ? r0 : r1;
  final startX = innerR * math.cos(a0);
  final startY = innerR * math.sin(a0);
  path.moveTo(startX, startY);

  for (var i = 0; i < n; i++) {
    final a1 = a0 + da * 0.30;
    final a2 = a0 + da * 0.70;
    final a3 = a0 + da;
    final a4 = a0 + da * 2.0;

    path
      ..lineTo(outerR * math.cos(a1), outerR * math.sin(a1))
      ..lineTo(outerR * math.cos(a2), outerR * math.sin(a2))
      ..lineTo(innerR * math.cos(a3), innerR * math.sin(a3))
      ..lineTo(innerR * math.cos(a4), innerR * math.sin(a4));
    a0 = a4;
  }
  path.close();

  if (!annulus) {
    // Center shaft bore cutout.
    path.addOval(Rect.fromCircle(center: Offset.zero, radius: r3));
  }

  return path;
}

/// Static miniature thumbnail for the Epicyclic Gearing gallery card.
class const EpicyclicGearingThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [EpicyclicGearingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _EpicyclicPainter(
        psi: () => 0.35,
        frameOffset: () => 0.0,
        colorScheme: Theme.of(context).colorScheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive animated planetary involute gear train
/// (`@d3/epicyclic-gearing`).
class const EpicyclicGearingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [EpicyclicGearingPage].
  this;

  @override
  State<EpicyclicGearingPage> createState() => _EpicyclicGearingPageState();
}

class _EpicyclicGearingPageState()
    extends State<EpicyclicGearingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..addListener(_onFrame);

  _ReferenceFrame _frame = _ReferenceFrame.annulus;
  bool _playing = true;
  double _speed = 1;

  double _psi = 0;
  double _frameOffset = 0;
  Duration? _lastElapsed;
  final ValueNotifier<int> _paintTick = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  void _onFrame() {
    final elapsed = _controller.lastElapsedDuration;
    if (elapsed == null) return;
    final prev = _lastElapsed;
    _lastElapsed = elapsed;
    if (prev == null || !_playing) return;

    final dt = ((elapsed - prev).inMicroseconds / 1e6).clamp(0.0, 0.05);
    // Base meshing rate (radians/sec of relative carrier-to-annulus phase).
    final frameScale = _frame == _ReferenceFrame.sun ? 0.42 : 0.72;
    final dPsi = dt * _speed * frameScale;
    _psi += dPsi;

    switch (_frame) {
      case _ReferenceFrame.annulus:
        // Keep annulus angle (frameOffset - psi) constant.
        _frameOffset += dPsi;
      case _ReferenceFrame.planet:
        // Keep carrier angle (frameOffset) constant.
        break;
      case _ReferenceFrame.sun:
        // Keep sun angle (frameOffset + 5 * psi) constant.
        _frameOffset -= 5.0 * dPsi;
    }
    _paintTick.value++;
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _lastElapsed = null;
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onFrame)
      ..dispose();
    _paintTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final (sunRatio, planetRatio, annulusRatio) = switch (_frame) {
      _ReferenceFrame.annulus => ('+6.0×', '-1.5×', '0.0× (fixed)'),
      _ReferenceFrame.planet => ('+5.0×', '-2.5×', '-1.0×'),
      _ReferenceFrame.sun => ('0.0× (fixed)', '-7.5×', '-6.0×'),
    };

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          Text(
            'Reference Frame',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final frame in _ReferenceFrame.values)
            ChoiceChip(
              label: Text(frame.label),
              selected: _frame == frame,
              onSelected: (_) => setState(() => _frame = frame),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Speed',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 126,
                child: Slider(
                  value: _speed,
                  min: 0.2,
                  max: 2.5,
                  divisions: 23,
                  onChanged: (v) => setState(() => _speed = v),
                ),
              ),
              Text(
                '${_speed.toStringAsFixed(1)}×',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ],
      ),
      readout: Wrap(
        spacing: 14,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${_frame.label} frame · ${_frame.subtitle}',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
          Text(
            'Sun 16T: $sunRatio · Planets 3×32T: $planetRatio · '
            'Annulus 80T: $annulusRatio',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      chart: CustomPaint(
        painter: _EpicyclicPainter(
          psi: () => _psi,
          frameOffset: () => _frameOffset,
          colorScheme: scheme,
          compact: false,
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          repaint: _paintTick,
        ),
      ),
      notes:
          'Involute planetary gear train (80T annulus, three 32T planets, 16T '
          'sun) satisfying N_sun + 2·N_planet = N_annulus for exact zero-slip '
          'meshing across all three reference frames. Colored with '
          'flutter_d3_scale_chromatic_port (schemeTableau10).',
    );
  }
}

class _EpicyclicPainter({
  required final double Function() psi,
  required final double Function() frameOffset,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail gear outlines are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
  final Listenable? repaint,
}) extends CustomPainter {
  this : super(repaint: repaint);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  /// The annulus, planet and sun outlines by gear module: built once per
  /// size, not on each animation frame.
  static final Map<double, (Path, Path, Path)> _gearPaths = {};

  static (Path, Path, Path) _gearsFor(double module) {
    final cached = _gearPaths[module];
    if (cached != null) return cached;
    final toothDepth = module * 2.25;
    final gears = (
      _buildGearPath(
        teeth: _annulusTeeth,
        pitchRadius: _annulusTeeth * module,
        toothDepth: toothDepth,
        annulus: true,
      ),
      _buildGearPath(
        teeth: _planetTeeth,
        pitchRadius: _planetTeeth * module,
        toothDepth: toothDepth,
      ),
      _buildGearPath(
        teeth: _sunTeeth,
        pitchRadius: _sunTeeth * module,
        toothDepth: toothDepth,
      ),
    );
    if (_gearPaths.length >= 8) _gearPaths.remove(_gearPaths.keys.first);
    return _gearPaths[module] = gears;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    // Total outer radius = (80 + 8) * module => module = side * 0.45 / 92.
    final module = side * (compact ? 0.46 : 0.43) / 92.0;
    final toothDepth = module * 2.25;

    final rAnnulus = _annulusTeeth * module;
    final rPlanet = _planetTeeth * module;
    final rSun = _sunTeeth * module;
    final rOrbit = rSun + rPlanet;

    final p = psi();
    final fOff = frameOffset();

    final annulusAngle = fOff - p;
    final carrierAngle = fOff;
    final sunAngle = fOff + 5.0 * p;

    final (annulusPath, planetPath, sunPath) = _gearsFor(module);

    // The thumbnail outline is a hairline (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old 0.85 logical px stroke.
    final strokeColor = colorScheme.onSurface.withValues(
      alpha: compact ? (0.6 * 0.85 * devicePixelRatio).clamp(0.0, 1.0) : 0.72,
    );
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.35
      // Miter joins: on the obtuse tooth corners they differ from round ones
      // by about 0.1 px and tessellate with fewer vertices.
      ..strokeJoin = StrokeJoin.miter;

    final annulusColor = _palette[0].withValues(alpha: 0.78);
    final sunColor = _palette[1].withValues(alpha: 0.88);
    final planetColors = [
      _palette[2].withValues(alpha: 0.82),
      _palette[4].withValues(alpha: 0.82),
      _palette[6].withValues(alpha: 0.82),
    ];

    void drawGear(Path path, Color fill, double angle, {Offset? at}) {
      canvas.save();
      if (at != null) {
        canvas.translate(at.dx, at.dy);
      }
      canvas
        ..rotate(angle)
        ..drawPath(path, Paint()..color = fill)
        ..drawPath(path, strokePaint);
      // Small reference pin mark so rotation is clearly legible.
      if (!compact) {
        final markerR = at == null ? rSun * 0.62 : rPlanet * 0.62;
        canvas.drawCircle(
          Offset(markerR, 0),
          math.max(2.5, module * 1.4),
          Paint()..color = colorScheme.surfaceContainerLowest,
        );
      }
      canvas.restore();
    }

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      // 1. Annulus outer ring gear.
      ..save()
      ..rotate(annulusAngle)
      ..drawPath(annulusPath, Paint()..color = annulusColor)
      ..drawPath(annulusPath, strokePaint);
    if (!compact) {
      // Orientation notch on the annulus rim.
      canvas.drawCircle(
        Offset(rAnnulus + toothDepth * 1.55, 0),
        math.max<double>(3, module * 1.7),
        Paint()..color = colorScheme.surfaceContainerLowest,
      );
    }
    canvas.restore();

    // 2. Subtle planetary carrier triangle connecting the 3 planet centers.
    final carrierCenters = [
      for (final mount in _planetMountAngles)
        Offset(
          math.cos(mount + carrierAngle) * rOrbit,
          math.sin(mount + carrierAngle) * rOrbit,
        ),
    ];
    if (!compact) {
      final carrierPath = Path()
        ..moveTo(carrierCenters[0].dx, carrierCenters[0].dy)
        ..lineTo(carrierCenters[1].dx, carrierCenters[1].dy)
        ..lineTo(carrierCenters[2].dx, carrierCenters[2].dy)
        ..close();
      canvas.drawPath(
        carrierPath,
        Paint()
          ..color = colorScheme.outlineVariant.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // 3. Three 32-tooth planet gears with exact phase-locked initial offset:
    // theta_{p,k}(0) = 1.5 * mount - pi / 32.
    for (var k = 0; k < _planetMountAngles.length; k++) {
      final mount = _planetMountAngles[k];
      final initialPhase = 1.5 * mount - math.pi / _planetTeeth;
      final planetAngle = fOff + initialPhase - 2.5 * p;
      drawGear(planetPath, planetColors[k], planetAngle, at: carrierCenters[k]);
    }

    // 4. Central 16-tooth sun gear.
    drawGear(sunPath, sunColor, sunAngle);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EpicyclicPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      devicePixelRatio != oldDelegate.devicePixelRatio ||
      repaint != oldDelegate.repaint;
}
