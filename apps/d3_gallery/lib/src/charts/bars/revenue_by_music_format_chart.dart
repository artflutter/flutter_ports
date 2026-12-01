// Original code, not ported from D3: Revenue by music format, 1973–2018 (@d3/revenue-by-music-format-1973-2018).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const List<String> _musicFormats = [
  'Vinyl',
  '8-Track',
  'Cassette',
  'CD',
  'Download',
  'Streaming',
  'Other',
];

const int _startYear = 1973;
const int _endYear = 2018;

/// RIAA inflation-adjusted U.S. recorded music revenue by format, 1973–2018
/// (in billions of 2018 USD, modeled after
/// `@d3/revenue-by-music-format-1973-2018`).
final List<Map<String, double>> _musicRevenueData = _buildMusicRevenueData();

List<Map<String, double>> _buildMusicRevenueData() {
  // Keyframe profiles per format (billions of inflation-adjusted USD).
  double interp(int year, List<(int, double)> pts) {
    if (year <= pts.first.$1) return pts.first.$2;
    if (year >= pts.last.$1) return pts.last.$2;
    for (var i = 0; i < pts.length - 1; i++) {
      final (y0, v0) = pts[i];
      final (y1, v1) = pts[i + 1];
      if (year >= y0 && year <= y1) {
        final t = (year - y0) / (y1 - y0);
        return v0 + (v1 - v0) * t;
      }
    }
    return 0;
  }

  const vinylPts = <(int, double)>[
    (1973, 7.6),
    (1976, 8.9),
    (1978, 10.1),
    (1981, 6.8),
    (1984, 4.9),
    (1988, 1.5),
    (1992, 0.15),
    (2005, 0.05),
    (2012, 0.2),
    (2018, 0.42),
  ];
  const eightTrackPts = <(int, double)>[
    (1973, 2.7),
    (1977, 3.6),
    (1978, 3.7),
    (1980, 1.6),
    (1982, 0.25),
    (1984, 0.0),
    (2018, 0.0),
  ];
  const cassettePts = <(int, double)>[
    (1973, 0.45),
    (1978, 1.7),
    (1982, 3.9),
    (1985, 5.9),
    (1988, 7.6),
    (1990, 7.2),
    (1994, 5.4),
    (1998, 2.3),
    (2002, 0.35),
    (2006, 0.02),
    (2018, 0.0),
  ];
  const cdPts = <(int, double)>[
    (1973, 0.0),
    (1983, 0.04),
    (1985, 0.8),
    (1988, 4.3),
    (1991, 7.9),
    (1995, 15.1),
    (1999, 19.4),
    (2000, 19.2),
    (2003, 15.4),
    (2006, 11.7),
    (2009, 5.1),
    (2013, 2.3),
    (2016, 1.2),
    (2018, 0.7),
  ];
  const downloadPts = <(int, double)>[
    (1973, 0.0),
    (2003, 0.0),
    (2005, 0.65),
    (2008, 2.2),
    (2011, 3.1),
    (2012, 3.35),
    (2015, 2.5),
    (2018, 1.05),
  ];
  const streamingPts = <(int, double)>[
    (1973, 0.0),
    (2005, 0.15),
    (2009, 0.45),
    (2012, 1.15),
    (2014, 1.95),
    (2016, 4.0),
    (2017, 5.75),
    (2018, 7.4),
  ];
  const otherPts = <(int, double)>[
    (1973, 0.2),
    (1985, 0.25),
    (1995, 0.4),
    (2001, 0.75),
    (2006, 1.55),
    (2008, 1.3),
    (2012, 0.65),
    (2018, 0.35),
  ];

  final rows = <Map<String, double>>[];
  for (var year = _startYear; year <= _endYear; year++) {
    rows.add({
      'year': year.toDouble(),
      'Vinyl': interp(year, vinylPts),
      '8-Track': interp(year, eightTrackPts),
      'Cassette': interp(year, cassettePts),
      'CD': interp(year, cdPts),
      'Download': interp(year, downloadPts),
      'Streaming': interp(year, streamingPts),
      'Other': interp(year, otherPts),
    });
  }
  return rows;
}

