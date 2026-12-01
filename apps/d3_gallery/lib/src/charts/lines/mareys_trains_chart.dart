// Original code, not ported from D3: Marey's trains (@d3/mareys-trains).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart'
    as d3tfmt;
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _Station({
  required final String name,
  required final String shortName,
  required final double miles,
  required final bool isMajor,
});

const List<_Station> _stations = [
  _Station(name: 'San Francisco', shortName: 'SF', miles: 0, isMajor: true),
  _Station(name: '22nd Street', shortName: '22nd', miles: 1.9, isMajor: false),
  _Station(name: 'South SF', shortName: 'SSF', miles: 9.3, isMajor: false),
  _Station(name: 'Millbrae', shortName: 'Millbrae', miles: 13.7, isMajor: true),
  _Station(
    name: 'San Mateo',
    shortName: 'San Mateo',
    miles: 17.9,
    isMajor: false,
  ),
  _Station(
    name: 'Hillsdale',
    shortName: 'Hillsdale',
    miles: 20.3,
    isMajor: true,
  ),
  _Station(
    name: 'Redwood City',
    shortName: 'Redwood',
    miles: 25.4,
    isMajor: true,
  ),
  _Station(name: 'Menlo Park', shortName: 'Menlo', miles: 28.9, isMajor: false),
  _Station(
    name: 'Palo Alto',
    shortName: 'Palo Alto',
    miles: 30.1,
    isMajor: true,
  ),
  _Station(
    name: 'Mountain View',
    shortName: 'Mtn View',
    miles: 36.1,
    isMajor: true,
  ),
  _Station(
    name: 'Sunnyvale',
    shortName: 'Sunnyvale',
    miles: 38.8,
    isMajor: false,
  ),
  _Station(
    name: 'Lawrence',
    shortName: 'Lawrence',
    miles: 40.8,
    isMajor: false,
  ),
  _Station(
    name: 'Santa Clara',
    shortName: 'S. Clara',
    miles: 44.3,
    isMajor: false,
  ),
  _Station(
    name: 'San Jose Diridon',
    shortName: 'San Jose',
    miles: 47.4,
    isMajor: true,
  ),
];

enum _TrainService(final String label, final Color color) {
  local('Local', Color(0xFF475569)),
  limited('Limited', Color(0xFFD97706)),
  bullet('Baby Bullet', Color(0xFFDC2626)),
}

enum _TrainDirection(final String label) {
  both('Both'),
  southbound('Southbound (SF → SJ)'),
  northbound('Northbound (SJ → SF)'),
}

final class const _TrainStop({
  required final _Station station,
  required final DateTime time,
});

final class const _TrainRun({
  required final String number,
  required final _TrainService service,
  required final bool southbound,
  required final List<_TrainStop> stops,
});

DateTime _dayTime(int minutesFromMidnight) =>
    DateTime.utc(2024).add(Duration(minutes: minutesFromMidnight));

