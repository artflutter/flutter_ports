// Original code, not ported from D3: Nested Treemap (@d3/nested-treemap).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _NestedNode(
  final String name, {
  final double? value,
  final List<_NestedNode> children = const [],
});

const _NestedNode _nestedData = _NestedNode(
  'd3',
  children: [
    _NestedNode(
      'vis',
      children: [
        _NestedNode(
          'layout',
          children: [
            _NestedNode('treemap', value: 4900),
            _NestedNode('pack', value: 4200),
            _NestedNode('partition', value: 3100),
            _NestedNode('tree', value: 3800),
            _NestedNode('cluster', value: 2700),
          ],
        ),
        _NestedNode(
          'shape',
          children: [
            _NestedNode('arc', value: 4300),
            _NestedNode('line', value: 3500),
            _NestedNode('area', value: 3200),
            _NestedNode('stack', value: 2900),
          ],
        ),
      ],
    ),
    _NestedNode(
      'geo',
      children: [
        _NestedNode(
          'projection',
          children: [
            _NestedNode('albers', value: 5200),
            _NestedNode('mercator', value: 4100),
            _NestedNode('orthographic', value: 3600),
            _NestedNode('equalEarth', value: 2950),
          ],
        ),
        _NestedNode(
          'stream',
          children: [
            _NestedNode('clip', value: 4400),
            _NestedNode('resample', value: 3300),
            _NestedNode('bounds', value: 2400),
          ],
        ),
      ],
    ),
    _NestedNode(
      'scale',
      children: [
        _NestedNode(
          'continuous',
          children: [
            _NestedNode('linear', value: 4500),
            _NestedNode('log', value: 3100),
            _NestedNode('symlog', value: 2500),
            _NestedNode('pow', value: 2300),
          ],
        ),
        _NestedNode(
          'ordinal',
          children: [
            _NestedNode('band', value: 3700),
            _NestedNode('point', value: 2600),
            _NestedNode('diverging', value: 2900),
          ],
        ),
      ],
    ),
    _NestedNode(
      'color',
      children: [
        _NestedNode(
          'spaces',
          children: [
            _NestedNode('rgb', value: 2900),
            _NestedNode('lab', value: 3600),
            _NestedNode('hcl', value: 3200),
          ],
        ),
        _NestedNode(
          'chromatic',
          children: [
            _NestedNode('viridis', value: 3900),
            _NestedNode('magma', value: 3400),
            _NestedNode('tableau10', value: 2600),
          ],
        ),
      ],
    ),
  ],
);

enum _NestedTile(final String label) {
  squarify('Squarify'),
  binary('Binary'),
  sliceDice('Slice & Dice'),
}

final Color Function(double) _magmaUi = interpolateMagma
    .toUiColorInterpolator();

Color _nestedDepthColor(int depth, int maxDepth) {
  final t = maxDepth <= 0 ? 0.5 : (depth / maxDepth).clamp(0.0, 1.0);
  return _magmaUi(0.92 - t * 0.54);
}

Color _nestedTextColor(Color bg) =>
    bg.computeLuminance() > 0.45 ? const Color(0xFF14171F) : Colors.white;

String _breadcrumb(HierarchyNode<_NestedNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' › ');

HierarchyRectangularNode<_NestedNode> _computeNestedTreemap(
  Size size, {
  required _NestedTile tileMode,
  required double paddingTop,
  required double paddingOuter,
  required double paddingInner,
}) {
  final root =
      hierarchy<_NestedNode>(
          _nestedData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  final tile = switch (tileMode) {
    _NestedTile.squarify => treemapSquarify.call<_NestedNode>,
    _NestedTile.binary => treemapBinary<_NestedNode>,
    _NestedTile.sliceDice => treemapSliceDice<_NestedNode>,
  };

  return treemap<_NestedNode>(
    tile: tile,
    size: (math.max(1, size.width), math.max(1, size.height)),
    round: true,
    paddingOuterConst: paddingOuter,
    paddingTopConst: paddingTop,
    paddingInnerConst: paddingInner,
  )(root);
}

/// Live miniature thumbnail for the Nested Treemap gallery card.
class const NestedTreemapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [NestedTreemapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _NestedTreemapThumbnailPainter());
  }
}

class _NestedTreemapThumbnailPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final root = _computeNestedTreemap(
      size,
      tileMode: _NestedTile.squarify,
      paddingTop: 6,
      paddingOuter: 2,
      paddingInner: 1.5,
    );
    final maxDepth = root.height;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = Colors.white.withValues(alpha: 0.4);

    for (final node in root.descendants()) {
      final w = node.x1 - node.x0;
      final h = node.y1 - node.y0;
      if (w <= 0.8 || h <= 0.8) continue;
      fillPaint.color = _nestedDepthColor(node.depth, maxDepth);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(node.x0, node.y0, w, h),
        const Radius.circular(2),
      );
      canvas
        ..drawRRect(rrect, fillPaint)
        ..drawRRect(rrect, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _NestedTreemapThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive Nested Treemap visualization (`@d3/nested-treemap`).
class const NestedTreemapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [NestedTreemapPage].
  this;

  @override
  State<NestedTreemapPage> createState() => _NestedTreemapPageState();
}

