// Original code, not ported from D3: The Wealth & Health of Nations (@mbostock/the-wealth-health-of-nations).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

const int _minYear = 1800;
const int _maxYear = 2009;

enum _WorldRegion(final String label, final int colorIndex) {
  africa('Sub-Saharan Africa', 0),
  southAsia('South Asia', 1),
  mena('Middle East & N. Africa', 2),
  americas('America', 3),
  europe('Europe & Central Asia', 4),
  eastAsia('East Asia & Pacific', 5),
}

final class const _YearPoint(
  final int year,
  final double income,
  final double populationM,
  final double lifeExpectancy,
);

final class const _NationSeries(
  final String name,
  final _WorldRegion region,
  final List<_YearPoint> keyframes,
);

/// Representative Gapminder nation trajectories (1800–2009):
/// income per capita (PPP USD), population (millions), life expectancy (years).
const List<_NationSeries> _nations = [
  _NationSeries('China', _WorldRegion.eastAsia, [
    _YearPoint(1800, 985, 322, 32),
    _YearPoint(1860, 880, 378, 30.5),
    _YearPoint(1900, 740, 400, 32),
    _YearPoint(1930, 790, 489, 34),
    _YearPoint(1950, 540, 554, 41),
    _YearPoint(1960, 790, 667, 36),
    _YearPoint(1975, 1120, 916, 63.5),
    _YearPoint(1990, 1850, 1135, 69.3),
    _YearPoint(2009, 6820, 1331, 74.2),
  ]),
  _NationSeries('India', _WorldRegion.southAsia, [
    _YearPoint(1800, 860, 169, 25.4),
    _YearPoint(1860, 840, 200, 25.2),
    _YearPoint(1900, 910, 238, 24),
    _YearPoint(1930, 980, 279, 27.5),
    _YearPoint(1950, 870, 359, 36.5),
    _YearPoint(1970, 1180, 554, 49),
    _YearPoint(1990, 1780, 870, 58.5),
    _YearPoint(2009, 3280, 1166, 65.2),
  ]),
  _NationSeries('United States', _WorldRegion.americas, [
    _YearPoint(1800, 2130, 6, 39.4),
    _YearPoint(1850, 3250, 23, 40),
    _YearPoint(1900, 6850, 76, 48),
    _YearPoint(1920, 8950, 106, 54.1),
    _YearPoint(1940, 11200, 132, 63.2),
    _YearPoint(1960, 17800, 181, 69.8),
    _YearPoint(1985, 31500, 238, 74.7),
    _YearPoint(2009, 46400, 307, 78.5),
  ]),
  _NationSeries('Japan', _WorldRegion.eastAsia, [
    _YearPoint(1800, 1050, 31, 36.4),
    _YearPoint(1870, 1180, 34, 37),
    _YearPoint(1900, 1850, 44, 39),
    _YearPoint(1930, 3100, 64, 46.5),
    _YearPoint(1945, 2100, 72, 34),
    _YearPoint(1960, 6250, 94, 67.7),
    _YearPoint(1980, 19500, 117, 76.1),
    _YearPoint(2009, 32400, 128, 82.9),
  ]),
  _NationSeries('United Kingdom', _WorldRegion.europe, [
    _YearPoint(1800, 3430, 16, 38.7),
    _YearPoint(1850, 4550, 27, 41),
    _YearPoint(1900, 7920, 41, 48.2),
    _YearPoint(1930, 9200, 46, 60.8),
    _YearPoint(1960, 14200, 52, 71.1),
    _YearPoint(1985, 22400, 57, 74.6),
    _YearPoint(2009, 35100, 62, 80.1),
  ]),
  _NationSeries('Germany', _WorldRegion.europe, [
    _YearPoint(1800, 1640, 23, 38.4),
    _YearPoint(1860, 2450, 36, 39),
    _YearPoint(1900, 4850, 56, 44.8),
    _YearPoint(1930, 6600, 65, 61),
    _YearPoint(1945, 4200, 66, 48),
    _YearPoint(1965, 14800, 76, 70.6),
    _YearPoint(1990, 26500, 79, 75.3),
    _YearPoint(2009, 36200, 82, 80.2),
  ]),
  _NationSeries('France', _WorldRegion.europe, [
    _YearPoint(1800, 1800, 29, 34),
    _YearPoint(1860, 2900, 37, 42),
    _YearPoint(1900, 4600, 41, 46.8),
    _YearPoint(1935, 7100, 42, 58.6),
    _YearPoint(1960, 12100, 46, 70.3),
    _YearPoint(1985, 23800, 55, 75.5),
    _YearPoint(2009, 33600, 65, 81.4),
  ]),
  _NationSeries('Brazil', _WorldRegion.americas, [
    _YearPoint(1800, 1110, 3.6, 32),
    _YearPoint(1870, 1190, 9.8, 32),
    _YearPoint(1900, 1150, 18, 32.5),
    _YearPoint(1940, 2100, 41, 38),
    _YearPoint(1960, 3950, 72, 54.7),
    _YearPoint(1980, 8500, 122, 62.7),
    _YearPoint(2009, 10400, 194, 73.1),
  ]),
  _NationSeries('Mexico', _WorldRegion.americas, [
    _YearPoint(1800, 1360, 6.2, 26.9),
    _YearPoint(1870, 1250, 9.2, 27.5),
    _YearPoint(1900, 2240, 13.6, 29),
    _YearPoint(1940, 3150, 20, 40.4),
    _YearPoint(1965, 6500, 44, 59.5),
    _YearPoint(1985, 10800, 77, 68.9),
    _YearPoint(2009, 13800, 112, 76.2),
  ]),
  _NationSeries('Russia', _WorldRegion.europe, [
    _YearPoint(1800, 1430, 35, 29.6),
    _YearPoint(1870, 1680, 52, 30.2),
    _YearPoint(1900, 2210, 71, 32.5),
    _YearPoint(1930, 3100, 98, 41),
    _YearPoint(1943, 2700, 102, 35),
    _YearPoint(1965, 9200, 127, 68.5),
    _YearPoint(1990, 15200, 148, 69.2),
    _YearPoint(1998, 9100, 147, 66.8),
    _YearPoint(2009, 18900, 142, 68.7),
  ]),
  _NationSeries('South Korea', _WorldRegion.eastAsia, [
    _YearPoint(1800, 580, 9.4, 25.8),
    _YearPoint(1900, 890, 13, 27.5),
    _YearPoint(1950, 1120, 20, 47),
    _YearPoint(1970, 3250, 32, 62.1),
    _YearPoint(1990, 12400, 43, 71.5),
    _YearPoint(2009, 27100, 49, 80.2),
  ]),
  _NationSeries('Indonesia', _WorldRegion.eastAsia, [
    _YearPoint(1800, 960, 16, 30),
    _YearPoint(1900, 1240, 40, 30.5),
    _YearPoint(1950, 1340, 70, 37.5),
    _YearPoint(1975, 2320, 131, 55.2),
    _YearPoint(1995, 5100, 197, 65),
    _YearPoint(2009, 7200, 238, 69.4),
  ]),
  _NationSeries('Nigeria', _WorldRegion.africa, [
    _YearPoint(1800, 720, 12, 30),
    _YearPoint(1900, 840, 18, 30.2),
    _YearPoint(1950, 1320, 38, 34),
    _YearPoint(1975, 2680, 63, 43.8),
    _YearPoint(1995, 1980, 108, 46.2),
    _YearPoint(2009, 3420, 154, 51.3),
  ]),
  _NationSeries('South Africa', _WorldRegion.africa, [
    _YearPoint(1800, 1180, 1.5, 33.5),
    _YearPoint(1900, 2380, 5.1, 34),
    _YearPoint(1950, 5200, 13.7, 45),
    _YearPoint(1980, 9600, 29, 57.5),
    _YearPoint(1992, 8600, 39, 62.4),
    _YearPoint(2004, 10200, 47, 52.8),
    _YearPoint(2009, 11400, 50, 55.2),
  ]),
  _NationSeries('Ethiopia', _WorldRegion.africa, [
    _YearPoint(1800, 520, 3.2, 29.7),
    _YearPoint(1900, 560, 11, 29.7),
    _YearPoint(1950, 620, 18, 34),
    _YearPoint(1985, 580, 41, 44.5),
    _YearPoint(2009, 980, 85, 60.4),
  ]),
  _NationSeries('Kenya', _WorldRegion.africa, [
    _YearPoint(1800, 640, 2.5, 30),
    _YearPoint(1900, 740, 3.8, 31),
    _YearPoint(1950, 1180, 6.1, 41),
    _YearPoint(1985, 2050, 20, 59),
    _YearPoint(2000, 1980, 31, 52.5),
    _YearPoint(2009, 2320, 40, 59.6),
  ]),
  _NationSeries('Egypt', _WorldRegion.mena, [
    _YearPoint(1800, 790, 4.1, 33),
    _YearPoint(1900, 1340, 10.2, 33.5),
    _YearPoint(1950, 1820, 21, 41.2),
    _YearPoint(1975, 2850, 39, 54),
    _YearPoint(1995, 5450, 62, 66.5),
    _YearPoint(2009, 8600, 80, 70.4),
  ]),
  _NationSeries('Turkey', _WorldRegion.mena, [
    _YearPoint(1800, 1220, 9.8, 35),
    _YearPoint(1900, 1780, 13.5, 35.5),
    _YearPoint(1950, 3150, 21, 43.6),
    _YearPoint(1980, 7400, 44, 58.7),
    _YearPoint(2009, 14800, 72, 74.1),
  ]),
  _NationSeries('Bangladesh', _WorldRegion.southAsia, [
    _YearPoint(1800, 870, 19, 25.5),
    _YearPoint(1900, 910, 29, 25.5),
    _YearPoint(1950, 890, 38, 38),
    _YearPoint(1975, 920, 71, 49),
    _YearPoint(1995, 1380, 118, 62.2),
    _YearPoint(2009, 2350, 149, 69.5),
  ]),
  _NationSeries('Vietnam', _WorldRegion.eastAsia, [
    _YearPoint(1800, 860, 6.6, 32),
    _YearPoint(1900, 980, 13, 32.5),
    _YearPoint(1955, 1050, 28, 55),
    _YearPoint(1975, 1180, 48, 63),
    _YearPoint(1995, 2150, 75, 71.8),
    _YearPoint(2009, 4120, 88, 74.8),
  ]),
  _NationSeries('Argentina', _WorldRegion.americas, [
    _YearPoint(1800, 1510, 0.5, 33.2),
    _YearPoint(1870, 2400, 1.9, 34),
    _YearPoint(1900, 5150, 4.7, 39),
    _YearPoint(1940, 7800, 14, 56),
    _YearPoint(1970, 11200, 24, 66.5),
    _YearPoint(2009, 15900, 41, 75.7),
  ]),
  _NationSeries('Sweden', _WorldRegion.europe, [
    _YearPoint(1800, 1410, 2.3, 32),
    _YearPoint(1860, 2100, 3.9, 45),
    _YearPoint(1900, 3850, 5.1, 52.2),
    _YearPoint(1940, 8500, 6.4, 66.7),
    _YearPoint(1970, 20500, 8, 74.7),
    _YearPoint(2009, 38200, 9.3, 81.3),
  ]),
  _NationSeries('Australia', _WorldRegion.eastAsia, [
    _YearPoint(1800, 815, 0.35, 34),
    _YearPoint(1860, 5600, 1.1, 46.5),
    _YearPoint(1900, 6800, 3.7, 54),
    _YearPoint(1940, 10500, 7, 66.4),
    _YearPoint(1975, 21400, 13.9, 72.8),
    _YearPoint(2009, 39800, 21.8, 81.8),
  ]),
  _NationSeries('Canada', _WorldRegion.americas, [
    _YearPoint(1800, 1310, 0.65, 39),
    _YearPoint(1870, 2650, 3.7, 42.6),
    _YearPoint(1900, 4800, 5.4, 48),
    _YearPoint(1940, 8900, 11.7, 64.2),
    _YearPoint(1970, 19800, 21.4, 72.7),
    _YearPoint(2009, 39200, 33.7, 81),
  ]),
];