List<_TrainRun> _buildSchedule() {
  final runs = <_TrainRun>[];
  var sbLocal = 102;
  var sbLimited = 206;
  var sbBullet = 308;
  var nbLocal = 101;
  var nbLimited = 205;
  var nbBullet = 307;

  _TrainRun makeRun({
    required String number,
    required _TrainService service,
    required bool southbound,
    required int departMinutes,
  }) {
    final orderedStations = southbound
        ? _stations
        : _stations.reversed.toList();
    final served = <_Station>[
      for (var i = 0; i < orderedStations.length; i++)
        if (service == _TrainService.local ||
            i == 0 ||
            i == orderedStations.length - 1 ||
            (service == _TrainService.bullet && orderedStations[i].isMajor) ||
            (service == _TrainService.limited &&
                (orderedStations[i].isMajor || i.isEven)))
          orderedStations[i],
    ];

    // Minutes per mile + per-stop dwell time vary realistically by service.
    final pacePerMile = switch (service) {
      _TrainService.local => 1.38,
      _TrainService.limited => 1.24,
      _TrainService.bullet => 1.08,
    };
    final dwellPerStop = switch (service) {
      _TrainService.local => 2.1,
      _TrainService.limited => 1.8,
      _TrainService.bullet => 1.4,
    };

    final startMile = served.first.miles;
    final stops = <_TrainStop>[];
    for (var i = 0; i < served.length; i++) {
      final s = served[i];
      final dist = (s.miles - startMile).abs();
      final elapsed = (dist * pacePerMile + i * dwellPerStop).round();
      stops.add(
        _TrainStop(station: s, time: _dayTime(departMinutes + elapsed)),
      );
    }
    return _TrainRun(
      number: number,
      service: service,
      southbound: southbound,
      stops: stops,
    );
  }

  // Departures from 5:00 AM (300m) through 9:30 PM (1290m).
  const southboundSpecs = <(int, _TrainService)>[
    (305, _TrainService.local),
    (360, _TrainService.local),
    (405, _TrainService.limited),
    (430, _TrainService.bullet),
    (455, _TrainService.local),
    (480, _TrainService.bullet),
    (505, _TrainService.limited),
    (540, _TrainService.local),
    (600, _TrainService.local),
    (660, _TrainService.limited),
    (720, _TrainService.local),
    (780, _TrainService.local),
    (840, _TrainService.limited),
    (900, _TrainService.local),
    (950, _TrainService.limited),
    (975, _TrainService.bullet),
    (1000, _TrainService.local),
    (1025, _TrainService.bullet),
    (1055, _TrainService.limited),
    (1085, _TrainService.bullet),
    (1125, _TrainService.local),
    (1185, _TrainService.local),
    (1245, _TrainService.local),
  ];

  for (final (dep, svc) in southboundSpecs) {
    final numStr = switch (svc) {
      _TrainService.local => '${sbLocal += 2}',
      _TrainService.limited => '${sbLimited += 2}',
      _TrainService.bullet => '${sbBullet += 2}',
    };
    runs.add(
      makeRun(
        number: '#$numStr',
        service: svc,
        southbound: true,
        departMinutes: dep,
      ),
    );
  }

  const northboundSpecs = <(int, _TrainService)>[
    (310, _TrainService.local),
    (355, _TrainService.limited),
    (390, _TrainService.bullet),
    (415, _TrainService.local),
    (440, _TrainService.bullet),
    (465, _TrainService.limited),
    (495, _TrainService.bullet),
    (535, _TrainService.local),
    (595, _TrainService.local),
    (655, _TrainService.limited),
    (715, _TrainService.local),
    (775, _TrainService.local),
    (835, _TrainService.limited),
    (895, _TrainService.local),
    (945, _TrainService.limited),
    (970, _TrainService.bullet),
    (1005, _TrainService.local),
    (1030, _TrainService.bullet),
    (1065, _TrainService.limited),
    (1115, _TrainService.local),
    (1175, _TrainService.local),
    (1235, _TrainService.local),
  ];

  for (final (dep, svc) in northboundSpecs) {
    final numStr = switch (svc) {
      _TrainService.local => '${nbLocal += 2}',
      _TrainService.limited => '${nbLimited += 2}',
      _TrainService.bullet => '${nbBullet += 2}',
    };
    runs.add(
      makeRun(
        number: '#$numStr',
        service: svc,
        southbound: false,
        departMinutes: dep,
      ),
    );
  }

  return runs;
}

final List<_TrainRun> _allTrains = _buildSchedule();
final DateTime _minDayTime = _dayTime(285); // 4:45 AM
final DateTime _maxDayTime = _dayTime(1380); // 11:00 PM

final class const _TrainHover({
  required final _TrainRun train,
  required final _TrainStop nearestStop,
});

double _distToSeg(Offset p, Offset a, Offset b) {
  final abx = b.dx - a.dx;
  final aby = b.dy - a.dy;
  final len2 = abx * abx + aby * aby;
  if (len2 == 0) return (p - a).distance;
  final t = (((p.dx - a.dx) * abx + (p.dy - a.dy) * aby) / len2).clamp(
    0.0,
    1.0,
  );
  return (p - Offset(a.dx + t * abx, a.dy + t * aby)).distance;
}

String _formatHourTick(DateTime dt) {
  final h = dt.hour;
  if (h == 0) return '12 AM';
  if (h < 12) return '$h AM';
  if (h == 12) return '12 PM';
  return '${h - 12} PM';
}

/// Live miniature thumbnail for Marey's trains gallery card.
class const MareysTrainsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [MareysTrainsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _MareyThumbnailPainter(
        guideColor: scheme.outlineVariant.withValues(alpha: 0.45),
      ),
    );
  }
}

