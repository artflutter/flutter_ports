// Original code, not ported from D3: Indented Tree (@d3/indented-tree).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _IndentedDatum(
  final String name, {
  final double? size,
  final List<_IndentedDatum> children = const [],
});

const _IndentedDatum _indentedData = _IndentedDatum(
  'd3',
  children: [
    _IndentedDatum(
      'hierarchy',
      children: [
        _IndentedDatum('treemap', size: 4200),
        _IndentedDatum('pack', size: 3800),
        _IndentedDatum('tree', size: 3300),
        _IndentedDatum('cluster', size: 2400),
        _IndentedDatum('partition', size: 2600),
      ],
    ),
    _IndentedDatum(
      'shape',
      children: [
        _IndentedDatum(
          'curves',
          children: [
            _IndentedDatum('basis', size: 2600),
            _IndentedDatum('catmullRom', size: 2950),
            _IndentedDatum('monotone', size: 3400),
          ],
        ),
        _IndentedDatum('arc', size: 4100),
        _IndentedDatum('area', size: 3200),
        _IndentedDatum('line', size: 3500),
        _IndentedDatum('link', size: 2450),
      ],
    ),
    _IndentedDatum(
      'scale',
      children: [
        _IndentedDatum('linear', size: 4000),
        _IndentedDatum('log', size: 2800),
        _IndentedDatum('band', size: 3250),
        _IndentedDatum('time', size: 3600),
      ],
    ),
    _IndentedDatum(
      'geo',
      children: [
        _IndentedDatum('albersUsa', size: 4600),
        _IndentedDatum('mercator', size: 3900),
        _IndentedDatum('orthographic', size: 3100),
        _IndentedDatum('stream', size: 3500),
      ],
    ),
    _IndentedDatum(
      'color',
      children: [
        _IndentedDatum('rgb', size: 2400),
        _IndentedDatum('lab', size: 3100),
        _IndentedDatum('hcl', size: 2800),
        _IndentedDatum('chromatic', size: 3700),
      ],
    ),
  ],
);

final class const _VisibleRow({
  required final String id,
  required final String name,
  required final String path,
  required final int depth,
  required final int rowIndex,
  required final int? parentRowIndex,
  required final double totalSize,
  required final int leafCount,
  required final bool isBranch,
  required final bool isCollapsed,
  required final int groupIndex,
});

List<_VisibleRow> _buildIndentedRows(Set<String> collapsedIds) {
  final sizeRoot = hierarchy<_IndentedDatum>(
    _indentedData,
    (d) => d.children.isEmpty ? null : d.children,
  )..sum((d) => d.size ?? 0);

  final countRoot = hierarchy<_IndentedDatum>(
    _indentedData,
    (d) => d.children.isEmpty ? null : d.children,
  )..count();

  final countsByPath = <String, int>{};
  countRoot.eachBefore((n) {
    final p = n.ancestors().reversed.map((a) => a.data.name).join('/');
    countsByPath[p] = (n.value ?? 0).round();
  });

  final rows = <_VisibleRow>[];
  final rowIndexByPath = <String, int>{};

  void visit(HierarchyNode<_IndentedDatum> node, int groupIndex) {
    final path = node.ancestors().reversed.map((a) => a.data.name).join('/');
    final parentPath = node.parent
        ?.ancestors()
        .reversed
        .map((a) => a.data.name)
        .join('/');
    final isBranch = node.children != null && node.children!.isNotEmpty;
    final isCollapsed = collapsedIds.contains(path);
    final idx = rows.length;
    rowIndexByPath[path] = idx;

    rows.add(
      _VisibleRow(
        id: path,
        name: node.data.name,
        path: path.replaceAll('/', ' / '),
        depth: node.depth,
        rowIndex: idx,
        parentRowIndex: parentPath == null ? null : rowIndexByPath[parentPath],
        totalSize: node.value ?? 0,
        leafCount: countsByPath[path] ?? 0,
        isBranch: isBranch,
        isCollapsed: isCollapsed,
        groupIndex: groupIndex,
      ),
    );

    if (isBranch && !isCollapsed) {
      final kids = node.children!;
      for (var i = 0; i < kids.length; ++i) {
        final childGroup = node.depth == 0 ? i : groupIndex;
        visit(kids[i], childGroup);
      }
    }
  }

  visit(sizeRoot, 0);
  return rows;
}

Set<String> _allBranchIds() {
  final root = hierarchy<_IndentedDatum>(
    _indentedData,
    (d) => d.children.isEmpty ? null : d.children,
  );
  final ids = <String>{};
  root.eachBefore((n) {
    if (n.depth > 0 && n.children != null && n.children!.isNotEmpty) {
      ids.add(n.ancestors().reversed.map((a) => a.data.name).join('/'));
    }
  });
  return ids;
}

