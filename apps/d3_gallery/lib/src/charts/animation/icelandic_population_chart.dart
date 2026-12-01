// Original code, not ported from D3: Icelandic Population by Age, 1841–2019 (@d3/icelandic-population-by-age-1841-2019).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const int _minYear = 1841;
const int _maxYear = 2019;
const int _maxAge = 95;

enum _SexFilter(final String label) {
  combined('Combined'),
  male('Male'),
  female('Female'),
}

final class const _AgeCohort(
  final int age,
  final int birthYear,
  final double male,
  final double female,
) {
  double get total => male + female;
}

/// Deterministic cohort-based demographic model of Iceland (1841–2019).
///
/// Modeling births by cohort year and applying era-dependent age survival
/// makes historical baby booms, dips, and aging waves visibly march rightward
/// across the age axis as the year advances.
double _cohortBirths(int birthYear) {
  // Baseline annual births rise from ~1,900 in 1841 to ~4,400 by the 1960s+.
  final t = ((birthYear - 1750) / 270).clamp(0.0, 1.0);
  var births = 1300 + 2750 * math.pow(t, 1.35);

  // Historical Icelandic demographic waves (gaussians by birth year).
  double wave(double center, double width, double amp) {
    final z = (birthYear - center) / width;
    return amp * math.exp(-0.5 * z * z);
  }

  births += wave(1858, 7, 320); // Mid-19th c. expansion.
  births += wave(1884, 6, -420); // 1880s famine & North American emigration.
  births += wave(1910, 8, 380); // Early 20th c. urbanization wave.
  births += wave(1930, 5, -240); // Great Depression trough.
  births += wave(1958, 9, 1380); // Post-WWII baby boom peak.
  births += wave(1975, 6, -340); // 1970s fertility dip.
  births += wave(1990, 7, 740); // Baby-boom echo.
  births += wave(2009, 4.5, 680); // 2008–2011 birth spike.
  births += wave(2016, 4, -260); // Recent fertility decline.

  // Subtle deterministic year-to-year stochastic ripple per cohort so
  // individual single-year bars are visibly trackable as they move right.
  final ripple =
      1.0 +
      0.045 * math.sin(birthYear * 1.73) +
      0.03 * math.cos(birthYear * 2.91);
  return math.max<double>(450, births * ripple);
}

double _survivalRate(int age, int year, {required bool isFemale}) {
  if (age <= 0) return 1;
  final era = ((year - _minYear) / (_maxYear - _minYear)).clamp(0.0, 1.0);

  // Infant mortality fell sharply from ~22% in 1841 to <0.5% in 2019.
  final infantLoss = 0.22 * math.pow(1 - era, 2.2);
  // Median age at death rose from ~52 in 1841 to ~84 (F) / ~81 (M) in 2019.
  final medianAge =
      (isFemale ? 53.0 : 50.0) + (isFemale ? 31.5 : 29.0) * math.pow(era, 0.85);
  final steepness = 0.062 + 0.055 * era;

  final adultSurvival = 1.0 / (1.0 + math.exp(steepness * (age - medianAge)));
  // Slight excess working-age migration boost in the 2000s–2010s.
  final migEra = ((year - 1995) / 24).clamp(0.0, 1.0);
  final zAge = (age - 31) / 11;
  final migrationBoost = 1.0 + 0.22 * migEra * math.exp(-0.5 * zAge * zAge);

  return ((1 - infantLoss) * adultSurvival * migrationBoost).clamp(0.0, 1.45);
}

List<_AgeCohort> _populationForYear(int year) {
  return List<_AgeCohort>.generate(_maxAge + 1, (age) {
    final birthYear = year - age;
    final births = _cohortBirths(birthYear);
    // ~51.2% male births at age 0, offset by slightly higher female survival.
    final male = births * 0.512 * _survivalRate(age, year, isFemale: false);
    final female = births * 0.488 * _survivalRate(age, year, isFemale: true);
    return _AgeCohort(age, birthYear, male, female);
  }, growable: false);
}

final Color Function(double) _cohortSpectral = interpolateSpectral
    .toUiColorInterpolator();

