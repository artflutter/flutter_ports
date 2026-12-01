// Original code, not ported from D3: Bubble chart (@d3/bubble-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _FlareBubble({
  required final String id,
  required final double value,
});

extension on _FlareBubble {
  String get group {
    final parts = id.split('.');
    return parts.length > 1 ? parts[1] : parts.first;
  }

  String get shortName => id.split('.').last;
}

/// Flat Flare package-size dataset (modeled after `@d3/bubble-chart/2`).
const List<_FlareBubble> _flareBubbles = [
  _FlareBubble(id: 'flare.analytics.cluster.AgglomerativeCluster', value: 3938),
  _FlareBubble(id: 'flare.analytics.cluster.CommunityStructure', value: 3812),
  _FlareBubble(id: 'flare.analytics.cluster.HierarchicalCluster', value: 6714),
  _FlareBubble(id: 'flare.analytics.graph.BetweennessCentrality', value: 3534),
  _FlareBubble(id: 'flare.analytics.graph.LinkDistance', value: 5731),
  _FlareBubble(id: 'flare.analytics.graph.MaxFlowMinCut', value: 7840),
  _FlareBubble(id: 'flare.analytics.graph.ShortestPaths', value: 5914),
  _FlareBubble(id: 'flare.animate.Easing', value: 17010),
  _FlareBubble(id: 'flare.animate.Scheduler', value: 5593),
  _FlareBubble(id: 'flare.animate.Transition', value: 9201),
  _FlareBubble(id: 'flare.animate.Transitioner', value: 19975),
  _FlareBubble(id: 'flare.animate.Tween', value: 6006),
  _FlareBubble(id: 'flare.data.converters.JSONConverter', value: 2220),
  _FlareBubble(id: 'flare.data.converters.GraphMLConverter', value: 9800),
  _FlareBubble(id: 'flare.data.DataField', value: 1759),
  _FlareBubble(id: 'flare.data.DataSchema', value: 2165),
  _FlareBubble(id: 'flare.data.DataSet', value: 5860),
  _FlareBubble(id: 'flare.display.DirtySprite', value: 8833),
  _FlareBubble(id: 'flare.display.LineSprite', value: 1732),
  _FlareBubble(id: 'flare.display.RectSprite', value: 3623),
  _FlareBubble(id: 'flare.display.TextSprite', value: 10066),
  _FlareBubble(id: 'flare.physics.DragForce', value: 1082),
  _FlareBubble(id: 'flare.physics.GravityForce', value: 1336),
  _FlareBubble(id: 'flare.physics.NBodyForce', value: 10498),
  _FlareBubble(id: 'flare.physics.Simulation', value: 9983),
  _FlareBubble(id: 'flare.physics.SpringForce', value: 1681),
  _FlareBubble(id: 'flare.query.AggregateExpression', value: 1616),
  _FlareBubble(id: 'flare.query.Arithmetic', value: 3891),
  _FlareBubble(id: 'flare.query.Expression', value: 5130),
  _FlareBubble(id: 'flare.query.Query', value: 13896),
  _FlareBubble(id: 'flare.scale.LinearScale', value: 1316),
  _FlareBubble(id: 'flare.scale.LogScale', value: 3151),
  _FlareBubble(id: 'flare.scale.QuantitativeScale', value: 4839),
  _FlareBubble(id: 'flare.scale.TimeScale', value: 5833),
  _FlareBubble(id: 'flare.util.Dates', value: 8217),
  _FlareBubble(id: 'flare.util.Displays', value: 12555),
  _FlareBubble(id: 'flare.util.Geometry', value: 10993),
  _FlareBubble(id: 'flare.util.Property', value: 5559),
  _FlareBubble(id: 'flare.util.Shapes', value: 19118),
  _FlareBubble(id: 'flare.util.Strings', value: 22026),
  _FlareBubble(id: 'flare.vis.axis.Axis', value: 24593),
  _FlareBubble(id: 'flare.vis.controls.HoverControl', value: 4969),
  _FlareBubble(id: 'flare.vis.data.Data', value: 20544),
  _FlareBubble(id: 'flare.vis.data.EdgeSprite', value: 3301),
  _FlareBubble(id: 'flare.vis.data.NodeSprite', value: 19382),
  _FlareBubble(id: 'flare.vis.layout.ForceDirected', value: 8411),
  _FlareBubble(id: 'flare.vis.layout.NodeLinkTree', value: 12870),
  _FlareBubble(id: 'flare.vis.layout.RadialTree', value: 12348),
  _FlareBubble(id: 'flare.vis.Visualization', value: 16540),
];

final List<String> _groups = [
  for (final g in {for (final b in _flareBubbles) b.group}) g,
];

final List<Color> _palette = schemeTableau10.toUiColors();

Color _groupColor(String group) {
  final idx = _groups.indexOf(group);
  return _palette[(idx < 0 ? 0 : idx) % _palette.length];
}

final double _totalValue = _flareBubbles.fold<double>(
  0,
  (sum, b) => sum + b.value,
);

HierarchyCircularNode<_FlareBubble?> _computePack(
  Size size, {
  required double padding,
}) {
  final root = hierarchy<_FlareBubble?>(
    null,
    (d) => d == null ? _flareBubbles : null,
  )..sum((d) => d?.value ?? 0);

  final layout = pack<_FlareBubble?>(
    size: (math.max(1, size.width), math.max(1, size.height)),
    paddingConst: padding,
  );
  return layout(root);
}

/// Live miniature thumbnail for the Bubble chart gallery card.
class const BubbleChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BubbleChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BubbleChartThumbnailPainter());
  }
}

