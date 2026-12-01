// Original code, not ported from D3: Sankey diagram (@d3/sankey/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

enum _SankeyAlign(final String label) {
  justify('Justify'),
  left('Left'),
  right('Right'),
  center('Center'),
}

enum _LinkColorMode(final String label) {
  gradient('Gradient'),
  source('Source'),
  target('Target'),
}

final class const _EnergyFlow(
  final String source,
  final String target,
  final double value,
);

/// UK energy flow sample modeled on the classic DECC / Observable Sankey data
/// (values in TWh).
const List<_EnergyFlow> _ukEnergyFlows = [
  _EnergyFlow('Nuclear', 'Thermal generation', 84),
  _EnergyFlow('Solar', 'Electricity grid', 28),
  _EnergyFlow('Wind', 'Electricity grid', 82),
  _EnergyFlow('Tidal & Hydro', 'Electricity grid', 18),
  _EnergyFlow('Biomass', 'Thermal generation', 46),
  _EnergyFlow('Biomass', 'Solid fuel', 34),
  _EnergyFlow('Coal', 'Thermal generation', 76),
  _EnergyFlow('Coal', 'Industry', 22),
  _EnergyFlow('Natural gas', 'Thermal generation', 132),
  _EnergyFlow('Natural gas', 'Gas grid', 218),
  _EnergyFlow('Oil imports', 'Liquid fuel', 260),
  _EnergyFlow('Thermal generation', 'Electricity grid', 154),
  _EnergyFlow('Thermal generation', 'District heating', 38),
  _EnergyFlow('Thermal generation', 'Conversion losses', 146),
  _EnergyFlow('Electricity grid', 'Homes & buildings', 112),
  _EnergyFlow('Electricity grid', 'Industry', 98),
  _EnergyFlow('Electricity grid', 'Rail & EVs', 34),
  _EnergyFlow('Electricity grid', 'Grid losses', 38),
  _EnergyFlow('Gas grid', 'Homes & buildings', 144),
  _EnergyFlow('Gas grid', 'Industry', 62),
  _EnergyFlow('Gas grid', 'District heating', 12),
  _EnergyFlow('District heating', 'Homes & buildings', 50),
  _EnergyFlow('Solid fuel', 'Homes & buildings', 18),
  _EnergyFlow('Solid fuel', 'Industry', 16),
  _EnergyFlow('Liquid fuel', 'Road transport', 168),
  _EnergyFlow('Liquid fuel', 'Aviation & shipping', 58),
  _EnergyFlow('Liquid fuel', 'Agriculture', 18),
  _EnergyFlow('Liquid fuel', 'Industry', 16),
];

final class _SankeyNode(final String name, final int index) {
  final List<_SankeyLink> sourceLinks = [];
  final List<_SankeyLink> targetLinks = [];
  int depth = 0;
  int height = 0;
  int layer = 0;
  double value = 0;
  double x0 = 0;
  double x1 = 0;
  double y0 = 0;
  double y1 = 0;
}

final class _SankeyLink(
  final _SankeyNode source,
  final _SankeyNode target,
  final double value,
) {
  double width = 0;
  double y0 = 0;
  double y1 = 0;
}

final class _SankeyLayoutResult(
  final List<_SankeyNode> nodes,
  final List<_SankeyLink> links,
);

