// Original code, not ported from D3: Calendar heatmap (@d3/calendar/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_time_port/flutter_d3_time_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _TradingDay(
  final DateTime date,
  final double? change,
  final double close,
);

enum _CalendarWeekMode(final String label) {
  weekdays('Weekdays (Mon–Fri)'),
  fullWeek('Full Week (Sun–Sat)'),
}

const List<int> _years = [2021, 2022, 2023, 2024];

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayInitials = ['M', 'T', 'W', 'T', 'F'];
const List<String> _fullWeekInitials = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
const List<String> _dayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Deterministic multi-year daily equity index changes (2021–2024), modeled
/// after the Dow Jones Industrial Average calendar (`@d3/calendar/2`).
final Map<int, List<_TradingDay>> _calendarByYear = _buildCalendarData();

Map<int, List<_TradingDay>> _buildCalendarData() {
  final rng = math.Random(20240101);
  final byYear = <int, List<_TradingDay>>{};
  var close = 30600.0;
  var vol = 0.0085;

  for (final year in _years) {
    final days = utcDay.range(DateTime.utc(year), DateTime.utc(year + 1));
    final entries = <_TradingDay>[];
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final isWeekend =
          d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;
      if (isWeekend) {
        entries.add(_TradingDay(d, null, close));
        continue;
      }
      // Clustered GARCH-like volatility with occasional regime shocks.
      final u1 = math.max<double>(1e-9, rng.nextDouble());
      final u2 = rng.nextDouble();
      final z = math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
      final regime = year == 2022 ? 1.35 : 0.92;
      final drift = year == 2022 ? -0.0003 : 0.00045;
      final shock = rng.nextDouble() < 0.025
          ? (rng.nextBool() ? 2.4 : -2.6)
          : 1.0;
      final pct = (drift + z * vol * regime * shock).clamp(-0.055, 0.055);
      vol = (0.88 * vol + 0.12 * (0.006 + pct.abs() * 0.65)).clamp(
        0.005,
        0.024,
      );
      close = math.max(15000, close * (1 + pct));
      entries.add(_TradingDay(d, pct, close));
    }
    byYear[year] = entries;
  }
  return byYear;
}

ScaleDiverging<Color> _makeDivergingScale() => scaleDiverging<Color>(
  interpolatePiYG.toUiColorInterpolator(),
  domain: const [-0.04, 0, 0.04],
)..clamp = true;

int _weekColumn(DateTime d, _CalendarWeekMode mode) {
  final yearStart = utcYear.floor(d);
  return mode == _CalendarWeekMode.weekdays
      ? utcMonday.count(yearStart, d)
      : utcSunday.count(yearStart, d);
}

int _dayRow(DateTime d, _CalendarWeekMode mode) =>
    mode == _CalendarWeekMode.weekdays ? d.weekday - 1 : d.weekday % 7;

String _formatIsoDate(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${_dayNames[d.weekday - 1]}, ${d.year}-$m-$day';
}

/// Live miniature thumbnail for the Calendar heatmap gallery card.
class const CalendarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CalendarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CalendarThumbnailPainter(
        emptyColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    );
  }
}

