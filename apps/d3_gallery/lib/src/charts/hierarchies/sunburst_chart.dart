// Original code, not ported from D3: Sunburst (@d3/sunburst/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _SunburstNode(
  final String name, {
  final double? value,
  final List<_SunburstNode> children = const [],
});

const _SunburstNode _flareSunburstTree = _SunburstNode(
  'flare',
  children: [
    _SunburstNode(
      'vis',
      children: [
        _SunburstNode(
          'operator',
          children: [
            _SunburstNode(
              'layout',
              children: [
                _SunburstNode('AxisLayout', value: 6725),
                _SunburstNode('CirclePacking', value: 12003),
                _SunburstNode('ForceDirected', value: 10411),
                _SunburstNode('IcicleTree', value: 4864),
                _SunburstNode('RadialTree', value: 9354),
                _SunburstNode('Treemap', value: 9191),
              ],
            ),
            _SunburstNode(
              'encoder',
              children: [
                _SunburstNode('ColorEncoder', value: 3179),
                _SunburstNode('PropertyEncoder', value: 4138),
                _SunburstNode('ShapeEncoder', value: 1690),
                _SunburstNode('SizeEncoder', value: 1830),
              ],
            ),
            _SunburstNode(
              'filter',
              children: [
                _SunburstNode('FisheyeTree', value: 5219),
                _SunburstNode('GraphDistance', value: 3165),
                _SunburstNode('Visibility', value: 3509),
              ],
            ),
          ],
        ),
        _SunburstNode(
          'data',
          children: [
            _SunburstNode('DataList', value: 19788),
            _SunburstNode('DataSprite', value: 10349),
            _SunburstNode('EdgeSprite', value: 3301),
            _SunburstNode('NodeSprite', value: 19382),
            _SunburstNode('TreeBuilder', value: 9930),
          ],
        ),
      ],
    ),
    _SunburstNode(
      'analytics',
      children: [
        _SunburstNode(
          'cluster',
          children: [
            _SunburstNode('Agglomerative', value: 3938),
            _SunburstNode('Community', value: 3812),
            _SunburstNode('Hierarchical', value: 6714),
            _SunburstNode('MergeEdge', value: 743),
          ],
        ),
        _SunburstNode(
          'graph',
          children: [
            _SunburstNode('Betweenness', value: 3534),
            _SunburstNode('LinkDistance', value: 5731),
            _SunburstNode('MaxFlowMinCut', value: 7840),
            _SunburstNode('ShortestPaths', value: 5914),
            _SunburstNode('SpanningTree', value: 3416),
          ],
        ),
        _SunburstNode(
          'optimization',
          children: [_SunburstNode('AspectRatioBanker', value: 7074)],
        ),
      ],
    ),
    _SunburstNode(
      'animate',
      children: [
        _SunburstNode('Easing', value: 17010),
        _SunburstNode('Interpolator', value: 8746),
        _SunburstNode('Scheduler', value: 5593),
        _SunburstNode('Transition', value: 9201),
        _SunburstNode('Tween', value: 6006),
      ],
    ),
    _SunburstNode(
      'physics',
      children: [
        _SunburstNode('DragForce', value: 1082),
        _SunburstNode('GravityForce', value: 1336),
        _SunburstNode('NBodyForce', value: 10498),
        _SunburstNode('Particle', value: 2822),
        _SunburstNode('Simulation', value: 9983),
        _SunburstNode('SpringForce', value: 1681),
      ],
    ),
    _SunburstNode(
      'scale',
      children: [
        _SunburstNode('LinearScale', value: 4206),
        _SunburstNode('LogScale', value: 3151),
        _SunburstNode('OrdinalScale', value: 3770),
        _SunburstNode('QuantileScale', value: 2435),
        _SunburstNode('TimeScale', value: 5833),
      ],
    ),
    _SunburstNode(
      'query',
      children: [
        _SunburstNode('Aggregate', value: 1616),
        _SunburstNode('Expression', value: 5130),
        _SunburstNode('Query', value: 13896),
        _SunburstNode('Range', value: 1594),
        _SunburstNode('Variable', value: 1124),
      ],
    ),
    _SunburstNode(
      'display',
      children: [
        _SunburstNode('DirtySprite', value: 8833),
        _SunburstNode('LineSprite', value: 1732),
        _SunburstNode('RectSprite', value: 3623),
        _SunburstNode('TextSprite', value: 10066),
      ],
    ),
  ],
);

enum _SunburstPalette(final String label) {
  rainbow('Rainbow'),
  tableau10('Tableau 10'),
}