_SankeyLayoutResult _computeSankey({
  required Rect bounds,
  required _SankeyAlign align,
  double nodeWidth = 14,
  double nodePadding = 12,
  int iterations = 16,
}) {
  final byName = <String, _SankeyNode>{};
  final nodes = <_SankeyNode>[];
  _SankeyNode nodeFor(String name) => byName.putIfAbsent(name, () {
    final n = _SankeyNode(name, nodes.length);
    nodes.add(n);
    return n;
  });

  final links = <_SankeyLink>[];
  for (final f in _ukEnergyFlows) {
    final s = nodeFor(f.source);
    final t = nodeFor(f.target);
    final link = _SankeyLink(s, t, f.value);
    s.sourceLinks.add(link);
    t.targetLinks.add(link);
    links.add(link);
  }

  for (final n in nodes) {
    var outSum = 0.0;
    for (final l in n.sourceLinks) {
      outSum += l.value;
    }
    var inSum = 0.0;
    for (final l in n.targetLinks) {
      inSum += l.value;
    }
    n.value = math.max(outSum, inSum);
  }

  // Forward BFS depth.
  var current = [
    for (final n in nodes)
      if (n.targetLinks.isEmpty) n,
  ];
  var depth = 0;
  while (current.isNotEmpty) {
    final next = <_SankeyNode>{};
    for (final n in current) {
      n.depth = depth;
      for (final l in n.sourceLinks) {
        next.add(l.target);
      }
    }
    current = next.toList();
    depth++;
  }

  // Backward BFS height.
  current = [
    for (final n in nodes)
      if (n.sourceLinks.isEmpty) n,
  ];
  var height = 0;
  while (current.isNotEmpty) {
    final next = <_SankeyNode>{};
    for (final n in current) {
      n.height = height;
      for (final l in n.targetLinks) {
        next.add(l.source);
      }
    }
    current = next.toList();
    height++;
  }

  final maxDepth = nodes.fold<int>(0, (m, n) => math.max(m, n.depth));
  final columnCount = math.max(1, maxDepth + 1);

  for (final n in nodes) {
    n.layer = switch (align) {
      _SankeyAlign.left => n.depth,
      _SankeyAlign.right => maxDepth - n.height,
      _SankeyAlign.justify => n.sourceLinks.isEmpty ? maxDepth : n.depth,
      _SankeyAlign.center =>
        n.targetLinks.isEmpty
            ? (n.sourceLinks.isEmpty
                  ? 0
                  : n.sourceLinks.map((l) => l.target.depth).reduce(math.min) -
                        1)
            : n.depth,
    };
    n.layer = n.layer.clamp(0, columnCount - 1);
  }

  final columns = List<List<_SankeyNode>>.generate(
    columnCount,
    (_) => <_SankeyNode>[],
  );
  for (final n in nodes) {
    columns[n.layer].add(n);
  }

  final kx = columnCount > 1
      ? (bounds.width - nodeWidth) / (columnCount - 1)
      : 0.0;
  for (var col = 0; col < columnCount; col++) {
    final x0 = bounds.left + col * kx;
    for (final n in columns[col]) {
      n
        ..x0 = x0
        ..x1 = x0 + nodeWidth;
    }
  }

  // Global vertical value-to-pixel scale.
  var ky = double.infinity;
  for (final col in columns) {
    if (col.isEmpty) continue;
    final sumVal = col.fold<double>(0, (s, n) => s + n.value);
    if (sumVal <= 0) continue;
    final avail = math.max<double>(
      16,
      bounds.height - (col.length - 1) * nodePadding,
    );
    ky = math.min(ky, avail / sumVal);
  }
  if (!ky.isFinite) ky = 1;

  for (final col in columns) {
    var y = bounds.top;
    for (final n in col) {
      final h = math.max<double>(4, n.value * ky);
      n
        ..y0 = y
        ..y1 = y + h;
      y += h + nodePadding;
    }
  }
  for (final l in links) {
    l.width = math.max<double>(1.2, l.value * ky);
  }

  void resolveCollisions(List<_SankeyNode> col) {
    if (col.isEmpty) return;
    col.sort((a, b) => a.y0.compareTo(b.y0));
    var y = bounds.top;
    for (final n in col) {
      final dy = y - n.y0;
      if (dy > 0) {
        n
          ..y0 += dy
          ..y1 += dy;
      }
      y = n.y1 + nodePadding;
    }
    final overflow = col.last.y1 - bounds.bottom;
    if (overflow > 0) {
      col.last
        ..y0 -= overflow
        ..y1 -= overflow;
      for (var i = col.length - 2; i >= 0; i--) {
        final a = col[i];
        final b = col[i + 1];
        final dy = a.y1 + nodePadding - b.y0;
        if (dy > 0) {
          a
            ..y0 -= dy
            ..y1 -= dy;
        }
      }
    }
  }

  for (var iter = 0; iter < iterations; iter++) {
    final alpha = math.pow(0.99, iter).toDouble();
    // Forward relaxation (left to right).
    for (var c = 1; c < columnCount; c++) {
      for (final n in columns[c]) {
        if (n.targetLinks.isEmpty) continue;
        var weightedY = 0.0;
        var total = 0.0;
        for (final l in n.targetLinks) {
          final sy = (l.source.y0 + l.source.y1) * 0.5;
          weightedY += sy * l.value;
          total += l.value;
        }
        if (total > 0) {
          final targetCenter = weightedY / total;
          final currentCenter = (n.y0 + n.y1) * 0.5;
          final dy = (targetCenter - currentCenter) * alpha;
          n
            ..y0 += dy
            ..y1 += dy;
        }
      }
      resolveCollisions(columns[c]);
    }
    // Backward relaxation (right to left).
    for (var c = columnCount - 2; c >= 0; c--) {
      for (final n in columns[c]) {
        if (n.sourceLinks.isEmpty) continue;
        var weightedY = 0.0;
        var total = 0.0;
        for (final l in n.sourceLinks) {
          final ty = (l.target.y0 + l.target.y1) * 0.5;
          weightedY += ty * l.value;
          total += l.value;
        }
        if (total > 0) {
          final targetCenter = weightedY / total;
          final currentCenter = (n.y0 + n.y1) * 0.5;
          final dy = (targetCenter - currentCenter) * alpha;
          n
            ..y0 += dy
            ..y1 += dy;
        }
      }
      resolveCollisions(columns[c]);
    }
  }

  // Assign vertical ribbon offsets inside each node.
  for (final n in nodes) {
    n.sourceLinks.sort((a, b) => a.target.y0.compareTo(b.target.y0));
    n.targetLinks.sort((a, b) => a.source.y0.compareTo(b.source.y0));
    var sy = n.y0;
    for (final l in n.sourceLinks) {
      l.y0 = sy + l.width * 0.5;
      sy += l.width;
    }
    var ty = n.y0;
    for (final l in n.targetLinks) {
      l.y1 = ty + l.width * 0.5;
      ty += l.width;
    }
  }

  return _SankeyLayoutResult(nodes, links);
}