class _BubbleChartThumbnailPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    final inner = Size(
      math.max(1, size.width - pad * 2),
      math.max(1, size.height - pad * 2),
    );
    final root = _computePack(inner, padding: 1.5);
    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final leaf in root.leaves()) {
      final datum = leaf.data;
      if (datum == null || leaf.r <= 0.5) continue;
      fillPaint.color = _groupColor(datum.group).withValues(alpha: 0.78);
      canvas.drawCircle(Offset(pad + leaf.x, pad + leaf.y), leaf.r, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubbleChartThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive flat circle-packed Flare bubble chart (`@d3/bubble-chart/2`).
class const BubbleChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BubbleChartPage].
  this;

  @override
  State<BubbleChartPage> createState() => _BubbleChartPageState();
}

class _BubbleChartPageState() extends State<BubbleChartPage> {
  double _padding = 3;
  bool _showValues = true;
  final ValueNotifier<String?> _hoveredId = ValueNotifier<String?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Padding',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(
                    width: 150,
                    child: Slider(
                      value: _padding,
                      max: 12,
                      divisions: 24,
                      label: '${_padding.toStringAsFixed(1)} px',
                      onChanged: (v) => setState(() => _padding = v),
                    ),
                  ),
                  Text(
                    '${_padding.toStringAsFixed(1)} px',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(fontFamily: 'monospace'),
                  ),
                ],
              ),
              FilterChip(
                label: const Text('Show byte counts'),
                selected: _showValues,
                onSelected: (v) => setState(() => _showValues = v),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final group in _groups)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: _groupColor(group),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      group,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredId,
        builder: (context, id, _) {
          if (id == null) {
            return Text(
              'Hover or tap any bubble to inspect its Flare class path, '
              'package group, and byte weight (${_flareBubbles.length} '
              'modules).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final item = _flareBubbles.firstWhere((b) => b.id == id);
          return Wrap(
            spacing: 12,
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
                      color: _groupColor(item.group),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.id,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                '${_valFmt(item.value)} B',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_pctFmt(item.value / _totalValue)} of total',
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
          const pad = 12.0;
          final innerSize = Size(
            math.max(40, size.width - pad * 2),
            math.max(40, size.height - pad * 2),
          );
          final root = _computePack(innerSize, padding: _padding);
          final leaves = root.leaves();

          void hitTest(Offset local) {
            final lx = local.dx - pad;
            final ly = local.dy - pad;
            for (final leaf in leaves) {
              final datum = leaf.data;
              if (datum == null) continue;
              final dx = lx - leaf.x;
              final dy = ly - leaf.y;
              if (dx * dx + dy * dy <= leaf.r * leaf.r) {
                _hoveredId.value = datum.id;
                return;
              }
            }
            _hoveredId.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredId.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _BubbleChartPainter(
                  leaves: leaves,
                  padding: pad,
                  showValues: _showValues,
                  hoveredId: _hoveredId,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, pack), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _BubbleChartPainter({
  required final List<HierarchyCircularNode<_FlareBubble?>> leaves,
  required final double padding,
  required final bool showValues,
  required final ValueNotifier<String?> hoveredId,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredId);

  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  /// Splits CamelCase class names into clean stacked lines inside a circle.
  static List<String> _splitCamel(String name) {
    final words = <String>[];
    var start = 0;
    for (var i = 1; i < name.length; i++) {
      final isUpper = name.codeUnitAt(i) >= 65 && name.codeUnitAt(i) <= 90;
      final prevLower =
          name.codeUnitAt(i - 1) >= 97 && name.codeUnitAt(i - 1) <= 122;
      if (isUpper && prevLower) {
        words.add(name.substring(start, i));
        start = i;
      }
    }
    words.add(name.substring(start));
    return words;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(padding, padding);

    final hovered = hoveredId.value;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = colorScheme.onSurface;

    for (final leaf in leaves) {
      final datum = leaf.data;
      if (datum == null || leaf.r <= 1) continue;
      final base = _groupColor(datum.group);
      final isHovered = hovered == datum.id;
      final center = Offset(leaf.x, leaf.y);

      fillPaint.color = base.withValues(
        alpha: isHovered ? 0.94 : (hovered == null ? 0.72 : 0.42),
      );
      canvas.drawCircle(center, leaf.r, fillPaint);
      if (isHovered) {
        canvas.drawCircle(center, leaf.r, borderPaint);
      }

      if (leaf.r >= 22) {
        final clipPath = Path()
          ..addOval(Rect.fromCircle(center: center, radius: leaf.r - 2));
        canvas
          ..save()
          ..clipPath(clipPath);

        final words = _splitCamel(datum.shortName);
        final fontSize = (leaf.r * 0.25).clamp(9.0, 12.5);
        final lines = <TextSpan>[
          for (var i = 0; i < words.length; i++)
            TextSpan(
              text: i == words.length - 1 ? words[i] : '${words[i]}\n',
              style: TextStyle(
                color: Colors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          if (showValues && leaf.r >= 28)
            TextSpan(
              text: '\n${_valFmt(datum.value)}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.84),
                fontSize: math.max(8.5, fontSize - 1.5),
                fontFamily: 'monospace',
                height: 1.25,
              ),
            ),
        ];

        final tp = TextPainter(
          text: TextSpan(children: lines),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: leaf.r * 1.85);
        tp.paint(
          canvas,
          Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
        );

        canvas.restore();
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BubbleChartPainter oldDelegate) =>
      leaves != oldDelegate.leaves ||
      showValues != oldDelegate.showValues ||
      colorScheme != oldDelegate.colorScheme;
}
