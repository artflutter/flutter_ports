// Original code, not ported from D3: Volcano contours (@d3/volcano-contours/2).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_contour_port/flutter_d3_contour_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const int _gridW = 64;
const int _gridH = 44;

/// Synthetic Maungawhau-inspired dual-crater volcano elevation grid.
final Float64List _volcanoValues = () {
  final values = Float64List(_gridW * _gridH);
  for (var j = 0; j < _gridH; j++) {
    final ny = j / (_gridH - 1);
    for (var i = 0; i < _gridW; i++) {
      final nx = i / (_gridW - 1);
      final d1 =
          math.pow((nx - 0.44) / 0.25, 2) + math.pow((ny - 0.48) / 0.3, 2);
      final d2 =
          math.pow((nx - 0.68) / 0.2, 2) + math.pow((ny - 0.56) / 0.24, 2);
      final crater =
          math.pow((nx - 0.43) / 0.085, 2) + math.pow((ny - 0.47) / 0.1, 2);
      final ridge =
          math.pow((nx - 0.26) / 0.2, 2) + math.pow((ny - 0.62) / 0.18, 2);
      final elev =
          94 +
          96 * math.exp(-d1) +
          54 * math.exp(-d2) +
          28 * math.exp(-ridge) -
          36 * math.exp(-crater) +
          4.5 * math.sin(nx * 14) * math.cos(ny * 11);
      values[j * _gridW + i] = elev;
    }
  }
  return values;
}();

enum _ContourPalette(final String label) {
  turbo('Turbo'),
  magma('Magma'),
  viridis('Viridis'),
  inferno('Inferno'),
}

Color Function(double) _paletteInterpolator(_ContourPalette p) => switch (p) {
  _ContourPalette.turbo => interpolateTurbo.toUiColorInterpolator(),
  _ContourPalette.magma => interpolateMagma.toUiColorInterpolator(),
  _ContourPalette.viridis => interpolateViridis.toUiColorInterpolator(),
  _ContourPalette.inferno => interpolateInferno.toUiColorInterpolator(),
};

ui.Path _contourToPath(
  ContourMultiPolygon contour,
  double sx,
  double sy,
  double ox,
  double oy,
) {
  final path = ui.Path()..fillType = ui.PathFillType.evenOdd;
  for (final polygon in contour.coordinates) {
    for (final ring in polygon) {
      if (ring.isEmpty) continue;
      path.moveTo(ox + ring[0].$1 * sx, oy + ring[0].$2 * sy);
      for (var i = 1; i < ring.length; i++) {
        path.lineTo(ox + ring[i].$1 * sx, oy + ring[i].$2 * sy);
      }
      path.close();
    }
  }
  return path;
}

/// Live miniature thumbnail for the Volcano contours gallery card.
class const VolcanoContoursThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VolcanoContoursThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _VolcanoThumbPainter());
  }
}

class _VolcanoThumbPainter() extends CustomPainter {
  static final List<ContourMultiPolygon> _levels = contours(
    size: (_gridW, _gridH),
    thresholdsCount: 14,
  )(_volcanoValues);
  static final Color Function(double) _interp = interpolateTurbo
      .toUiColorInterpolator();
  static final List<Color> _colors = () {
    final minV = _levels.first.value;
    final span = math.max<double>(1e-6, _levels.last.value - minV);
    return [
      for (final c in _levels)
        _interp(((c.value - minV) / span).clamp(0.0, 1.0)),
    ];
  }();
  static Size? _pathSize;
  static List<ui.Path> _paths = const [];

  @override
  void paint(Canvas canvas, Size size) {
    if (_pathSize != size) {
      final sx = size.width / _gridW;
      final sy = size.height / _gridH;
      _paths = [for (final c in _levels) _contourToPath(c, sx, sy, 0, 0)];
      _pathSize = size;
    }
    final fillPaint = Paint()..style = PaintingStyle.fill;

    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      );
    // The thin dark separators between levels are invisible at card size.
    for (var i = 0; i < _paths.length; i++) {
      fillPaint.color = _colors[i];
      canvas.drawPath(_paths[i], fillPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VolcanoThumbPainter oldDelegate) => false;
}

/// Interactive Volcano contours visualization (`@d3/volcano-contours/2`).
class const VolcanoContoursPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VolcanoContoursPage].
  this;

  @override
  State<VolcanoContoursPage> createState() => _VolcanoContoursPageState();
}

class _VolcanoContoursPageState() extends State<VolcanoContoursPage> {
  int _thresholds = 18;
  _ContourPalette _palette = _ContourPalette.turbo;
  bool _smooth = true;
  late List<ContourMultiPolygon> _computed = _computeContours();

  List<ContourMultiPolygon> _computeContours() => contours(
    size: (_gridW, _gridH),
    smooth: _smooth,
    thresholdsCount: _thresholds,
  )(_volcanoValues);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final computed = _computed;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final p in _ContourPalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Levels',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 130,
                child: Slider(
                  value: _thresholds.toDouble(),
                  min: 6,
                  max: 28,
                  divisions: 22,
                  onChanged: (v) => setState(() {
                    _thresholds = v.round();
                    _computed = _computeContours();
                  }),
                ),
              ),
              Text(
                '${computed.length}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Smooth'),
            selected: _smooth,
            onSelected: (v) => setState(() {
              _smooth = v;
              _computed = _computeContours();
            }),
          ),
        ],
      ),
      readout: Text(
        'Grid: $_gridW × $_gridH elevation samples · '
        '${computed.length} marching-squares contour polygons '
        '(${computed.first.value.round()}m – ${computed.last.value.round()}m)',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chart: CustomPaint(
        painter: _VolcanoChartPainter(
          levels: computed,
          palette: _palette,
          colorScheme: scheme,
        ),
      ),
      notes:
          'Built with flutter_d3_contour_port (contours marching squares) and '
          'flutter_d3_scale_chromatic_port (interpolateTurbo, '
          'interpolateMagma, interpolateViridis, interpolateInferno).',
    );
  }
}

class _VolcanoChartPainter({
  required final List<ContourMultiPolygon> levels,
  required final _ContourPalette palette,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 20.0;
    final availW = math.max<double>(40, size.width - pad * 2);
    final availH = math.max<double>(40, size.height - pad * 2);
    final scale = math.min(availW / _gridW, availH / _gridH);
    final mapW = _gridW * scale;
    final mapH = _gridH * scale;
    final ox = (size.width - mapW) / 2;
    final oy = (size.height - mapH) / 2;

    final interp = _paletteInterpolator(palette);
    final minV = levels.first.value;
    final maxV = levels.last.value;
    final span = math.max<double>(1e-6, maxV - minV);

    final rect = Rect.fromLTWH(ox, oy, mapW, mapH);
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)))
      ..drawRect(rect, Paint()..color = interp(0));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = Colors.black.withValues(alpha: 0.26);

    // The level lines do not cross, so one stroke over all fills draws the
    // same lines as one stroke after each fill.
    final strokePath = ui.Path();
    for (final c in levels) {
      final t = ((c.value - minV) / span).clamp(0.0, 1.0);
      final path = _contourToPath(c, scale, scale, ox, oy);
      fillPaint.color = interp(t);
      canvas.drawPath(path, fillPaint);
      strokePath.addPath(path, Offset.zero);
    }
    canvas
      ..drawPath(strokePath, strokePaint)
      ..restore()
      ..drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = colorScheme.outlineVariant,
      );
  }

  @override
  bool shouldRepaint(covariant _VolcanoChartPainter oldDelegate) =>
      levels != oldDelegate.levels ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme;
}