Color _cohortColor(
  int birthYear,
  _SexFilter filter, {
  required bool isMalePart,
  required bool isDark,
}) {
  // Modulate slightly by birth decade so cohorts visually band as they move.
  final decadeMod = (birthYear ~/ 10).isEven ? 1.0 : 0.82;
  switch (filter) {
    case _SexFilter.male:
      final base = isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
      return base.withValues(alpha: 0.78 + 0.2 * decadeMod);
    case _SexFilter.female:
      final base = isDark ? const Color(0xFFF472B6) : const Color(0xFFDB2777);
      return base.withValues(alpha: 0.78 + 0.2 * decadeMod);
    case _SexFilter.combined:
      // Color cohorts smoothly across birth century in combined mode while
      // distinguishing male (lower) and female (upper) stacks clearly.
      final t = ((birthYear - 1760) / 260).clamp(0.0, 1.0);
      final tint = _cohortSpectral(0.1 + 0.8 * t);
      if (isMalePart) {
        final maleBase = isDark
            ? const Color(0xFF3B82F6)
            : const Color(0xFF2563EB);
        return Color.lerp(maleBase, tint, 0.32)!.withValues(alpha: 0.92);
      }
      final femaleBase = isDark
          ? const Color(0xFFFB7185)
          : const Color(0xFFE11D48);
      return Color.lerp(femaleBase, tint, 0.28)!.withValues(alpha: 0.86);
  }
}

