// Original code, not ported from D3: Circle Packing (@d3/pack/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _PackNode(
  final String name, {
  final double? value,
  final List<_PackNode> children = const [],
});

const _PackNode _packData = _PackNode(
  'd3',
  children: [
    _PackNode(
      'hierarchy',
      children: [
        _PackNode(
          'layouts',
          children: [
            _PackNode('treemap', value: 4200),
            _PackNode('pack', value: 3800),
            _PackNode('tree', value: 3300),
            _PackNode('cluster', value: 2400),
            _PackNode('partition', value: 2600),
          ],
        ),
        _PackNode(
          'traversal',
          children: [
            _PackNode('stratify', value: 2900),
            _PackNode('ancestors', value: 1600),
            _PackNode('descendants', value: 1850),
          ],
        ),
      ],
    ),
    _PackNode(
      'shape',
      children: [
        _PackNode(
          'curves',
          children: [
            _PackNode('basis', value: 2600),
            _PackNode('cardinal', value: 2300),
            _PackNode('catmullRom', value: 2950),
            _PackNode('monotone', value: 3400),
            _PackNode('natural', value: 2100),
          ],
        ),
        _PackNode(
          'generators',
          children: [
            _PackNode('arc', value: 4100),
            _PackNode('area', value: 3200),
            _PackNode('line', value: 3500),
            _PackNode('link', value: 2450),
            _PackNode('stack', value: 2800),
          ],
        ),
      ],
    ),
    _PackNode(
      'geo',
      children: [
        _PackNode('mercator', value: 3900),
        _PackNode('albersUsa', value: 4600),
        _PackNode('orthographic', value: 3100),
        _PackNode('equirectangular', value: 2200),
        _PackNode('stream', value: 3500),
        _PackNode('clip', value: 3750),
      ],
    ),
    _PackNode(
      'scales',
      children: [
        _PackNode('linear', value: 4000),
        _PackNode('log', value: 2800),
        _PackNode('pow', value: 2150),
        _PackNode('band', value: 3250),
        _PackNode('time', value: 3600),
        _PackNode('sequential', value: 2950),
      ],
    ),
    _PackNode(
      'color',
      children: [
        _PackNode('rgb', value: 2400),
        _PackNode('lab', value: 3100),
        _PackNode('hcl', value: 2800),
        _PackNode('viridis', value: 3300),
        _PackNode('interpolate', value: 3700),
      ],
    ),
  ],
);

enum _PackPalette(final String label) {
  gnBu('GnBu'),
  viridis('Viridis'),
}

final Color Function(double) _gnBuUi = interpolateGnBu.toUiColorInterpolator();
final Color Function(double) _viridisUi = interpolateViridis
    .toUiColorInterpolator();

Color _packDepthColor(int depth, int maxDepth, _PackPalette palette) {
  final t = maxDepth <= 0 ? 0.5 : (depth / maxDepth).clamp(0.0, 1.0);
  return switch (palette) {
    _PackPalette.gnBu => _gnBuUi(0.14 + t * 0.72),
    _PackPalette.viridis => _viridisUi(0.88 - t * 0.62),
  };
}

Color _packLabelColor(Color bg) =>
    bg.computeLuminance() > 0.44 ? const Color(0xFF14171F) : Colors.white;

String _packPath(HierarchyNode<_PackNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

HierarchyCircularNode<_PackNode> _computePack(
  double diameter, {
  required double padding,
}) {
  final root =
      hierarchy<_PackNode>(
          _packData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  return pack<_PackNode>(size: (diameter, diameter), paddingConst: padding)(
    root,
  );
}

/// Live miniature thumbnail for the Circle Packing gallery card.
class const CirclePackingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CirclePackingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CirclePackingThumbnailPainter());
  }
}

class _CirclePackingThumbnailPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final diameter = math.max<double>(
      24,
      math.min(size.width, size.height) - 10,
    );
    final root = _computePack(diameter, padding: 2);
    final maxDepth = root.height;
    final dx = (size.width - diameter) / 2;
    final dy = (size.height - diameter) / 2;

    canvas
      ..save()
      ..translate(dx, dy);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    for (final node in root.descendants()) {
      if (node.r < 0.8) continue;
      final base = _packDepthColor(node.depth, maxDepth, _PackPalette.gnBu);
      fillPaint.color = node.children == null
          ? base
          : base.withValues(alpha: 0.78);
      strokePaint.color = _packLabelColor(base).withValues(alpha: 0.28);
      final center = Offset(node.x, node.y);
      canvas
        ..drawCircle(center, node.r, fillPaint)
        ..drawCircle(center, node.r, strokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CirclePackingThumbnailPainter oldDelegate) =>
      false;
}

/// Interactive Circle Packing visualization (`@d3/pack/2`).
class const CirclePackingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CirclePackingPage].
  this;

  @override
  State<CirclePackingPage> createState() => _CirclePackingPageState();
}

