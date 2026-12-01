// Original code, not ported from D3: Polar Clock (@mbostock/polar-clock).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const double _tau = math.pi * 2;

final Color Function(double) _rainbowUi = interpolateRainbow
    .toUiColorInterpolator();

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

const List<String> _weekdayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

enum _ClockMode(final String label) {
  live('Live'),
  scrub('Scrub'),
}

final class _ClockRing(
  final String label,
  final String valueLabel,
  final double fraction,
);

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

List<_ClockRing> _computeClockRings(DateTime dt) {
  final secFrac = (dt.second + dt.millisecond / 1000.0) / 60.0;
  final minFrac = (dt.minute + secFrac) / 60.0;
  final hourFrac = (dt.hour + minFrac) / 24.0;
  final weekdayIndex = dt.weekday - 1; // 0 = Monday .. 6 = Sunday
  final weekFrac = (weekdayIndex + hourFrac) / 7.0;
  final monthDays = _daysInMonth(dt.year, dt.month);
  final dayFrac = (dt.day - 1 + hourFrac) / monthDays;
  final monthFrac = (dt.month - 1 + dayFrac) / 12.0;

  String pad2(int n) => n.toString().padLeft(2, '0');

  return [
    _ClockRing('Month', _monthNames[dt.month - 1], monthFrac.clamp(0, 1)),
    _ClockRing('Day', '${dt.day}/$monthDays', dayFrac.clamp(0, 1)),
    _ClockRing('Weekday', _weekdayNames[weekdayIndex], weekFrac.clamp(0, 1)),
    _ClockRing('Hour', '${pad2(dt.hour)}h', hourFrac.clamp(0, 1)),
    _ClockRing('Minute', '${pad2(dt.minute)}m', minFrac.clamp(0, 1)),
    _ClockRing('Second', '${pad2(dt.second)}s', secFrac.clamp(0, 1)),
  ];
}

final DateTime _thumbSnapshot = DateTime(2026, 10, 14, 10, 22, 43, 500);

/// Static miniature thumbnail for the Polar Clock gallery card.
class const PolarClockThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PolarClockThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PolarClockPainter(
        dateTime: () => _thumbSnapshot,
        colorScheme: Theme.of(context).colorScheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Polar Clock visualization (`@mbostock/polar-clock`).
class const PolarClockPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PolarClockPage].
  this;

  @override
  State<PolarClockPage> createState() => _PolarClockPageState();
}

class _PolarClockPageState()
    extends State<PolarClockPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );

  _ClockMode _mode = _ClockMode.live;
  // Scrub state: day of year (0..364) and seconds into day (0..86399).
  double _scrubDayOfYear = 286;
  double _scrubSeconds = 14 * 3600 + 38 * 60 + 24;
  final ValueNotifier<int> _scrubTick = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _ticker.repeat();
  }

  DateTime _currentDateTime() {
    if (_mode == _ClockMode.live) return DateTime.now();
    final year = DateTime.now().year;
    final start = DateTime(year);
    final totalMs =
        (_scrubDayOfYear.round() * 86400 + _scrubSeconds).round() * 1000;
    return start.add(Duration(milliseconds: totalMs));
  }

  void _setMode(_ClockMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      if (mode == _ClockMode.scrub) {
        final now = DateTime.now();
        final startOfYear = DateTime(now.year);
        _scrubDayOfYear = now.difference(startOfYear).inDays.toDouble();
        _scrubSeconds = (now.hour * 3600 + now.minute * 60 + now.second)
            .toDouble();
        _ticker.stop();
        _scrubTick.value++;
      } else {
        _ticker.repeat();
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrubTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final repaint = _mode == _ClockMode.live ? _ticker : _scrubTick;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final mode in _ClockMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _mode == mode,
              onSelected: (_) => _setMode(mode),
            ),
          if (_mode == _ClockMode.scrub) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Time',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: Slider(
                    value: _scrubSeconds,
                    max: 86399,
                    onChanged: (v) {
                      setState(() => _scrubSeconds = v);
                      _scrubTick.value++;
                    },
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Day',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Slider(
                    value: _scrubDayOfYear,
                    max: 364,
                    onChanged: (v) {
                      setState(() => _scrubDayOfYear = v);
                      _scrubTick.value++;
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      readout: AnimatedBuilder(
        animation: repaint,
        builder: (context, _) {
          final dt = _currentDateTime();
          final rings = _computeClockRings(dt);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final r in rings)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: _rainbowUi(r.fraction),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${r.label} ${r.valueLabel}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontFamily: 'monospace',
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
      chart: CustomPaint(
        painter: _PolarClockPainter(
          dateTime: _currentDateTime,
          colorScheme: scheme,
          compact: false,
          repaint: repaint,
        ),
      ),
      notes:
          'Built with flutter_d3_shape_port (arc, ArcUiPath.toUiPath) and '
          'flutter_d3_scale_chromatic_port (interpolateRainbow). Outer to '
          'inner rings track Month, Day of Month, Day of Week, Hour, Minute, '
          'and Second.',
    );
  }
}

