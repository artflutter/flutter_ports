// Original code, not ported from D3: Dot plot (@d3/dot-plot/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const List<String> _ageGroups = [
  '<10',
  '10–19',
  '20–29',
  '30–39',
  '40–49',
  '50–59',
  '60+',
];

final class const _StateAgeRow({
  required final String state,
  required final String code,
  required final List<double> shares,
});

/// U.S. state population shares across seven age brackets (modeled after
/// `@d3/dot-plot/2`).
const List<_StateAgeRow> _stateRows = [
  _StateAgeRow(
    state: 'Utah',
    code: 'UT',
    shares: [0.168, 0.162, 0.156, 0.144, 0.114, 0.100, 0.156],
  ),
  _StateAgeRow(
    state: 'District of Columbia',
    code: 'DC',
    shares: [0.104, 0.098, 0.214, 0.186, 0.122, 0.110, 0.166],
  ),
  _StateAgeRow(
    state: 'Alaska',
    code: 'AK',
    shares: [0.138, 0.136, 0.150, 0.146, 0.122, 0.128, 0.180],
  ),
  _StateAgeRow(
    state: 'Texas',
    code: 'TX',
    shares: [0.140, 0.145, 0.146, 0.142, 0.128, 0.120, 0.179],
  ),
  _StateAgeRow(
    state: 'California',
    code: 'CA',
    shares: [0.122, 0.130, 0.148, 0.144, 0.130, 0.124, 0.202],
  ),
  _StateAgeRow(
    state: 'Colorado',
    code: 'CO',
    shares: [0.120, 0.126, 0.150, 0.152, 0.130, 0.122, 0.200],
  ),
  _StateAgeRow(
    state: 'Georgia',
    code: 'GA',
    shares: [0.128, 0.138, 0.140, 0.134, 0.132, 0.128, 0.200],
  ),
  _StateAgeRow(
    state: 'Washington',
    code: 'WA',
    shares: [0.120, 0.124, 0.142, 0.146, 0.128, 0.124, 0.216],
  ),
  _StateAgeRow(
    state: 'Illinois',
    code: 'IL',
    shares: [0.118, 0.130, 0.138, 0.136, 0.128, 0.130, 0.220],
  ),
  _StateAgeRow(
    state: 'New York',
    code: 'NY',
    shares: [0.112, 0.120, 0.144, 0.138, 0.126, 0.132, 0.228],
  ),
  _StateAgeRow(
    state: 'Massachusetts',
    code: 'MA',
    shares: [0.106, 0.122, 0.146, 0.134, 0.126, 0.136, 0.230],
  ),
  _StateAgeRow(
    state: 'North Carolina',
    code: 'NC',
    shares: [0.118, 0.130, 0.136, 0.130, 0.130, 0.130, 0.226],
  ),
  _StateAgeRow(
    state: 'Arizona',
    code: 'AZ',
    shares: [0.120, 0.130, 0.136, 0.128, 0.120, 0.122, 0.244],
  ),
  _StateAgeRow(
    state: 'Oregon',
    code: 'OR',
    shares: [0.110, 0.120, 0.136, 0.140, 0.128, 0.124, 0.242],
  ),
  _StateAgeRow(
    state: 'Michigan',
    code: 'MI',
    shares: [0.114, 0.128, 0.134, 0.124, 0.122, 0.136, 0.242],
  ),
  _StateAgeRow(
    state: 'Ohio',
    code: 'OH',
    shares: [0.118, 0.128, 0.132, 0.126, 0.122, 0.134, 0.240],
  ),
  _StateAgeRow(
    state: 'Pennsylvania',
    code: 'PA',
    shares: [0.110, 0.122, 0.132, 0.126, 0.122, 0.136, 0.252],
  ),
  _StateAgeRow(
    state: 'Montana',
    code: 'MT',
    shares: [0.116, 0.124, 0.132, 0.126, 0.116, 0.128, 0.258],
  ),
  _StateAgeRow(
    state: 'Hawaii',
    code: 'HI',
    shares: [0.116, 0.116, 0.134, 0.134, 0.122, 0.122, 0.256],
  ),
  _StateAgeRow(
    state: 'New Hampshire',
    code: 'NH',
    shares: [0.098, 0.120, 0.126, 0.122, 0.126, 0.148, 0.260],
  ),
  _StateAgeRow(
    state: 'West Virginia',
    code: 'WV',
    shares: [0.106, 0.118, 0.124, 0.120, 0.124, 0.136, 0.272],
  ),
  _StateAgeRow(
    state: 'Vermont',
    code: 'VT',
    shares: [0.098, 0.124, 0.130, 0.120, 0.120, 0.138, 0.270],
  ),
  _StateAgeRow(
    state: 'Florida',
    code: 'FL',
    shares: [0.106, 0.114, 0.124, 0.126, 0.124, 0.130, 0.276],
  ),
  _StateAgeRow(
    state: 'Maine',
    code: 'ME',
    shares: [0.096, 0.114, 0.118, 0.120, 0.124, 0.142, 0.286],
  ),
];

