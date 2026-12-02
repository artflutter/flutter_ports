// Original code, not ported from D3: Watercolor Wash (@veltman/watercolor).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_color_port/flutter_d3_color_port.dart' as d3c;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:material_ui/material_ui.dart';

enum _WatercolorPalette(final String label, final List<Color> pigments) {
  mediterranean('Mediterranean', [
    Color(0xFF1D6F9A),
    Color(0xFF3E9BB8),
    Color(0xFFE08E45),
    Color(0xFFC8553D),
    Color(0xFF63A69F),
  ]),
  sunset('Sunset', [
    Color(0xFFE05A47),
    Color(0xFFF2A541),
    Color(0xFFC94277),
    Color(0xFF6F3B8E),
    Color(0xFFF6C667),
  ]),
  botanical('Botanical', [
    Color(0xFF2D6A4F),
    Color(0xFF52B788),
    Color(0xFF8FB996),
    Color(0xFFD98A8C),
    Color(0xFF748E54),
  ]),
  indigo('Indigo', [
    Color(0xFF1B2A4A),
    Color(0xFF324A7D),
    Color(0xFF537A9C),
    Color(0xFF8AA8C7),
    Color(0xFF425B76),
  ]),
}

final class _WashLayer(final List<Offset> vertices, final Color color);

final class _PaperGrain(
  final double nx,
  final double ny,
  final double radius,
  final double alpha,
);

/// Recursively subdivides polygon edges by displacing each midpoint along its
/// perpendicular normal using a Gaussian offset proportional to edge length.
List<Offset> _deformPolygon(
  List<Offset> poly,
  int depth,
  double variance,
  double Function() normal,
) {
  var current = poly;
  for (var level = 0; level < depth; level++) {
    final n = current.length;
    final next = <Offset>[];
    final scale = variance / math.pow(1.22, level);
    for (var i = 0; i < n; i++) {
      final a = current[i];
      final b = current[(i + 1) % n];
      next.add(a);
      final dx = b.dx - a.dx;
      final dy = b.dy - a.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      if (len > 1e-6) {
        final mx = (a.dx + b.dx) * 0.5;
        final my = (a.dy + b.dy) * 0.5;
        final disp = normal() * len * scale;
        // Normal vector (-dy / len, dx / len).
        next.add(Offset(mx - dy / len * disp, my + dx / len * disp));
      }
    }
    current = next;
  }
  return current;
}

List<Offset> _regularIrregularPolygon(
  Offset center,
  double rx,
  double ry,
  int sides,
  double Function() rng,
) {
  final angleOffset = rng() * math.pi * 2;
  return [
    for (var i = 0; i < sides; i++)
      () {
        final a = angleOffset + (i / sides) * math.pi * 2;
        final jitter = 0.78 + rng() * 0.44;
        return Offset(
          center.dx + math.cos(a) * rx * jitter,
          center.dy + math.sin(a) * ry * jitter,
        );
      }(),
  ];
}

Color _jitterPigment(Color base, double Function() rng) {
  final hsl = d3c.hslConvert(base.toD3Rgb());
  final h = hsl.h.isNaN ? 0.0 : hsl.h + (rng() - 0.5) * 18;
  final s = (hsl.s + (rng() - 0.5) * 0.14).clamp(0.08, 0.95);
  final l = (hsl.l + (rng() - 0.5) * 0.12).clamp(0.14, 0.86);
  return d3c.Hsl(h, s, l).toUiColor();
}