/// Live miniature thumbnail for the Indented Tree gallery card.
class const IndentedTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [IndentedTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _IndentedTreeThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _IndentedTreeThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final rows = _buildIndentedRows(const {'d3/geo', 'd3/color'});
    const padX = 12.0;
    const padY = 10.0;
    final visible = math.min(rows.length, 13);
    final stepY = (size.height - padY * 2) / math.max(1, visible - 1);
    const indent = 12.0;

    final linkPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final barPaint = Paint()..style = PaintingStyle.fill;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < visible; ++i) {
      final row = rows[i];
      final x = padX + row.depth * indent;
      final y = padY + i * stepY;
      final pIdx = row.parentRowIndex;
      if (pIdx != null && pIdx < visible) {
        final px = padX + rows[pIdx].depth * indent;
        final py = padY + pIdx * stepY;
        final path = Path()
          ..moveTo(px, py)
          ..lineTo(px, y)
          ..lineTo(x, y);
        canvas.drawPath(path, linkPaint);
      }

      final color = row.depth == 0
          ? colorScheme.primary
          : _palette[row.groupIndex % _palette.length];
      dotPaint.color = color;
      canvas.drawCircle(Offset(x, y), row.isBranch ? 3 : 2.2, dotPaint);

      final barW = math.max<double>(
        10,
        math.min(size.width - x - 18, 20 + (row.totalSize / 52000) * 60),
      );
      barPaint.color = color.withValues(alpha: row.isBranch ? 0.55 : 0.35);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 7, y - 2, barW, 4),
          const Radius.circular(2),
        ),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IndentedTreeThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Indented Tree visualization (`@d3/indented-tree`).
class const IndentedTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [IndentedTreePage].
  this;

  @override
  State<IndentedTreePage> createState() => _IndentedTreePageState();
}

class _IndentedTreePageState() extends State<IndentedTreePage> {
  final Set<String> _collapsed = {'d3/shape/curves'};
  final ValueNotifier<int?> _hoveredRow = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _sizeFmt = d3fmt.format(',.0f');

  static const double _headerHeight = 32;
  static const double _rowHeight = 26;

  @override
  void dispose() {
    _hoveredRow.dispose();
    super.dispose();
  }