class _CalendarThumbnailPainter({required final Color emptyColor})
    extends CustomPainter {
  static final ScaleDiverging<Color> _color = _makeDivergingScale();

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 6.0;
    const padY = 8.0;
    final yearsToDraw = _years.sublist(1); // 3 compact bands in thumbnail
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);
    const cols = 53;
    const rows = 5;
    const yearGap = 6.0;
    final yearH = (h - yearGap * (yearsToDraw.length - 1)) / yearsToDraw.length;
    final cell = math.min(w / cols, yearH / rows);
    final offsetX = padX + (w - cell * cols) / 2;

    final paint = Paint()..style = PaintingStyle.fill;
    for (var yi = 0; yi < yearsToDraw.length; yi++) {
      final year = yearsToDraw[yi];
      final topY = padY + yi * (yearH + yearGap);
      for (final td in _calendarByYear[year]!) {
        if (td.change == null) continue;
        final col = _weekColumn(td.date, _CalendarWeekMode.weekdays);
        final row = _dayRow(td.date, _CalendarWeekMode.weekdays);
        paint.color = _color(td.change!);
        canvas.drawRect(
          Rect.fromLTWH(
            offsetX + col * cell + 0.3,
            topY + row * cell + 0.3,
            math.max(1, cell - 0.6),
            math.max(1, cell - 0.6),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CalendarThumbnailPainter oldDelegate) =>
      emptyColor != oldDelegate.emptyColor;
}

/// Interactive Calendar heatmap visualization (`@d3/calendar/2`).
class const CalendarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CalendarPage].
  this;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState() extends State<CalendarPage> {
  _CalendarWeekMode _mode = _CalendarWeekMode.weekdays;
  final ValueNotifier<_TradingDay?> _hovered = ValueNotifier<_TradingDay?>(
    null,
  );
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.1%');
  final d3fmt.NumberFormat _closeFmt = d3fmt.format(',.0f');

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chartH = _mode == _CalendarWeekMode.weekdays ? 460.0 : 540.0;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: chartH,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Layout',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final m in _CalendarWeekMode.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) {
                _hovered.value = null;
                setState(() => _mode = m);
              },
            ),
          const SizedBox(width: 8),
          _DivergingColorBar(colorScheme: scheme),
        ],
      ),
      readout: ValueListenableBuilder<_TradingDay?>(
        valueListenable: _hovered,
        builder: (context, td, _) {
          if (td == null) {
            return Text(
              'Hover or tap any calendar day to inspect daily return '
              '(${_years.first}–${_years.last}, diverging PiYG scale).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final wk = utcWeek.count(utcYear.floor(td.date), td.date) + 1;
          if (td.change == null) {
            return Row(
              children: [
                Text(
                  _formatIsoDate(td.date),
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 12),
                Text(
                  'Market closed (Weekend) · Week $wk',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            );
          }
          final c = _makeDivergingScale()(td.change!);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatIsoDate(td.date),
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                _pctFmt(td.change!),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Close ${_closeFmt(td.close)} · Week $wk',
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
          final geom = _computeCalendarGeometry(size, _mode);

          void hitTest(Offset local) {
            for (var yi = 0; yi < _years.length; yi++) {
              final year = _years[yi];
              final topY = geom.yearTop(yi);
              final rowCount = _mode == _CalendarWeekMode.weekdays ? 5 : 7;
              final gridH = rowCount * geom.cellSize;
              if (local.dy < topY || local.dy > topY + gridH) continue;
              final col = ((local.dx - geom.gridLeft) / geom.cellSize).floor();
              final row = ((local.dy - topY) / geom.cellSize).floor();
              if (col < 0 || col >= 54 || row < 0 || row >= rowCount) {
                _hovered.value = null;
                return;
              }
              for (final td in _calendarByYear[year]!) {
                if (_mode == _CalendarWeekMode.weekdays &&
                    (td.date.weekday == DateTime.saturday ||
                        td.date.weekday == DateTime.sunday)) {
                  continue;
                }
                if (_weekColumn(td.date, _mode) == col &&
                    _dayRow(td.date, _mode) == row) {
                  _hovered.value = td;
                  return;
                }
              }
              _hovered.value = null;
              return;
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
                painter: _CalendarPainter(
                  mode: _mode,
                  geometry: geom,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_time_port (utcWeek, utcSunday, utcMonday, '
          'utcDay, utcMonth, utcYear), flutter_d3_scale_port '
          '(scaleDiverging), flutter_d3_scale_chromatic_port '
          '(interpolatePiYG), and flutter_d3_format_port (format).',
    );
  }
}

final class const _CalendarGeometry({
  required final double gridLeft,
  required final double topPad,
  required final double cellSize,
  required final double yearStride,
  required final int rowCount,
}) {
  double yearTop(int index) => topPad + index * yearStride;
}

_CalendarGeometry _computeCalendarGeometry(Size size, _CalendarWeekMode mode) {
  const leftMargin = 62.0;
  const rightMargin = 18.0;
  const topPad = 24.0;
  const bottomPad = 14.0;
  const monthLabelH = 18.0;
  const yearGap = 14.0;
  final rows = mode == _CalendarWeekMode.weekdays ? 5 : 7;

  final availW = math.max<double>(100, size.width - leftMargin - rightMargin);
  final availH = math.max<double>(100, size.height - topPad - bottomPad);
  final maxCellW = availW / 54;
  final maxCellH =
      (availH - (_years.length - 1) * (yearGap + monthLabelH) - monthLabelH) /
      (_years.length * rows);
  final cell = math.max<double>(4, math.min(maxCellW, maxCellH));
  final totalW = cell * 53;
  final gridLeft = leftMargin + math.max<double>(0, (availW - totalW) / 2);
  final stride = rows * cell + monthLabelH + yearGap;

  return _CalendarGeometry(
    gridLeft: gridLeft,
    topPad: topPad + monthLabelH,
    cellSize: cell,
    yearStride: stride,
    rowCount: rows,
  );
}

class _CalendarPainter({
  required final _CalendarWeekMode mode,
  required final _CalendarGeometry geometry,
  required final ValueNotifier<_TradingDay?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  static final ScaleDiverging<Color> _color = _makeDivergingScale();

  @override
  void paint(Canvas canvas, Size size) {
    final cell = geometry.cellSize;
    final gap = math.min<double>(1.5, cell * 0.12);
    final initials = mode == _CalendarWeekMode.weekdays
        ? _weekdayInitials
        : _fullWeekInitials;
    final active = hovered.value;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final emptyColor = colorScheme.surfaceContainerHighest.withValues(
      alpha: 0.45,
    );
    final monthSepPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = colorScheme.surfaceContainerLowest;
    final hoverBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = colorScheme.onSurface;

    for (var yi = 0; yi < _years.length; yi++) {
      final year = _years[yi];
      final topY = geometry.yearTop(yi);

      // Year label on the left.
      TextPainter(
          text: TextSpan(
            text: '$year',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(geometry.gridLeft - 52, topY + 2));

      // Day-of-week initials immediately left of the cells.
      for (var r = 0; r < initials.length; r++) {
        if (cell < 9 && r.isOdd) continue;
        final tp = TextPainter(
          text: TextSpan(
            text: initials[r],
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: math.min(9.5, cell * 0.72),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            geometry.gridLeft - tp.width - 5,
            topY + r * cell + (cell - tp.height) / 2,
          ),
        );
      }

      // Draw day cells.
      for (final td in _calendarByYear[year]!) {
        if (mode == _CalendarWeekMode.weekdays &&
            (td.date.weekday == DateTime.saturday ||
                td.date.weekday == DateTime.sunday)) {
          continue;
        }
        final col = _weekColumn(td.date, mode);
        final row = _dayRow(td.date, mode);
        final rect = Rect.fromLTWH(
          geometry.gridLeft + col * cell + gap / 2,
          topY + row * cell + gap / 2,
          math.max(1, cell - gap),
          math.max(1, cell - gap),
        );
        fillPaint.color = td.change == null ? emptyColor : _color(td.change!);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
          fillPaint,
        );
        if (active != null && active.date == td.date) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
            hoverBorder,
          );
        }
      }

      // Month labels and crisp Bostock-style month separator paths.
      final months = utcMonth.range(DateTime.utc(year), DateTime.utc(year + 1));
      for (var mi = 0; mi < months.length; mi++) {
        final mStart = months[mi];
        final firstCol = _weekColumn(mStart, mode);

        TextPainter(
            text: TextSpan(
              text: _monthNames[mi],
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            textDirection: TextDirection.ltr,
          )
          ..layout()
          ..paint(
            canvas,
            Offset(geometry.gridLeft + firstCol * cell + 2, topY - 14),
          );

        if (mi == 0) continue;
        final d0 = mode == _CalendarWeekMode.weekdays
            ? math.min(5, mStart.weekday - 1)
            : mStart.weekday % 7;
        final w0 = _weekColumn(mStart, mode);
        final path = Path();
        final x0 = geometry.gridLeft + w0 * cell;
        final x1 = geometry.gridLeft + (w0 + 1) * cell;
        if (d0 == 0) {
          path
            ..moveTo(x0, topY)
            ..lineTo(x0, topY + geometry.rowCount * cell);
        } else {
          path
            ..moveTo(x1, topY)
            ..lineTo(x1, topY + d0 * cell)
            ..lineTo(x0, topY + d0 * cell)
            ..lineTo(x0, topY + geometry.rowCount * cell);
        }
        canvas.drawPath(path, monthSepPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CalendarPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      geometry != oldDelegate.geometry ||
      colorScheme != oldDelegate.colorScheme;
}

class const _DivergingColorBar({required final ColorScheme colorScheme})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final interp = interpolatePiYG.toUiColorInterpolator();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '−4%',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 110,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: colorScheme.outlineVariant),
            gradient: LinearGradient(
              colors: [for (var i = 0; i <= 10; i++) interp(i / 10)],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '+4%',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
