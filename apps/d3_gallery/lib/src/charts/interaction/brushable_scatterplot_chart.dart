// Original code, not ported from D3: Brushable scatterplot (@d3/brushable-scatterplot).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _CarOrigin(final String label) {
  usa('USA'),
  europe('Europe'),
  japan('Japan'),
}

final class const _CarDatum({
  required final double mpg,
  required final double horsepower,
  required final _CarOrigin origin,
});

/// Synthetic Cars dataset matching the canonical MPG vs Horsepower inverse
/// power-law curve and origin clusters of `@d3/brushable-scatterplot`.
final List<_CarDatum> _carsData = () {
  final rng = randomLcg(0.314159);
  final normal = randomNormal.source(rng)();
  final list = <_CarDatum>[];

  void addCluster(_CarOrigin origin, int count, double hpMean, double hpSd) {
    for (var i = 0; i < count; i++) {
      final hp = (hpMean + normal() * hpSd).clamp(48.0, 228.0);
      final baseMpg = 1480.0 / math.pow(hp, 0.87);
      final noise = normal() * 3.1;
      final originBias = switch (origin) {
        _CarOrigin.usa => -1.4,
        _CarOrigin.europe => 0.8,
        _CarOrigin.japan => 2.2,
      };
      final mpg = (baseMpg + noise + originBias).clamp(10.5, 45.5);
      list.add(_CarDatum(mpg: mpg, horsepower: hp, origin: origin));
    }
  }

  addCluster(_CarOrigin.usa, 62, 132, 38);
  addCluster(_CarOrigin.europe, 26, 86, 20);
  addCluster(_CarOrigin.japan, 32, 78, 17);
  return list;
}();

const double _marginLeft = 56;
const double _marginRight = 24;
const double _marginTop = 22;
const double _marginBottom = 42;

/// Live miniature thumbnail for the Brushable scatterplot gallery card.
class const BrushableScatterplotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BrushableScatterplotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BrushScatterThumbPainter(
        accent: scheme.primary,
        muted: scheme.outlineVariant,
      ),
    );
  }
}

class _BrushScatterThumbPainter({
  required final Color accent,
  required final Color muted,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final x = scaleLinear(domain: [8, 48], range: [pad, size.width - pad]);
    final y = scaleLinear(domain: [40, 235], range: [size.height - pad, pad]);

    // Representative static brush box in the mid-upper MPG range.
    final bx0 = x(22);
    final bx1 = x(38);
    final by0 = y(135);
    final by1 = y(55);
    final brushRect = Rect.fromLTRB(bx0, by0, bx1, by1);

    canvas
      ..drawRect(brushRect, Paint()..color = accent.withValues(alpha: 0.14))
      ..drawRect(
        brushRect,
        Paint()
          ..color = accent.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

    final selectedPaint = Paint()..color = accent;
    final dimmedPaint = Paint()
      ..color = muted.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final car in _carsData) {
      final pt = Offset(x(car.mpg), y(car.horsepower));
      final inside = brushRect.contains(pt);
      canvas.drawCircle(
        pt,
        inside ? 2.4 : 2.0,
        inside ? selectedPaint : dimmedPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BrushScatterThumbPainter oldDelegate) =>
      accent != oldDelegate.accent || muted != oldDelegate.muted;
}

/// Interactive Brushable scatterplot (`@d3/brushable-scatterplot`).
class const BrushableScatterplotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BrushableScatterplotPage].
  this;

  @override
  State<BrushableScatterplotPage> createState() =>
      _BrushableScatterplotPageState();
}

class _BrushableScatterplotPageState() extends State<BrushableScatterplotPage> {
  final D3BrushController _brush = D3BrushController();
  final AxisPaintCache _axisCache = AxisPaintCache();
  bool _colorByOrigin = true;
  Size _lastSize = const Size(640, 440);

  @override
  void dispose() {
    _brush.dispose();
    super.dispose();
  }

  void _selectEfficientPreset() {
    final plotW = math.max<double>(
      40,
      _lastSize.width - _marginLeft - _marginRight,
    );
    final plotH = math.max<double>(
      40,
      _lastSize.height - _marginTop - _marginBottom,
    );
    final x = scaleLinear(
      domain: [8, 48],
      range: [_marginLeft, _marginLeft + plotW],
    );
    final y = scaleLinear(
      domain: [40, 235],
      range: [_marginTop + plotH, _marginTop],
    );
    _brush.move(BrushSelection2D(x(26), y(110), x(42), y(55)));
  }

