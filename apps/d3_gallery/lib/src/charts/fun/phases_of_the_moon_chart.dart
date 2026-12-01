// Original code, not ported from D3: Phases of the moon (@mbostock/phases-of-the-moon).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:material_ui/material_ui.dart';

const double _synodicMonthDays = 29.530588853;
const int _minYear = 2020;
const int _maxYear = 2030;

const List<String> _monthNames = <String>[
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

const List<String> _weekdayNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

enum _Hemisphere(final String label) {
  northern('Northern'),
  southern('Southern'),
}

final class const _LunarDay({
  required final DateTime date,
  required final int month,
  required final int day,
  required final double phase,
  required final double illumination,
  required final double ageDays,
  required final bool isFullMoon,
  required final bool isNewMoon,
});

/// Computes accurate astronomical synodic lunar phase for [utcDate] at 12:00
/// UTC using Jean Meeus's Chapter 48 solar/lunar anomaly expansion.
(double phase, double illumination, double ageDays) _computeLunarPhase(
  DateTime utcDate,
) {
  final j2000Ms = DateTime.utc(2000, 1, 1, 12).millisecondsSinceEpoch;
  final d = (utcDate.millisecondsSinceEpoch - j2000Ms) / 86400000.0;

  double degToRad(double deg) => (deg % 360) * math.pi / 180;

  final meanElong = 297.8501921 + 12.19074912 * d;
  final sunAnom = degToRad(357.5291092 + 0.98560028 * d);
  final moonAnom = degToRad(134.9633964 + 13.06499295 * d);
  final dRad = degToRad(meanElong);

  // True ecliptic elongation of the Moon from the Sun in degrees [0, 360).
  var elong =
      meanElong +
      6.289 * math.sin(moonAnom) -
      2.100 * math.sin(sunAnom) +
      1.274 * math.sin(2 * dRad - moonAnom) +
      0.658 * math.sin(2 * dRad) +
      0.214 * math.sin(2 * moonAnom) -
      0.110 * math.sin(dRad);
  elong = ((elong % 360) + 360) % 360;

  final phase = elong / 360.0;
  final illumination = (1.0 - math.cos(elong * math.pi / 180)) * 0.5;
  final ageDays = phase * _synodicMonthDays;
  return (phase, illumination, ageDays);
}

String _phaseName(double phase, {required bool isFull, required bool isNew}) {
  if (isNew) return 'New Moon';
  if (isFull) return 'Full Moon';
  if (phase < 0.03 || phase >= 0.97) return 'New Moon';
  if (phase < 0.22) return 'Waxing Crescent';
  if (phase < 0.28) return 'First Quarter';
  if (phase < 0.47) return 'Waxing Gibbous';
  if (phase < 0.53) return 'Full Moon';
  if (phase < 0.72) return 'Waning Gibbous';
  if (phase < 0.78) return 'Last Quarter';
  return 'Waning Crescent';
}

List<_LunarDay> _buildYearCalendar(int year) {
  final raw = <(DateTime, double, double, double)>[];
  for (var m = 1; m <= 12; m++) {
    final daysInMonth = DateTime.utc(year, m + 1, 0).day;
    for (var d = 1; d <= daysInMonth; d++) {
      final dt = DateTime.utc(year, m, d, 12);
      final (p, illum, age) = _computeLunarPhase(dt);
      raw.add((dt, p, illum, age));
    }
  }

  double distToFull(double p) => (p - 0.5).abs();
  double distToNew(double p) => math.min(p, 1.0 - p);

  final out = <_LunarDay>[];
  for (var i = 0; i < raw.length; i++) {
    final (dt, p, illum, age) = raw[i];
    final prevP = i > 0
        ? raw[i - 1].$2
        : _computeLunarPhase(dt.subtract(const Duration(days: 1))).$1;
    final nextP = i + 1 < raw.length
        ? raw[i + 1].$2
        : _computeLunarPhase(dt.add(const Duration(days: 1))).$1;

    final df = distToFull(p);
    final isFull =
        df < 0.035 && df <= distToFull(prevP) && df < distToFull(nextP);
    final dn = distToNew(p);
    final isNew = dn < 0.035 && dn <= distToNew(prevP) && dn < distToNew(nextP);

    out.add(
      _LunarDay(
        date: dt,
        month: dt.month,
        day: dt.day,
        phase: p,
        illumination: illum,
        ageDays: age,
        isFullMoon: isFull,
        isNewMoon: isNew,
      ),
    );
  }
  return out;
}

/// Appends the lit part of a moon disc at [center] with [radius] for synodic
/// [phase] in `[0, 1)` (0 = New, 0.25 = First, 0.5 = Full, 0.75 = Last) to
/// [path] as one closed contour (nothing near New Moon).
void _addMoonLit(
  Path path, {
  required Offset center,
  required double radius,
  required double phase,
  required bool southernHemisphere,
}) {
  // Flip left/right illumination for Southern Hemisphere viewers.
  final effectivePhase = southernHemisphere ? (1.0 - phase) % 1.0 : phase;
  if (effectivePhase <= 0.008 || effectivePhase >= 0.992) return;

  if ((effectivePhase - 0.5).abs() < 0.008) {
    path.addOval(Rect.fromCircle(center: center, radius: radius));
    return;
  }
  final top = Offset(center.dx, center.dy - radius);
  final bottom = Offset(center.dx, center.dy + radius);
  final waxing = effectivePhase <= 0.5;
  final rx = radius * math.cos(effectivePhase * math.pi * 2).abs();

  path
    ..moveTo(top.dx, top.dy)
    ..arcToPoint(bottom, radius: Radius.circular(radius), clockwise: waxing);

  if (rx < 0.15) {
    path.lineTo(top.dx, top.dy);
  } else {
    // Crescent curves toward the outer lit limb; gibbous curves away.
    final isGibbous = effectivePhase > 0.25 && effectivePhase < 0.75;
    final terminatorClockwise = waxing ? isGibbous : !isGibbous;
    path.arcToPoint(
      top,
      radius: Radius.elliptical(rx, radius),
      clockwise: terminatorClockwise,
    );
  }
  path.close();
}

double _moonRimWidth(double radius) => math.max<double>(0.55, radius * 0.08);

/// Draws a crisp 3D-projected moon disc at [center] with [radius] for synodic
/// [phase] in `[0, 1)` (0 = New, 0.25 = First, 0.5 = Full, 0.75 = Last).
void _drawMoonDisc({
  required Canvas canvas,
  required Offset center,
  required double radius,
  required double phase,
  required bool southernHemisphere,
  required Color litColor,
  required Color darkColor,
  required Color rimColor,
}) {
  // Base shadow disc.
  canvas.drawCircle(center, radius, Paint()..color = darkColor);

  // Flip left/right illumination for Southern Hemisphere viewers.
  final effectivePhase = southernHemisphere ? (1.0 - phase) % 1.0 : phase;
  if (effectivePhase > 0.008 && effectivePhase < 0.992) {
    final litPaint = Paint()
      ..color = litColor
      ..isAntiAlias = true;
    if ((effectivePhase - 0.5).abs() < 0.008) {
      canvas.drawCircle(center, radius, litPaint);
    } else {
      final lit = Path();
      _addMoonLit(
        lit,
        center: center,
        radius: radius,
        phase: phase,
        southernHemisphere: southernHemisphere,
      );
      canvas.drawPath(lit, litPaint);
    }
  }

  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _moonRimWidth(radius),
  );
}