HierarchyRectangularNode<_SunburstNode> _computeSunburst(double radius) {
  final root =
      hierarchy<_SunburstNode>(
          _flareSunburstTree,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  final layout = partition<_SunburstNode>(
    size: (2 * math.pi, math.max<double>(1, radius)),
  );
  return layout(root);
}

int _topCategoryIndex(HierarchyNode<_SunburstNode> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
}

Color _sunburstColor(
  HierarchyRectangularNode<_SunburstNode> node,
  int topCount,
  _SunburstPalette mode,
  List<Color> tableau,
  Color Function(double) rainbow,
) {
  final idx = _topCategoryIndex(node);
  final base = switch (mode) {
    _SunburstPalette.rainbow => rainbow(
      topCount <= 1 ? 0 : idx / (topCount + 1),
    ),
    _SunburstPalette.tableau10 => tableau[idx % tableau.length],
  };
  final depthFactor = switch (node.depth) {
    <= 1 => 0.92,
    2 => 0.76,
    3 => 0.62,
    _ => 0.50,
  };
  return base.withValues(alpha: depthFactor);
}

String _sunburstKey(HierarchyNode<_SunburstNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

/// Live miniature thumbnail for the Sunburst gallery card.
class const SunburstThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SunburstThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _SunburstThumbnailPainter());
  }
}

class _SunburstThumbnailPainter() extends CustomPainter {
  static final List<Color> _tableau = schemeTableau10.toUiColors();
  static final Color Function(double) _rainbow = interpolateRainbow
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.45;
    final root = _computeSunburst(radius);
    final topCount = root.children?.length ?? 1;

    final arcGen = arc<HierarchyRectangularNode<_SunburstNode>>()
      ..startAngle = ((d) => d.x0)
      ..endAngle = ((d) => d.x1)
      ..padAngle = ((d) => math.min((d.x1 - d.x0) / 2, 0.008))
      ..padRadiusConst(radius / 2)
      ..innerRadius = ((d) => d.y0)
      ..outerRadius = ((d) => math.max<double>(d.y0, d.y1 - 1));

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final node in root.descendants()) {
      if (node.depth == 0) continue;
      fillPaint.color = _sunburstColor(
        node,
        topCount,
        _SunburstPalette.rainbow,
        _tableau,
        _rainbow,
      );
      canvas.drawPath(arcGen.toUiPath(node), fillPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SunburstThumbnailPainter oldDelegate) => false;
}

/// Interactive Sunburst visualization (`@d3/sunburst/2`).
class const SunburstPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SunburstPage].
  this;

  @override
  State<SunburstPage> createState() => _SunburstPageState();
}