  List<_CarDatum> _selectedCars(BrushSelection? sel, Size size) {
    if (sel is! BrushSelection2D) return const <_CarDatum>[];
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );
    final x = scaleLinear(
      domain: [8, 48],
      range: [_marginLeft, _marginLeft + plotW],
    );
    final y = scaleLinear(
      domain: [40, 235],
      range: [_marginTop + plotH, _marginTop],
    );
    final selected = <_CarDatum>[];
    for (final c in _carsData) {
      final px = x(c.mpg);
      final py = y(c.horsepower);
      if (px >= sel.x0 && px <= sel.x1 && py >= sel.y0 && py <= sel.y1) {
        selected.add(c);
      }
    }
    return selected;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brushStyle = BrushStyle(
      fill: scheme.primary.withValues(alpha: 0.14),
      border: scheme.primary,
      handle: scheme.primary.withValues(alpha: 0.5),
      borderWidth: 1.4,
    );

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Color by origin'),
            selected: _colorByOrigin,
            onSelected: (v) => setState(() => _colorByOrigin = v),
          ),
          OutlinedButton.icon(
            onPressed: _selectEfficientPreset,
            icon: const Icon(Icons.crop_free, size: 16),
            label: const Text('Select high-MPG'),
          ),
          ValueListenableBuilder<BrushSelection?>(
            valueListenable: _brush,
            builder: (context, sel, _) => FilledButton.tonalIcon(
              onPressed: sel == null ? null : _brush.clear,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Clear brush'),
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<BrushSelection?>(
        valueListenable: _brush,
        builder: (context, sel, _) {
          if (sel == null) {
            return Text(
              'Drag a rectangle inside the plot to brush cars · drag edges to '
              'resize, drag interior to pan, or press Esc to clear '
              '(${_carsData.length} cars).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final hits = _selectedCars(sel, _lastSize);
          if (hits.isEmpty) {
            return Text(
              '0 / ${_carsData.length} cars inside brush selection.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final avgMpg =
              hits.fold<double>(0, (s, c) => s + c.mpg) / hits.length;
          final avgHp =
              hits.fold<double>(0, (s, c) => s + c.horsepower) / hits.length;
          final usa = hits.where((c) => c.origin == _CarOrigin.usa).length;
          final eur = hits.where((c) => c.origin == _CarOrigin.europe).length;
          final jpn = hits.where((c) => c.origin == _CarOrigin.japan).length;
          return Text(
            '${hits.length} / ${_carsData.length} selected · '
            'avg ${avgMpg.toStringAsFixed(1)} MPG · '
            'avg ${avgHp.toStringAsFixed(0)} HP · '
            'USA $usa · Europe $eur · Japan $jpn',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          _lastSize = size;
          final plotW = math.max<double>(
            40,
            size.width - _marginLeft - _marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - _marginTop - _marginBottom,
          );
          _brush.behavior.extent = BrushExtent(
            _marginLeft,
            _marginTop,
            _marginLeft + plotW,
            _marginTop + plotH,
          );

          return D3BrushView(
            controller: _brush,
            style: brushStyle,
            semanticLabel: 'Cars MPG versus Horsepower brushable scatterplot',
            child: CustomPaint(
              size: size,
              painter: _BrushableScatterPainter(
                controller: _brush,
                colorByOrigin: _colorByOrigin,
                colorScheme: scheme,
                axisCache: _axisCache,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_brush_port (D3BrushController, D3BrushView, '
          'BrushSelection2D, BrushExtent), flutter_d3_scale_port, '
          'flutter_d3_axis_port, flutter_d3_random_port, and '
          'flutter_d3_scale_chromatic_port.',
    );
  }
}

class _BrushableScatterPainter({
  required final D3BrushController controller,
  required final bool colorByOrigin,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: controller);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final x = scaleLinear(domain: [8, 48], range: [0, plotW]);
    final y = scaleLinear(domain: [40, 235], range: [plotH, 0]);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.linear(AxisOrientation.bottom, x)
      ..ticksCount(math.max(4, (plotW / 85).floor()))
      ..tickSizeOuter = 0;
    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(math.max(4, (plotH / 65).floor()))
      ..tickSizeOuter = 0;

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

    // Axis titles.
    final titleStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
    final xTitle = TextPainter(
      text: TextSpan(text: 'Miles per gallon (MPG) →', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - xTitle.width, _marginTop + plotH + 22),
    );
    TextPainter(
        text: TextSpan(text: '↑ Horsepower', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(_marginLeft + 6, _marginTop - 16));

    final sel = controller.value;
    final hasBrush = sel is BrushSelection2D;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final dimmedStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.35);

    final steelblue = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    for (final car in _carsData) {
      final px = _marginLeft + x(car.mpg);
      final py = _marginTop + y(car.horsepower);
      final center = Offset(px, py);
      final isSelected =
          !hasBrush ||
          (px >= sel.x0 && px <= sel.x1 && py >= sel.y0 && py <= sel.y1);
      final baseColor = colorByOrigin
          ? _palette[car.origin.index % _palette.length]
          : steelblue;

      if (isSelected) {
        fillPaint.color = baseColor.withValues(alpha: hasBrush ? 0.92 : 0.78);
        strokePaint.color = hasBrush
            ? colorScheme.surfaceContainerLowest
            : baseColor;
        canvas
          ..drawCircle(center, hasBrush ? 5.2 : 4.5, fillPaint)
          ..drawCircle(center, hasBrush ? 5.2 : 4.5, strokePaint);
      } else {
        canvas.drawCircle(center, 3.8, dimmedStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BrushableScatterPainter oldDelegate) =>
      colorByOrigin != oldDelegate.colorByOrigin ||
      colorScheme != oldDelegate.colorScheme;
}
