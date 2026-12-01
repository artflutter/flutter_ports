// Original code, not ported from D3: Cascaded Treemap (@d3/cascaded-treemap).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _CascadeNode(
  final String name, {
  final double? value,
  final List<_CascadeNode> children = const [],
});

const _CascadeNode _cascadeData = _CascadeNode(
  'flare',
  children: [
    _CascadeNode(
      'vis',
      children: [
        _CascadeNode(
          'operator',
          children: [
            _CascadeNode('layout', value: 6200),
            _CascadeNode('encoder', value: 4100),
            _CascadeNode('filter', value: 2900),
            _CascadeNode('label', value: 3300),
          ],
        ),
        _CascadeNode(
          'data',
          children: [
            _CascadeNode('DataList', value: 4800),
            _CascadeNode('NodeSprite', value: 3700),
            _CascadeNode('EdgeSprite', value: 2600),
            _CascadeNode('ScaleBinding', value: 3100),
          ],
        ),
        _CascadeNode(
          'controls',
          children: [
            _CascadeNode('DragControl', value: 2400),
            _CascadeNode('HoverControl', value: 2100),
            _CascadeNode('PanZoomControl', value: 3600),
          ],
        ),
      ],
    ),
    _CascadeNode(
      'analytics',
      children: [
        _CascadeNode(
          'cluster',
          children: [
            _CascadeNode('Agglomerative', value: 3938),
            _CascadeNode('Community', value: 3812),
            _CascadeNode('MergeEdge', value: 1743),
          ],
        ),
        _CascadeNode(
          'graph',
          children: [
            _CascadeNode('Betweenness', value: 3534),
            _CascadeNode('LinkDistance', value: 5731),
            _CascadeNode('ShortestPaths', value: 4914),
          ],
        ),
        _CascadeNode(
          'optimization',
          children: [
            _CascadeNode('AspectRatio', value: 4240),
            _CascadeNode('Simplex', value: 2850),
          ],
        ),
      ],
    ),
    _CascadeNode(
      'scale',
      children: [
        _CascadeNode(
          'quantitative',
          children: [
            _CascadeNode('LinearScale', value: 4100),
            _CascadeNode('LogScale', value: 3150),
            _CascadeNode('QuantileScale', value: 2450),
          ],
        ),
        _CascadeNode(
          'temporal',
          children: [
            _CascadeNode('TimeScale', value: 3800),
            _CascadeNode('UtcScale', value: 2200),
          ],
        ),
      ],
    ),
    _CascadeNode(
      'animate',
      children: [
        _CascadeNode('Easing', value: 5100),
        _CascadeNode('Interpolator', value: 4600),
        _CascadeNode('Transitioner', value: 3900),
        _CascadeNode('Tween', value: 2700),
      ],
    ),
    _CascadeNode(
      'physics',
      children: [
        _CascadeNode('DragForce', value: 2800),
        _CascadeNode('GravityForce', value: 3400),
        _CascadeNode('NBodyForce', value: 5400),
        _CascadeNode('SpringForce', value: 3100),
      ],
    ),
  ],
);

enum _CascadePalette(final String label) {
  magma('Magma'),
  ylGnBu('YlGnBu'),
}

final Color Function(double) _magmaUi = interpolateMagma
    .toUiColorInterpolator();
final Color Function(double) _ylGnBuUi = interpolateYlGnBu
    .toUiColorInterpolator();

Color _depthColor(int depth, int maxDepth, _CascadePalette palette) {
  final t = maxDepth <= 0 ? 0.5 : (depth / maxDepth).clamp(0.0, 1.0);
  return switch (palette) {
    _CascadePalette.magma => _magmaUi(0.92 - t * 0.62),
    _CascadePalette.ylGnBu => _ylGnBuUi(0.18 + t * 0.72),
  };
}

Color _contrastText(Color bg) =>
    bg.computeLuminance() > 0.44 ? const Color(0xFF14171F) : Colors.white;