final d3arr.Bisector<_YearPoint, double> _yearBisector = d3arr
    .bisector<_YearPoint, double>((p) => p.year.toDouble());

final class const _NationSnapshot(
  final _NationSeries nation,
  final double income,
  final double populationM,
  final double lifeExpectancy,
);

_NationSnapshot _sampleNation(_NationSeries nation, double year) {
  final kf = nation.keyframes;
  final idx = _yearBisector.left(kf, year);
  if (idx <= 0) {
    final p = kf.first;
    return _NationSnapshot(nation, p.income, p.populationM, p.lifeExpectancy);
  }
  if (idx >= kf.length) {
    final p = kf.last;
    return _NationSnapshot(nation, p.income, p.populationM, p.lifeExpectancy);
  }
  final a = kf[idx - 1];
  final b = kf[idx];
  final t = ((year - a.year) / (b.year - a.year)).clamp(0.0, 1.0);
  return _NationSnapshot(
    nation,
    interpolateNumber(a.income, b.income)(t),
    interpolateNumber(a.populationM, b.populationM)(t),
    interpolateNumber(a.lifeExpectancy, b.lifeExpectancy)(t),
  );
}

/// Static miniature thumbnail for The Wealth & Health of Nations gallery card.
class const WealthHealthOfNationsThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [WealthHealthOfNationsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _WealthHealthPainter(
        year: 2009,
        selectedNation: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Wealth & Health of Nations animated bubble chart
/// (`@mbostock/the-wealth-health-of-nations`).
class const WealthHealthOfNationsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WealthHealthOfNationsPage].
  this;

  @override
  State<WealthHealthOfNationsPage> createState() =>
      _WealthHealthOfNationsPageState();
}