class _PolarClockPainter({
  required final DateTime Function() dateTime,
  required final ColorScheme colorScheme,
  required final bool compact,
  final Listenable? repaint,
}) extends CustomPainter {
  this : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final dt = dateTime();
    final rings = _computeClockRings(dt);
    final maxR = math.min(size.width, size.height) * (compact ? 0.45 : 0.43);
    final innerCore = maxR * (compact ? 0.24 : 0.30);
    final bandTotal = (maxR - innerCore) / rings.length;
    final gap = bandTotal * (compact ? 0.16 : 0.20);
    final thickness = math.max<double>(2, bandTotal - gap);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Subtle 12-hour radial hairlines on the full clock.
    if (!compact) {
      final tickPaint = Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.45)
        ..strokeWidth = 1.0;
      for (var i = 0; i < 12; i++) {
        final a = i * _tau / 12 - math.pi / 2;
        final len = i % 3 == 0 ? 10.0 : 5.5;
        canvas.drawLine(
          Offset(math.cos(a) * (maxR + 4), math.sin(a) * (maxR + 4)),
          Offset(
            math.cos(a) * (maxR + 4 + len),
            math.sin(a) * (maxR + 4 + len),
          ),
          tickPaint,
        );
      }
    }

    final trackPaint = Paint()
      ..color = colorScheme.surfaceContainerHighest.withValues(
        alpha: compact ? 0.7 : 0.8,
      )
      ..style = PaintingStyle.fill;
    final arcPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < rings.length; i++) {
      final ring = rings[i];
      final outerR = maxR - i * bandTotal;
      final innerR = outerR - thickness;
      final corner = math.min<double>(thickness * 0.45, compact ? 3 : 8);

      final trackGen = arc<double>()
        ..innerRadiusConst(innerR)
        ..outerRadiusConst(outerR)
        ..startAngleConst(0)
        ..endAngleConst(_tau);
      canvas.drawPath(trackGen.toUiPath(_tau), trackPaint);

      final angle = math.max<double>(0.015, ring.fraction * _tau);
      final fgGen = arc<double>()
        ..innerRadiusConst(innerR)
        ..outerRadiusConst(outerR)
        ..cornerRadiusConst(corner)
        ..startAngleConst(0)
        ..endAngle = ((a) => a);

      final color = _rainbowUi(ring.fraction);
      arcPaint.color = color;
      canvas.drawPath(fgGen.toUiPath(angle), arcPaint);

      if (!compact && thickness >= 12) {
        final midR = (innerR + outerR) * 0.5;
        final tipAngle = angle - math.pi / 2;
        final tipOffset = Offset(
          math.cos(tipAngle) * midR,
          math.sin(tipAngle) * midR,
        );
        canvas.drawCircle(
          tipOffset,
          thickness * 0.22,
          Paint()..color = colorScheme.surfaceContainerLowest,
        );

        final labelTp = TextPainter(
          text: TextSpan(
            text: ring.valueLabel,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.78),
              fontSize: 9.5,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        labelTp.paint(
          canvas,
          Offset(-labelTp.width - 6, -midR - labelTp.height / 2),
        );
      }
    }

    if (!compact) {
      String pad2(int n) => n.toString().padLeft(2, '0');
      final timeStr = '${pad2(dt.hour)}:${pad2(dt.minute)}:${pad2(dt.second)}';
      final dateStr =
          '${_weekdayNames[dt.weekday - 1]}, '
          '${_monthNames[dt.month - 1]} ${dt.day}';

      final timeTp = TextPainter(
        text: TextSpan(
          text: timeStr,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: math.min(22, innerCore * 0.34),
            fontFamily: 'monospace',
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final dateTp = TextPainter(
        text: TextSpan(
          text: dateStr,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: math.min(11.5, innerCore * 0.18),
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      timeTp.paint(canvas, Offset(-timeTp.width / 2, -timeTp.height * 0.68));
      dateTp.paint(canvas, Offset(-dateTp.width / 2, timeTp.height * 0.22));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PolarClockPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      repaint != oldDelegate.repaint;
}