List<_WashLayer> _generateWatercolorScene(
  _WatercolorPalette palette,
  int washLayers,
  int seed, {
  int blobCount = 5,
  int baseDepth = 3,
  int layerDepth = 2,
}) {
  final rng = randomLcg((seed * 0.6180339887 + 0.137) % 1.0);
  final normal = randomNormal.source(rng)(0, 0.42);
  final layers = <_WashLayer>[];

  // Arrange harmonious overlapping organic blots in normalized [0, 1]^2 space.
  final blobs = <(List<Offset>, Color)>[];
  for (var b = 0; b < blobCount; b++) {
    final angle = (b / blobCount) * math.pi * 2 + rng() * 0.8;
    final radial = b == 0 ? 0.06 : 0.14 + rng() * 0.17;
    final cx = (0.5 + math.cos(angle) * radial).clamp(0.24, 0.76);
    final cy = (0.5 + math.sin(angle) * radial * 0.82).clamp(0.26, 0.74);
    final rx = 0.19 + rng() * 0.14;
    final ry = 0.16 + rng() * 0.13;
    final sides = 6 + (rng() * 3).floor();
    final seedPoly = _regularIrregularPolygon(
      Offset(cx, cy),
      rx,
      ry,
      sides,
      rng,
    );
    final baseShape = _deformPolygon(seedPoly, baseDepth, 0.48, normal);
    final pigment = palette.pigments[b % palette.pigments.length];
    blobs.add((baseShape, pigment));
  }

  // Interleave translucent glaze passes across blobs so colors bleed naturally.
  final baseAlpha = (1.05 / math.sqrt(washLayers + 4)).clamp(0.035, 0.11);
  for (var pass = 0; pass < washLayers; pass++) {
    for (var b = 0; b < blobs.length; b++) {
      final (basePoly, pigment) = blobs[b];
      final deformed = _deformPolygon(basePoly, layerDepth, 0.36, normal);
      final jittered = _jitterPigment(pigment, rng);
      final alpha = (baseAlpha * (0.72 + rng() * 0.55)).clamp(0.025, 0.14);
      layers.add(_WashLayer(deformed, jittered.withValues(alpha: alpha)));
    }
  }

  return layers;
}

List<_PaperGrain> _generatePaperGrain(int count) {
  final rng = randomLcg(0.918273);
  return [
    for (var i = 0; i < count; i++)
      _PaperGrain(rng(), rng(), 0.5 + rng() * 1.4, 0.02 + rng() * 0.035),
  ];
}

final List<_PaperGrain> _paperGrain = _generatePaperGrain(380);

final List<_WashLayer> _thumbWatercolor = _generateWatercolorScene(
  _WatercolorPalette.mediterranean,
  12,
  3,
  blobCount: 4,
  baseDepth: 2,
);

/// Static miniature thumbnail for the Watercolor Wash gallery card.
class const WatercolorThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WatercolorThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WatercolorPainter(
        layers: _thumbWatercolor,
        colorScheme: Theme.of(context).colorScheme,
        compact: true,
      ),
    );
  }
}

/// Interactive generative organic watercolor wash painting
/// (`@veltman/watercolor`).
class const WatercolorPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WatercolorPage].
  this;

  @override
  State<WatercolorPage> createState() => _WatercolorPageState();
}

class _WatercolorPageState() extends State<WatercolorPage> {
  _WatercolorPalette _palette = _WatercolorPalette.mediterranean;
  int _washLayers = 20;
  int _seed = 1;

  late List<_WashLayer> _layers = _generateWatercolorScene(
    _palette,
    _washLayers,
    _seed,
  );

  void _rebuild({_WatercolorPalette? palette, int? washLayers, int? seed}) {
    final nextPalette = palette ?? _palette;
    final nextLayers = washLayers ?? _washLayers;
    final nextSeed = seed ?? _seed;
    setState(() {
      _palette = nextPalette;
      _washLayers = nextLayers;
      _seed = nextSeed;
      _layers = _generateWatercolorScene(nextPalette, nextLayers, nextSeed);
    });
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
          for (final pal in _WatercolorPalette.values)
            ChoiceChip(
              label: Text(pal.label),
              selected: _palette == pal,
              onSelected: (_) => _rebuild(palette: pal),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Layers',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 136,
                child: Slider(
                  value: _washLayers.toDouble(),
                  min: 8,
                  max: 36,
                  divisions: 14,
                  onChanged: (v) => _rebuild(washLayers: v.round()),
                ),
              ),
              Text(
                '$_washLayers',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          FilledButton.tonalIcon(
            onPressed: () => _rebuild(seed: _seed + 1),
            icon: const Icon(Icons.auto_fix_high, size: 17),
            label: const Text('New Seed'),
          ),
        ],
      ),
      readout: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${_palette.label} · $_washLayers glaze passes/blot · '
            '${_layers.length} polygons · Seed #$_seed',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          ),
          for (final swatch in _palette.pigments)
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: swatch,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant, width: 0.8),
              ),
            ),
        ],
      ),
      chart: CustomPaint(
        painter: _WatercolorPainter(
          layers: _layers,
          colorScheme: scheme,
          compact: false,
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        ),
      ),
      notes:
          'Recursive midpoint-displaced polygon edge deformation layered '
          'with translucent watercolor washes and procedural paper grain. '
          'Built with flutter_d3_random_port (randomLcg, randomNormal) and '
          'flutter_d3_color_port (hsl pigment jitter).',
    );
  }
}

