// Original code, not ported from D3: Hertzsprung–Russell diagram (@d3/hertzsprung-russell-diagram).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _StarClass(final String label) {
  all('All stars'),
  mainSequence('Main sequence'),
  giants('Giants'),
  supergiants('Supergiants'),
  whiteDwarfs('White dwarfs'),
}

final class const _Star({
  required final String id,
  required final String? name,
  required final double bv,
  required final double absMag,
  required final String spectralType,
  required final _StarClass group,
});

/// Ballesteros' formula converting B–V color index to effective surface
/// temperature in Kelvin (used in `@d3/hertzsprung-russell-diagram`).
double _bvToTemperature(double bv) =>
    4600.0 * (1.0 / (0.92 * bv + 1.7) + 1.0 / (0.92 * bv + 0.62));

/// Solar luminosity ratio `L / L☉` from visual absolute magnitude `M_V`.
double _magToLuminosity(double absMag) =>
    math.pow(10.0, (4.83 - absMag) / 2.5).toDouble();

/// Piecewise blackbody RGB color mapping from B–V color index (matching
/// Mitchell Charity's `bv2rgb` curve in `@d3/hertzsprung-russell-diagram`).
Color _bvToColor(double bv) {
  final c = bv.clamp(-0.4, 2.0);
  double r;
  double g;
  double b;

  if (c < 0.0) {
    final t = (c + 0.4) / 0.4;
    r = 0.61 + 0.11 * t + 0.1 * t * t;
  } else if (c < 0.4) {
    final t = c / 0.4;
    r = 0.83 + 0.17 * t;
  } else {
    r = 1.0;
  }

  if (c < 0.0) {
    final t = (c + 0.4) / 0.4;
    g = 0.70 + 0.07 * t + 0.1 * t * t;
  } else if (c < 0.4) {
    final t = c / 0.4;
    g = 0.87 + 0.11 * t;
  } else if (c < 1.6) {
    final t = (c - 0.4) / 1.2;
    g = 0.98 - 0.16 * t;
  } else {
    final t = (c - 1.6) / 0.4;
    g = 0.82 - 0.5 * t * t;
  }

  if (c < 0.4) {
    b = 1.0;
  } else if (c < 1.5) {
    final t = (c - 0.4) / 1.1;
    b = 1.0 - 0.47 * t + 0.1 * t * t;
  } else if (c < 1.94) {
    final t = (c - 1.5) / 0.44;
    b = 0.63 - 0.6 * t * t;
  } else {
    b = 0.03;
  }

  return Color.fromARGB(
    255,
    (r.clamp(0.0, 1.0) * 255).round(),
    (g.clamp(0.0, 1.0) * 255).round(),
    (b.clamp(0.0, 1.0) * 255).round(),
  );
}

String _spectralLetter(double bv) {
  if (bv < -0.27) return 'O';
  if (bv < -0.02) return 'B';
  if (bv < 0.30) return 'A';
  if (bv < 0.58) return 'F';
  if (bv < 0.81) return 'G';
  if (bv < 1.40) return 'K';
  return 'M';
}