Path _buildRibbonPath(_SankeyLink l) {
  final x0 = l.source.x1;
  final x1 = l.target.x0;
  final midX = (x0 + x1) * 0.5;
  final half = l.width * 0.5;
  return Path()
    ..moveTo(x0, l.y0 - half)
    ..cubicTo(midX, l.y0 - half, midX, l.y1 - half, x1, l.y1 - half)
    ..lineTo(x1, l.y1 + half)
    ..cubicTo(midX, l.y1 + half, midX, l.y0 + half, x0, l.y0 + half)
    ..close();
}

/// Static miniature thumbnail for the Sankey diagram gallery card.
class const SankeyDiagramThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SankeyDiagramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SankeyThumbnailPainter(outlineColor: scheme.outlineVariant),
    );
  }
}

class _SankeyThumbnailPainter({required final Color outlineColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  /// One ribbon path per source color and one node path per color, for the
  /// last thumbnail size.
  static final Map<Size, (Map<int, Path>, Map<int, Path>)> _pathsBySize = {};

  static (Map<int, Path>, Map<int, Path>) _pathsFor(Size size) {
    final cached = _pathsBySize[size];
    if (cached != null) return cached;
    final layout = _computeSankey(
      bounds: Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
      align: _SankeyAlign.justify,
      nodeWidth: 5,
      nodePadding: 3,
      iterations: 10,
    );
    final ribbons = <int, Path>{};
    for (final l in layout.links) {
      (ribbons[l.source.index % _palette.length] ??= Path()).addPath(
        _buildRibbonPath(l),
        Offset.zero,
      );
    }
    final nodes = <int, Path>{};
    for (final n in layout.nodes) {
      (nodes[n.index % _palette.length] ??= Path()).addRect(
        Rect.fromLTRB(n.x0, n.y0, n.x1, n.y1),
      );
    }
    _pathsBySize
      ..clear()
      ..[size] = (ribbons, nodes);
    return (ribbons, nodes);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // At thumbnail size the ribbons take the source color (the page's
    // "source" mode), so the ribbons of one color draw as one path.
    final (ribbons, nodes) = _pathsFor(size);
    final paint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(key: colorIndex, value: path) in ribbons.entries) {
      paint.color = _palette[colorIndex].withValues(alpha: 0.45);
      canvas.drawPath(path, paint);
    }
    for (final MapEntry(key: colorIndex, value: path) in nodes.entries) {
      paint.color = _palette[colorIndex];
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SankeyThumbnailPainter oldDelegate) =>
      outlineColor != oldDelegate.outlineColor;
}

/// Interactive Sankey diagram (`@d3/sankey/2`).
class const SankeyDiagramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SankeyDiagramPage].
  this;

  @override
  State<SankeyDiagramPage> createState() => _SankeyDiagramPageState();
}