class _MareyThumbnailPainter({required final Color guideColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final x = scaleLinear(
      domain: [0, _stations.last.miles],
      range: [pad, math.max<double>(pad + 10, size.width - pad)],
    );
    final y = scaleUtc(
      domain: [_dayTime(360), _dayTime(1140)],
      range: [pad, math.max<double>(pad + 10, size.height - pad)],
    );

    final guidePaint = Paint()
      ..color = guideColor
      ..strokeWidth = 0.7;
    for (final s in _stations) {
      if (!s.isMajor) continue;
      final sx = x(s.miles);
      canvas.drawLine(
        Offset(sx, pad),
        Offset(sx, size.height - pad),
        guidePaint,
      );
    }

    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(pad, pad, size.width - pad, size.height - pad));

    final lineGen = line<_TrainStop>()
      ..x = ((d, _, _) => x(d.station.miles))
      ..y = ((d, _, _) => y(d.time));

    for (var i = 0; i < _allTrains.length; i += 2) {
      final train = _allTrains[i];
      canvas.drawPath(
        lineGen.toUiPath(train.stops),
        Paint()
          ..color = train.service.color.withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = train.service == _TrainService.bullet ? 1.5 : 1.0,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MareyThumbnailPainter oldDelegate) =>
      guideColor != oldDelegate.guideColor;
}

/// Interactive Caltrain graphical schedule (`@d3/mareys-trains`).
class const MareysTrainsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [MareysTrainsPage].
  this;

  @override
  State<MareysTrainsPage> createState() => _MareysTrainsPageState();
}

class _MareysTrainsPageState() extends State<MareysTrainsPage> {
  _TrainDirection _direction = _TrainDirection.both;
  final Set<_TrainService> _services = {
    _TrainService.local,
    _TrainService.limited,
    _TrainService.bullet,
  };
  final ValueNotifier<_TrainHover?> _hovered = ValueNotifier<_TrainHover?>(
    null,
  );
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3tfmt.TimeFormat _clockFmt = d3tfmt.utcFormat('%I:%M %p');