/// Well-known named landmark stars placed at authentic `(B–V, M_V)` positions.
const List<_Star> _landmarkStars = <_Star>[
  _Star(
    id: 'HIP 102098',
    name: 'Deneb',
    bv: 0.09,
    absMag: -7.2,
    spectralType: 'A2 Ia',
    group: _StarClass.supergiants,
  ),
  _Star(
    id: 'HIP 24436',
    name: 'Rigel',
    bv: -0.03,
    absMag: -6.7,
    spectralType: 'B8 Ia',
    group: _StarClass.supergiants,
  ),
  _Star(
    id: 'HIP 27989',
    name: 'Betelgeuse',
    bv: 1.85,
    absMag: -5.85,
    spectralType: 'M1 Ia',
    group: _StarClass.supergiants,
  ),
  _Star(
    id: 'HIP 30438',
    name: 'Canopus',
    bv: 0.15,
    absMag: -5.53,
    spectralType: 'A9 II',
    group: _StarClass.supergiants,
  ),
  _Star(
    id: 'HIP 80763',
    name: 'Antares',
    bv: 1.83,
    absMag: -5.28,
    spectralType: 'M1 Ib',
    group: _StarClass.supergiants,
  ),
  _Star(
    id: 'HIP 65474',
    name: 'Spica',
    bv: -0.23,
    absMag: -3.55,
    spectralType: 'B1 III',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 25336',
    name: 'Bellatrix',
    bv: -0.22,
    absMag: -2.72,
    spectralType: 'B2 III',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 7588',
    name: 'Achernar',
    bv: -0.16,
    absMag: -2.77,
    spectralType: 'B6 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 21421',
    name: 'Aldebaran',
    bv: 1.54,
    absMag: -0.64,
    spectralType: 'K5 III',
    group: _StarClass.giants,
  ),
  _Star(
    id: 'HIP 24608',
    name: 'Capella',
    bv: 0.80,
    absMag: -0.48,
    spectralType: 'G8 III',
    group: _StarClass.giants,
  ),
  _Star(
    id: 'HIP 69673',
    name: 'Arcturus',
    bv: 1.23,
    absMag: -0.31,
    spectralType: 'K1 III',
    group: _StarClass.giants,
  ),
  _Star(
    id: 'HIP 49669',
    name: 'Regulus',
    bv: -0.11,
    absMag: -0.52,
    spectralType: 'B8 IV',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 91262',
    name: 'Vega',
    bv: 0,
    absMag: 0.58,
    spectralType: 'A0 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 37826',
    name: 'Pollux',
    bv: 1,
    absMag: 1.08,
    spectralType: 'K0 III',
    group: _StarClass.giants,
  ),
  _Star(
    id: 'HIP 32349',
    name: 'Sirius',
    bv: 0.01,
    absMag: 1.42,
    spectralType: 'A1 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 113368',
    name: 'Fomalhaut',
    bv: 0.09,
    absMag: 1.72,
    spectralType: 'A3 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 97649',
    name: 'Altair',
    bv: 0.22,
    absMag: 2.21,
    spectralType: 'A7 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 37279',
    name: 'Procyon',
    bv: 0.42,
    absMag: 2.66,
    spectralType: 'F5 IV',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'SOL 0',
    name: 'Sun ☉',
    bv: 0.65,
    absMag: 4.83,
    spectralType: 'G2 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 8102',
    name: 'Tau Ceti',
    bv: 0.72,
    absMag: 5.69,
    spectralType: 'G8 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 16537',
    name: 'Epsilon Eridani',
    bv: 0.88,
    absMag: 6.19,
    spectralType: 'K2 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 87937',
    name: "Barnard's Star",
    bv: 1.73,
    absMag: 13.22,
    spectralType: 'M4 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 70890',
    name: 'Proxima Centauri',
    bv: 1.82,
    absMag: 15.60,
    spectralType: 'M5 V',
    group: _StarClass.mainSequence,
  ),
  _Star(
    id: 'HIP 32349B',
    name: 'Sirius B',
    bv: -0.03,
    absMag: 11.18,
    spectralType: 'DA2',
    group: _StarClass.whiteDwarfs,
  ),
  _Star(
    id: 'HIP 19849B',
    name: '40 Eridani B',
    bv: 0.03,
    absMag: 11.01,
    spectralType: 'DA4',
    group: _StarClass.whiteDwarfs,
  ),
  _Star(
    id: 'HIP 37279B',
    name: 'Procyon B',
    bv: 0.48,
    absMag: 13,
    spectralType: 'DQZ',
    group: _StarClass.whiteDwarfs,
  ),
];

/// Deterministic Hipparcos-style stellar catalog (~920 stars across Main
/// Sequence, Red Giant Branch, Supergiants, and White Dwarfs).
final List<_Star> _catalogStars = _generateCatalog();

