// Original code, not ported from D3: Parallel sets (@d3/parallel-sets).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _TitanicCell({
  required final String cabinClass,
  required final String sex,
  required final String age,
  required final bool survived,
  required final int count,
});

/// Canonical R / Observable `@d3/parallel-sets` Titanic contingency table
/// (2,201 passengers across Class, Sex, Age, and Survived).
const List<_TitanicCell> _titanicData = <_TitanicCell>[
  _TitanicCell(
    cabinClass: '1st',
    sex: 'Female',
    age: 'Child',
    survived: true,
    count: 1,
  ),
  _TitanicCell(
    cabinClass: '1st',
    sex: 'Male',
    age: 'Child',
    survived: true,
    count: 5,
  ),
  _TitanicCell(
    cabinClass: '1st',
    sex: 'Female',
    age: 'Adult',
    survived: true,
    count: 140,
  ),
  _TitanicCell(
    cabinClass: '1st',
    sex: 'Female',
    age: 'Adult',
    survived: false,
    count: 4,
  ),
  _TitanicCell(
    cabinClass: '1st',
    sex: 'Male',
    age: 'Adult',
    survived: true,
    count: 57,
  ),
  _TitanicCell(
    cabinClass: '1st',
    sex: 'Male',
    age: 'Adult',
    survived: false,
    count: 118,
  ),
  _TitanicCell(
    cabinClass: '2nd',
    sex: 'Female',
    age: 'Child',
    survived: true,
    count: 13,
  ),
  _TitanicCell(
    cabinClass: '2nd',
    sex: 'Male',
    age: 'Child',
    survived: true,
    count: 11,
  ),
  _TitanicCell(
    cabinClass: '2nd',
    sex: 'Female',
    age: 'Adult',
    survived: true,
    count: 80,
  ),
  _TitanicCell(
    cabinClass: '2nd',
    sex: 'Female',
    age: 'Adult',
    survived: false,
    count: 13,
  ),
  _TitanicCell(
    cabinClass: '2nd',
    sex: 'Male',
    age: 'Adult',
    survived: true,
    count: 14,
  ),
  _TitanicCell(
    cabinClass: '2nd',
    sex: 'Male',
    age: 'Adult',
    survived: false,
    count: 154,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Female',
    age: 'Child',
    survived: true,
    count: 14,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Female',
    age: 'Child',
    survived: false,
    count: 17,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Male',
    age: 'Child',
    survived: true,
    count: 13,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Male',
    age: 'Child',
    survived: false,
    count: 35,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Female',
    age: 'Adult',
    survived: true,
    count: 76,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Female',
    age: 'Adult',
    survived: false,
    count: 89,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Male',
    age: 'Adult',
    survived: true,
    count: 75,
  ),
  _TitanicCell(
    cabinClass: '3rd',
    sex: 'Male',
    age: 'Adult',
    survived: false,
    count: 387,
  ),
  _TitanicCell(
    cabinClass: 'Crew',
    sex: 'Female',
    age: 'Adult',
    survived: true,
    count: 20,
  ),
  _TitanicCell(
    cabinClass: 'Crew',
    sex: 'Female',
    age: 'Adult',
    survived: false,
    count: 3,
  ),
  _TitanicCell(
    cabinClass: 'Crew',
    sex: 'Male',
    age: 'Adult',
    survived: true,
    count: 192,
  ),
  _TitanicCell(
    cabinClass: 'Crew',
    sex: 'Male',
    age: 'Adult',
    survived: false,
    count: 670,
  ),
];

enum _Dimension(final String title, final List<String> categories) {
  cabinClass('Class', ['1st', '2nd', '3rd', 'Crew']),
  sex('Sex', ['Female', 'Male']),
  age('Age', ['Child', 'Adult']),
  survived('Survived', ['Survived', 'Perished']),
}

String _cellValue(_TitanicCell c, _Dimension d) => switch (d) {
  _Dimension.cabinClass => c.cabinClass,
  _Dimension.sex => c.sex,
  _Dimension.age => c.age,
  _Dimension.survived => c.survived ? 'Survived' : 'Perished',
};