class _WealthHealthOfNationsPageState()
    extends State<WealthHealthOfNationsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..addListener(_onTick);

  final ValueNotifier<double> _year = ValueNotifier<double>(
    _minYear.toDouble(),
  );
  final ValueNotifier<String?> _hoveredNation = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _pinnedNation = ValueNotifier<String?>(null);
  bool _playing = true;

  static final List<Color> _palette = schemeCategory10.toUiColors();
  static final d3fmt.NumberFormat _incomeFmt = d3fmt.format(r'$,.0f');
  static final d3fmt.NumberFormat _popFmt = d3fmt.format('.2s');

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  void _onTick() {
    _year.value = _minYear + _controller.value * (_maxYear - _minYear);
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

  void _restart() {
    _controller
      ..value = 0
      ..forward();
    setState(() => _playing = true);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _year.dispose();
    _hoveredNation.dispose();
    _pinnedNation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          OutlinedButton.icon(
            onPressed: _restart,
            icon: const Icon(Icons.replay, size: 16),
            label: const Text('Restart'),
          ),
          ValueListenableBuilder<double>(
            valueListenable: _year,
            builder: (context, year, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Year',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: Slider(
                    value: year,
                    min: _minYear.toDouble(),
                    max: _maxYear.toDouble(),
                    onChanged: (v) {
                      _controller.stop();
                      if (_playing) setState(() => _playing = false);
                      _controller.value =
                          (v - _minYear) / (_maxYear - _minYear);
                      _year.value = v;
                    },
                  ),
                ),
                Text(
                  '${year.round()}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          for (final region in _WorldRegion.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: _palette[region.colorIndex % _palette.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  region.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge([_year, _hoveredNation, _pinnedNation]),
        builder: (context, _) {
          final year = _year.value;
          final activeName = _hoveredNation.value ?? _pinnedNation.value;
          if (activeName == null) {
            return Text(
              'Year ${year.round()} · Hover or click any nation bubble to '
              'trace its 1800–2009 trajectory.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          final series = _nations.firstWhere((n) => n.name == activeName);
          final snap = _sampleNation(series, year);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                series.name,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                series.region.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${year.round()} · Income ${_incomeFmt(snap.income)} · '
                'Life ${snap.lifeExpectancy.toStringAsFixed(1)} yrs · '
                'Pop ${_popFmt(snap.populationM * 1e6)}',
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
          const marginLeft = 56.0;
          const marginRight = 24.0;
          const marginTop = 26.0;
          const marginBottom = 46.0;

          final xScale = scaleLog(
            domain: [300, 75000],
            range: [marginLeft, size.width - marginRight],
          );
          final yScale = scaleLinear(
            domain: [18, 86],
            range: [size.height - marginBottom, marginTop],
          );
          final rScale = scaleSqrt(domain: [0, 1400], range: [4, 42]);

          String? hitNation(Offset local) {
            final year = _year.value;
            final snaps = [for (final n in _nations) _sampleNation(n, year)]
              ..sort((a, b) => a.populationM.compareTo(b.populationM));

            for (final s in snaps) {
              final cx = xScale(s.income);
              final cy = yScale(s.lifeExpectancy);
              final r = math.max<double>(10, rScale(s.populationM) + 4);
              final dx = cx - local.dx;
              final dy = cy - local.dy;
              if (dx * dx + dy * dy <= r * r) {
                return s.nation.name;
              }
            }
            return null;
          }

          return MouseRegion(
            onHover: (e) => _hoveredNation.value = hitNation(e.localPosition),
            onExit: (_) => _hoveredNation.value = null,
            child: GestureDetector(
              onTapDown: (d) {
                final hit = hitNation(d.localPosition);
                _pinnedNation.value = hit == _pinnedNation.value ? null : hit;
              },
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _year,
                  _hoveredNation,
                  _pinnedNation,
                ]),
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _WealthHealthPainter(
                    year: _year.value,
                    selectedNation: _hoveredNation.value ?? _pinnedNation.value,
                    colorScheme: scheme,
                    compact: false,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleLog, scaleLinear, '
          'scaleSqrt), flutter_d3_array_port (bisector), '
          'flutter_d3_interpolate_port (interpolateNumber), '
          'flutter_d3_scale_chromatic_port (schemeCategory10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _WealthHealthPainter({
  required final double year,
  required final String? selectedNation,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static final List<Color> _palette = schemeCategory10.toUiColors();
  static final d3fmt.NumberFormat _incomeAxisFmt = d3fmt.format(r'$,.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = compact ? 10.0 : 56.0;
    final marginRight = compact ? 10.0 : 24.0;
    final marginTop = compact ? 10.0 : 26.0;
    final marginBottom = compact ? 10.0 : 46.0;

    final xScale = scaleLog(
      domain: [300, 75000],
      range: [marginLeft, math.max(marginLeft + 10, size.width - marginRight)],
    );
    final yScale = scaleLinear(
      domain: [18, 86],
      range: [math.max(marginTop + 10, size.height - marginBottom), marginTop],
    );
    final rScale = scaleSqrt(
      domain: [0, 1400],
      range: compact ? [2.2, 16.0] : [4.0, 42.0],
    );

    if (!compact) {
      _paintAxes(
        canvas,
        size,
        xScale,
        yScale,
        marginLeft,
        marginRight,
        marginTop,
        marginBottom,
      );

      // Large watermark year in bottom-right corner.
      final yearTp = TextPainter(
        text: TextSpan(
          text: '${year.round()}',
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.13),
            fontSize: 72,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      yearTp.paint(
        canvas,
        Offset(
          size.width - marginRight - yearTp.width - 8,
          size.height - marginBottom - yearTp.height - 4,
        ),
      );
    }

    // Draw trajectory trail for selected/hovered nation.
    if (!compact && selectedNation != null) {
      final nation = _nations.firstWhere((n) => n.name == selectedNation);
      final trailColor = _palette[nation.region.colorIndex % _palette.length];
      final fullPath = Path();
      final pastPath = Path();
      var startedFull = false;
      var startedPast = false;

      for (var y = _minYear; y <= _maxYear; y += 2) {
        final s = _sampleNation(nation, y.toDouble());
        final pt = Offset(xScale(s.income), yScale(s.lifeExpectancy));
        if (!startedFull) {
          fullPath.moveTo(pt.dx, pt.dy);
          startedFull = true;
        } else {
          fullPath.lineTo(pt.dx, pt.dy);
        }
        if (y <= year) {
          if (!startedPast) {
            pastPath.moveTo(pt.dx, pt.dy);
            startedPast = true;
          } else {
            pastPath.lineTo(pt.dx, pt.dy);
          }
        }
      }
      final curSnap = _sampleNation(nation, year);
      final curPt = Offset(
        xScale(curSnap.income),
        yScale(curSnap.lifeExpectancy),
      );
      if (startedPast) pastPath.lineTo(curPt.dx, curPt.dy);

      canvas
        ..drawPath(
          fullPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = trailColor.withValues(alpha: 0.25),
        )
        ..drawPath(
          pastPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round
            ..color = trailColor.withValues(alpha: 0.9),
        );

      // Decade breadcrumb dots along the traveled trail.
      for (var y = _minYear; y <= year.floor(); y += 20) {
        final s = _sampleNation(nation, y.toDouble());
        canvas.drawCircle(
          Offset(xScale(s.income), yScale(s.lifeExpectancy)),
          2.6,
          Paint()..color = trailColor,
        );
      }
    }

    // Sort descending by population so smaller bubbles paint on top.
    final snaps = [for (final n in _nations) _sampleNation(n, year)]
      ..sort((a, b) => b.populationM.compareTo(a.populationM));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()..style = PaintingStyle.stroke;

    for (final s in snaps) {
      final center = Offset(xScale(s.income), yScale(s.lifeExpectancy));
      final r = rScale(s.populationM);
      final base = _palette[s.nation.region.colorIndex % _palette.length];
      final isSelected = selectedNation == s.nation.name;
      final dimmed = selectedNation != null && !isSelected;

      fillPaint.color = base.withValues(
        alpha: dimmed ? 0.22 : (isSelected ? 0.92 : 0.78),
      );
      strokePaint
        ..color = isSelected
            ? colorScheme.onSurface
            : colorScheme.surface.withValues(alpha: dimmed ? 0.35 : 0.85)
        ..strokeWidth = isSelected ? 2.4 : (compact ? 0.8 : 1.2);

      canvas
        ..drawCircle(center, r, fillPaint)
        ..drawCircle(center, r, strokePaint);

      if (!compact && (isSelected || r >= 15)) {
        final tp = TextPainter(
          text: TextSpan(
            text: s.nation.name,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(
                alpha: dimmed ? 0.3 : 0.92,
              ),
              fontSize: isSelected ? 11.5 : 10,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(center.dx - tp.width * 0.5, center.dy - r - 14),
        );
      }
    }
  }

  void _paintAxes(
    Canvas canvas,
    Size size,
    ScaleLog<double> xScale,
    ScaleLinear<double> yScale,
    double marginLeft,
    double marginRight,
    double marginTop,
    double marginBottom,
  ) {
    final gridPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    final labelStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 10.5,
      fontFamily: 'monospace',
    );

    const xTicks = [400.0, 1000.0, 2000.0, 4000.0, 10000.0, 20000.0, 40000.0];
    for (final tx in xTicks) {
      final gx = xScale(tx);
      canvas.drawLine(
        Offset(gx, marginTop),
        Offset(gx, size.height - marginBottom),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: _incomeAxisFmt(tx), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(gx - tp.width * 0.5, size.height - marginBottom + 8),
      );
    }

    for (final ty in yScale.ticks(6)) {
      final gy = yScale(ty);
      canvas.drawLine(
        Offset(marginLeft, gy),
        Offset(size.width - marginRight, gy),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: ty.toStringAsFixed(0), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(marginLeft - tp.width - 8, gy - tp.height * 0.5));
    }

    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
    );
    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Income per capita (USD, log scale) →',
        style: titleStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(size.width - marginRight - xTitle.width, size.height - 18),
    );

    TextPainter(
        text: TextSpan(text: '↑ Life expectancy (years)', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(marginLeft, 8));
  }

  @override
  bool shouldRepaint(covariant _WealthHealthPainter oldDelegate) =>
      year != oldDelegate.year ||
      selectedNation != oldDelegate.selectedNation ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}
