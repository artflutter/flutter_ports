// Original code, not ported from D3: Marimekko chart (@d3/marimekko-chart).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _SalesRecord(
  final String market,
  final String segment,
  final double sales,
);

/// Market sales by retail channel and region (modeled after
/// `@d3/marimekko-chart`).
const List<_SalesRecord> _salesData = [
  _SalesRecord('Mass Market', 'North America', 3840),
  _SalesRecord('Mass Market', 'Europe', 2920),
  _SalesRecord('Mass Market', 'Asia-Pacific', 4180),
  _SalesRecord('Mass Market', 'Latin America', 1640),
  _SalesRecord('Specialty', 'North America', 2460),
  _SalesRecord('Specialty', 'Europe', 2740),
  _SalesRecord('Specialty', 'Asia-Pacific', 1980),
  _SalesRecord('Specialty', 'Latin America', 760),
  _SalesRecord('Superstore', 'North America', 3120),
  _SalesRecord('Superstore', 'Europe', 1840),
  _SalesRecord('Superstore', 'Asia-Pacific', 2650),
  _SalesRecord('Superstore', 'Latin America', 1190),
  _SalesRecord('Warehouse Club', 'North America', 2280),
  _SalesRecord('Warehouse Club', 'Europe', 960),
  _SalesRecord('Warehouse Club', 'Asia-Pacific', 1420),
  _SalesRecord('Warehouse Club', 'Latin America', 610),
  _SalesRecord('Direct Online', 'North America', 1940),
  _SalesRecord('Direct Online', 'Europe', 1620),
  _SalesRecord('Direct Online', 'Asia-Pacific', 2890),
  _SalesRecord('Direct Online', 'Latin America', 890),
];

const List<String> _markets = [
  'Mass Market',
  'Specialty',
  'Superstore',
  'Warehouse Club',
  'Direct Online',
];

const List<String> _regions = [
  'North America',
  'Europe',
  'Asia-Pacific',
  'Latin America',
];

enum _MarimekkoGrouping(final String label) {
  byMarket('By Channel'),
  byRegion('By Region'),
}

final class const _MosaicNode(
  final String name, {
  final String? group,
  final double? value,
  final List<_MosaicNode> children = const [],
});

final class const _HoveredTile({
  required final String column,
  required final String row,
  required final double sales,
  required final double columnTotal,
  required final double grandTotal,
  required final Color color,
});

HierarchyRectangularNode<_MosaicNode> _buildMarimekkoLayout(
  Size size,
  _MarimekkoGrouping grouping, {
  required bool sortColumns,
  required double paddingInner,
}) {
  final columnKeys = grouping == _MarimekkoGrouping.byMarket
      ? _markets
      : _regions;
  final rowKeys = grouping == _MarimekkoGrouping.byMarket ? _regions : _markets;

  final columnNodes = <_MosaicNode>[];
  for (final col in columnKeys) {
    final leaves = <_MosaicNode>[];
    for (final row in rowKeys) {
      final match = _salesData.firstWhere(
        (d) => grouping == _MarimekkoGrouping.byMarket
            ? d.market == col && d.segment == row
            : d.segment == col && d.market == row,
      );
      leaves.add(_MosaicNode(row, group: col, value: match.sales));
    }
    columnNodes.add(_MosaicNode(col, children: leaves));
  }

  final tree = _MosaicNode('Total', children: columnNodes);
  final root = hierarchy<_MosaicNode>(
    tree,
    (d) => d.children.isEmpty ? null : d.children,
  )..sum((d) => d.value ?? 0);

  if (sortColumns) {
    root.sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));
  }

  final layout = treemap<_MosaicNode>(
    tile: treemapSliceDice<_MosaicNode>,
    size: (math.max(1, size.width), math.max(1, size.height)),
    round: true,
    paddingInnerConst: paddingInner,
  );
  return layout(root);
}

int _rowColorIndex(String rowName, _MarimekkoGrouping grouping) {
  final keys = grouping == _MarimekkoGrouping.byMarket ? _regions : _markets;
  final idx = keys.indexOf(rowName);
  return idx < 0 ? 0 : idx;
}