enum _DimOrder(final String label, final List<_Dimension> dims) {
  classic('Class → Sex → Age → Survived', [
    _Dimension.cabinClass,
    _Dimension.sex,
    _Dimension.age,
    _Dimension.survived,
  ]),
  bySex('Sex → Class → Age → Survived', [
    _Dimension.sex,
    _Dimension.cabinClass,
    _Dimension.age,
    _Dimension.survived,
  ]),
  outcomeFirst('Survived → Class → Sex → Age', [
    _Dimension.survived,
    _Dimension.cabinClass,
    _Dimension.sex,
    _Dimension.age,
  ]),
}

enum _SurvivalFilter(final String label) {
  all('All'),
  survived('Survived'),
  perished('Perished'),
}

final class _SetNode(
  final int col,
  final _Dimension dimension,
  final String category,
  final int total,
  final int survivedCount,
  final Rect rect,
);

final class _SetRibbon(
  final int id,
  final int col,
  final _SetNode source,
  final _SetNode target,
  final bool survived,
  final int count,
  final double y0Top,
  final double y0Bot,
  final double y1Top,
  final double y1Bot,
  final Path path,
);

final class _ParallelSetsLayout(
  final List<_Dimension> dims,
  final List<double> columnXs,
  final List<_SetNode> nodes,
  final List<_SetRibbon> ribbons,
  final int totalPassengers,
);

final d3s.Area<(double, double, double)> _ribbonArea =
    d3s.area<(double, double, double)>()
      ..x0 = ((d, _, _) => d.$1)
      ..y0 = ((d, _, _) => d.$2)
      ..y1 = ((d, _, _) => d.$3)
      ..curve = d3s.curveBumpX;

_ParallelSetsLayout _computeParallelSets({
  required Rect bounds,
  required List<_Dimension> dims,
  double nodeWidth = 10,
  double nodePadding = 14,
}) {
  const total = 2201;
  final colCount = dims.length;
  final colStep = colCount > 1
      ? (bounds.width - nodeWidth) / (colCount - 1)
      : 0.0;

  final columnXs = <double>[
    for (var c = 0; c < colCount; c++) bounds.left + c * colStep,
  ];

  // Build nodes per column.
  final nodesByCol = List<List<_SetNode>>.generate(colCount, (_) => []);
  final nodeLookup = <String, _SetNode>{};

  for (var c = 0; c < colCount; c++) {
    final dim = dims[c];
    final activeCats = <String>[];
    final totals = <String, int>{};
    final survivedTotals = <String, int>{};
    for (final cat in dim.categories) {
      var sum = 0;
      var surv = 0;
      for (final cell in _titanicData) {
        if (_cellValue(cell, dim) == cat) {
          sum += cell.count;
          if (cell.survived) surv += cell.count;
        }
      }
      if (sum > 0) {
        activeCats.add(cat);
        totals[cat] = sum;
        survivedTotals[cat] = surv;
      }
    }

    final availH = math.max<double>(
      20,
      bounds.height - (activeCats.length - 1) * nodePadding,
    );
    var y = bounds.top;
    for (final cat in activeCats) {
      final t = totals[cat]!;
      final h = math.max<double>(2.5, availH * (t / total));
      final node = _SetNode(
        c,
        dim,
        cat,
        t,
        survivedTotals[cat]!,
        Rect.fromLTWH(columnXs[c], y, nodeWidth, h),
      );
      nodesByCol[c].add(node);
      nodeLookup['$c:$cat'] = node;
      y += h + nodePadding;
    }
  }

  // Build ribbons between adjacent columns, grouped by (srcCat, dstCat, surv).
  final ribbons = <_SetRibbon>[];
  var nextId = 0;
  for (var c = 0; c < colCount - 1; c++) {
    final srcDim = dims[c];
    final dstDim = dims[c + 1];
    final counts = <(String, String, bool), int>{};
    for (final cell in _titanicData) {
      final sCat = _cellValue(cell, srcDim);
      final dCat = _cellValue(cell, dstDim);
      final key = (sCat, dCat, cell.survived);
      counts[key] = (counts[key] ?? 0) + cell.count;
    }

    // Track current vertical stack cursor on each source & target node.
    final srcCursor = <String, double>{
      for (final n in nodesByCol[c]) n.category: n.rect.top,
    };
    final dstCursor = <String, double>{
      for (final n in nodesByCol[c + 1]) n.category: n.rect.top,
    };

    // Order flows deterministically: source category order, target category
    // order, then Survived before Perished so ribbons avoid tangling.
    for (final sNode in nodesByCol[c]) {
      for (final dNode in nodesByCol[c + 1]) {
        for (final surv in const [true, false]) {
          final cnt = counts[(sNode.category, dNode.category, surv)] ?? 0;
          if (cnt == 0) continue;
          final hSrc = sNode.rect.height * (cnt / sNode.total);
          final hDst = dNode.rect.height * (cnt / dNode.total);

          final y0Top = srcCursor[sNode.category]!;
          final y0Bot = y0Top + hSrc;
          srcCursor[sNode.category] = y0Bot;

          final y1Top = dstCursor[dNode.category]!;
          final y1Bot = y1Top + hDst;
          dstCursor[dNode.category] = y1Bot;

          final path = _ribbonArea.toUiPath(<(double, double, double)>[
            (sNode.rect.right, y0Top, y0Bot),
            (dNode.rect.left, y1Top, y1Bot),
          ]);

          ribbons.add(
            _SetRibbon(
              nextId++,
              c,
              sNode,
              dNode,
              surv,
              cnt,
              y0Top,
              y0Bot,
              y1Top,
              y1Bot,
              path,
            ),
          );
        }
      }
    }
  }

  final allNodes = <_SetNode>[for (final col in nodesByCol) ...col];
  return _ParallelSetsLayout(dims, columnXs, allNodes, ribbons, total);
}

