// Original code, not ported from D3: Scatterplot with shapes (@d3/scatterplot-with-shapes).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _Species(final String label, final SymbolType symbolType) {
  setosa('Iris setosa', symbolCircle),
  versicolor('Iris versicolor', symbolCross),
  virginica('Iris virginica', symbolDiamond),
  sibirica('Iris sibirica', symbolSquare),
  kaempferi('Iris kaempferi', symbolTriangle),
}

final class const _Specimen({
  required final _Species species,
  required final double sepalLength,
  required final double sepalWidth,
});

/// Botanical iris sepal measurements across five species encoded by both
/// `schemeCategory10` color and distinct `d3-shape` symbol types.
const List<_Specimen> _specimens = [
  // Iris setosa
  _Specimen(species: _Species.setosa, sepalLength: 5.1, sepalWidth: 3.5),
  _Specimen(species: _Species.setosa, sepalLength: 4.9, sepalWidth: 3),
  _Specimen(species: _Species.setosa, sepalLength: 4.7, sepalWidth: 3.2),
  _Specimen(species: _Species.setosa, sepalLength: 4.6, sepalWidth: 3.1),
  _Specimen(species: _Species.setosa, sepalLength: 5, sepalWidth: 3.6),
  _Specimen(species: _Species.setosa, sepalLength: 5.4, sepalWidth: 3.9),
  _Specimen(species: _Species.setosa, sepalLength: 4.6, sepalWidth: 3.4),
  _Specimen(species: _Species.setosa, sepalLength: 5, sepalWidth: 3.4),
  _Specimen(species: _Species.setosa, sepalLength: 4.4, sepalWidth: 2.9),
  _Specimen(species: _Species.setosa, sepalLength: 5.4, sepalWidth: 3.7),
  _Specimen(species: _Species.setosa, sepalLength: 4.8, sepalWidth: 3.4),
  _Specimen(species: _Species.setosa, sepalLength: 5.8, sepalWidth: 4),
  _Specimen(species: _Species.setosa, sepalLength: 5.7, sepalWidth: 4.4),
  _Specimen(species: _Species.setosa, sepalLength: 5.2, sepalWidth: 3.5),
  // Iris versicolor
  _Specimen(species: _Species.versicolor, sepalLength: 7, sepalWidth: 3.2),
  _Specimen(species: _Species.versicolor, sepalLength: 6.4, sepalWidth: 3.2),
  _Specimen(species: _Species.versicolor, sepalLength: 6.9, sepalWidth: 3.1),
  _Specimen(species: _Species.versicolor, sepalLength: 5.5, sepalWidth: 2.3),
  _Specimen(species: _Species.versicolor, sepalLength: 6.5, sepalWidth: 2.8),
  _Specimen(species: _Species.versicolor, sepalLength: 5.7, sepalWidth: 2.8),
  _Specimen(species: _Species.versicolor, sepalLength: 6.3, sepalWidth: 3.3),
  _Specimen(species: _Species.versicolor, sepalLength: 4.9, sepalWidth: 2.4),
  _Specimen(species: _Species.versicolor, sepalLength: 6.6, sepalWidth: 2.9),
  _Specimen(species: _Species.versicolor, sepalLength: 5.2, sepalWidth: 2.7),
  _Specimen(species: _Species.versicolor, sepalLength: 5.9, sepalWidth: 3),
  _Specimen(species: _Species.versicolor, sepalLength: 6, sepalWidth: 2.2),
  _Specimen(species: _Species.versicolor, sepalLength: 6.1, sepalWidth: 2.9),
  _Specimen(species: _Species.versicolor, sepalLength: 5.6, sepalWidth: 2.9),
  // Iris virginica
  _Specimen(species: _Species.virginica, sepalLength: 6.3, sepalWidth: 3.3),
  _Specimen(species: _Species.virginica, sepalLength: 5.8, sepalWidth: 2.7),
  _Specimen(species: _Species.virginica, sepalLength: 7.1, sepalWidth: 3),
  _Specimen(species: _Species.virginica, sepalLength: 6.3, sepalWidth: 2.9),
  _Specimen(species: _Species.virginica, sepalLength: 6.5, sepalWidth: 3),
  _Specimen(species: _Species.virginica, sepalLength: 7.6, sepalWidth: 3),
  _Specimen(species: _Species.virginica, sepalLength: 7.3, sepalWidth: 2.9),
  _Specimen(species: _Species.virginica, sepalLength: 6.7, sepalWidth: 2.5),
  _Specimen(species: _Species.virginica, sepalLength: 7.2, sepalWidth: 3.6),
  _Specimen(species: _Species.virginica, sepalLength: 6.5, sepalWidth: 3.2),
  _Specimen(species: _Species.virginica, sepalLength: 6.8, sepalWidth: 3),
  _Specimen(species: _Species.virginica, sepalLength: 7.7, sepalWidth: 3.8),
  _Specimen(species: _Species.virginica, sepalLength: 7.7, sepalWidth: 2.6),
  _Specimen(species: _Species.virginica, sepalLength: 6.9, sepalWidth: 3.2),
  // Iris sibirica
  _Specimen(species: _Species.sibirica, sepalLength: 5.6, sepalWidth: 3.7),
  _Specimen(species: _Species.sibirica, sepalLength: 5.9, sepalWidth: 3.9),
  _Specimen(species: _Species.sibirica, sepalLength: 6.1, sepalWidth: 3.6),
  _Specimen(species: _Species.sibirica, sepalLength: 6.2, sepalWidth: 4.1),
  _Specimen(species: _Species.sibirica, sepalLength: 5.8, sepalWidth: 3.5),
  _Specimen(species: _Species.sibirica, sepalLength: 6.4, sepalWidth: 3.8),
  _Specimen(species: _Species.sibirica, sepalLength: 6, sepalWidth: 3.8),
  _Specimen(species: _Species.sibirica, sepalLength: 6.5, sepalWidth: 4),
  _Specimen(species: _Species.sibirica, sepalLength: 5.7, sepalWidth: 3.4),
  _Specimen(species: _Species.sibirica, sepalLength: 6.3, sepalWidth: 4.2),
  _Specimen(species: _Species.sibirica, sepalLength: 5.5, sepalWidth: 3.8),
  _Specimen(species: _Species.sibirica, sepalLength: 6.6, sepalWidth: 3.7),
  // Iris kaempferi
  _Specimen(species: _Species.kaempferi, sepalLength: 7.1, sepalWidth: 2.3),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.4, sepalWidth: 2.5),
  _Specimen(species: _Species.kaempferi, sepalLength: 6.8, sepalWidth: 2.1),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.5, sepalWidth: 2.2),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.8, sepalWidth: 2.4),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.2, sepalWidth: 2.1),
  _Specimen(species: _Species.kaempferi, sepalLength: 6.9, sepalWidth: 2.3),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.6, sepalWidth: 2.6),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.3, sepalWidth: 2),
  _Specimen(species: _Species.kaempferi, sepalLength: 7.9, sepalWidth: 2.5),
  _Specimen(species: _Species.kaempferi, sepalLength: 6.6, sepalWidth: 2.2),
  _Specimen(species: _Species.kaempferi, sepalLength: 7, sepalWidth: 2.4),
];