String _nodePath(HierarchyNode<_CascadeNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

HierarchyRectangularNode<_CascadeNode> _computeCascadedTreemap(
  Size size, {
  required double cascadeOffset,
  required double headerHeight,
}) {
  final root =
      hierarchy<_CascadeNode>(
          _cascadeData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  final maxDepth = root.height;
  final reserve = math.max<double>(0, maxDepth * cascadeOffset);
  final layoutW = math.max<double>(24, size.width - reserve);
  final layoutH = math.max<double>(24, size.height - reserve);

  // Shift each depth level diagonally downward-right so nested tiles cascade
  // like elevated cards, matching @d3/cascaded-treemap.
  return treemap<_CascadeNode>(
    size: (layoutW, layoutH),
    round: true,
    paddingInnerConst: 2,
    paddingOuterConst: 3,
    paddingTopConst: headerHeight,
  )(root)..eachBefore((node) {
    final shift = node.depth * cascadeOffset;
    node
      ..x0 += shift
      ..y0 += shift
      ..x1 += shift
      ..y1 += shift;
  });
}

/// Live miniature thumbnail for the Cascaded Treemap gallery card.
class const CascadedTreemapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CascadedTreemapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CascadedTreemapThumbnailPainter());
  }
}

class _CascadedTreemapThumbnailPainter() extends CustomPainter {
  static Size? _cachedSize;
  static List<(Color, Path, Path)> _layers = const [];