List<_Star> _generateCatalog() {
  final rng = math.Random(19890808); // Hipparcos launch date seed.

  double gaussian() {
    final u1 = math.max<double>(1e-9, rng.nextDouble());
    final u2 = rng.nextDouble();
    return math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2);
  }

  // Smooth empirical Main Sequence ridge M_V(B–V).
  double mainSequenceMag(double bv) {
    if (bv < 0.0) return 0.9 + 15.0 * bv - 14.0 * bv * bv;
    if (bv < 0.65) return 0.9 + 6.0 * bv;
    if (bv < 1.40) return 4.8 + 4.9 * (bv - 0.65);
    return 8.48 + 10.6 * (bv - 1.40);
  }

  final stars = <_Star>[..._landmarkStars];
  var hipId = 1000;

  // 1. Main Sequence (~640 stars).
  for (var i = 0; i < 640; i++) {
    // Realistic observational mix peaking in A/F/G/K with tail into O/B & M.
    final u = rng.nextDouble();
    final double bv;
    if (u < 0.09) {
      bv = -0.33 + rng.nextDouble() * 0.35;
    } else if (u < 0.42) {
      bv = 0.02 + rng.nextDouble() * 0.56;
    } else if (u < 0.78) {
      bv = 0.58 + rng.nextDouble() * 0.72;
    } else {
      bv = 1.30 + rng.nextDouble() * 0.72;
    }
    final spread = bv < 0.0 ? 0.85 : (bv > 1.4 ? 0.95 : 0.68);
    final absMag = (mainSequenceMag(bv) + gaussian() * spread).clamp(
      -5.5,
      16.4,
    );
    hipId += 137;
    stars.add(
      _Star(
        id: 'HIP $hipId',
        name: null,
        bv: bv.clamp(-0.36, 2.08),
        absMag: absMag,
        spectralType: '${_spectralLetter(bv)}${rng.nextInt(10)} V',
        group: _StarClass.mainSequence,
      ),
    );
  }

  // 2. Red Giant & Horizontal Branch (~175 stars).
  for (var i = 0; i < 175; i++) {
    final bv = (1.18 + gaussian() * 0.24).clamp(0.76, 1.88);
    // Slight upward tilt as cooler giants ascend the RGB/AGB.
    final ridge = 1.35 - 1.55 * (bv - 0.85);
    final absMag = (ridge + gaussian() * 0.85).clamp(-2.8, 3.0);
    hipId += 149;
    stars.add(
      _Star(
        id: 'HIP $hipId',
        name: null,
        bv: bv,
        absMag: absMag,
        spectralType: '${_spectralLetter(bv)}${rng.nextInt(10)} III',
        group: _StarClass.giants,
      ),
    );
  }

  // 3. Supergiants & Bright Giants (~45 stars).
  for (var i = 0; i < 45; i++) {
    final bv = (-0.28 + rng.nextDouble() * 2.22).clamp(-0.32, 2.02);
    final absMag = (-4.2 + gaussian() * 1.35).clamp(-7.2, -1.8);
    hipId += 211;
    stars.add(
      _Star(
        id: 'HIP $hipId',
        name: null,
        bv: bv,
        absMag: absMag,
        spectralType: '${_spectralLetter(bv)}${rng.nextInt(10)} I',
        group: _StarClass.supergiants,
      ),
    );
  }

  // 4. White Dwarfs (~55 stars).
  for (var i = 0; i < 55; i++) {
    final bv = (-0.24 + rng.nextDouble() * 1.24).clamp(-0.28, 1.15);
    final absMag = (10.7 + 3.4 * bv + gaussian() * 0.72).clamp(9.6, 16.0);
    hipId += 193;
    stars.add(
      _Star(
        id: 'WD $hipId',
        name: null,
        bv: bv,
        absMag: absMag,
        spectralType: 'D${bv < 0.2 ? 'A' : 'B'}${rng.nextInt(8) + 1}',
        group: _StarClass.whiteDwarfs,
      ),
    );
  }

  return stars;
}

const List<(String, double)> _spectralBands = <(String, double)>[
  ('O', -0.32),
  ('B', -0.14),
  ('A', 0.14),
  ('F', 0.44),
  ('G', 0.70),
  ('K', 1.10),
  ('M', 1.72),
];

/// Live miniature thumbnail for the Hertzsprung–Russell diagram gallery card.
class const HertzsprungRussellThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HertzsprungRussellThumbnail].
  this;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _HertzsprungRussellThumbnailPainter());
}

class _HertzsprungRussellThumbnailPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0A0F1D),
    );

    const pad = 8.0;
    final w = math.max<double>(16, size.width - pad * 2);
    final h = math.max<double>(16, size.height - pad * 2);
    final x = scaleLinear(domain: [-0.39, 2.19], range: [pad, pad + w]);
    final y = scaleLinear(domain: [-7, 17], range: [pad, pad + h]);

    // One path per color band: 16 B–V bands are indistinguishable from the
    // exact star colors at this dot size.
    final paths = List<Path>.generate(_bands, (_) => Path());
    for (var i = 0; i < _catalogStars.length; i += 2) {
      final s = _catalogStars[i];
      paths[_bandOf(s.bv)].addOval(
        Rect.fromCircle(center: Offset(x(s.bv), y(s.absMag)), radius: 1.25),
      );
    }
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (var b = 0; b < _bands; b++) {
      dotPaint.color = _bandColors[b];
      canvas.drawPath(paths[b], dotPaint);
    }
  }

  static const int _bands = 16;
  static const double _bvMin = -0.4;
  static const double _bvMax = 2;

  static int _bandOf(double bv) =>
      ((bv - _bvMin) / (_bvMax - _bvMin) * _bands).floor().clamp(0, _bands - 1);

  static final List<Color> _bandColors = [
    for (var b = 0; b < _bands; b++)
      _bvToColor(_bvMin + (b + 0.5) * (_bvMax - _bvMin) / _bands)
          .withValues(alpha: 0.85),
  ];

  @override
  bool shouldRepaint(
    covariant _HertzsprungRussellThumbnailPainter oldDelegate,
  ) => false;
}

/// Interactive Hertzsprung–Russell astronomical diagram
/// (`@d3/hertzsprung-russell-diagram`).
class const HertzsprungRussellPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HertzsprungRussellPage].
  this;

  @override
  State<HertzsprungRussellPage> createState() => _HertzsprungRussellPageState();
}

class _HertzsprungRussellPageState() extends State<HertzsprungRussellPage> {
  static const double _marginLeft = 56;
  static const double _marginRight = 64;
  static const double _marginTop = 44;
  static const double _marginBottom = 46;