final List<Color> _speciesPalette = schemeCategory10.toUiColors();

Color _speciesColor(_Species species) =>
    _speciesPalette[species.index % _speciesPalette.length];

Path _buildSymbolPath(SymbolType type, double area) =>
    symbol<void>(type, area).toUiPath();

/// Live miniature thumbnail for the Scatterplot with shapes gallery card.
class const ScatterplotWithShapesThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [ScatterplotWithShapesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ScatterplotWithShapesThumbnailPainter(
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _ScatterplotWithShapesThumbnailPainter({required final Color axisColor})
    extends CustomPainter {
  static final Map<_Species, Path> _paths = {
    for (final s in _Species.values) s: _buildSymbolPath(s.symbolType, 22),
  };

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleLinear(domain: [4.2, 8.1], range: [pad, pad + w]);
    final y = scaleLinear(domain: [1.8, 4.6], range: [pad + h, pad]);

    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1;
    canvas
      ..drawLine(const Offset(pad, pad), Offset(pad, pad + h), axisPaint)
      ..drawLine(Offset(pad, pad + h), Offset(pad + w, pad + h), axisPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // One stroked path per species.
    final merged = {for (final s in _Species.values) s: Path()};
    for (final d in _specimens) {
      merged[d.species]!.addPath(
        _paths[d.species]!,
        Offset(x(d.sepalLength), y(d.sepalWidth)),
      );
    }
    for (final MapEntry(key: species, value: path) in merged.entries) {
      strokePaint.color = _speciesColor(species);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(
    covariant _ScatterplotWithShapesThumbnailPainter oldDelegate,
  ) => axisColor != oldDelegate.axisColor;
}

class _SymbolBadgePainter({
  required final SymbolType symbolType,
  required final Color color,
  required final bool filled,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildSymbolPath(symbolType, 44);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);
    if (filled) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.fill
          ..color = color.withValues(alpha: 0.78),
      );
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = 1.5,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _SymbolBadgePainter oldDelegate) =>
      symbolType != oldDelegate.symbolType ||
      color != oldDelegate.color ||
      filled != oldDelegate.filled;
}

/// Interactive Scatterplot with shapes visualization
/// (`@d3/scatterplot-with-shapes`).
class const ScatterplotWithShapesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ScatterplotWithShapesPage].
  this;

  @override
  State<ScatterplotWithShapesPage> createState() =>
      _ScatterplotWithShapesPageState();
}