class _CirclePackingPageState() extends State<CirclePackingPage> {
  _PackPalette _palette = _PackPalette.gnBu;
  double _padding = 4;
  final ValueNotifier<_PackHover?> _hovered = ValueNotifier<_PackHover?>(null);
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
      chartHeight: 520,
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
          for (final p in _PackPalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          const SizedBox(width: 8),
          Text(
            'Padding: ${_padding.toStringAsFixed(0)} px',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(
            width: 150,
            child: Slider(
              value: _padding,
              min: 1,
              max: 12,
              divisions: 11,
              onChanged: (v) => setState(() => _padding = v),
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_PackHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Hover or tap any nested circle to inspect its path, depth, '
              'and value.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final detail = info.childCount > 0
              ? '${info.childCount} children'
              : 'leaf';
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
                'depth ${info.depth} · $detail',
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
          final diameter = math.max<double>(
            60,
            math.min(size.width, size.height) - 24,
          );
          final offset = Offset(
            (size.width - diameter) / 2,
            (size.height - diameter) / 2,
          );
          final root = _computePack(diameter, padding: _padding);
          final nodes = root.descendants();

          void hitTest(Offset local) {
            final lx = local.dx - offset.dx;
            final ly = local.dy - offset.dy;
            // Search in reverse breadth-first order so deepest circle wins.
            for (var i = nodes.length - 1; i >= 0; --i) {
              final n = nodes[i];
              final dx = lx - n.x;
              final dy = ly - n.y;
              if (dx * dx + dy * dy <= n.r * n.r) {
                final ancestors = {for (final a in n.ancestors()) _packPath(a)};
                _hovered.value = _PackHover(
                  path: _packPath(n),
                  depth: n.depth,
                  value: n.value ?? 0,
                  childCount: n.children?.length ?? 0,
                  ancestorPaths: ancestors,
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
                painter: _CirclePackingPainter(
                  root: root,
                  origin: offset,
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
          'Built with flutter_d3_hierarchy_port (hierarchy, pack), '
          'flutter_d3_scale_chromatic_port (interpolateGnBu, '
          'interpolateViridis), and flutter_d3_format_port.',
    );
  }
}

final class const _PackHover({
  required final String path,
  required final int depth,
  required final double value,
  required final int childCount,
  required final Set<String> ancestorPaths,
});

class _CirclePackingPainter({
  required final HierarchyCircularNode<_PackNode> root,
  required final Offset origin,
  required final _PackPalette palette,
  required final ValueNotifier<_PackHover?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy);

    final maxDepth = root.height;
    final info = hovered.value;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()..style = PaintingStyle.stroke;

    for (final node in root.descendants()) {
      if (node.r < 1) continue;
      final path = _packPath(node);
      final isExact = info?.path == path;
      final isAncestor = info?.ancestorPaths.contains(path) ?? false;
      final base = _packDepthColor(node.depth, maxDepth, palette);
      final isLeaf = node.children == null;

      final dimmed = info != null && !isExact && !isAncestor;
      fillPaint.color = dimmed
          ? base.withValues(alpha: isLeaf ? 0.42 : 0.35)
          : base.withValues(alpha: isLeaf ? 0.94 : 0.85);
      strokePaint
        ..color = isExact
            ? colorScheme.primary
            : _packLabelColor(base).withValues(alpha: isAncestor ? 0.65 : 0.25)
        ..strokeWidth = isExact ? 2.4 : (isAncestor ? 1.4 : 0.9);

      final center = Offset(node.x, node.y);
      canvas
        ..drawCircle(center, node.r, fillPaint)
        ..drawCircle(center, node.r, strokePaint);
    }

    // Draw labels in a second pass so they are never occluded by sibling rings.
    for (final node in root.descendants()) {
      if (node.depth == 0 || node.r < 14) continue;
      final base = _packDepthColor(node.depth, maxDepth, palette);
      final textColor = _packLabelColor(base);
      final isLeaf = node.children == null;

      if (isLeaf && node.r >= 15) {
        final painter = TextPainter(
          text: TextSpan(
            text: node.data.name,
            style: TextStyle(
              color: textColor,
              fontSize: math.min(11.5, math.max(8.5, node.r * 0.36)),
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: node.r * 1.75);
        painter.paint(
          canvas,
          Offset(node.x - painter.width / 2, node.y - painter.height / 2),
        );
      } else if (!isLeaf && node.r >= 38) {
        final painter = TextPainter(
          text: TextSpan(
            text: node.data.name.toUpperCase(),
            style: TextStyle(
              color: textColor.withValues(alpha: 0.82),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )..layout(maxWidth: node.r * 1.4);
        painter.paint(
          canvas,
          Offset(node.x - painter.width / 2, node.y - node.r + 5),
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CirclePackingPainter oldDelegate) =>
      root != oldDelegate.root ||
      origin != oldDelegate.origin ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme;
}