class _NestedTreemapPageState() extends State<NestedTreemapPage> {
  _NestedTile _tile = _NestedTile.squarify;
  final ValueNotifier<_NestedHover?> _hovered = ValueNotifier<_NestedHover?>(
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
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Tiling',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final mode in _NestedTile.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _tile == mode,
              onSelected: (_) => setState(() => _tile = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_NestedHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Hover or tap any nested group header or leaf tile to trace '
              'its breadcrumb path.',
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
                info.breadcrumb,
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
          const pad = 12.0;
          final innerSize = Size(
            math.max(60, size.width - pad * 2),
            math.max(60, size.height - pad * 2),
          );
          final root = _computeNestedTreemap(
            innerSize,
            tileMode: _tile,
            paddingTop: 18,
            paddingOuter: 4,
            paddingInner: 2,
          );
          final nodes = root.descendants();

          void hitTest(Offset local) {
            final lx = local.dx - pad;
            final ly = local.dy - pad;
            for (var i = nodes.length - 1; i >= 0; --i) {
              final n = nodes[i];
              if (lx >= n.x0 && lx <= n.x1 && ly >= n.y0 && ly <= n.y1) {
                final ancestorPaths = {
                  for (final a in n.ancestors()) _breadcrumb(a),
                };
                _hovered.value = _NestedHover(
                  breadcrumb: _breadcrumb(n),
                  depth: n.depth,
                  value: n.value ?? 0,
                  ancestorBreadcrumbs: ancestorPaths,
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
                painter: _NestedTreemapPainter(
                  root: root,
                  padding: pad,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, treemap with '
          'paddingTopConst: 18), flutter_d3_scale_chromatic_port '
          '(interpolateMagma), and flutter_d3_format_port.',
    );
  }
}

final class const _NestedHover({
  required final String breadcrumb,
  required final int depth,
  required final double value,
  required final Set<String> ancestorBreadcrumbs,
});

class _NestedTreemapPainter({
  required final HierarchyRectangularNode<_NestedNode> root,
  required final double padding,
  required final ValueNotifier<_NestedHover?> hovered,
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
    final info = hovered.value;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final headerPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final focusBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colorScheme.primary;

    for (final node in root.descendants()) {
      final w = node.x1 - node.x0;
      final h = node.y1 - node.y0;
      if (w <= 1 || h <= 1) continue;

      final crumb = _breadcrumb(node);
      final isExact = info?.breadcrumb == crumb;
      final isAncestor = info?.ancestorBreadcrumbs.contains(crumb) ?? false;
      final base = _nestedDepthColor(node.depth, maxDepth);
      final rect = Rect.fromLTWH(node.x0, node.y0, w, h);
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(node.children != null ? 5 : 3),
      );

      final alpha = info == null || isExact || isAncestor ? 1.0 : 0.62;
      fillPaint.color = base.withValues(alpha: alpha);
      borderPaint.color = _nestedTextColor(base).withValues(alpha: 0.25);

      canvas
        ..drawRRect(rrect, fillPaint)
        ..drawRRect(rrect, borderPaint);

      final textColor = _nestedTextColor(base);
      final isInternal = node.children != null;

      if (isInternal) {
        // Subtle tinted header strip at the top of every internal container.
        if (h >= 18) {
          headerPaint.color = Colors.black.withValues(alpha: 0.08);
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(node.x0, node.y0, w, 18),
              topLeft: const Radius.circular(5),
              topRight: const Radius.circular(5),
            ),
            headerPaint,
          );
        }
        if (w > 40 && h > 16) {
          final title = w > 96
              ? '${node.data.name}  (${_valFmt(node.value ?? 0)})'
              : node.data.name;
          TextPainter(
              text: TextSpan(
                text: title,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.94),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              textDirection: TextDirection.ltr,
              maxLines: 1,
              ellipsis: '…',
            )
            ..layout(maxWidth: w - 10)
            ..paint(canvas, Offset(node.x0 + 5, node.y0 + 2));
        }
      } else if (w > 34 && h > 18) {
        TextPainter(
            text: TextSpan(
              text: node.data.name,
              style: TextStyle(
                color: textColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: w - 8)
          ..paint(canvas, Offset(node.x0 + 4, node.y0 + 3));

        if (h > 32) {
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
            ..paint(canvas, Offset(node.x0 + 4, node.y0 + 16));
        }
      }

      if (isExact) {
        canvas.drawRRect(rrect, focusBorder);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NestedTreemapPainter oldDelegate) =>
      root != oldDelegate.root || colorScheme != oldDelegate.colorScheme;
}