  /// One (fill color, shadow path, fill path) layer per depth: all tiles of a
  /// depth share their color and never overlap, so a depth draws as one
  /// shadow and one fill, in the order of the levels.
  static List<(Color, Path, Path)> _layersFor(Size size) {
    if (size == _cachedSize) return _layers;
    const pad = 6.0;
    final inner = Size(
      math.max(24, size.width - pad * 2),
      math.max(24, size.height - pad * 2),
    );
    final root = _computeCascadedTreemap(
      inner,
      cascadeOffset: 3,
      headerHeight: 5,
    );
    final maxDepth = root.height;
    final shadows = <int, Path>{};
    final fills = <int, Path>{};
    for (final node in root.descendants()) {
      if (node.depth == 0) continue;
      final w = node.x1 - node.x0;
      final h = node.y1 - node.y0;
      if (w <= 1 || h <= 1) continue;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(node.x0 + pad, node.y0 + pad, w, h),
        const Radius.circular(2),
      );
      (shadows[node.depth] ??= Path()).addRRect(
        rrect.shift(const Offset(1, 1.5)),
      );
      (fills[node.depth] ??= Path()).addRRect(rrect);
    }
    final depths = fills.keys.toList()..sort();
    _cachedSize = size;
    return _layers = [
      for (final d in depths)
        (
          _depthColor(d, maxDepth, _CascadePalette.magma),
          shadows[d]!,
          fills[d]!,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()
      ..color = const Color(0x30000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final fillPaint = Paint()..style = PaintingStyle.fill;

    // The thin white tile outlines are invisible at card size.
    for (final (color, shadow, fill) in _layersFor(size)) {
      fillPaint.color = color;
      canvas
        ..drawPath(shadow, shadowPaint)
        ..drawPath(fill, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CascadedTreemapThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive Cascaded Treemap visualization (`@d3/cascaded-treemap`).
class const CascadedTreemapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CascadedTreemapPage].
  this;

  @override
  State<CascadedTreemapPage> createState() => _CascadedTreemapPageState();
}

class _CascadedTreemapPageState() extends State<CascadedTreemapPage> {
  _CascadePalette _palette = _CascadePalette.magma;
  double _cascadeOffset = 7;
  final ValueNotifier<_CascadeHover?> _hovered = ValueNotifier<_CascadeHover?>(
    null,
  );
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Color scale',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final p in _CascadePalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          const SizedBox(width: 8),
          Text(
            'Cascade offset: ${_cascadeOffset.toStringAsFixed(0)} px',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(
            width: 150,
            child: Slider(
              value: _cascadeOffset,
              min: 2,
              max: 14,
              divisions: 12,
              onChanged: (v) => setState(() => _cascadeOffset = v),
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_CascadeHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Hover or tap any cascaded level to inspect its depth, '
              'hierarchy path, and cumulative size.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                info.path,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'depth ${info.depth}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
              Text(
                '${_valFmt(info.value)} B',
                style: theme.textTheme.labelLarge?.copyWith(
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
          const pad = 16.0;
          final innerSize = Size(
            math.max(60, size.width - pad * 2),
            math.max(60, size.height - pad * 2),
          );
          final root = _computeCascadedTreemap(
            innerSize,
            cascadeOffset: _cascadeOffset,
            headerHeight: 19,
          );
          final nodes = root.descendants();

          void hitTest(Offset local) {
            final lx = local.dx - pad;
            final ly = local.dy - pad;
            for (var i = nodes.length - 1; i >= 0; --i) {
              final n = nodes[i];
              if (n.depth == 0) continue;
              if (lx >= n.x0 && lx <= n.x1 && ly >= n.y0 && ly <= n.y1) {
                _hovered.value = _CascadeHover(
                  path: _nodePath(n),
                  depth: n.depth,
                  value: n.value ?? 0,
                );
                return;
              }
            }
            _hovered.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _CascadedTreemapPainter(
                  root: root,
                  padding: pad,
                  palette: _palette,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, treemap), '
          'flutter_d3_scale_chromatic_port (interpolateMagma, '
          'interpolateYlGnBu), and flutter_d3_format_port.',
    );
  }
}

final class const _CascadeHover({
  required final String path,
  required final int depth,
  required final double value,
});

class _CascadedTreemapPainter({
  required final HierarchyRectangularNode<_CascadeNode> root,
  required final double padding,
  required final _CascadePalette palette,
  required final ValueNotifier<_CascadeHover?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(padding, padding);

    final maxDepth = root.height;
    final hoveredPath = hovered.value?.path;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final hoverBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = colorScheme.primary;

    for (final node in root.descendants()) {
      if (node.depth == 0) continue;
      final w = node.x1 - node.x0;
      final h = node.y1 - node.y0;
      if (w <= 1 || h <= 1) continue;

      final rect = Rect.fromLTWH(node.x0, node.y0, w, h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));

      // Per-depth soft drop shadow giving each level physical elevation.
      final blur = 2.0 + node.depth * 1.4;
      final shadowOffset = Offset(
        1.2 + node.depth * 0.4,
        2.0 + node.depth * 0.5,
      );
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.14 + node.depth * 0.04)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      canvas.drawRRect(rrect.shift(shadowOffset), shadowPaint);

      final path = _nodePath(node);
      final isHovered = hoveredPath == path;
      final base = _depthColor(node.depth, maxDepth, palette);
      final dimmed = hoveredPath != null && !isHovered;

      fillPaint.color = dimmed ? base.withValues(alpha: 0.65) : base;
      borderPaint.color = _contrastText(base).withValues(alpha: 0.28);

      canvas
        ..drawRRect(rrect, fillPaint)
        ..drawRRect(rrect, borderPaint);

      if (isHovered) {
        canvas.drawRRect(rrect, hoverBorder);
      }

      final textColor = _contrastText(base);
      final isInternal = node.children != null;
      if (isInternal && w > 48 && h > 18) {
        TextPainter(
            text: TextSpan(
              text: '${node.data.name}  ${_valFmt(node.value ?? 0)}',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.92),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: w - 10)
          ..paint(canvas, Offset(node.x0 + 6, node.y0 + 3));
      } else if (!isInternal && w > 38 && h > 18) {
        TextPainter(
            text: TextSpan(
              text: node.data.name,
              style: TextStyle(
                color: textColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: w - 8)
          ..paint(canvas, Offset(node.x0 + 5, node.y0 + 4));

        if (h > 34) {
          TextPainter(
              text: TextSpan(
                text: _valFmt(node.value ?? 0),
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.78),
                  fontSize: 9.5,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
              maxLines: 1,
              ellipsis: '…',
            )
            ..layout(maxWidth: w - 8)
            ..paint(canvas, Offset(node.x0 + 5, node.y0 + 18));
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CascadedTreemapPainter oldDelegate) =>
      root != oldDelegate.root ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme;
}