class _SankeyDiagramPageState() extends State<SankeyDiagramPage> {
  _SankeyAlign _align = _SankeyAlign.justify;
  _LinkColorMode _colorMode = _LinkColorMode.gradient;
  int? _hoveredNodeIndex;
  int? _hoveredLinkIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<_SankeyAlign>(
            segments: [
              for (final a in _SankeyAlign.values)
                ButtonSegment<_SankeyAlign>(value: a, label: Text(a.label)),
            ],
            selected: {_align},
            onSelectionChanged: (v) => setState(() => _align = v.first),
          ),
          SegmentedButton<_LinkColorMode>(
            segments: [
              for (final m in _LinkColorMode.values)
                ButtonSegment<_LinkColorMode>(value: m, label: Text(m.label)),
            ],
            selected: {_colorMode},
            onSelectionChanged: (v) => setState(() => _colorMode = v.first),
          ),
        ],
      ),
      readout: Builder(
        builder: (context) {
          final layout = _computeSankey(
            bounds: const Rect.fromLTWH(0, 0, 800, 460),
            align: _align,
          );
          String text;
          if (_hoveredLinkIndex case final li? when li < layout.links.length) {
            final l = layout.links[li];
            text =
                '${l.source.name} -> ${l.target.name}: '
                '${l.value.toStringAsFixed(0)} TWh';
          } else if (_hoveredNodeIndex case final ni?
              when ni < layout.nodes.length) {
            final n = layout.nodes[ni];
            text =
                '${n.name}: ${n.value.toStringAsFixed(0)} TWh '
                '(${n.targetLinks.length} in · ${n.sourceLinks.length} out)';
          } else {
            text =
                'Hover any energy node or flow ribbon to inspect UK energy '
                'transfers (TWh).';
          }
          return Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final bounds = Rect.fromLTWH(
            18,
            18,
            math.max<double>(120, size.width - 36),
            math.max<double>(120, size.height - 36),
          );
          final layout = _computeSankey(bounds: bounds, align: _align);
          final ribbonPaths = [
            for (final l in layout.links) _buildRibbonPath(l),
          ];

          return MouseRegion(
            onHover: (event) =>
                _hitTest(event.localPosition, layout, ribbonPaths),
            onExit: (_) {
              if (_hoveredNodeIndex != null || _hoveredLinkIndex != null) {
                setState(() {
                  _hoveredNodeIndex = null;
                  _hoveredLinkIndex = null;
                });
              }
            },
            child: GestureDetector(
              onTapDown: (details) =>
                  _hitTest(details.localPosition, layout, ribbonPaths),
              child: CustomPaint(
                size: size,
                painter: _SankeyPainter(
                  layout: layout,
                  ribbonPaths: ribbonPaths,
                  colorMode: _colorMode,
                  hoveredNodeIndex: _hoveredNodeIndex,
                  hoveredLinkIndex: _hoveredLinkIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Native Dart iterative barycenter Sankey layout supporting Justify, '
          'Left, Right, and Center column alignment, cubic Bézier flow '
          'ribbons, and Source/Target/Gradient link shading.',
    );
  }

  void _hitTest(
    Offset pos,
    _SankeyLayoutResult layout,
    List<Path> ribbonPaths,
  ) {
    int? nodeHit;
    for (final n in layout.nodes) {
      if (pos.dx >= n.x0 - 4 &&
          pos.dx <= n.x1 + 4 &&
          pos.dy >= n.y0 - 2 &&
          pos.dy <= n.y1 + 2) {
        nodeHit = n.index;
        break;
      }
    }
    int? linkHit;
    if (nodeHit == null) {
      for (var i = 0; i < ribbonPaths.length; i++) {
        if (ribbonPaths[i].contains(pos)) {
          linkHit = i;
          break;
        }
      }
    }
    if (nodeHit != _hoveredNodeIndex || linkHit != _hoveredLinkIndex) {
      setState(() {
        _hoveredNodeIndex = nodeHit;
        _hoveredLinkIndex = linkHit;
      });
    }
  }
}

class _SankeyPainter({
  required final _SankeyLayoutResult layout,
  required final List<Path> ribbonPaths,
  required final _LinkColorMode colorMode,
  required final int? hoveredNodeIndex,
  required final int? hoveredLinkIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final hasHover = hoveredNodeIndex != null || hoveredLinkIndex != null;

    // Draw ribbons (unhighlighted first, then highlighted on top).
    for (final pass in [false, true]) {
      for (var i = 0; i < layout.links.length; i++) {
        final l = layout.links[i];
        final isHighlighted =
            hoveredLinkIndex == i ||
            (hoveredNodeIndex != null &&
                (l.source.index == hoveredNodeIndex ||
                    l.target.index == hoveredNodeIndex));
        if (isHighlighted != pass) continue;

        final alpha = !hasHover ? 0.42 : (isHighlighted ? 0.78 : 0.08);
        final cSrc = _palette[l.source.index % _palette.length];
        final cDst = _palette[l.target.index % _palette.length];

        final paint = Paint()..style = PaintingStyle.fill;
        switch (colorMode) {
          case _LinkColorMode.source:
            paint.color = cSrc.withValues(alpha: alpha);
          case _LinkColorMode.target:
            paint.color = cDst.withValues(alpha: alpha);
          case _LinkColorMode.gradient:
            paint.shader =
                LinearGradient(
                  colors: [
                    cSrc.withValues(alpha: alpha),
                    cDst.withValues(alpha: alpha),
                  ],
                ).createShader(
                  Rect.fromLTRB(l.source.x1, 0, l.target.x0, size.height),
                );
        }
        canvas.drawPath(ribbonPaths[i], paint);
      }
    }

    // Draw nodes and labels.
    final nodePaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colorScheme.surfaceContainerLowest;
    final midX = size.width * 0.5;

    for (final n in layout.nodes) {
      final isFocus = hoveredNodeIndex == n.index;
      final isLinked =
          !hasHover ||
          isFocus ||
          (hoveredLinkIndex != null &&
              (layout.links[hoveredLinkIndex!].source.index == n.index ||
                  layout.links[hoveredLinkIndex!].target.index == n.index)) ||
          (hoveredNodeIndex != null &&
              (n.sourceLinks.any((l) => l.target.index == hoveredNodeIndex) ||
                  n.targetLinks.any(
                    (l) => l.source.index == hoveredNodeIndex,
                  )));

      final color = _palette[n.index % _palette.length];
      nodePaint.color = color.withValues(alpha: isLinked ? 1 : 0.3);
      final rect = Rect.fromLTRB(n.x0, n.y0, n.x1, n.y1);
      canvas
        ..drawRect(rect, nodePaint)
        ..drawRect(rect, borderPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: n.name,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(
              alpha: isLinked ? 0.92 : 0.3,
            ),
            fontSize: isFocus ? 11.5 : 10.5,
            fontWeight: isFocus ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final placeRight = n.x0 < midX;
      final lx = placeRight ? n.x1 + 6 : n.x0 - 6 - tp.width;
      final ly = (n.y0 + n.y1) * 0.5 - tp.height * 0.5;
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _SankeyPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      colorMode != oldDelegate.colorMode ||
      hoveredNodeIndex != oldDelegate.hoveredNodeIndex ||
      hoveredLinkIndex != oldDelegate.hoveredLinkIndex ||
      colorScheme != oldDelegate.colorScheme;
}
