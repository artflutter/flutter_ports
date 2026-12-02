// Original code, not ported from D3: Hierarchical bar chart (@d3/hierarchical-bar-chart).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _BarNode(
  final String name, {
  final double? value,
  final List<_BarNode> children = const [],
});

const _BarNode _barTree = _BarNode(
  'flare',
  children: [
    _BarNode(
      'vis',
      children: [
        _BarNode(
          'operator',
          children: [
            _BarNode('layout', value: 18400),
            _BarNode('encoder', value: 13600),
            _BarNode('filter', value: 8900),
            _BarNode('distortion', value: 7400),
            _BarNode('label', value: 6200),
          ],
        ),
        _BarNode(
          'data',
          children: [
            _BarNode('DataList', value: 12100),
            _BarNode('DataSprite', value: 10350),
            _BarNode('EdgeSprite', value: 6800),
            _BarNode('NodeSprite', value: 9400),
            _BarNode('TreeBuilder', value: 5700),
          ],
        ),
        _BarNode(
          'controls',
          children: [
            _BarNode('DragControl', value: 6200),
            _BarNode('HoverControl', value: 5100),
            _BarNode('PanZoomControl', value: 9800),
            _BarNode('TooltipControl', value: 7900),
          ],
        ),
        _BarNode('axis', value: 14800),
        _BarNode('legend', value: 11200),
      ],
    ),
    _BarNode(
      'animate',
      children: [
        _BarNode(
          'interpolate',
          children: [
            _BarNode('ColorInterpolator', value: 8600),
            _BarNode('NumberInterpolator', value: 6100),
            _BarNode('PointInterpolator', value: 7300),
            _BarNode('RectangleInterpolator', value: 5900),
          ],
        ),
        _BarNode('Easing', value: 17010),
        _BarNode('Parallel', value: 9176),
        _BarNode('Sequence', value: 8534),
        _BarNode('Transitioner', value: 12975),
        _BarNode('Tween', value: 7606),
      ],
    ),
    _BarNode(
      'analytics',
      children: [
        _BarNode(
          'cluster',
          children: [
            _BarNode('Agglomerative', value: 11938),
            _BarNode('CommunityStructure', value: 9812),
            _BarNode('Hierarchical', value: 7714),
            _BarNode('MergeEdge', value: 4743),
          ],
        ),
        _BarNode(
          'graph',
          children: [
            _BarNode('Betweenness', value: 10534),
            _BarNode('LinkDistance', value: 8731),
            _BarNode('MaxFlowMinCut', value: 9840),
            _BarNode('ShortestPaths', value: 8914),
            _BarNode('SpanningTree', value: 6416),
          ],
        ),
        _BarNode('optimization', value: 9074),
      ],
    ),
    _BarNode(
      'scale',
      children: [
        _BarNode('LinearScale', value: 13160),
        _BarNode('LogScale', value: 9151),
        _BarNode('OrdinalScale', value: 8770),
        _BarNode('QuantileScale', value: 7435),
        _BarNode('TimeScale', value: 10833),
      ],
    ),
    _BarNode(
      'util',
      children: [
        _BarNode('Arrays', value: 8258),
        _BarNode('Colors', value: 10001),
        _BarNode('Geometry', value: 10993),
        _BarNode('Shapes', value: 8822),
        _BarNode('Stats', value: 6557),
      ],
    ),
    _BarNode(
      'query',
      children: [
        _BarNode('Aggregate', value: 7616),
        _BarNode('Arithmetic', value: 6420),
        _BarNode('Query', value: 13896),
        _BarNode('StringUtil', value: 5130),
      ],
    ),
  ],
);

HierarchyNode<_BarNode> _buildHierarchy() =>
    hierarchy<_BarNode>(_barTree, (d) => d.children.isEmpty ? null : d.children)
      ..sum((d) => d.value ?? 0)
      ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

double _maxChildValue(HierarchyNode<_BarNode> node) {
  final kids = node.children;
  if (kids == null || kids.isEmpty) return math.max(1, node.value ?? 1);
  var m = 0.0;
  for (final k in kids) {
    final v = k.value ?? 0;
    if (v > m) m = v;
  }
  return math.max(1, m);
}

