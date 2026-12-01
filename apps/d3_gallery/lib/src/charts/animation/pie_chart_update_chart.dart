// Original code, not ported from D3: Pie Chart Update (@d3/pie-chart-update).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _sliceCategories = [
  'North',
  'South',
  'East',
  'West',
  'Central',
  'Export',
];

enum _FruitDataset(final String label, final List<double> counts) {
  apples('Apples', [53245, 28479, 19697, 24037, 40245, 14820]),
  oranges('Oranges', [19200, 48320, 31400, 12800, 22650, 37900]),
  pears('Pears', [34100, 15250, 44800, 38900, 9600, 21450]),
}

final class const _AnimatedSlice({
  required final int index,
  required final String category,
  required final double value,
  required final double startAngle,
  required final double endAngle,
});

List<_AnimatedSlice> _computePieSlices(List<double> values) {
  final indexed = List<int>.generate(values.length, (i) => i);
  final pieGen = pie<int>()
    ..value = ((i, _, _) => math.max<double>(0, values[i]))
    ..sort = null
    ..padAngleConst(0.014);
  final arcs = pieGen(indexed);
  // Keep slices ordered by index so tweening matches slice i -> slice i.
  final byIdx = <int, PieArc<int>>{for (final a in arcs) a.data: a};
  return [
    for (var i = 0; i < values.length; i++)
      _AnimatedSlice(
        index: i,
        category: _sliceCategories[i],
        value: values[i],
        startAngle: byIdx[i]?.startAngle ?? 0,
        endAngle: byIdx[i]?.endAngle ?? 0,
      ),
  ];
}

_AnimatedSlice _lerpSlice(_AnimatedSlice a, _AnimatedSlice b, double t) =>
    _AnimatedSlice(
      index: b.index,
      category: b.category,
      value: a.value + (b.value - a.value) * t,
      startAngle: a.startAngle + (b.startAngle - a.startAngle) * t,
      endAngle: a.endAngle + (b.endAngle - a.endAngle) * t,
    );

/// Static miniature thumbnail for the Pie Chart Update gallery card.
class const PieChartUpdateThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PieChartUpdateThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PieUpdateThumbnailPainter());
  }
}

class _PieUpdateThumbnailPainter() extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final List<_AnimatedSlice> _slices = _computePieSlices(
    _FruitDataset.apples.counts,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.44;
    final innerR = outerR * 0.56;
    final arcGen = arc<_AnimatedSlice>()
      ..innerRadiusConst(innerR)
      ..outerRadiusConst(outerR)
      ..padAngleConst(0.018)
      ..cornerRadiusConst(2)
      ..startAngle = ((d) => d.startAngle)
      ..endAngle = ((d) => d.endAngle);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < _slices.length; i++) {
      paint.color = _palette[i % _palette.length];
      canvas.drawPath(arcGen.toUiPath(_slices[i]), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PieUpdateThumbnailPainter oldDelegate) => false;
}

/// Interactive Pie Chart Update animation (`@d3/pie-chart-update`).
class const PieChartUpdatePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PieChartUpdatePage].
  this;

  @override
  State<PieChartUpdatePage> createState() => _PieChartUpdatePageState();
}