const Color _moonLitColor = Color(0xFFFEF3C7);
const Color _moonDarkColor = Color(0xFF232F46);
const Color _moonFullRingColor = Color(0xFFF59E0B);
const Color _moonNewRingColor = Color(0xFF60A5FA);
final Color _moonRimColor = const Color(0xFF64748B).withValues(alpha: 0.48);

/// The grid of the full calendar at one size.
final class _CalendarGrid(
  final double leftPad,
  final double topPad,
  final double gridW,
  final double cellW,
  final double cellH,
  final double moonR,
) {
  factory of(Size size) {
    const leftPad = 46.0;
    const rightPad = 16.0;
    const topPad = 32.0;
    const bottomPad = 14.0;
    final gridW = math.max<double>(60, size.width - leftPad - rightPad);
    final gridH = math.max<double>(60, size.height - topPad - bottomPad);
    final cellW = gridW / 31;
    final cellH = gridH / 12;
    final moonR = math.max<double>(3.5, math.min(cellW, cellH) * 0.36);
    return _CalendarGrid(leftPad, topPad, gridW, cellW, cellH, moonR);
  }

  Offset center(_LunarDay d) =>
      Offset(leftPad + (d.day - 0.5) * cellW, topPad + (d.month - 0.5) * cellH);
}