/// Static miniature thumbnail for the Icelandic Population gallery card.
class const IcelandicPopulationThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [IcelandicPopulationThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _IcelandicThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _IcelandicThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static final List<_AgeCohort> _snapshot = _populationForYear(2019);

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 10.0;
    final w = math.max<double>(10, size.width - padX * 2);
    final h = math.max<double>(10, size.height - padY * 2);
    final isDark = colorScheme.brightness == Brightness.dark;

    final x = scaleBand<int>(
      domain: List<int>.generate(_snapshot.length, (i) => i),
      range: [padX, padX + w],
    )..padding = 0.08;
    final y = scaleLinear(domain: [0, 6200], range: [padY + h, padY]);

    final bw = math.max<double>(1, x.bandwidth);

    // All 2 × 96 bars (each its own color) go out as one triangle mesh with
    // per-vertex colors: 6 vertices for each bar.
    final positions = Float32List(_snapshot.length * 2 * 12);
    final colors = Int32List(_snapshot.length * 2 * 6);
    var p = 0;
    var k = 0;
    void addBar(double l, double t, double r, double b, Color color) {
      positions
        ..[p++] = l
        ..[p++] = t
        ..[p++] = r
        ..[p++] = t
        ..[p++] = r
        ..[p++] = b
        ..[p++] = l
        ..[p++] = t
        ..[p++] = r
        ..[p++] = b
        ..[p++] = l
        ..[p++] = b;
      final argb = color.toARGB32();
      for (var i = 0; i < 6; i++) {
        colors[k++] = argb;
      }
    }

    for (final c in _snapshot) {
      final bx = x(c.age);
      if (bx == null) continue;
      final yMale = y(c.male);
      final yTot = y(c.total);
      addBar(
        bx,
        yMale,
        bx + bw,
        padY + h,
        _cohortColor(
          c.birthYear,
          _SexFilter.combined,
          isMalePart: true,
          isDark: isDark,
        ),
      );
      addBar(
        bx,
        yTot,
        bx + bw,
        yMale,
        _cohortColor(
          c.birthYear,
          _SexFilter.combined,
          isMalePart: false,
          isDark: isDark,
        ),
      );
    }
    canvas
      ..drawVertices(
        ui.Vertices.raw(
          ui.VertexMode.triangles,
          Float32List.sublistView(positions, 0, p),
          colors: Int32List.sublistView(colors, 0, k),
        ),
        BlendMode.dst,
        Paint(),
      )
      ..drawLine(
        Offset(padX, padY + h),
        Offset(padX + w, padY + h),
        Paint()
          ..color = colorScheme.outlineVariant
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(covariant _IcelandicThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Icelandic Population by Age (1841–2019) visualization
/// (`@d3/icelandic-population-by-age-1841-2019`).
class const IcelandicPopulationPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [IcelandicPopulationPage].
  this;

  @override
  State<IcelandicPopulationPage> createState() =>
      _IcelandicPopulationPageState();
}

class _IcelandicPopulationPageState()
    extends State<IcelandicPopulationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..addListener(_onTick);

  final ValueNotifier<int> _year = ValueNotifier<int>(_minYear);
  final ValueNotifier<int?> _hoveredAge = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _intFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.2%');

  _SexFilter _sexFilter = _SexFilter.combined;
  bool _playing = false;

  void _onTick() {
    final yr = (_minYear + _controller.value * (_maxYear - _minYear))
        .round()
        .clamp(_minYear, _maxYear);
    if (_year.value != yr) {
      _year.value = yr;
    }
    if (_controller.isCompleted && _playing) {
      setState(() => _playing = false);
    }
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      if (_controller.value >= 0.999) {
        _controller.value = 0;
      }
      _controller.forward();
      setState(() => _playing = true);
    }
  }

  void _setYearFromSlider(double value) {
    final yr = value.round().clamp(_minYear, _maxYear);
    _controller.stop();
    if (_playing) {
      setState(() => _playing = false);
    }
    _controller.value = (yr - _minYear) / (_maxYear - _minYear);
    _year.value = yr;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _year.dispose();
    _hoveredAge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 460,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _year,
            builder: (context, yr, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$yr',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: Slider(
                    min: _minYear.toDouble(),
                    max: _maxYear.toDouble(),
                    value: yr.toDouble(),
                    onChanged: _setYearFromSlider,
                  ),
                ),
              ],
            ),
          ),
          for (final mode in _SexFilter.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _sexFilter == mode,
              onSelected: (_) => setState(() => _sexFilter = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int>(
        valueListenable: _year,
        builder: (context, yr, _) => ValueListenableBuilder<int?>(
          valueListenable: _hoveredAge,
          builder: (context, age, _) {
            final data = _populationForYear(yr);
            final totalPop = data.fold<double>(
              0,
              (sum, c) =>
                  sum +
                  switch (_sexFilter) {
                    _SexFilter.combined => c.total,
                    _SexFilter.male => c.male,
                    _SexFilter.female => c.female,
                  },
            );
            if (age == null || age < 0 || age >= data.length) {
              return Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Year $yr · Total ${_intFmt(totalPop)}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Press Play or scrub the slider to watch birth cohorts '
                    'age rightward; hover any bar for cohort details.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            }
            final cohort = data[age];
            final activeVal = switch (_sexFilter) {
              _SexFilter.combined => cohort.total,
              _SexFilter.male => cohort.male,
              _SexFilter.female => cohort.female,
            };
            return Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Age $age (born ${cohort.birthYear})',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Male ${_intFmt(cohort.male)} · '
                  'Female ${_intFmt(cohort.female)} · '
                  'Total ${_intFmt(cohort.total)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${_pctFmt(activeVal / math.max<double>(1, totalPop))} '
                  'of $yr',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 52.0;
          const marginRight = 20.0;
          const marginTop = 26.0;
          const marginBottom = 40.0;
          final plotW = math.max<double>(
            40,
            size.width - marginLeft - marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - marginTop - marginBottom,
          );

          void hitTest(Offset local) {
            final px = local.dx - marginLeft;
            final py = local.dy - marginTop;
            if (px < 0 || px > plotW || py < 0 || py > plotH) {
              _hoveredAge.value = null;
              return;
            }
            final age = ((px / plotW) * (_maxAge + 1)).floor().clamp(
              0,
              _maxAge,
            );
            _hoveredAge.value = age;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredAge.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _IcelandicPopulationPainter(
                  year: _year,
                  hoveredAge: _hoveredAge,
                  sexFilter: _sexFilter,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_axis_port (Axis.linear, paintAxis), '
          'flutter_d3_scale_chromatic_port (interpolateSpectral), and '
          'flutter_d3_format_port. Cohort-modeled historical demographics.',
    );
  }
}

class _IcelandicPopulationPainter({
  required final ValueNotifier<int> year,
  required final ValueNotifier<int?> hoveredAge,
  required final _SexFilter sexFilter,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([year, hoveredAge]));

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 52.0;
    const marginRight = 20.0;
    const marginTop = 26.0;
    const marginBottom = 40.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);
    final isDark = colorScheme.brightness == Brightness.dark;
    final yr = year.value;
    final hovered = hoveredAge.value;
    final data = _populationForYear(yr);

    final yMax = sexFilter == _SexFilter.combined ? 6400.0 : 3400.0;
    final x = scaleBand<int>(
      domain: List<int>.generate(_maxAge + 1, (i) => i),
      range: [0, plotW],
    )..padding = 0.08;
    final xLin = scaleLinear(
      domain: [0, _maxAge.toDouble()],
      range: [0, plotW],
    );
    final y = scaleLinear(domain: [0, yMax], range: [plotH, 0]);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.6);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.82),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;
    final bottomAxis = Axis.linear(AxisOrientation.bottom, xLin)
      ..ticksCount(10)
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => '${v.round()}');

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotW,
      ),
    );

    // Subtle background year watermark in top-right corner of the plot.
    final watermarkTp = TextPainter(
      text: TextSpan(
        text: '$yr',
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.11),
          fontSize: 64,
          fontWeight: FontWeight.w800,
          fontFamily: 'monospace',
          letterSpacing: -2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    watermarkTp.paint(
      canvas,
      Offset(marginLeft + plotW - watermarkTp.width - 6, marginTop - 4),
    );

    final bw = math.max<double>(1.5, x.bandwidth);
    final barPaint = Paint()..style = PaintingStyle.fill;
    final highlightStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = colorScheme.onSurface;

    for (final c in data) {
      final bx = x(c.age);
      if (bx == null) continue;
      final left = marginLeft + bx;
      final isHot = hovered == c.age;
      final dimFactor = hovered == null || isHot ? 1.0 : 0.48;

      if (sexFilter == _SexFilter.combined) {
        final yMale = marginTop + y(c.male);
        final yTotal = marginTop + y(c.total);
        final maleColor = _cohortColor(
          c.birthYear,
          sexFilter,
          isMalePart: true,
          isDark: isDark,
        );
        final femaleColor = _cohortColor(
          c.birthYear,
          sexFilter,
          isMalePart: false,
          isDark: isDark,
        );

        barPaint.color = maleColor.withValues(alpha: maleColor.a * dimFactor);
        canvas.drawRect(
          Rect.fromLTRB(left, yMale, left + bw, marginTop + plotH),
          barPaint,
        );

        barPaint.color = femaleColor.withValues(
          alpha: femaleColor.a * dimFactor,
        );
        canvas.drawRect(
          Rect.fromLTRB(left, yTotal, left + bw, yMale),
          barPaint,
        );

        if (isHot) {
          canvas.drawRect(
            Rect.fromLTRB(left, yTotal, left + bw, marginTop + plotH),
            highlightStroke,
          );
        }
      } else {
        final value = sexFilter == _SexFilter.male ? c.male : c.female;
        final top = marginTop + y(value);
        final col = _cohortColor(
          c.birthYear,
          sexFilter,
          isMalePart: sexFilter == _SexFilter.male,
          isDark: isDark,
        );
        barPaint.color = isHot
            ? colorScheme.primary
            : col.withValues(alpha: col.a * dimFactor);
        final rect = Rect.fromLTRB(left, top, left + bw, marginTop + plotH);
        canvas.drawRect(rect, barPaint);
        if (isHot) {
          canvas.drawRect(rect, highlightStroke);
        }
      }
    }

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );

    // Axis title: "Age (years) →".
    final ageAxisTp = TextPainter(
      text: TextSpan(
        text: 'Age (years) →',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    ageAxisTp.paint(
      canvas,
      Offset(marginLeft + plotW - ageAxisTp.width, marginTop + plotH + 22),
    );

    // Compact legend for Combined mode.
    if (sexFilter == _SexFilter.combined) {
      final maleSw = isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
      final femSw = isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);
      const legendY = marginTop + 2;
      const legendX = marginLeft + 10;

      void drawSwatch(double dx, Color color, String text) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(dx, legendY + 2, 10, 10),
            const Radius.circular(2),
          ),
          Paint()..color = color,
        );
        TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
          )
          ..layout()
          ..paint(canvas, Offset(dx + 14, legendY));
      }

      drawSwatch(legendX, maleSw, 'Male (lower)');
      drawSwatch(legendX + 94, femSw, 'Female (upper)');
    }
  }

  @override
  bool shouldRepaint(covariant _IcelandicPopulationPainter oldDelegate) =>
      sexFilter != oldDelegate.sexFilter ||
      colorScheme != oldDelegate.colorScheme;
}