Color _ribbonColor(bool survived, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  if (survived) {
    return dark ? const Color(0xFFFB7185) : const Color(0xFFDA4F81);
  }
  return dark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
}

/// Static miniature thumbnail for the Parallel sets gallery card.
class const ParallelSetsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ParallelSetsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ParallelSetsThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _ParallelSetsThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Rect.fromLTWH(
      8,
      8,
      math.max<double>(20, size.width - 16),
      math.max<double>(20, size.height - 16),
    );
    final layout = _computeParallelSets(
      bounds: bounds,
      dims: _DimOrder.classic.dims,
      nodeWidth: 4,
      nodePadding: 5,
    );

    final survColor = _ribbonColor(true, colorScheme.brightness);
    final diedColor = _ribbonColor(false, colorScheme.brightness);
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw perished first, survived on top.
    for (final survPass in const [false, true]) {
      paint.color = (survPass ? survColor : diedColor).withValues(
        alpha: survPass ? 0.72 : 0.35,
      );
      for (final r in layout.ribbons) {
        if (r.survived != survPass) continue;
        canvas.drawPath(r.path, paint);
      }
    }

    final nodePaint = Paint()..color = colorScheme.onSurface;
    for (final n in layout.nodes) {
      canvas.drawRect(n.rect, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParallelSetsThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Titanic Parallel sets diagram (`@d3/parallel-sets`).
class const ParallelSetsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ParallelSetsPage].
  this;

  @override
  State<ParallelSetsPage> createState() => _ParallelSetsPageState();
}

class _ParallelSetsPageState() extends State<ParallelSetsPage> {
  _DimOrder _order = _DimOrder.classic;
  _SurvivalFilter _filter = _SurvivalFilter.all;
  int? _hoveredRibbonId;
  _SetNode? _hoveredNode;