/// Live miniature thumbnail for the Hierarchical bar chart gallery card.
class const HierarchicalBarChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HierarchicalBarChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HierarchicalBarThumbnailPainter(
        colorScheme: scheme,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _HierarchicalBarThumbnailPainter({
  required final ColorScheme colorScheme,
  required final double devicePixelRatio,
}) extends CustomPainter {
  final HierarchyNode<_BarNode> _root = _buildHierarchy();

  @override
  void paint(Canvas canvas, Size size) {
    final kids = _root.children ?? const [];
    if (kids.isEmpty) return;
    const padL = 12.0;
    const padR = 10.0;
    const padT = 12.0;
    const padB = 10.0;
    final w = math.max<double>(10, size.width - padL - padR);
    final h = math.max<double>(10, size.height - padT - padB);
    final maxVal = _maxChildValue(_root);
    final step = h / kids.length;
    final barH = math.max<double>(4, step * 0.68);
    final dark = colorScheme.brightness == Brightness.dark;
    final parentColor = dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    // A hairline is the cheapest stroke on the web renderer; the alpha keeps
    // the ink of the old 0.9 logical px line.
    final axisColor = colorScheme.outlineVariant;
    canvas.drawLine(
      const Offset(padL, padT),
      Offset(padL + w, padT),
      Paint()
        ..color = axisColor.withValues(
          alpha: (axisColor.a * 0.9 * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..strokeWidth = 0,
    );

    final paint = Paint()..color = parentColor;
    for (var i = 0; i < kids.length; i++) {
      final bw = ((kids[i].value ?? 0) / maxVal) * w;
      final y = padT + 4 + i * step;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(padL, y, math.max(2, bw), barH),
          topRight: const Radius.circular(2),
          bottomRight: const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HierarchicalBarThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive drill-down Hierarchical bar chart (`@d3/hierarchical-bar-chart`).
class const HierarchicalBarChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HierarchicalBarChartPage].
  this;

  @override
  State<HierarchicalBarChartPage> createState() =>
      _HierarchicalBarChartPageState();
}

enum _DrillDirection() {
  none,
  down,
  up,
}

class _HierarchicalBarChartPageState()
    extends State<HierarchicalBarChartPage>
    with SingleTickerProviderStateMixin {
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  static const double _marginTop = 36;
  static const double _marginRight = 56;
  static const double _marginBottom = 20;
  static const double _marginLeft = 132;
  static const double _barStep = 34;

  final HierarchyNode<_BarNode> _root = _buildHierarchy();
  final AxisPaintCache _axisCache = AxisPaintCache();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  late HierarchyNode<_BarNode> _current = _root;
  HierarchyNode<_BarNode>? _previous;
  _DrillDirection _direction = _DrillDirection.none;
  int _clickedIndex = 0;
  int? _hoveredIndex;

  void _drillDown(HierarchyNode<_BarNode> target, int index) {
    if (target.children == null || target.children!.isEmpty) return;
    _previous = _current;
    _current = target;
    _direction = _DrillDirection.down;
    _clickedIndex = index;
    _hoveredIndex = null;
    _controller
      ..stop()
      ..value = 0
      ..forward();
    setState(() {});
  }

  void _drillUp([HierarchyNode<_BarNode>? ancestor]) {
    final target = ancestor ?? _current.parent;
    if (target == null || identical(target, _current)) return;
    final parentKids = target.children ?? const [];
    final idx = parentKids.indexOf(_current);
    _previous = _current;
    _current = target;
    _direction = _DrillDirection.up;
    _clickedIndex = idx >= 0 ? idx : 0;
    _hoveredIndex = null;
    _controller
      ..stop()
      ..value = 0
      ..forward();
    setState(() {});
  }

  int? _hitIndex(Offset local, Size size) {
    final kids = _current.children ?? const [];
    if (local.dx < 16 || local.dx > size.width - 12) return null;
    final relY = local.dy - (_marginTop + 8);
    if (relY < 0) return null;
    final idx = (relY / _barStep).floor();
    if (idx >= 0 && idx < kids.length) return idx;
    return null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trail = _current.ancestors().reversed.toList();
    final kids = _current.children ?? const [];

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 440,
      controls: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _current.parent == null ? null : _drillUp,
            icon: const Icon(Icons.arrow_upward, size: 16),
            label: const Text('Up'),
          ),
          for (var i = 0; i < trail.length; i++) ...[
            if (i > 0)
              Icon(
                Icons.chevron_right,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ActionChip(
              label: Text(trail[i].data.name),
              backgroundColor: i == trail.length - 1
                  ? scheme.primaryContainer
                  : null,
              onPressed: i == trail.length - 1
                  ? null
                  : () => _drillUp(trail[i]),
            ),
          ],
        ],
      ),
      readout: Builder(
        builder: (context) {
          final hovered = _hoveredIndex != null && _hoveredIndex! < kids.length
              ? kids[_hoveredIndex!]
              : null;
          final pathText = trail.map((n) => n.data.name).join(' / ');
          if (hovered != null) {
            final canDrill = hovered.children != null;
            return Text(
              '$pathText / ${hovered.data.name} · '
              '${_valFmt(hovered.value ?? 0)} · '
              '${canDrill ? 'Click to drill down' : 'Leaf node'}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          return Text(
            '$pathText (${kids.length} items · '
            'Total ${_valFmt(_current.value ?? 0)}) · '
            'Click a blue bar to drill down, background to climb up',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor:
                _hoveredIndex != null &&
                    _hoveredIndex! < kids.length &&
                    kids[_hoveredIndex!].children != null
                ? SystemMouseCursors.click
                : (_current.parent != null
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic),
            onHover: (e) {
              final idx = _hitIndex(e.localPosition, size);
              if (idx != _hoveredIndex) {
                setState(() => _hoveredIndex = idx);
              }
            },
            onExit: (_) {
              if (_hoveredIndex != null) {
                setState(() => _hoveredIndex = null);
              }
            },
            child: GestureDetector(
              onTapDown: (d) {
                final idx = _hitIndex(d.localPosition, size);
                if (idx != null && kids[idx].children != null) {
                  _drillDown(kids[idx], idx);
                } else if (idx == null && _current.parent != null) {
                  _drillUp();
                }
              },
              child: ClipRect(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    size: size,
                    painter: _HierarchicalBarPainter(
                      current: _current,
                      previous: _previous,
                      direction: _direction,
                      clickedIndex: _clickedIndex,
                      progress: _previous == null ? 1 : _controller.value,
                      hoveredIndex: _hoveredIndex,
                      colorScheme: scheme,
                      axisCache: _axisCache,
                      marginTop: _marginTop,
                      marginRight: _marginRight,
                      marginBottom: _marginBottom,
                      marginLeft: _marginLeft,
                      barStep: _barStep,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, sum, sort), '
          'flutter_d3_scale_port (scaleLinear), flutter_d3_axis_port '
          '(Axis.linear top, paintAxis), and flutter_d3_ease_port. Blue bars '
          'have children you can drill into; grey bars are leaves.',
    );
  }
}

class _HierarchicalBarPainter({
  required final HierarchyNode<_BarNode> current,
  required final HierarchyNode<_BarNode>? previous,
  required final _DrillDirection direction,
  required final int clickedIndex,
  required final double progress,
  required final int? hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
  required final double marginTop,
  required final double marginRight,
  required final double marginBottom,
  required final double marginLeft,
  required final double barStep,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _fmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final eased = easeCubicInOut(progress.clamp(0.0, 1.0));
    final prevMax = previous != null
        ? _maxChildValue(previous!)
        : _maxChildValue(current);
    final currMax = _maxChildValue(current);
    final domainMax = interpolateNumber(prevMax, currMax)(eased);

    final x = scaleLinear(domain: [0, domainMax], range: [0, plotW])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    final tickStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'monospace',
    );

    final topAxis = Axis.linear(AxisOrientation.top, x)
      ..ticksCount(5)
      ..tickSizeOuter = 0
      ..tickFormat = _fmt.call;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: tickStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );

    final dark = colorScheme.brightness == Brightness.dark;
    final parentColor = dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);
    final leafColor = dark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

    // Draw exiting bars during transition.
    final prev = previous;
    if (prev != null && progress < 1) {
      final exitAlpha = (1 - easeCubicOut((progress * 1.4).clamp(0.0, 1.0)))
          .clamp(0.0, 1.0);
      if (exitAlpha > 0.01) {
        final prevKids = prev.children ?? const [];
        final yShift = direction == _DrillDirection.down
            ? -22.0 * eased
            : 22.0 * eased;
        _paintBarGroup(
          canvas: canvas,
          nodes: prevKids,
          x: x,
          yOffset: yShift,
          alpha: exitAlpha,
          widthScale: 1,
          hovered: null,
          parentColor: parentColor,
          leafColor: leafColor,
        );
      }
    }

    // Draw entering/active bars with staggered vertical drop/rise.
    final currKids = current.children ?? const [];
    final originY = marginTop + 8 + clickedIndex * barStep;
    final barH = barStep * 0.72;
    final barPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < currKids.length; i++) {
      final node = currKids[i];
      final stagger = (i * 0.045).clamp(0.0, 0.35);
      final localT = prev == null
          ? 1.0
          : easeCubicInOut(
              ((progress - stagger) / (1 - stagger)).clamp(0.0, 1.0),
            );
      final targetY = marginTop + 8 + i * barStep;
      final y = direction == _DrillDirection.down
          ? interpolateNumber(originY, targetY)(localT)
          : direction == _DrillDirection.up
          ? interpolateNumber(targetY - 18, targetY)(localT)
          : targetY;

      final isParent = node.children != null && node.children!.isNotEmpty;
      final isHover = hoveredIndex == i && progress >= 0.99;
      final base = isParent ? parentColor : leafColor;
      final alpha = (0.15 + 0.85 * localT).clamp(0.0, 1.0);

      barPaint.color = (isHover ? colorScheme.primary : base).withValues(
        alpha: alpha,
      );

      final bw = math.max<double>(
        2,
        x(node.value ?? 0) * (0.25 + 0.75 * localT),
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(marginLeft, y, bw, barH),
          topRight: const Radius.circular(3),
          bottomRight: const Radius.circular(3),
        ),
        barPaint,
      );

      // Left category label.
      final labelPainter = TextPainter(
        text: TextSpan(
          text: isParent ? '${node.data.name} ▸' : node.data.name,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.9 * alpha),
            fontSize: 12,
            fontWeight: isHover
                ? FontWeight.w700
                : (isParent ? FontWeight.w600 : FontWeight.w400),
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: marginLeft - 16);
      labelPainter.paint(
        canvas,
        Offset(
          marginLeft - labelPainter.width - 10,
          y + (barH - labelPainter.height) * 0.5,
        ),
      );

      // Right value label.
      final valPainter = TextPainter(
        text: TextSpan(
          text: _fmt(node.value ?? 0),
          style: TextStyle(
            color: colorScheme.onSurfaceVariant.withValues(alpha: alpha),
            fontSize: 10.5,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valPainter.paint(
        canvas,
        Offset(marginLeft + bw + 6, y + (barH - valPainter.height) * 0.5),
      );
    }

    // Crisp y-axis baseline.
    canvas.drawLine(
      Offset(marginLeft, marginTop),
      Offset(marginLeft, marginTop + plotH),
      Paint()
        ..color = domainColor
        ..strokeWidth = 1.1,
    );
  }

  void _paintBarGroup({
    required Canvas canvas,
    required List<HierarchyNode<_BarNode>> nodes,
    required ScaleLinear<double> x,
    required double yOffset,
    required double alpha,
    required double widthScale,
    required int? hovered,
    required Color parentColor,
    required Color leafColor,
  }) {
    final barH = barStep * 0.72;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      final y = marginTop + 8 + i * barStep + yOffset;
      final isParent = node.children != null && node.children!.isNotEmpty;
      paint.color = (isParent ? parentColor : leafColor).withValues(
        alpha: alpha,
      );
      final bw = math.max<double>(2, x(node.value ?? 0) * widthScale);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(marginLeft, y, bw, barH),
          topRight: const Radius.circular(3),
          bottomRight: const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HierarchicalBarPainter oldDelegate) =>
      current != oldDelegate.current ||
      previous != oldDelegate.previous ||
      progress != oldDelegate.progress ||
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme;
}