/// Live miniature thumbnail for the Marimekko chart gallery card.
class const MarimekkoThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [MarimekkoThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _MarimekkoThumbnailPainter());
  }
}

class _MarimekkoThumbnailPainter() extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    final inner = Size(
      math.max(4, size.width - pad * 2),
      math.max(4, size.height - pad * 2),
    );
    final root = _buildMarimekkoLayout(
      inner,
      _MarimekkoGrouping.byMarket,
      sortColumns: true,
      paddingInner: 1.5,
    );

    final paint = Paint()..style = PaintingStyle.fill;
    canvas
      ..save()
      ..translate(pad, pad);
    for (final leaf in root.leaves()) {
      final w = leaf.x1 - leaf.x0;
      final h = leaf.y1 - leaf.y0;
      if (w <= 0.5 || h <= 0.5) continue;
      final ci = _rowColorIndex(leaf.data.name, _MarimekkoGrouping.byMarket);
      paint.color = _palette[ci % _palette.length].withValues(alpha: 0.88);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(leaf.x0, leaf.y0, w, h),
          const Radius.circular(1.5),
        ),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarimekkoThumbnailPainter oldDelegate) => false;
}

/// Interactive Marimekko mosaic chart (`@d3/marimekko-chart`).
class const MarimekkoPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [MarimekkoPage].
  this;

  @override
  State<MarimekkoPage> createState() => _MarimekkoPageState();
}