/// The merged discs of the static thumbnail at one size.
final class _CompactMoons(
  final Path dark,
  final Path lit,
  final Path fullRings,
  final Path newRings,
);

final Map<Size, _CompactMoons> _compactMoonsCache = {};

final List<_LunarDay> _thumbDays = _buildYearCalendar(2026);

/// Live miniature thumbnail for the Phases of the moon gallery card.
class const PhasesOfTheMoonThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PhasesOfTheMoonThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _MoonCalendarPainter(
        days: _thumbDays,
        year: 2026,
        hemisphere: _Hemisphere.northern,
        highlightExtremes: true,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive full-year lunar phase calendar (`@mbostock/phases-of-the-moon`).
class const PhasesOfTheMoonPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PhasesOfTheMoonPage].
  this;

  @override
  State<PhasesOfTheMoonPage> createState() => _PhasesOfTheMoonPageState();
}

class _PhasesOfTheMoonPageState() extends State<PhasesOfTheMoonPage> {
  int _year = 2026;
  _Hemisphere _hemisphere = _Hemisphere.northern;
  bool _highlightExtremes = true;
  late List<_LunarDay> _days = _buildYearCalendar(_year);

  /// The hovered day: a pointer move repaints the hover layer and the readout
  /// only, not the page.
  final ValueNotifier<_LunarDay?> _hoveredDay = ValueNotifier<_LunarDay?>(null);

  @override
  void dispose() {
    _hoveredDay.dispose();
    super.dispose();
  }

  void _setYear(int next) {
    final clamped = next.clamp(_minYear, _maxYear);
    if (clamped == _year) return;
    setState(() {
      _year = clamped;
      _days = _buildYearCalendar(_year);
    });
    _hoveredDay.value = null;
  }