/// The closed wash paths and the paper grain of one scene at one size.
final class _WatercolorGeometry(
  final List<Path> washes,
  final Map<int, Path> grainByAlpha,
);

final Map<(List<_WashLayer>, Size), _WatercolorGeometry>
_watercolorGeometryCache = {};

/// Grain alphas are grouped in steps of 1 / [_grainAlphaSteps] (invisible on
/// 2 to 5 % alpha dots), so each group is one path.
const double _grainAlphaSteps = 200;

_WatercolorGeometry _watercolorGeometry(List<_WashLayer> layers, Size size) {
  final key = (layers, size);
  final cached = _watercolorGeometryCache.remove(key);
  if (cached != null) return _watercolorGeometryCache[key] = cached;

  final washes = <Path>[];
  for (final layer in layers) {
    final verts = layer.vertices;
    final path = Path();
    if (verts.length >= 3) {
      path.moveTo(verts.first.dx * size.width, verts.first.dy * size.height);
      for (var i = 1; i < verts.length; i++) {
        path.lineTo(verts[i].dx * size.width, verts[i].dy * size.height);
      }
      path.close();
    }
    washes.add(path);
  }

  final grainByAlpha = <int, Path>{};
  for (final g in _paperGrain) {
    final step = (g.alpha * _grainAlphaSteps).round();
    (grainByAlpha[step] ??= Path()).addOval(
      Rect.fromCircle(
        center: Offset(g.nx * size.width, g.ny * size.height),
        radius: g.radius,
      ),
    );
  }

  if (_watercolorGeometryCache.length >= 8) {
    _watercolorGeometryCache.remove(_watercolorGeometryCache.keys.first);
  }
  return _watercolorGeometryCache[key] = _WatercolorGeometry(
    washes,
    grainByAlpha,
  );
}

class _WatercolorPainter({
  required final List<_WashLayer> layers,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the page edge strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final isDark = colorScheme.brightness == Brightness.dark;
    // Archival warm paper tone in light mode; muted slate cotton in dark mode.
    final paperColor = isDark
        ? Color.lerp(
            colorScheme.surfaceContainerLowest,
            const Color(0xFF1F2229),
            0.5,
          )!
        : Color.lerp(
            colorScheme.surfaceContainerLowest,
            const Color(0xFFFAF6EE),
            0.72,
          )!;

    canvas.drawRect(Offset.zero & size, Paint()..color = paperColor);

    final geometry = _watercolorGeometry(layers, size);

    // Over the opaque paper, multiply with a translucent pigment (c, a) equals
    // modulate with the opaque color 1 - a + c * a: a fixed-function blend,
    // so the GPU reads no destination copy per glaze.
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true
      ..blendMode = isDark ? BlendMode.screen : BlendMode.modulate;

    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old 1 logical px stroke. Only the page draws the edges.
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..isAntiAlias = true;

    for (var l = 0; l < layers.length; l++) {
      final layer = layers[l];
      if (layer.vertices.length < 3) continue;
      final path = geometry.washes[l];
      final c = layer.color;
      fillPaint.color = isDark
          ? c.withValues(alpha: c.a * 0.75)
          : Color.from(
              alpha: 1,
              red: 1 - c.a * (1 - c.r),
              green: 1 - c.a * (1 - c.g),
              blue: 1 - c.a * (1 - c.b),
            );
      canvas.drawPath(path, fillPaint);

      // Subtle wet pigment pooling along outer edge on selected passes.
      if (!compact && c.a > 0.055) {
        edgePaint.color = c.withValues(
          alpha: (c.a * 0.35 * devicePixelRatio).clamp(0.0, 1.0),
        );
        canvas.drawPath(path, edgePaint);
      }
    }

    // Subtle paper fiber grain overlay.
    if (!compact) {
      final grainBase = isDark ? Colors.white : const Color(0xFF5A4B3C);
      final grainPaint = Paint()..style = PaintingStyle.fill;
      for (final MapEntry(key: step, value: grain)
          in geometry.grainByAlpha.entries) {
        grainPaint.color = grainBase.withValues(alpha: step / _grainAlphaSteps);
        canvas.drawPath(grain, grainPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WatercolorPainter oldDelegate) =>
      layers != oldDelegate.layers ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