class _MarimekkoPageState() extends State<MarimekkoPage> {
  _MarimekkoGrouping _grouping = _MarimekkoGrouping.byMarket;
  bool _sortColumns = true;
  final ValueNotifier<_HoveredTile?> _hovered = ValueNotifier<_HoveredTile?>(
    null,
  );
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final legendKeys = _grouping == _MarimekkoGrouping.byMarket
        ? _regions
        : _markets;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Columns',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final g in _MarimekkoGrouping.values)
            ChoiceChip(
              label: Text(g.label),
              selected: _grouping == g,
              onSelected: (_) {
                _hovered.value = null;
                setState(() => _grouping = g);
              },
            ),
          FilterChip(
            label: const Text('Sort by total'),
            selected: _sortColumns,
            onSelected: (v) {
              _hovered.value = null;
              setState(() => _sortColumns = v);
            },
          ),
          const SizedBox(width: 8),
          for (var i = 0; i < legendKeys.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _palette[i % _palette.length],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  legendKeys[i],
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
        ],
      ),
      readout: ValueListenableBuilder<_HoveredTile?>(
        valueListenable: _hovered,
        builder: (context, tile, _) {
          if (tile == null) {
            final grandTotal = _salesData.fold<double>(
              0,
              (acc, d) => acc + d.sales,
            );
            return Text(
              'Hover or tap any mosaic tile to inspect column share and '
              'overall market share (Total: \$${_valFmt(grandTotal)}M).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final colShare = tile.columnTotal > 0
              ? tile.sales / tile.columnTotal
              : 0.0;
          final totalShare = tile.grandTotal > 0
              ? tile.sales / tile.grandTotal
              : 0.0;
          return Wrap(
            spacing: 14,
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
                      color: tile.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${tile.column} · ${tile.row}',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                '\$${_valFmt(tile.sales)}M',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_pctFmt(colShare)} of ${tile.column}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${_pctFmt(totalShare)} of total '
                '(\$${_valFmt(tile.columnTotal)}M col)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
          const marginLeft = 18.0;
          const marginRight = 18.0;
          const marginTop = 48.0;
          const marginBottom = 18.0;

          final plotSize = Size(
            math.max(40, size.width - marginLeft - marginRight),
            math.max(40, size.height - marginTop - marginBottom),
          );
          final root = _buildMarimekkoLayout(
            plotSize,
            _grouping,
            sortColumns: _sortColumns,
            paddingInner: 2.5,
          );
          final leaves = root.leaves();
          final grandTotal = root.value ?? 1;

          void hitTest(Offset local) {
            final lx = local.dx - marginLeft;
            final ly = local.dy - marginTop;
            for (final leaf in leaves) {
              if (lx >= leaf.x0 &&
                  lx <= leaf.x1 &&
                  ly >= leaf.y0 &&
                  ly <= leaf.y1) {
                final col = leaf.parent?.data.name ?? '';
                final colTotal = leaf.parent?.value ?? 1;
                final ci = _rowColorIndex(leaf.data.name, _grouping);
                _hovered.value = _HoveredTile(
                  column: col,
                  row: leaf.data.name,
                  sales: leaf.value ?? 0,
                  columnTotal: colTotal,
                  grandTotal: grandTotal,
                  color: _palette[ci % _palette.length],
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
                painter: _MarimekkoPainter(
                  root: root,
                  grouping: _grouping,
                  marginLeft: marginLeft,
                  marginTop: marginTop,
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
          'treemapSliceDice), flutter_d3_scale_chromatic_port '
          '(schemeTableau10), and flutter_d3_format_port (format).',
    );
  }
}

class _MarimekkoPainter({
  required final HierarchyRectangularNode<_MosaicNode> root,
  required final _MarimekkoGrouping grouping,
  required final double marginLeft,
  required final double marginTop,
  required final ValueNotifier<_HoveredTile?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    final grandTotal = root.value ?? 1;
    final active = hovered.value;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    // Column headers above each variable-width stacked bar.
    for (final col
        in root.children ?? const <HierarchyRectangularNode<_MosaicNode>>[]) {
      final colW = col.x1 - col.x0;
      if (colW < 28) continue;
      final colTotal = col.value ?? 0;
      final colShare = grandTotal > 0 ? colTotal / grandTotal : 0.0;

      TextPainter(
          text: TextSpan(
            text: col.data.name,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )
        ..layout(maxWidth: colW - 4)
        ..paint(canvas, Offset(col.x0 + 2, -36));

      TextPainter(
          text: TextSpan(
            text: '\$${_valFmt(colTotal)}M (${_pctFmt(colShare)})',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
          ellipsis: '…',
        )
        ..layout(maxWidth: colW - 4)
        ..paint(canvas, Offset(col.x0 + 2, -20));
    }

    // Stacked tiles inside each variable-width column.
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colorScheme.onSurface;

    for (final leaf in root.leaves()) {
      final w = leaf.x1 - leaf.x0;
      final h = leaf.y1 - leaf.y0;
      if (w <= 1 || h <= 1) continue;

      final colName = leaf.parent?.data.name ?? '';
      final colTotal = leaf.parent?.value ?? 1;
      final ci = _rowColorIndex(leaf.data.name, grouping);
      final base = _palette[ci % _palette.length];
      final isHovered =
          active != null &&
          active.column == colName &&
          active.row == leaf.data.name;

      fillPaint.color = isHovered
          ? base
          : base.withValues(alpha: active == null ? 0.84 : 0.45);

      final rect = Rect.fromLTWH(leaf.x0, leaf.y0, w, h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      canvas.drawRRect(rrect, fillPaint);
      if (isHovered) {
        canvas.drawRRect(rrect, borderPaint);
      }

      if (w > 54 && h > 22) {
        TextPainter(
            text: TextSpan(
              text: leaf.data.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: w - 10)
          ..paint(canvas, Offset(leaf.x0 + 6, leaf.y0 + 5));

        if (h > 38) {
          final val = leaf.value ?? 0;
          final pct = colTotal > 0 ? val / colTotal : 0.0;
          TextPainter(
              text: TextSpan(
                text: '\$${_valFmt(val)}M · ${_pctFmt(pct)}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
              maxLines: 1,
              ellipsis: '…',
            )
            ..layout(maxWidth: w - 10)
            ..paint(canvas, Offset(leaf.x0 + 6, leaf.y0 + 20));
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarimekkoPainter oldDelegate) =>
      root != oldDelegate.root ||
      grouping != oldDelegate.grouping ||
      colorScheme != oldDelegate.colorScheme;
}