  void _toggleRow(_VisibleRow row) {
    if (!row.isBranch) return;
    setState(() {
      if (!_collapsed.remove(row.id)) {
        _collapsed.add(row.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rows = _buildIndentedRows(_collapsed);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Branches',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          ActionChip(
            label: const Text('Expand all'),
            onPressed: () => setState(_collapsed.clear),
          ),
          ActionChip(
            label: const Text('Collapse groups'),
            onPressed: () => setState(() {
              _collapsed
                ..clear()
                ..addAll(_allBranchIds());
            }),
          ),
          Text(
            '${rows.length} visible rows · tap any branch to toggle',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredRow,
        builder: (context, idx, _) {
          if (idx == null || idx < 0 || idx >= rows.length) {
            return Text(
              'Hover a row to inspect totals, or click a branch row to '
              'collapse or expand its subtree.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final row = rows[idx];
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                row.path,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Size: ${_sizeFmt(row.totalSize)} B',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Count: ${row.leafCount}',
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
          final contentHeight = math.max(
            constraints.maxHeight,
            _headerHeight + rows.length * _rowHeight + 16,
          );
          final canvasSize = Size(constraints.maxWidth, contentHeight);

          int? rowAt(double dy) {
            final idx = ((dy - _headerHeight) / _rowHeight).floor();
            if (idx < 0 || idx >= rows.length) return null;
            return idx;
          }

          return SingleChildScrollView(
            child: MouseRegion(
              onHover: (e) => _hoveredRow.value = rowAt(e.localPosition.dy),
              onExit: (_) => _hoveredRow.value = null,
              child: GestureDetector(
                onTapUp: (d) {
                  final idx = rowAt(d.localPosition.dy);
                  if (idx != null) _toggleRow(rows[idx]);
                },
                child: CustomPaint(
                  size: canvasSize,
                  painter: _IndentedTreePainter(
                    rows: rows,
                    headerHeight: _headerHeight,
                    rowHeight: _rowHeight,
                    hoveredRow: _hoveredRow,
                    colorScheme: scheme,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, sum, count, '
          'eachBefore), flutter_d3_scale_chromatic_port (schemeTableau10), '
          'and flutter_d3_format_port.',
    );
  }
}

class _IndentedTreePainter({
  required final List<_VisibleRow> rows,
  required final double headerHeight,
  required final double rowHeight,
  required final ValueNotifier<int?> hoveredRow,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredRow);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _sizeFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 24.0;
    const indent = 22.0;
    final countColRight = size.width - 20;
    final sizeColRight = countColRight - 72;
    final hovered = hoveredRow.value;

    // Column header bar.
    final headerBg = Paint()
      ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.7);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, headerHeight), headerBg);

    final dividerPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, headerHeight),
      Offset(size.width, headerHeight),
      dividerPaint,
    );

    final headerStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    );
    _paintText(canvas, 'NAME', headerStyle, const Offset(padLeft, 8));
    _paintRightAligned(canvas, 'SIZE', headerStyle, Offset(sizeColRight, 8));
    _paintRightAligned(canvas, 'COUNT', headerStyle, Offset(countColRight, 8));

    // Row hover / zebra backgrounds.
    final zebraPaint = Paint()
      ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.32);
    final hoverBg = Paint()
      ..color = colorScheme.primaryContainer.withValues(alpha: 0.42);
    for (var i = 0; i < rows.length; ++i) {
      final top = headerHeight + i * rowHeight;
      if (hovered == i) {
        canvas.drawRect(Rect.fromLTWH(0, top, size.width, rowHeight), hoverBg);
      } else if (i.isOdd) {
        canvas.drawRect(
          Rect.fromLTWH(0, top, size.width, rowHeight),
          zebraPaint,
        );
      }
    }

    // Orthogonal connector lines from each parent to its visible children.
    final linkPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final row in rows) {
      final pIdx = row.parentRowIndex;
      if (pIdx == null) continue;
      final parent = rows[pIdx];
      final px = padLeft + parent.depth * indent;
      final py = headerHeight + (parent.rowIndex + 0.5) * rowHeight;
      final cx = padLeft + row.depth * indent;
      final cy = headerHeight + (row.rowIndex + 0.5) * rowHeight;
      final path = Path()
        ..moveTo(px, py)
        ..lineTo(px, cy)
        ..lineTo(cx, cy);
      canvas.drawPath(path, linkPaint);
    }

    // Draw nodes, collapse badges, names, and right-aligned columns.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final badgeBg = Paint()..style = PaintingStyle.fill;
    final badgeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    for (final row in rows) {
      final x = padLeft + row.depth * indent;
      final cy = headerHeight + (row.rowIndex + 0.5) * rowHeight;
      final accent = row.depth == 0
          ? colorScheme.primary
          : _palette[row.groupIndex % _palette.length];

      if (row.isBranch) {
        badgeBg.color = row.isCollapsed
            ? accent
            : colorScheme.surfaceContainerLowest;
        badgeStroke.color = accent;
        canvas
          ..drawCircle(Offset(x, cy), 6.5, badgeBg)
          ..drawCircle(Offset(x, cy), 6.5, badgeStroke);

        final signPaint = Paint()
          ..color = row.isCollapsed ? Colors.white : accent
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x - 3, cy), Offset(x + 3, cy), signPaint);
        if (row.isCollapsed) {
          canvas.drawLine(Offset(x, cy - 3), Offset(x, cy + 3), signPaint);
        }
      } else {
        dotPaint.color = accent.withValues(alpha: 0.85);
        canvas.drawCircle(Offset(x, cy), 3.4, dotPaint);
      }

      final nameMaxW = math.max<double>(40, sizeColRight - x - 90);
      final nameStyle = TextStyle(
        color: hovered == row.rowIndex
            ? colorScheme.primary
            : colorScheme.onSurface,
        fontSize: 12,
        fontWeight: row.isBranch ? FontWeight.w700 : FontWeight.w400,
      );
      _paintText(
        canvas,
        row.isCollapsed ? '${row.name} (${row.leafCount})' : row.name,
        nameStyle,
        Offset(x + 12, cy - 7.5),
        maxWidth: nameMaxW,
      );

      final numStyle = TextStyle(
        color: row.isBranch
            ? colorScheme.onSurface
            : colorScheme.onSurfaceVariant,
        fontSize: 11.5,
        fontFamily: 'monospace',
        fontWeight: row.isBranch ? FontWeight.w600 : FontWeight.w400,
      );
      _paintRightAligned(
        canvas,
        _sizeFmt(row.totalSize),
        numStyle,
        Offset(sizeColRight, cy - 7),
      );
      _paintRightAligned(
        canvas,
        '${row.leafCount}',
        numStyle,
        Offset(countColRight, cy - 7),
      );
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    TextStyle style,
    Offset offset, {
    double? maxWidth,
  }) {
    TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )
      ..layout(maxWidth: maxWidth ?? double.infinity)
      ..paint(canvas, offset);
  }

  void _paintRightAligned(
    Canvas canvas,
    String text,
    TextStyle style,
    Offset rightTop,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset(rightTop.dx - painter.width, rightTop.dy));
  }

  @override
  bool shouldRepaint(covariant _IndentedTreePainter oldDelegate) =>
      rows != oldDelegate.rows || colorScheme != oldDelegate.colorScheme;
}