class _ScatterplotWithShapesPageState()
    extends State<ScatterplotWithShapesPage> {
  static const double _marginLeft = 56;
  static const double _marginRight = 28;
  static const double _marginTop = 28;
  static const double _marginBottom = 46;

  final Set<_Species> _activeSpecies = Set<_Species>.of(_Species.values);
  bool _filledSymbols = false;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _cmFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  void _toggleSpecies(_Species species, bool selected) {
    setState(() {
      if (selected) {
        _activeSpecies.add(species);
      } else if (_activeSpecies.length > 1) {
        _activeSpecies.remove(species);
      }
      _hoveredIndex.value = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final species in _Species.values)
            FilterChip(
              avatar: SizedBox(
                width: 14,
                height: 14,
                child: CustomPaint(
                  painter: _SymbolBadgePainter(
                    symbolType: species.symbolType,
                    color: _speciesColor(species),
                    filled: _filledSymbols,
                  ),
                ),
              ),
              label: Text(species.label),
              selected: _activeSpecies.contains(species),
              onSelected: (v) => _toggleSpecies(species, v),
            ),
          FilterChip(
            label: const Text('Filled shapes'),
            selected: _filledSymbols,
            onSelected: (v) => setState(() => _filledSymbols = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            final visibleCount = _specimens
                .where((d) => _activeSpecies.contains(d.species))
                .length;
            return Text(
              'Hover or tap any symbol to inspect sepal measurements '
              '($visibleCount of ${_specimens.length} specimens shown across '
              '${_activeSpecies.length} species).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final d = _specimens[idx];
          final color = _speciesColor(d.species);
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CustomPaint(
                      painter: _SymbolBadgePainter(
                        symbolType: d.species.symbolType,
                        color: color,
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    d.species.label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                'Sepal length ${_cmFmt(d.sepalLength)} cm',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Sepal width ${_cmFmt(d.sepalWidth)} cm',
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

          void findNearest(Offset local) {
            final plotW = math.max<double>(
              40,
              size.width - _marginLeft - _marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - _marginTop - _marginBottom,
            );
            final x = scaleLinear(domain: [4.2, 8.1], range: [0, plotW])
              ..nice();
            final y = scaleLinear(domain: [1.8, 4.6], range: [plotH, 0])
              ..nice();

            final px = local.dx - _marginLeft;
            final py = local.dy - _marginTop;
            if (px < -16 || px > plotW + 16 || py < -16 || py > plotH + 16) {
              _hoveredIndex.value = null;
              return;
            }

            int? bestIdx;
            var bestDistSq = 40.0 * 40.0;
            for (var i = 0; i < _specimens.length; i++) {
              final d = _specimens[i];
              if (!_activeSpecies.contains(d.species)) continue;
              final dx = x(d.sepalLength) - px;
              final dy = y(d.sepalWidth) - py;
              final dSq = dx * dx + dy * dy;
              if (dSq < bestDistSq) {
                bestDistSq = dSq;
                bestIdx = i;
              }
            }
            _hoveredIndex.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => findNearest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => findNearest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _ScatterplotWithShapesPainter(
                  activeSpecies: Set<_Species>.of(_activeSpecies),
                  filledSymbols: _filledSymbols,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (symbol, symbolCircle, '
          'symbolCross, symbolDiamond, symbolSquare, symbolTriangle, '
          'toUiPath), flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_scale_chromatic_port (schemeCategory10), and '
          'flutter_d3_axis_port.',
    );
  }
}

class _ScatterplotWithShapesPainter({
  required final Set<_Species> activeSpecies,
  required final bool filledSymbols,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const double _marginLeft = 56;
  static const double _marginRight = 28;
  static const double _marginTop = 28;
  static const double _marginBottom = 46;

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('.1f');
  static final Map<_Species, Path> _basePaths = {
    for (final s in _Species.values) s: _buildSymbolPath(s.symbolType, 68),
  };
  static final Map<_Species, Path> _hoverPaths = {
    for (final s in _Species.values) s: _buildSymbolPath(s.symbolType, 160),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final x = scaleLinear(domain: [4.2, 8.1], range: [0, plotW])..nice();
    final y = scaleLinear(domain: [1.8, 4.6], range: [plotH, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.bottom(AxisScale.linear(x))
      ..ticksCount(8)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;
    final leftAxis = Axis.left(AxisScale.linear(y))
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotW,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(_marginLeft, _marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );

    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
    );
    TextPainter(
        text: TextSpan(text: '↑ Sepal width (cm)', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(_marginLeft - 24, 6));

    final xTitle = TextPainter(
      text: TextSpan(text: 'Sepal length (cm) →', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - xTitle.width, _marginTop + plotH + 26),
    );

    final hovered = hoveredIndex.value;
    if (hovered != null) {
      final d = _specimens[hovered];
      final cx = _marginLeft + x(d.sepalLength);
      final cy = _marginTop + y(d.sepalWidth);
      final guidePaint = Paint()
        ..color = _speciesColor(d.species).withValues(alpha: 0.45)
        ..strokeWidth = 1.0;
      canvas
        ..drawLine(
          Offset(cx, _marginTop),
          Offset(cx, _marginTop + plotH),
          guidePaint,
        )
        ..drawLine(
          Offset(_marginLeft, cy),
          Offset(_marginLeft + plotW, cy),
          guidePaint,
        );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()..style = PaintingStyle.stroke;

    for (var i = 0; i < _specimens.length; i++) {
      final d = _specimens[i];
      if (!activeSpecies.contains(d.species)) continue;
      final isHovered = hovered == i;
      final color = _speciesColor(d.species);
      final path = isHovered ? _hoverPaths[d.species]! : _basePaths[d.species]!;
      final alpha = hovered == null || isHovered ? 1.0 : 0.32;

      strokePaint
        ..color = color.withValues(alpha: alpha)
        ..strokeWidth = isHovered ? 2.2 : 1.7;
      fillPaint.color = color.withValues(
        alpha: isHovered ? 0.35 : (filledSymbols ? 0.55 * alpha : 0.12 * alpha),
      );

      canvas
        ..save()
        ..translate(
          _marginLeft + x(d.sepalLength),
          _marginTop + y(d.sepalWidth),
        )
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint)
        ..restore();
    }

    if (hovered != null &&
        activeSpecies.contains(_specimens[hovered].species)) {
      final d = _specimens[hovered];
      final cx = _marginLeft + x(d.sepalLength);
      final cy = _marginTop + y(d.sepalWidth);
      final tp = TextPainter(
        text: TextSpan(
          text:
              '${d.species.label} '
              '(${_tickFmt(d.sepalLength)}, ${_tickFmt(d.sepalWidth)})',
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      var lx = cx + 12;
      var ly = cy - tp.height / 2;
      if (lx + tp.width + 10 > size.width - 8) {
        lx = cx - tp.width - 14;
      }
      ly = ly.clamp(8.0, size.height - tp.height - 8.0);
      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx - 6, ly - 3, tp.width + 12, tp.height + 6),
        const Radius.circular(6),
      );
      canvas
        ..drawRRect(bg, Paint()..color = colorScheme.primaryContainer)
        ..drawRRect(
          bg,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = _speciesColor(d.species).withValues(alpha: 0.7)
            ..strokeWidth = 1.2,
        );
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterplotWithShapesPainter oldDelegate) =>
      filledSymbols != oldDelegate.filledSymbols ||
      colorScheme != oldDelegate.colorScheme ||
      activeSpecies.length != oldDelegate.activeSpecies.length ||
      !activeSpecies.containsAll(oldDelegate.activeSpecies);
}