  List<_TrainRun> get _visibleTrains => [
    for (final t in _allTrains)
      if (_services.contains(t.service) &&
          (_direction == _TrainDirection.both ||
              (_direction == _TrainDirection.southbound && t.southbound) ||
              (_direction == _TrainDirection.northbound && !t.southbound)))
        t,
  ];

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visibleTrains;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 580,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Direction',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final dir in _TrainDirection.values)
            ChoiceChip(
              label: Text(dir.label),
              selected: _direction == dir,
              onSelected: (_) => setState(() {
                _direction = dir;
                _hovered.value = null;
              }),
            ),
          const SizedBox(width: 8),
          for (final svc in _TrainService.values)
            FilterChip(
              avatar: CircleAvatar(backgroundColor: svc.color, radius: 5),
              label: Text(svc.label),
              selected: _services.contains(svc),
              onSelected: (v) => setState(() {
                if (v) {
                  _services.add(svc);
                } else if (_services.length > 1) {
                  _services.remove(svc);
                }
                _hovered.value = null;
              }),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_TrainHover?>(
        valueListenable: _hovered,
        builder: (context, hit, _) {
          if (hit == null) {
            return Text(
              'Stations are spaced by track distance (47.4 mi, SF → San Jose); '
              'time flows downward. Hover any train line to inspect stops '
              '(${visible.length} trains shown).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final t = hit.train;
          final dur = t.stops.last.time.difference(t.stops.first.time);
          final dirText = t.southbound ? 'Southbound' : 'Northbound';
          return Wrap(
            spacing: 12,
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
                      color: t.service.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Train ${t.number} · ${t.service.label} ($dirText)',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                '${_clockFmt(t.stops.first.time)} → '
                '${_clockFmt(t.stops.last.time)} (${dur.inMinutes} min)',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Stop: ${hit.nearestStop.station.name} '
                'at ${_clockFmt(hit.nearestStop.time)}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
          void updateHover(Offset local) {
            const marginLeft = 58.0;
            const marginRight = 24.0;
            const marginTop = 84.0;
            const marginBottom = 22.0;

            final plotW = math.max<double>(
              40,
              size.width - marginLeft - marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - marginTop - marginBottom,
            );
            final mx = local.dx - marginLeft;
            final my = local.dy - marginTop;
            if (mx < -8 || mx > plotW + 8 || my < -8 || my > plotH + 8) {
              _hovered.value = null;
              return;
            }

            final x = scaleLinear(
              domain: [0, _stations.last.miles],
              range: [0, plotW],
            );
            final y = scaleUtc(
              domain: [_minDayTime, _maxDayTime],
              range: [0, plotH],
            );

            _TrainRun? bestTrain;
            var bestDist = 18.0;
            final p = Offset(mx, my);

            for (final train in visible) {
              final stops = train.stops;
              for (var i = 0; i < stops.length - 1; i++) {
                final a = Offset(x(stops[i].station.miles), y(stops[i].time));
                final b = Offset(
                  x(stops[i + 1].station.miles),
                  y(stops[i + 1].time),
                );
                final d = _distToSeg(p, a, b);
                if (d < bestDist) {
                  bestDist = d;
                  bestTrain = train;
                }
              }
            }

            if (bestTrain != null) {
              var nearest = bestTrain.stops.first;
              var nearestD = double.infinity;
              for (final s in bestTrain.stops) {
                final pt = Offset(x(s.station.miles), y(s.time));
                final d = (pt - p).distance;
                if (d < nearestD) {
                  nearestD = d;
                  nearest = s;
                }
              }
              _hovered.value = _TrainHover(
                train: bestTrain,
                nearestStop: nearest,
              );
            } else {
              _hovered.value = null;
            }
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _MareyPainter(
                  trains: visible,
                  hovered: _hovered,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          "Inspired by E.J. Marey's 1885 Paris–Lyon timetable and Observable "
          '@d3/mareys-trains. Steeper slopes indicate slower Local runs; '
          'shallower slopes mark express Baby Bullet trains.',
    );
  }
}

class _MareyPainter({
  required final List<_TrainRun> trains,
  required final ValueNotifier<_TrainHover?> hovered,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hovered);

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 58.0;
    const marginRight = 24.0;
    const marginTop = 84.0;
    const marginBottom = 22.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleLinear(
      domain: [0, _stations.last.miles],
      range: [0, plotWidth],
    );
    final y = scaleUtc(
      domain: [_minDayTime, _maxDayTime],
      range: [0, plotHeight],
    );

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.38);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 10.5,
      fontFamily: 'sans-serif',
    );

    // Explicit hourly ticks from 5 AM to 11 PM.
    final hourTicks = [
      for (var h = 5; h <= 23; h += 2) DateTime.utc(2024, 1, 1, h),
    ];
    final leftAxis = Axis.time(AxisOrientation.left, y)
      ..tickValues = hourTicks
      ..tickSizeOuter = 0
      ..tickFormat = _formatHourTick;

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
        gridLength: plotWidth,
      ),
    );

    // Station vertical guides and rotated top station headers.
    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    for (final s in _stations) {
      final sx = x(s.miles);
      final guidePaint = Paint()
        ..color = s.isMajor
            ? colorScheme.outline.withValues(alpha: 0.45)
            : colorScheme.outlineVariant.withValues(alpha: 0.4)
        ..strokeWidth = s.isMajor ? 1.0 : 0.7;
      canvas.drawLine(Offset(sx, 0), Offset(sx, plotHeight), guidePaint);

      // Angled station name above the plot.
      final tp = TextPainter(
        text: TextSpan(
          text: s.shortName,
          style: TextStyle(
            color: s.isMajor
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
            fontSize: s.isMajor ? 10.5 : 9.5,
            fontWeight: s.isMajor ? FontWeight.w700 : FontWeight.w400,
            fontFamily: 'sans-serif',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas
        ..save()
        ..translate(sx, -8)
        ..rotate(-math.pi / 3);
      tp.paint(canvas, Offset(0, -tp.height / 2));
      canvas.restore();
    }

    final hit = hovered.value;
    final lineGen = line<_TrainStop>()
      ..x = ((d, _, _) => x(d.station.miles))
      ..y = ((d, _, _) => y(d.time));

    for (final train in trains) {
      if (hit != null && identical(train, hit.train)) continue;
      final alpha = hit == null ? 0.8 : 0.18;
      canvas.drawPath(
        lineGen.toUiPath(train.stops),
        Paint()
          ..color = train.service.color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = train.service == _TrainService.bullet ? 1.9 : 1.35
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (hit != null) {
      final train = hit.train;
      final color = train.service.color;
      canvas.drawPath(
        lineGen.toUiPath(train.stops),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

      for (final stop in train.stops) {
        final pt = Offset(x(stop.station.miles), y(stop.time));
        final isNearest = identical(stop, hit.nearestStop);
        canvas
          ..drawCircle(
            pt,
            isNearest ? 5.5 : 3.2,
            Paint()..color = colorScheme.surfaceContainerLowest,
          )
          ..drawCircle(pt, isNearest ? 3.8 : 2.1, Paint()..color = color);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MareyPainter oldDelegate) =>
      trains != oldDelegate.trains || colorScheme != oldDelegate.colorScheme;
}