  _StarClass _filterClass = _StarClass.all;
  bool _showLandmarks = true;
  bool _showRegions = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _tempFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _bvFmt = d3fmt.format('+.2f');
  final d3fmt.NumberFormat _magFmt = d3fmt.format('+.2f');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  String _formatLuminosity(double lum) {
    if (lum >= 1000) return '${_tempFmt(lum)} L☉';
    if (lum >= 10) return '${lum.toStringAsFixed(1)} L☉';
    if (lum >= 0.01) return '${lum.toStringAsFixed(2)} L☉';
    return '${lum.toStringAsExponential(1)} L☉';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final cls in _StarClass.values)
            ChoiceChip(
              label: Text(cls.label),
              selected: _filterClass == cls,
              onSelected: (_) => setState(() {
                _filterClass = cls;
                _hoveredIndex.value = null;
              }),
            ),
          FilterChip(
            label: const Text('Named stars'),
            selected: _showLandmarks,
            onSelected: (v) => setState(() => _showLandmarks = v),
          ),
          FilterChip(
            label: const Text('Region labels'),
            selected: _showRegions,
            onSelected: (v) => setState(() => _showRegions = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer over the starfield to inspect any star '
              '(${_catalogStars.length} stars plotted by B–V color index vs. '
              'Absolute Magnitude M_V).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final star = _catalogStars[idx];
          final temp = _bvToTemperature(star.bv);
          final lum = _magToLuminosity(star.absMag);
          final swatch = _bvToColor(star.bv);

          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.outline.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    star.name != null ? '${star.name} (${star.id})' : star.id,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                'Class ${star.spectralType}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'B–V ${_bvFmt(star.bv)}  ·  M_V ${_magFmt(star.absMag)}  ·  '
                '${_tempFmt(temp)} K  ·  ${_formatLuminosity(lum)}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);

          void hitTest(Offset local) {
            final plotW = math.max<double>(
              40,
              size.width - _marginLeft - _marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - _marginTop - _marginBottom,
            );
            final x = scaleLinear(domain: [-0.39, 2.19], range: [0, plotW]);
            final y = scaleLinear(domain: [-7, 17], range: [0, plotH]);

            final px = local.dx - _marginLeft;
            final py = local.dy - _marginTop;
            if (px < -16 || px > plotW + 16 || py < -16 || py > plotH + 16) {
              _hoveredIndex.value = null;
              return;
            }

            int? bestIdx;
            var bestScore = 26.0 * 26.0;
            for (var i = 0; i < _catalogStars.length; i++) {
              final s = _catalogStars[i];
              if (_filterClass != _StarClass.all && s.group != _filterClass) {
                continue;
              }
              final dx = x(s.bv) - px;
              final dy = y(s.absMag) - py;
              final dSq = dx * dx + dy * dy;
              // Slight preference for famous landmark stars within 14 px.
              final score = s.name != null && dSq < 196 ? dSq * 0.45 : dSq;
              if (score < bestScore) {
                bestScore = score;
                bestIdx = i;
              }
            }
            _hoveredIndex.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _HertzsprungRussellPainter(
                  filterClass: _filterClass,
                  showLandmarks: _showLandmarks,
                  showRegions: _showRegions,
                  hoveredIndex: _hoveredIndex,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_axis_port (Axis.left, Axis.bottom, Axis.right, '
          'paintAxis), and flutter_d3_format_port (format). Star colors use '
          "Mitchell Charity's blackbody B–V color curve and Ballesteros' "
          'effective temperature conversion.',
    );
  }
}

class _HertzsprungRussellPainter({
  required final _StarClass filterClass,
  required final bool showLandmarks,
  required final bool showRegions,
  required final ValueNotifier<int?> hoveredIndex,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const double _marginLeft = 56;
  static const double _marginRight = 64;
  static const double _marginTop = 44;
  static const double _marginBottom = 46;

  static final d3fmt.NumberFormat _bvTickFmt = d3fmt.format('.1f');
  static final d3fmt.NumberFormat _magTickFmt = d3fmt.format('+.0f');

  @override
  void paint(Canvas canvas, Size size) {
    // Deep night-sky gradient background.
    final bgRect = Offset.zero & size;
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF070B16),
            Color(0xFF0D1326),
            Color(0xFF090C15),
          ],
        ).createShader(bgRect),
    );

    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final x = scaleLinear(domain: [-0.39, 2.19], range: [0, plotW]);
    final y = scaleLinear(domain: [-7, 17], range: [0, plotH]);

    const axisLineColor = Color(0xFF64748B);
    const gridColor = Color(0xFF1E293B);
    const axisLabelStyle = TextStyle(
      color: Color(0xFFCBD5E1),
      fontSize: 10.5,
      fontFamily: 'monospace',
    );

    // Left axis: Absolute Magnitude M_V.
    final leftAxis = Axis.left(AxisScale.linear(y))
      ..ticksCount(8)
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => v == 0 ? '0' : _magTickFmt(v));

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: const AxisStyle(
        domainColor: axisLineColor,
        labelStyle: axisLabelStyle,
        gridColor: gridColor,
        gridLength: 0,
      ),
    );

    // Paint subtle horizontal & vertical gridlines inside the plot frame.
    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        showDomain: false,
        showTicks: false,
        showLabels: false,
        gridColor: gridColor.withValues(alpha: 0.75),
        gridLength: plotW,
      ),
    );

    // Bottom axis: B–V color index.
    final bottomAxis = Axis.bottom(AxisScale.linear(x))
      ..ticksCount(8)
      ..tickSizeOuter = 0
      ..tickFormat = _bvTickFmt.call;

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(_marginLeft, _marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: axisLineColor,
        labelStyle: axisLabelStyle,
        gridColor: gridColor.withValues(alpha: 0.75),
        gridLength: plotH,
      ),
    );

    // Right axis: Relative Luminosity L / L☉ at key magnitude anchors.
    const lumMags = <double>[-5.17, -0.17, 4.83, 9.83, 14.83];
    const lumLabels = <String>['10⁴', '10²', '1', '10⁻²', '10⁻⁴'];
    final rightAxis = Axis.right(AxisScale.linear(y))
      ..tickValues = lumMags
      ..tickSizeOuter = 0
      ..tickFormat = ((v) {
        final idx = lumMags.indexOf(v.toDouble());
        return idx >= 0 ? lumLabels[idx] : '';
      });

    paintAxis(
      canvas,
      rightAxis.layout(),
      origin: Offset(_marginLeft + plotW, _marginTop),
      cache: axisCache,
      style: const AxisStyle(
        domainColor: axisLineColor,
        labelStyle: axisLabelStyle,
      ),
    );

    // Top spectral class headers (O B A F G K M) with colored glow markers.
    canvas.drawLine(
      const Offset(_marginLeft, _marginTop),
      Offset(_marginLeft + plotW, _marginTop),
      Paint()
        ..color = axisLineColor
        ..strokeWidth = 1.0,
    );
    for (final (letter, bv) in _spectralBands) {
      final sx = _marginLeft + x(bv);
      final bandColor = _bvToColor(bv);
      canvas.drawLine(
        Offset(sx, _marginTop),
        Offset(sx, _marginTop - 5),
        Paint()
          ..color = bandColor.withValues(alpha: 0.85)
          ..strokeWidth = 1.2,
      );
      final letterTp = TextPainter(
        text: TextSpan(
          text: letter,
          style: TextStyle(
            color: bandColor,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      letterTp.paint(canvas, Offset(sx - letterTp.width / 2, _marginTop - 24));

      final tempK = (_bvToTemperature(bv) / 100).round() * 100;
      final tempTp = TextPainter(
        text: TextSpan(
          text: '${tempK}K',
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 8.5,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tempTp.paint(canvas, Offset(sx - tempTp.width / 2, _marginTop - 37));
    }

    // Axis titles.
    const titleStyle = TextStyle(
      color: Color(0xFFE2E8F0),
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
    final leftTitle = TextPainter(
      text: const TextSpan(text: 'Absolute magnitude (M_V)', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(14, _marginTop + plotH / 2 + leftTitle.width / 2)
      ..rotate(-math.pi / 2);
    leftTitle.paint(canvas, Offset.zero);
    canvas.restore();

    final rightTitle = TextPainter(
      text: const TextSpan(text: 'Luminosity (L / L☉)', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(
        size.width - 14,
        _marginTop + plotH / 2 - rightTitle.width / 2,
      )
      ..rotate(math.pi / 2);
    rightTitle.paint(canvas, Offset.zero);
    canvas.restore();

    final bottomTitle = TextPainter(
      text: const TextSpan(
        text: 'Color index (B–V) · Hotter ←  → Cooler',
        style: titleStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    bottomTitle.paint(
      canvas,
      Offset(
        _marginLeft + (plotW - bottomTitle.width) / 2,
        _marginTop + plotH + 26,
      ),
    );

    // Optional faint astronomical region annotations.
    if (showRegions) {
      void paintRegion(String text, double bv, double mag, double angle) {
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: const Color(0xFF94A3B8).withValues(alpha: 0.48),
              fontSize: 11.5,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas
          ..save()
          ..translate(_marginLeft + x(bv), _marginTop + y(mag))
          ..rotate(angle);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }

      paintRegion('SUPERGIANTS', 0.90, -5.2, 0);
      paintRegion('GIANTS', 1.56, -0.9, -0.14);
      paintRegion('MAIN SEQUENCE', 0.72, 7.6, 0.50);
      paintRegion('WHITE DWARFS', 0.28, 13.8, 0.34);
    }

    // Clip starfield strictly to the plot rectangle.
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH));

    final hovered = hoveredIndex.value;
    final starPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < _catalogStars.length; i++) {
      final s = _catalogStars[i];
      final matchesFilter =
          filterClass == _StarClass.all || s.group == filterClass;
      final sx = _marginLeft + x(s.bv);
      final sy = _marginTop + y(s.absMag);
      final color = _bvToColor(s.bv);
      final isLandmark = s.name != null;

      final alpha = !matchesFilter
          ? 0.08
          : (hovered != null && hovered != i
                ? 0.45
                : (isLandmark ? 1.0 : 0.82));
      final radius = isLandmark && showLandmarks ? 2.8 : 1.7;

      if (isLandmark && showLandmarks && matchesFilter) {
        canvas.drawCircle(
          Offset(sx, sy),
          6,
          Paint()..color = color.withValues(alpha: 0.18),
        );
      }
      starPaint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(sx, sy), radius, starPaint);
    }

    // Labels for famous landmark stars (non-overlapping).
    if (showLandmarks) {
      final placed = <Rect>[];
      for (var i = 0; i < _landmarkStars.length; i++) {
        final s = _landmarkStars[i];
        if (filterClass != _StarClass.all && s.group != filterClass) continue;
        if (hovered == i) continue;
        final sx = _marginLeft + x(s.bv);
        final sy = _marginTop + y(s.absMag);
        final isSun = s.id == 'SOL 0';

        if (isSun) {
          canvas.drawCircle(
            Offset(sx, sy),
            6.5,
            Paint()
              ..color = const Color(0xFFFDE047)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2,
          );
        }

        final tp = TextPainter(
          text: TextSpan(
            text: s.name,
            style: TextStyle(
              color: isSun
                  ? const Color(0xFFFDE047)
                  : const Color(0xFFE2E8F0).withValues(alpha: 0.85),
              fontSize: isSun ? 10.5 : 9.5,
              fontWeight: isSun ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        var lx = sx + 7;
        final ly = sy - tp.height / 2;
        if (lx + tp.width > _marginLeft + plotW - 4) {
          lx = sx - tp.width - 7;
        }
        final rect = Rect.fromLTWH(lx - 2, ly - 1, tp.width + 4, tp.height + 2);
        if (!placed.any(rect.overlaps)) {
          placed.add(rect);
          tp.paint(canvas, Offset(lx, ly));
        }
      }
    }

    canvas.restore();

    // Hovered star reticle and floating astronomy card.
    if (hovered != null) {
      final s = _catalogStars[hovered];
      final sx = _marginLeft + x(s.bv);
      final sy = _marginTop + y(s.absMag);
      final starColor = _bvToColor(s.bv);

      final guidePaint = Paint()
        ..color = starColor.withValues(alpha: 0.35)
        ..strokeWidth = 0.9;
      canvas
        ..drawLine(
          Offset(sx, _marginTop),
          Offset(sx, _marginTop + plotH),
          guidePaint,
        )
        ..drawLine(
          Offset(_marginLeft, sy),
          Offset(_marginLeft + plotW, sy),
          guidePaint,
        )
        ..drawCircle(
          Offset(sx, sy),
          7.5,
          Paint()
            ..color = starColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        )
        ..drawCircle(Offset(sx, sy), 3.4, Paint()..color = Colors.white);

      final tempK = _bvToTemperature(s.bv).round();
      final label = s.name != null
          ? '${s.name} · ${s.spectralType}'
          : '${s.id} · ${s.spectralType}';
      final detail =
          'B–V ${s.bv.toStringAsFixed(2)} · '
          'M_V ${s.absMag.toStringAsFixed(2)} · $tempK K';

      final tp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label\n',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text: detail,
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 9.8,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      var lx = sx + 14;
      var ly = sy - tp.height / 2;
      if (lx + tp.width + 16 > size.width - 8) {
        lx = sx - tp.width - 18;
      }
      ly = ly.clamp(10.0, size.height - tp.height - 10.0);

      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx - 8, ly - 6, tp.width + 16, tp.height + 12),
        const Radius.circular(8),
      );
      canvas
        ..drawRRect(bg, Paint()..color = const Color(0xE60F172A))
        ..drawRRect(
          bg,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = starColor.withValues(alpha: 0.7)
            ..strokeWidth = 1.1,
        );
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _HertzsprungRussellPainter oldDelegate) =>
      filterClass != oldDelegate.filterClass ||
      showLandmarks != oldDelegate.showLandmarks ||
      showRegions != oldDelegate.showRegions;
}