final List<int> _musicYears = [for (var y = _startYear; y <= _endYear; y++) y];

/// Live miniature thumbnail for the Revenue by music format gallery card.
class const RevenueByMusicFormatThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RevenueByMusicFormatThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MusicRevenueThumbPainter(
        axisColor: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }
}

class _MusicRevenueThumbPainter({required final Color axisColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  /// The stacked series and their top, computed once.
  static final List<StackSeries<Map<String, double>, String>> _series =
      stack<Map<String, double>, String>(keys: _musicFormats)(
        _musicRevenueData,
      );
  static final double _maxY = () {
    var maxY = 0.0;
    for (final s in _series) {
      for (final pt in s.points) {
        if (pt.y1 > maxY) maxY = pt.y1;
      }
    }
    return maxY;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 6.0;
    const padTop = 8.0;
    const padBottom = 10.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padTop - padBottom);

    final x = scaleBand<int>(domain: _musicYears, range: [padX, padX + w])
      ..padding = 0.14;
    final y = scaleLinear(domain: [0, _maxY], range: [padTop + h, padTop]);

    // One path per format: the stacked bars of one color never overlap.
    final paint = Paint()..style = PaintingStyle.fill;
    final bw = math.max<double>(1, x.bandwidth);
    for (var si = 0; si < _series.length; si++) {
      final pts = _series[si].points;
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final bx = x(_musicYears[i]);
        if (bx == null) continue;
        final top = y(pts[i].y1);
        final bot = y(pts[i].y0);
        if (bot - top <= 0.2) continue;
        path.addRect(Rect.fromLTWH(bx, top, bw, bot - top));
      }
      paint.color = _palette[si % _palette.length];
      canvas.drawPath(path, paint);
    }

    canvas.drawLine(
      Offset(padX, padTop + h),
      Offset(padX + w, padTop + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _MusicRevenueThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive RIAA revenue by music format stacked bar chart
/// (`@d3/revenue-by-music-format-1973-2018`).
class const RevenueByMusicFormatPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RevenueByMusicFormatPage].
  this;

  @override
  State<RevenueByMusicFormatPage> createState() =>
      _RevenueByMusicFormatPageState();
}

class _RevenueByMusicFormatPageState() extends State<RevenueByMusicFormatPage> {
  String? _isolatedFormat;
  final ValueNotifier<int?> _hoveredYear = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _usdFmt = d3fmt.format(r'$,.1f');
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void dispose() {
    _hoveredYear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeKeys = _isolatedFormat == null
        ? _musicFormats
        : <String>[_isolatedFormat!];

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 470,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Format',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          ChoiceChip(
            label: const Text('All'),
            selected: _isolatedFormat == null,
            onSelected: (_) => setState(() => _isolatedFormat = null),
          ),
          for (var i = 0; i < _musicFormats.length; i++)
            ChoiceChip(
              avatar: CircleAvatar(
                radius: 5,
                backgroundColor: _palette[i % _palette.length],
              ),
              label: Text(_musicFormats[i]),
              selected: _isolatedFormat == _musicFormats[i],
              onSelected: (_) => setState(() {
                final fmt = _musicFormats[i];
                _isolatedFormat = _isolatedFormat == fmt ? null : fmt;
              }),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredYear,
        builder: (context, year, _) {
          if (year == null) {
            return Text(
              'Hover or tap any year bar to inspect RIAA inflation-adjusted '
              'U.S. music revenue (1973–2018, 2018 USD billions).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final row = _musicRevenueData[year - _startYear];
          final total = activeKeys.fold<double>(
            0,
            (acc, k) => acc + (row[k] ?? 0),
          );
          final topFormats = [
            for (final k in activeKeys)
              if ((row[k] ?? 0) >= 0.05) (k, row[k]!),
          ]..sort((a, b) => b.$2.compareTo(a.$2));

          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$year',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_usdFmt(total)}B',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final (fmt, val) in topFormats.take(4))
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _palette[_musicFormats.indexOf(fmt) %
                                _palette.length],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$fmt ${_usdFmt(val)}B',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 64.0;
          const marginRight = 22.0;
          final plotW = math.max<double>(
            40,
            size.width - marginLeft - marginRight,
          );

          void updateHover(Offset local) {
            final lx = local.dx - marginLeft;
            if (lx < 0 || lx > plotW) {
              _hoveredYear.value = null;
              return;
            }
            final idx = ((lx / plotW) * _musicYears.length).floor().clamp(
              0,
              _musicYears.length - 1,
            );
            _hoveredYear.value = _musicYears[idx];
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredYear.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _MusicRevenuePainter(
                  isolatedFormat: _isolatedFormat,
                  hoveredYear: _hoveredYear,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (stack), flutter_d3_scale_port '
          '(scaleBand, scaleLinear), flutter_d3_axis_port (Axis.bottom, '
          'Axis.left, paintAxis), flutter_d3_scale_chromatic_port '
          '(schemeTableau10), and flutter_d3_format_port (format).',
    );
  }
}

class _MusicRevenuePainter({
  required final String? isolatedFormat,
  required final ValueNotifier<int?> hoveredYear,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredYear);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _yFmt = d3fmt.format(r'$,.1f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 64.0;
    const marginRight = 22.0;
    const marginTop = 28.0;
    const marginBottom = 38.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final activeKeys = isolatedFormat == null
        ? _musicFormats
        : <String>[isolatedFormat!];
    final series = stack<Map<String, double>, String>(keys: activeKeys)(
      _musicRevenueData,
    );

    var maxY = 1.0;
    for (final s in series) {
      for (final pt in s.points) {
        if (pt.y1 > maxY) maxY = pt.y1;
      }
    }

    final x = scaleBand<int>(domain: _musicYears, range: [0, plotW])
      ..padding = 0.16;
    final y = scaleLinear(domain: [0, maxY], range: [plotH, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.82),
      fontSize: 10.5,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.left(y.toAxisScale())
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => '${_yFmt(v)}B');

    final bottomAxis = Axis.bottom(x.toAxisScale())
      ..tickValues = const [
        1975,
        1980,
        1985,
        1990,
        1995,
        2000,
        2005,
        2010,
        2015,
      ]
      ..tickSizeOuter = 0;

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

    // Axis unit annotation in top-left.
    TextPainter(
        text: TextSpan(
          text: 'Billions (2018 USD)',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft + 4, 8));

    // Draw stacked bars.
    final hovered = hoveredYear.value;
    final bw = x.bandwidth;
    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (final layer in series) {
      final colorIdx = _musicFormats.indexOf(layer.key);
      final base = _palette[(colorIdx < 0 ? 0 : colorIdx) % _palette.length];
      final pts = layer.points;
      for (var i = 0; i < pts.length; i++) {
        final year = _musicYears[i];
        final bx = x(year);
        if (bx == null) continue;
        final top = y(pts[i].y1);
        final bot = y(pts[i].y0);
        final segH = bot - top;
        if (segH <= 0.25) continue;

        final isHovered = hovered == year;
        fillPaint.color = isHovered
            ? base
            : hovered == null
            ? base.withValues(alpha: 0.9)
            : base.withValues(alpha: 0.42);
        canvas.drawRect(
          Rect.fromLTWH(marginLeft + bx, marginTop + top, bw, segH),
          fillPaint,
        );
      }
    }

    // Subtle vertical highlight column around hovered year.
    if (hovered != null) {
      final bx = x(hovered);
      if (bx != null) {
        canvas.drawRect(
          Rect.fromLTWH(marginLeft + bx - 1, marginTop, bw + 2, plotH),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = colorScheme.onSurface.withValues(alpha: 0.55),
        );
      }
    }

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _MusicRevenuePainter oldDelegate) =>
      isolatedFormat != oldDelegate.isolatedFormat ||
      colorScheme != oldDelegate.colorScheme;
}