final List<Color> _spectralColors = schemeSpectral[7]!.toUiColors();

List<_StateAgeRow> _sortedRows(int? ageIndex) {
  final list = List<_StateAgeRow>.of(_stateRows);
  if (ageIndex == null) {
    list.sort((a, b) => a.state.compareTo(b.state));
  } else {
    list.sort((a, b) => b.shares[ageIndex].compareTo(a.shares[ageIndex]));
  }
  return list;
}

/// Live miniature thumbnail for the Dot plot gallery card.
class const DotPlotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DotPlotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DotPlotThumbnailPainter(lineColor: scheme.outlineVariant),
    );
  }
}

class _DotPlotThumbnailPainter({required final Color lineColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 8.0;
    final rows = _sortedRows(6).take(12).toList();
    final x = scaleLinear(
      domain: [0.08, 0.30],
      range: [padX, math.max(padX + 1, size.width - padX)],
    );
    final y = scalePoint<String>(
      domain: [for (final r in rows) r.code],
      range: [padY, math.max(padY + 1, size.height - padY)],
    )..padding = 0.4;

    final rangePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.1;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (final row in rows) {
      final cy = y(row.code)!;
      var minVal = row.shares.first;
      var maxVal = row.shares.first;
      for (final s in row.shares) {
        if (s < minVal) minVal = s;
        if (s > maxVal) maxVal = s;
      }
      canvas.drawLine(Offset(x(minVal), cy), Offset(x(maxVal), cy), rangePaint);
      for (var i = 0; i < row.shares.length; i++) {
        dotPaint.color = _spectralColors[i];
        canvas.drawCircle(Offset(x(row.shares[i]), cy), 2.3, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotPlotThumbnailPainter oldDelegate) =>
      lineColor != oldDelegate.lineColor;
}

/// Interactive U.S. state age-group horizontal Cleveland dot plot
/// (`@d3/dot-plot/2`).
class const DotPlotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DotPlotPage].
  this;

  @override
  State<DotPlotPage> createState() => _DotPlotPageState();
}

class _DotPlotPageState() extends State<DotPlotPage> {
  static const double _marginTop = 34;
  static const double _marginBottom = 18;

  /// Null sorts alphabetically; 0..6 sorts descending by that age group.
  int? _sortAgeIndex = 6;
  final ValueNotifier<String?> _hoveredCode = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = _sortedRows(_sortAgeIndex);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Sort by',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              ChoiceChip(
                label: const Text('State (A–Z)'),
                selected: _sortAgeIndex == null,
                onSelected: (_) => setState(() => _sortAgeIndex = null),
              ),
              for (var i = 0; i < _ageGroups.length; i++)
                ChoiceChip(
                  avatar: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _spectralColors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.onSurface.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                  label: Text(_ageGroups[i]),
                  selected: _sortAgeIndex == i,
                  onSelected: (_) => setState(() => _sortAgeIndex = i),
                ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredCode,
        builder: (context, code, _) {
          if (code == null) {
            return Text(
              'Hover or tap any state row to inspect its age distribution '
              'across all ${_ageGroups.length} brackets.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = rows.firstWhere((r) => r.code == code);
          return Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${row.state} (${row.code})',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              for (var i = 0; i < _ageGroups.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _spectralColors[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_ageGroups[i]}: ${_pctFmt(row.shares[i])}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: _sortAgeIndex == i
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _sortAgeIndex == i
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);

          void hitTest(Offset local) {
            final plotH = math.max<double>(
              40,
              size.height - _marginTop - _marginBottom,
            );
            final y = scalePoint<String>(
              domain: [for (final r in rows) r.code],
              range: [0, plotH],
            )..padding = 0.6;
            final py = local.dy - _marginTop;
            if (py < -12 || py > plotH + 12) {
              _hoveredCode.value = null;
              return;
            }
            String? best;
            var bestDist = double.infinity;
            for (final r in rows) {
              final d = (y(r.code)! - py).abs();
              if (d < bestDist) {
                bestDist = d;
                best = r.code;
              }
            }
            _hoveredCode.value = bestDist <= 18 ? best : null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredCode.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _DotPlotPainter(
                  rows: rows,
                  highlightAgeIndex: _sortAgeIndex,
                  hoveredCode: _hoveredCode,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleLinear, scalePoint), '
          'flutter_d3_scale_chromatic_port (schemeSpectral), '
          'flutter_d3_axis_port (Axis.top, Axis.left, paintAxis), and '
          'flutter_d3_format_port.',
    );
  }
}

class _DotPlotPainter({
  required final List<_StateAgeRow> rows,
  required final int? highlightAgeIndex,
  required final ValueNotifier<String?> hoveredCode,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredCode);

  static const double _marginLeft = 46;
  static const double _marginRight = 24;
  static const double _marginTop = 34;
  static const double _marginBottom = 18;

  static final d3fmt.NumberFormat _pctAxisFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final x = scaleLinear(domain: [0.08, 0.30], range: [0, plotW])..nice();
    final y = scalePoint<String>(
      domain: [for (final r in rows) r.code],
      range: [0, plotH],
    )..padding = 0.6;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.6);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.48);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 10.5,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.top(AxisScale.linear(x))
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _pctAxisFmt.call;
    final leftAxis = Axis.left(AxisScale.point<String>(y))
      ..tickSizeInner = 0
      ..tickSizeOuter = 0
      ..tickPadding = 8;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );
    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: labelStyle.copyWith(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    final hovered = hoveredCode.value;
    final rowBgPaint = Paint()
      ..color = colorScheme.primaryContainer.withValues(alpha: 0.35);
    final linePaint = Paint()..strokeCap = StrokeCap.round;
    final dotFill = Paint()..style = PaintingStyle.fill;
    final dotStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final row in rows) {
      final cy = _marginTop + y(row.code)!;
      final isHovered = hovered == row.code;

      if (isHovered) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(_marginLeft - 38, cy - 9, plotW + 46, 18),
            const Radius.circular(4),
          ),
          rowBgPaint,
        );
      }

      var minVal = row.shares.first;
      var maxVal = row.shares.first;
      for (final s in row.shares) {
        if (s < minVal) minVal = s;
        if (s > maxVal) maxVal = s;
      }

      linePaint
        ..color = isHovered
            ? colorScheme.onSurface.withValues(alpha: 0.7)
            : colorScheme.outlineVariant.withValues(
                alpha: hovered == null ? 0.95 : 0.4,
              )
        ..strokeWidth = isHovered ? 2.4 : 1.5;

      canvas.drawLine(
        Offset(_marginLeft + x(minVal), cy),
        Offset(_marginLeft + x(maxVal), cy),
        linePaint,
      );

      for (var i = 0; i < row.shares.length; i++) {
        final cx = _marginLeft + x(row.shares[i]);
        final isSortedAge = highlightAgeIndex == i;
        final radius = isHovered
            ? (isSortedAge ? 5.6 : 4.6)
            : (isSortedAge ? 4.4 : 3.6);
        final alpha = hovered == null || isHovered ? 1.0 : 0.35;
        dotFill.color = _spectralColors[i].withValues(alpha: alpha);
        dotStroke
          ..color = (isSortedAge ? colorScheme.onSurface : colorScheme.surface)
              .withValues(alpha: isHovered ? 0.95 : 0.7 * alpha)
          ..strokeWidth = isSortedAge ? 1.4 : 0.9;

        canvas
          ..drawCircle(Offset(cx, cy), radius, dotFill)
          ..drawCircle(Offset(cx, cy), radius, dotStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotPlotPainter oldDelegate) =>
      rows != oldDelegate.rows ||
      highlightAgeIndex != oldDelegate.highlightAgeIndex ||
      colorScheme != oldDelegate.colorScheme;
}