class _SunburstPageState() extends State<SunburstPage> {
  _SunburstPalette _palette = _SunburstPalette.rainbow;
  bool _showLabels = true;
  final ValueNotifier<String?> _hoveredKey = ValueNotifier<String?>(null);
  final ValueNotifier<double?> _hoveredValue = ValueNotifier<double?>(null);
  final ValueNotifier<double?> _hoveredShare = ValueNotifier<double?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredKey.dispose();
    _hoveredValue.dispose();
    _hoveredShare.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Palette',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _SunburstPalette.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _palette == mode,
              onSelected: (_) => setState(() => _palette = mode),
            ),
          const SizedBox(width: 4),
          FilterChip(
            label: const Text('Radial labels'),
            selected: _showLabels,
            onSelected: (v) => setState(() => _showLabels = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredKey,
        builder: (context, path, _) {
          if (path == null) {
            return Text(
              'Hover or tap any arc segment to highlight its ancestor trail '
              'and share of total size.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final val = _hoveredValue.value ?? 0;
          final share = _hoveredShare.value ?? 0;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                path.replaceAll(' / ', ' › '),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_valFmt(val)} B (${_pctFmt(share)})',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final radius = math.max<double>(
            60,
            math.min(size.width, size.height) * 0.46,
          );
          final root = _computeSunburst(radius);
          final total = root.value ?? 1;
          final center = Offset(size.width / 2, size.height / 2);

          void hitTest(Offset local) {
            final p = local - center;
            final dist = p.distance;
            var angle = math.atan2(p.dy, p.dx) + math.pi / 2;
            if (angle < 0) angle += 2 * math.pi;

            for (final node in root.descendants()) {
              if (node.depth == 0) continue;
              if (dist >= node.y0 &&
                  dist <= node.y1 &&
                  angle >= node.x0 &&
                  angle <= node.x1) {
                _hoveredKey.value = _sunburstKey(node);
                _hoveredValue.value = node.value ?? 0;
                _hoveredShare.value = (node.value ?? 0) / total;
                return;
              }
            }
            _hoveredKey.value = null;
            _hoveredValue.value = null;
            _hoveredShare.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hoveredKey.value = null;
              _hoveredValue.value = null;
              _hoveredShare.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _SunburstPainter(
                  root: root,
                  radius: radius,
                  paletteMode: _palette,
                  showLabels: _showLabels,
                  hoveredKey: _hoveredKey,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, partition), '
          'flutter_d3_shape_port (arc), flutter_d3_scale_chromatic_port '
          '(interpolateRainbow, schemeTableau10), and flutter_d3_format_port.',
    );
  }
}

class _SunburstPainter({
  required final HierarchyRectangularNode<_SunburstNode> root,
  required final double radius,
  required final _SunburstPalette paletteMode,
  required final bool showLabels,
  required final ValueNotifier<String?> hoveredKey,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredKey);

  static final List<Color> _tableau = schemeTableau10.toUiColors();
  static final Color Function(double) _rainbow = interpolateRainbow
      .toUiColorInterpolator();
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredKey.value;
    HierarchyRectangularNode<_SunburstNode>? hoveredNode;
    final trailKeys = <String>{};
    if (hovered != null) {
      for (final node in root.descendants()) {
        if (_sunburstKey(node) == hovered) {
          hoveredNode = node;
          for (final anc in node.ancestors()) {
            trailKeys.add(_sunburstKey(anc));
          }
          break;
        }
      }
    }

    final topCount = root.children?.length ?? 1;
    final arcGen = arc<HierarchyRectangularNode<_SunburstNode>>()
      ..startAngle = ((d) => d.x0)
      ..endAngle = ((d) => d.x1)
      ..padAngle = ((d) => math.min((d.x1 - d.x0) / 2, 0.005))
      ..padRadiusConst(radius / 2)
      ..innerRadius = ((d) => d.y0)
      ..outerRadius = ((d) => math.max<double>(d.y0, d.y1 - 1.2));

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = colorScheme.onSurface;

    for (final node in root.descendants()) {
      if (node.depth == 0) continue;
      final key = _sunburstKey(node);
      final inTrail = trailKeys.contains(key);
      var color = _sunburstColor(
        node,
        topCount,
        paletteMode,
        _tableau,
        _rainbow,
      );
      if (hovered != null) {
        color = inTrail
            ? color.withValues(alpha: math.min(1, color.a + 0.14))
            : color.withValues(alpha: color.a * 0.28);
      }
      fillPaint.color = color;
      final path = arcGen.toUiPath(node);
      canvas.drawPath(path, fillPaint);

      if (hovered == key) {
        canvas.drawPath(path, strokePaint);
      }
    }

    // Radial arc labels for sufficiently spacious segments.
    if (showLabels) {
      for (final node in root.descendants()) {
        if (node.depth == 0) continue;
        final span = node.x1 - node.x0;
        final midR = (node.y0 + node.y1) * 0.5;
        final arcLen = span * midR;
        final thickness = node.y1 - node.y0;
        if (arcLen < 12 || thickness < 24) continue;

        final key = _sunburstKey(node);
        final inTrail = trailKeys.contains(key);
        final midAngle = (node.x0 + node.x1) * 0.5;
        final flip = midAngle >= math.pi;

        final tp = TextPainter(
          text: TextSpan(
            text: node.data.name,
            style: TextStyle(
              color: hovered == null || inTrail
                  ? colorScheme.onSurface
                  : colorScheme.onSurface.withValues(alpha: 0.25),
              fontSize: node.depth == 1 ? 10.5 : 9.2,
              fontWeight: inTrail ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: math.max<double>(16, thickness - 8));

        canvas
          ..save()
          ..rotate(midAngle - math.pi / 2)
          ..translate(midR, 0);
        if (flip) {
          canvas.rotate(math.pi);
        }
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }

    // Center summary readout inside the hole (depth 0 ring).
    final total = root.value ?? 1;
    final centerPrimary = hoveredNode != null
        ? _pctFmt((hoveredNode.value ?? 0) / total)
        : _valFmt(total);
    final centerSecondary = hoveredNode?.data.name ?? 'flare total';
    final innerHole = (root.y1 - 8).clamp(24.0, radius * 0.35);

    final primaryTp = TextPainter(
      text: TextSpan(
        text: centerPrimary,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: innerHole * 1.8);

    final secondaryTp = TextPainter(
      text: TextSpan(
        text: centerSecondary,
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: innerHole * 1.8);

    primaryTp.paint(
      canvas,
      Offset(-primaryTp.width / 2, -primaryTp.height + 1),
    );
    secondaryTp.paint(canvas, Offset(-secondaryTp.width / 2, 3));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SunburstPainter oldDelegate) =>
      root != oldDelegate.root ||
      paletteMode != oldDelegate.paletteMode ||
      showLabels != oldDelegate.showLabels ||
      colorScheme != oldDelegate.colorScheme;
}