  static final d3fmt.NumberFormat _intFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final survColor = _ribbonColor(true, scheme.brightness);
    final diedColor = _ribbonColor(false, scheme.brightness);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final ord in _DimOrder.values)
            ChoiceChip(
              label: Text(ord.label),
              selected: _order == ord,
              onSelected: (_) => setState(() {
                _order = ord;
                _hoveredRibbonId = null;
                _hoveredNode = null;
              }),
            ),
          SegmentedButton<_SurvivalFilter>(
            segments: [
              for (final f in _SurvivalFilter.values)
                ButtonSegment<_SurvivalFilter>(value: f, label: Text(f.label)),
            ],
            selected: {_filter},
            onSelectionChanged: (v) => setState(() => _filter = v.first),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: survColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text('Survived', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(width: 10),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: diedColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text('Perished', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
      readout: Builder(
        builder: (context) {
          if (_hoveredNode case final node?) {
            final rate = node.survivedCount / node.total;
            return Wrap(
              spacing: 14,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${node.dimension.title}: ${node.category}',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${_intFmt(node.total)} passengers '
                  '(${_pctFmt(node.total / 2201)} of total)',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Survival rate: ${_pctFmt(rate)} '
                  '(${_intFmt(node.survivedCount)} survived)',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }

          return Text(
            _hoveredRibbonId != null
                ? _describeHoveredRibbon()
                : 'Hover any flow ribbon or category bar to inspect Titanic '
                      'passenger counts and survival rates (2,201 total, '
                      '711 survived · 32.3%).',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: _hoveredRibbonId != null ? 'monospace' : null,
              color: _hoveredRibbonId != null
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final bounds = Rect.fromLTWH(
            56,
            34,
            math.max<double>(120, size.width - 112),
            math.max<double>(120, size.height - 54),
          );
          final layout = _computeParallelSets(
            bounds: bounds,
            dims: _order.dims,
          );

          void hitTest(Offset pos) {
            _SetNode? hitNode;
            for (final n in layout.nodes) {
              if (n.rect.inflate(6).contains(pos)) {
                hitNode = n;
                break;
              }
            }
            int? hitRibbon;
            if (hitNode == null) {
              // Check survived ribbons first so thin foreground bands are easy
              // to pick.
              for (final pass in const [true, false]) {
                for (final r in layout.ribbons) {
                  if (r.survived != pass) continue;
                  if (r.path.contains(pos)) {
                    hitRibbon = r.id;
                    break;
                  }
                }
                if (hitRibbon != null) break;
              }
            }
            if (hitNode != _hoveredNode || hitRibbon != _hoveredRibbonId) {
              setState(() {
                _hoveredNode = hitNode;
                _hoveredRibbonId = hitRibbon;
              });
            }
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              if (_hoveredNode != null || _hoveredRibbonId != null) {
                setState(() {
                  _hoveredNode = null;
                  _hoveredRibbonId = null;
                });
              }
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _ParallelSetsPainter(
                  layout: layout,
                  filter: _filter,
                  hoveredRibbonId: _hoveredRibbonId,
                  hoveredNode: _hoveredNode,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (area, curveBumpX, '
          'AreaUiPath.toUiPath) and flutter_d3_format_port on the 2,201 '
          'passenger Titanic contingency table.',
    );
  }

  String _describeHoveredRibbon() {
    final layout = _computeParallelSets(
      bounds: const Rect.fromLTWH(0, 0, 800, 420),
      dims: _order.dims,
    );
    final match = layout.ribbons
        .where((r) => r.id == _hoveredRibbonId)
        .firstOrNull;
    if (match == null) return '';
    final pairTotal = layout.ribbons
        .where(
          (r) =>
              r.col == match.col &&
              r.source.category == match.source.category &&
              r.target.category == match.target.category,
        )
        .fold<int>(0, (sum, r) => sum + r.count);
    final pairSurvived = layout.ribbons
        .where(
          (r) =>
              r.col == match.col &&
              r.source.category == match.source.category &&
              r.target.category == match.target.category &&
              r.survived,
        )
        .fold<int>(0, (sum, r) => sum + r.count);
    final outcome = match.survived ? 'Survived' : 'Perished';
    final survRate = pairTotal > 0 ? pairSurvived / pairTotal : 0.0;
    return '${match.source.category} → ${match.target.category} ($outcome): '
        '${_intFmt(match.count)} passengers '
        '(${_pctFmt(match.count / 2201)} of total · '
        'pair survival ${_pctFmt(survRate)})';
  }
}

class _ParallelSetsPainter({
  required final _ParallelSetsLayout layout,
  required final _SurvivalFilter filter,
  required final int? hoveredRibbonId,
  required final _SetNode? hoveredNode,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _intFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final survColor = _ribbonColor(true, colorScheme.brightness);
    final diedColor = _ribbonColor(false, colorScheme.brightness);
    final hasHover = hoveredRibbonId != null || hoveredNode != null;

    // Column headers above each dimension.
    final headerStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    );
    for (var c = 0; c < layout.dims.length; c++) {
      final tp = TextPainter(
        text: TextSpan(text: layout.dims[c].title, style: headerStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final cx = layout.columnXs[c] + 5;
      final lx = (cx - tp.width / 2).clamp(6.0, size.width - tp.width - 6.0);
      tp.paint(canvas, Offset(lx, 10));
    }

    // Draw ribbons: Perished first, Survived on top; hovered ribbon last.
    final paint = Paint()..style = PaintingStyle.fill;
    for (final pass in const [0, 1, 2]) {
      for (final r in layout.ribbons) {
        final isHovered =
            hoveredRibbonId == r.id ||
            (hoveredNode != null &&
                ((r.source.col == hoveredNode!.col &&
                        r.source.category == hoveredNode!.category) ||
                    (r.target.col == hoveredNode!.col &&
                        r.target.category == hoveredNode!.category)));
        final matchesFilter = switch (filter) {
          _SurvivalFilter.all => true,
          _SurvivalFilter.survived => r.survived,
          _SurvivalFilter.perished => !r.survived,
        };

        final ribbonPass = isHovered ? 2 : (r.survived ? 1 : 0);
        if (ribbonPass != pass) continue;

        double alpha;
        if (!matchesFilter) {
          alpha = 0.05;
        } else if (!hasHover) {
          alpha = r.survived ? 0.68 : 0.34;
        } else {
          alpha = isHovered ? (r.survived ? 0.90 : 0.68) : 0.08;
        }

        paint.color = (r.survived ? survColor : diedColor).withValues(
          alpha: alpha,
        );
        canvas.drawPath(r.path, paint);
      }
    }

    // Draw dimension category bars & crisp labels.
    final barPaint = Paint()..style = PaintingStyle.fill;
    final barBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colorScheme.surfaceContainerLowest;
    final lastCol = layout.dims.length - 1;

    for (final node in layout.nodes) {
      final isFocus =
          hoveredNode != null &&
          hoveredNode!.col == node.col &&
          hoveredNode!.category == node.category;
      barPaint.color = isFocus
          ? colorScheme.primary
          : colorScheme.onSurface.withValues(alpha: 0.85);
      canvas
        ..drawRect(node.rect, barPaint)
        ..drawRect(node.rect, barBorder);

      final labelText = node.rect.height >= 26
          ? '${node.category}\n${_intFmt(node.total)}'
          : '${node.category} (${_intFmt(node.total)})';
      final tp = TextPainter(
        text: TextSpan(
          text: labelText,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: isFocus ? 11.2 : 10.5,
            fontWeight: isFocus ? FontWeight.w700 : FontWeight.w600,
            height: 1.15,
          ),
        ),
        textAlign: node.col == lastCol ? TextAlign.left : TextAlign.right,
        textDirection: TextDirection.ltr,
      )..layout();

      final double lx;
      if (node.col == 0) {
        lx = math.max<double>(4, node.rect.left - tp.width - 6);
      } else if (node.col == lastCol) {
        lx = math.min<double>(size.width - tp.width - 4, node.rect.right + 6);
      } else {
        lx = node.rect.right + 6;
      }
      final ly = (node.rect.center.dy - tp.height / 2).clamp(
        24.0,
        size.height - tp.height - 4.0,
      );

      // Subtle pill backing for middle-column labels over ribbons.
      if (node.col > 0 && node.col < lastCol) {
        final pill = RRect.fromRectAndRadius(
          Rect.fromLTWH(lx - 4, ly - 2, tp.width + 8, tp.height + 4),
          const Radius.circular(4),
        );
        canvas.drawRRect(
          pill,
          Paint()
            ..color = colorScheme.surfaceContainerLowest.withValues(
              alpha: 0.82,
            ),
        );
      }
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _ParallelSetsPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      filter != oldDelegate.filter ||
      hoveredRibbonId != oldDelegate.hoveredRibbonId ||
      hoveredNode != oldDelegate.hoveredNode ||
      colorScheme != oldDelegate.colorScheme;
}