class _PieChartUpdatePageState()
    extends State<PieChartUpdatePage>
    with SingleTickerProviderStateMixin {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );

  final math.Random _rng = math.Random(42);
  String _activeLabel = _FruitDataset.apples.label;
  _FruitDataset? _selectedPreset = _FruitDataset.apples;

  late List<_AnimatedSlice> _fromSlices = _computePieSlices(
    _FruitDataset.apples.counts,
  );
  late List<_AnimatedSlice> _toSlices = List<_AnimatedSlice>.of(_fromSlices);

  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _controller.dispose();
    _hoveredIndex.dispose();
    super.dispose();
  }

  List<_AnimatedSlice> _currentSlices() {
    final t = easeCubicInOut(_controller.value.clamp(0.0, 1.0));
    return [
      for (var i = 0; i < _toSlices.length; i++)
        _lerpSlice(_fromSlices[i], _toSlices[i], t),
    ];
  }

  void _transitionTo(
    List<double> nextValues, {
    required String label,
    _FruitDataset? preset,
  }) {
    final snapshot = _currentSlices();
    final target = _computePieSlices(nextValues);
    setState(() {
      _activeLabel = label;
      _selectedPreset = preset;
      _fromSlices = snapshot;
      _toSlices = target;
    });
    _controller
      ..value = 0
      ..forward();
  }

  void _randomize() {
    final values = List<double>.generate(
      _sliceCategories.length,
      (_) => 4000 + _rng.nextDouble() * 52000,
    );
    _transitionTo(values, label: 'Random');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final targetTotal = _toSlices.fold<double>(0, (s, d) => s + d.value);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 470,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Dataset',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final ds in _FruitDataset.values)
            ChoiceChip(
              label: Text(ds.label),
              selected: _selectedPreset == ds,
              onSelected: (_) =>
                  _transitionTo(ds.counts, label: ds.label, preset: ds),
            ),
          const SizedBox(width: 4),
          FilledButton.tonalIcon(
            onPressed: _randomize,
            icon: const Icon(Icons.shuffle, size: 17),
            label: const Text('Randomize'),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null || idx < 0 || idx >= _toSlices.length) {
            return Text(
              'Switch datasets or randomize to smoothly tween every slice '
              'angle. Hover any slice or legend item to inspect.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final s = _toSlices[idx];
          final share = targetTotal <= 0 ? 0.0 : s.value / targetTotal;
          final deg = ((s.endAngle - s.startAngle) * 180 / math.pi).round();
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$_activeLabel · ${s.category}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_valFmt(s.value)} (${_pctFmt(share)})',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$deg° arc',
                style: theme.textTheme.labelMedium?.copyWith(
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
          final wide = constraints.maxWidth >= 560;
          final chartWidget = Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                final outerR = math.min(size.width, size.height) * 0.42;
                final innerR = outerR * 0.56;

                void hitTest(Offset local) {
                  final dx = local.dx - size.width / 2;
                  final dy = local.dy - size.height / 2;
                  final dist = math.sqrt(dx * dx + dy * dy);
                  if (dist < innerR || dist > outerR + 10) {
                    _hoveredIndex.value = null;
                    return;
                  }
                  var angle = math.atan2(dy, dx) + math.pi / 2;
                  if (angle < 0) angle += 2 * math.pi;
                  final slices = _currentSlices();
                  for (final s in slices) {
                    if (angle >= s.startAngle && angle <= s.endAngle) {
                      _hoveredIndex.value = s.index;
                      return;
                    }
                  }
                  _hoveredIndex.value = null;
                }

                return MouseRegion(
                  onHover: (e) => hitTest(e.localPosition),
                  onExit: (_) => _hoveredIndex.value = null,
                  child: GestureDetector(
                    onTapDown: (d) => hitTest(d.localPosition),
                    child: CustomPaint(
                      size: size,
                      painter: _PieChartUpdatePainter(
                        fromSlices: _fromSlices,
                        toSlices: _toSlices,
                        activeLabel: _activeLabel,
                        animation: _controller,
                        hoveredIndex: _hoveredIndex,
                        colorScheme: scheme,
                      ),
                    ),
                  ),
                );
              },
            ),
          );

          final legendWidget = ValueListenableBuilder<int?>(
            valueListenable: _hoveredIndex,
            builder: (context, hovered, _) => Padding(
              padding: EdgeInsets.all(wide ? 18 : 10),
              child: wide
                  ? SizedBox(
                      width: 224,
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < _toSlices.length; i++)
                                _LegendTile(
                                  color: _palette[i % _palette.length],
                                  label: _toSlices[i].category,
                                  valueText: _valFmt(_toSlices[i].value),
                                  shareText: _pctFmt(
                                    targetTotal <= 0
                                        ? 0
                                        : _toSlices[i].value / targetTotal,
                                  ),
                                  selected: hovered == i,
                                  onHover: (inside) =>
                                      _hoveredIndex.value = inside ? i : null,
                                  onTap: () => _hoveredIndex.value =
                                      _hoveredIndex.value == i ? null : i,
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        for (var i = 0; i < _toSlices.length; i++)
                          _LegendChip(
                            color: _palette[i % _palette.length],
                            label: _toSlices[i].category,
                            shareText: _pctFmt(
                              targetTotal <= 0
                                  ? 0
                                  : _toSlices[i].value / targetTotal,
                            ),
                            selected: hovered == i,
                            onHover: (inside) =>
                                _hoveredIndex.value = inside ? i : null,
                            onTap: () => _hoveredIndex.value =
                                _hoveredIndex.value == i ? null : i,
                          ),
                      ],
                    ),
            ),
          );

          return wide
              ? Row(children: [chartWidget, legendWidget])
              : Column(children: [chartWidget, legendWidget]);
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (pie, arc, PieArc, '
          'ArcUiPath.toUiPath), flutter_d3_ease_port (easeCubicInOut), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class const _LegendTile({
  required final Color color,
  required final String label,
  required final String valueText,
  required final String shareText,
  required final bool selected,
  required final ValueChanged<bool> onHover,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.55)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.3 : 0.7,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$valueText · $shareText',
                maxLines: 1,
                softWrap: false,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _LegendChip({
  required final Color color,
  required final String label,
  required final String shareText,
  required final bool selected,
  required final ValueChanged<bool> onHover,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.6)
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$label $shareText',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PieChartUpdatePainter({
  required final List<_AnimatedSlice> fromSlices,
  required final List<_AnimatedSlice> toSlices,
  required final String activeLabel,
  required final Animation<double> animation,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([animation, hoveredIndex]));

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.42;
    final innerR = outerR * 0.56;
    final t = easeCubicInOut(animation.value.clamp(0.0, 1.0));
    final hovered = hoveredIndex.value;

    final slices = [
      for (var i = 0; i < toSlices.length; i++)
        _lerpSlice(fromSlices[i], toSlices[i], t),
    ];
    final total = slices.fold<double>(0, (s, d) => s + d.value);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final arcGen = arc<_AnimatedSlice>()
      ..startAngle = ((d) => d.startAngle)
      ..endAngle = ((d) => d.endAngle)
      ..padAngleConst(0.014)
      ..cornerRadiusConst(3.5);

    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < slices.length; i++) {
      final s = slices[i];
      if (s.endAngle - s.startAngle <= 1e-4) continue;
      final isHovered = hovered == i;
      arcGen
        ..innerRadiusConst(innerR)
        ..outerRadiusConst(isHovered ? outerR + 8 : outerR);

      final color = _palette[i % _palette.length];
      fillPaint.color = hovered != null && !isHovered
          ? color.withValues(alpha: 0.4)
          : color;
      canvas.drawPath(arcGen.toUiPath(s), fillPaint);

      if (s.endAngle - s.startAngle > 0.34) {
        final (cx, cy) = arcGen.centroid(s);
        final pct = total <= 0 ? 0.0 : s.value / total;
        final tp = TextPainter(
          text: TextSpan(
            text: _pctFmt(pct),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
      }
    }

    // Center KPI readout.
    if (innerR > 42) {
      final activeSlice =
          hovered != null && hovered >= 0 && hovered < slices.length
          ? slices[hovered]
          : null;
      final title = activeSlice != null ? activeSlice.category : activeLabel;
      final headline = activeSlice != null
          ? _pctFmt(total <= 0 ? 0 : activeSlice.value / total)
          : _valFmt(total);
      final subtitle = activeSlice != null
          ? _valFmt(activeSlice.value)
          : 'total units';

      final titleTp = TextPainter(
        text: TextSpan(
          text: title,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final valTp = TextPainter(
        text: TextSpan(
          text: headline,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            fontFamily: 'monospace',
            letterSpacing: -0.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final subTp = TextPainter(
        text: TextSpan(
          text: subtitle,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      titleTp.paint(canvas, Offset(-titleTp.width / 2, -valTp.height / 2 - 16));
      valTp.paint(canvas, Offset(-valTp.width / 2, -valTp.height / 2));
      subTp.paint(canvas, Offset(-subTp.width / 2, valTp.height / 2 + 3));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PieChartUpdatePainter oldDelegate) =>
      fromSlices != oldDelegate.fromSlices ||
      toSlices != oldDelegate.toSlices ||
      activeLabel != oldDelegate.activeLabel ||
      colorScheme != oldDelegate.colorScheme;
}