  void _hitTest(Offset? pos, Size size) {
    if (pos == null) {
      _hoveredDay.value = null;
      return;
    }
    const leftPad = 46.0;
    const rightPad = 16.0;
    const topPad = 32.0;
    const bottomPad = 14.0;
    final gridW = math.max<double>(60, size.width - leftPad - rightPad);
    final gridH = math.max<double>(60, size.height - topPad - bottomPad);
    final cellW = gridW / 31;
    final cellH = gridH / 12;

    final col = ((pos.dx - leftPad) / cellW).floor();
    final row = ((pos.dy - topPad) / cellH).floor();
    if (col < 0 || col >= 31 || row < 0 || row >= 12) {
      _hoveredDay.value = null;
      return;
    }

    final targetMonth = row + 1;
    final targetDay = col + 1;
    _LunarDay? match;
    for (final d in _days) {
      if (d.month == targetMonth && d.day == targetDay) {
        match = d;
        break;
      }
    }
    _hoveredDay.value = match;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    final fullCount = _days.where((d) => d.isFullMoon).length;
    final newCount = _days.where((d) => d.isNewMoon).length;

    String readoutText(_LunarDay? hovered) {
      if (hovered case final h?) {
        final mm = h.month.toString().padLeft(2, '0');
        final dd = h.day.toString().padLeft(2, '0');
        final wd = _weekdayNames[h.date.weekday - 1];
        final name = _phaseName(
          h.phase,
          isFull: h.isFullMoon,
          isNew: h.isNewMoon,
        );
        final illumPct = (h.illumination * 100).toStringAsFixed(1);
        final ageStr = h.ageDays.toStringAsFixed(1);
        return '$_year-$mm-$dd ($wd) · $name · '
            'Illumination: $illumPct% · Lunar age: $ageStr d';
      }
      return 'Hover or tap any moon disc · $_year has $fullCount Full Moons '
          'and $newCount New Moons (synodic period 29.53 d)';
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Year', style: labelStyle),
              const SizedBox(width: 6),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _year > _minYear ? () => _setYear(_year - 1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Previous year',
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$_year',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _year < _maxYear ? () => _setYear(_year + 1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Next year',
              ),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _year.toDouble(),
                  min: _minYear.toDouble(),
                  max: _maxYear.toDouble(),
                  divisions: _maxYear - _minYear,
                  onChanged: (v) => _setYear(v.round()),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Hemisphere', style: labelStyle),
              for (final h in _Hemisphere.values)
                ChoiceChip(
                  label: Text(h.label),
                  selected: _hemisphere == h,
                  onSelected: (_) => setState(() => _hemisphere = h),
                ),
            ],
          ),
          FilterChip(
            label: const Text('Full / New Rings'),
            selected: _highlightExtremes,
            onSelected: (v) => setState(() => _highlightExtremes = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_LunarDay?>(
        valueListenable: _hoveredDay,
        builder: (context, hovered, _) => Text(
          readoutText(hovered),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (e) => _hitTest(e.localPosition, size),
            onExit: (_) => _hitTest(null, size),
            child: GestureDetector(
              onTapDown: (d) => _hitTest(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: _MoonCalendarPainter(
                  days: _days,
                  year: _year,
                  hemisphere: _hemisphere,
                  highlightExtremes: _highlightExtremes,
                  colorScheme: scheme,
                  compact: false,
                ),
                foregroundPainter: _MoonHoverPainter(
                  hoveredDay: _hoveredDay,
                  hemisphere: _hemisphere,
                  highlightExtremes: _highlightExtremes,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Full-year 12×31 lunar calendar modeled after '
          '@mbostock/phases-of-the-moon. Synodic elongation and illuminated '
          'fraction are computed for every calendar day (2020–2030) using '
          'Jean Meeus’s solar/lunar anomaly expansion; gold rings highlight '
          'Full Moons and cool indigo rings mark New Moons.',
    );
  }
}

/// Paints the calendar; the hovered day is [_MoonHoverPainter].
class _MoonCalendarPainter({
  required final List<_LunarDay> days,
  required final int year,
  required final _Hemisphere hemisphere,
  required final bool highlightExtremes,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final bgColor = dark ? const Color(0xFF0A101F) : const Color(0xFF141C2E);
    const labelColor = Color(0xFFCBD5E1);

    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

    if (compact) {
      _paintCompact(canvas, size);
      return;
    }

    final grid = _CalendarGrid.of(size);
    final _CalendarGrid(:leftPad, :topPad, :gridW, :cellW, :cellH, :moonR) =
        grid;

    // Column day numbers (1..31) — hide even labels on very narrow layouts.
    final dayStep = cellW < 19 ? 2 : 1;
    for (var day = 1; day <= 31; day += dayStep) {
      final cx = leftPad + (day - 0.5) * cellW;
      final tp = TextPainter(
        text: TextSpan(
          text: '$day',
          style: TextStyle(
            color: labelColor.withValues(alpha: 0.72),
            fontSize: 10,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, 10));
    }

    // Month labels (Jan..Dec) + subtle alternating row bands.
    for (var m = 0; m < 12; m++) {
      final ry = topPad + m * cellH;
      if (m.isOdd) {
        canvas.drawRect(
          Rect.fromLTWH(leftPad, ry, gridW, cellH),
          Paint()..color = Colors.white.withValues(alpha: 0.025),
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: _monthNames[m],
          style: const TextStyle(
            color: labelColor,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(12, ry + (cellH - tp.height) / 2));
    }

    final isSouthern = hemisphere == _Hemisphere.southern;
    for (final d in days) {
      final center = grid.center(d);
      if (highlightExtremes) _drawRing(canvas, center, moonR, d);
      _drawMoonDisc(
        canvas: canvas,
        center: center,
        radius: moonR,
        phase: d.phase,
        southernHemisphere: isSouthern,
        litColor: _moonLitColor,
        darkColor: _moonDarkColor,
        rimColor: _moonRimColor,
      );
    }
  }

  void _paintCompact(Canvas canvas, Size size) {
    final moons = _compactMoonsCache[size] ??= _buildCompactMoons(size);
    canvas
      ..drawPath(
        moons.fullRings,
        Paint()
          ..color = _moonFullRingColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawPath(
        moons.newRings,
        Paint()
          ..color = _moonNewRingColor.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      )
      ..drawPath(moons.dark, Paint()..color = _moonDarkColor)
      ..drawPath(
        moons.lit,
        Paint()
          ..color = _moonLitColor
          ..isAntiAlias = true,
      );
    // The sub-pixel rim of each disc is left out in the thumbnail.
  }

  /// The thumbnail discs merged by paint: the rings sit outside the discs and
  /// no two discs overlap, so the draw order does not show.
  _CompactMoons _buildCompactMoons(Size size) {
    const rows = 6;
    const cols = 15;
    const padX = 10.0;
    const padY = 10.0;
    final cellW = (size.width - padX * 2) / cols;
    final cellH = (size.height - padY * 2) / rows;
    final r = math.max<double>(2.4, math.min(cellW, cellH) * 0.36);
    final moons = _CompactMoons(Path(), Path(), Path(), Path());

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final idx = row * 30 + col * 2;
        if (idx >= days.length) continue;
        final d = days[idx];
        final center = Offset(
          padX + (col + 0.5) * cellW,
          padY + (row + 0.5) * cellH,
        );
        if (d.isFullMoon) {
          moons.fullRings.addOval(
            Rect.fromCircle(center: center, radius: r + 1.5),
          );
        } else if (d.isNewMoon) {
          moons.newRings.addOval(
            Rect.fromCircle(center: center, radius: r + 1.4),
          );
        }
        moons.dark.addOval(Rect.fromCircle(center: center, radius: r));
        _addMoonLit(
          moons.lit,
          center: center,
          radius: r,
          phase: d.phase,
          southernHemisphere: false,
        );
      }
    }
    return moons;
  }

  @override
  bool shouldRepaint(covariant _MoonCalendarPainter oldDelegate) =>
      days != oldDelegate.days ||
      year != oldDelegate.year ||
      hemisphere != oldDelegate.hemisphere ||
      highlightExtremes != oldDelegate.highlightExtremes ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}

/// The gold Full Moon or indigo New Moon ring of [d].
void _drawRing(Canvas canvas, Offset center, double moonR, _LunarDay d) {
  if (d.isFullMoon) {
    canvas.drawCircle(
      center,
      moonR + 2.6,
      Paint()
        ..color = _moonFullRingColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  } else if (d.isNewMoon) {
    canvas.drawCircle(
      center,
      moonR + 2.4,
      Paint()
        ..color = _moonNewRingColor.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }
}

/// Paints the hovered day: its cell highlight, its ring and its enlarged disc.
class _MoonHoverPainter({
  required final ValueNotifier<_LunarDay?> hoveredDay,
  required final _Hemisphere hemisphere,
  required final bool highlightExtremes,
}) extends CustomPainter {
  this : super(repaint: hoveredDay);

  @override
  void paint(Canvas canvas, Size size) {
    final d = hoveredDay.value;
    if (d == null) return;
    final grid = _CalendarGrid.of(size);
    final center = grid.center(d);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: grid.cellW - 1,
          height: grid.cellH - 1,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );
    if (highlightExtremes) _drawRing(canvas, center, grid.moonR, d);
    _drawMoonDisc(
      canvas: canvas,
      center: center,
      radius: grid.moonR * 1.15,
      phase: d.phase,
      southernHemisphere: hemisphere == _Hemisphere.southern,
      litColor: _moonLitColor,
      darkColor: _moonDarkColor,
      rimColor: _moonRimColor,
    );
  }

  @override
  bool shouldRepaint(covariant _MoonHoverPainter oldDelegate) =>
      hoveredDay != oldDelegate.hoveredDay ||
      hemisphere != oldDelegate.hemisphere ||
      highlightExtremes != oldDelegate.highlightExtremes;
}
