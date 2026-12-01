// Original code, not ported from D3: Radial stacked bar chart example (@d3/radial-stacked-bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _ageKeys = ['<5', '5–14', '15–24', '25–44', '45–64', '65+'];

final class const _StateAgePop({
  required final String code,
  required final String name,
  required final int under5,
  required final int age5to14,
  required final int age15to24,
  required final int age25to44,
  required final int age45to64,
  required final int age65plus,
}) {
  int get total =>
      under5 + age5to14 + age15to24 + age25to44 + age45to64 + age65plus;

  double valueFor(String key) => switch (key) {
    '<5' => under5.toDouble(),
    '5–14' => age5to14.toDouble(),
    '15–24' => age15to24.toDouble(),
    '25–44' => age25to44.toDouble(),
    '45–64' => age45to64.toDouble(),
    '65+' => age65plus.toDouble(),
    _ => 0,
  };
}

/// U.S. state population by age bracket (alphabetical, matching
/// `@d3/radial-stacked-bar-chart/2`).
const List<_StateAgePop> _usStates = [
  _StateAgePop(
    code: 'AL',
    name: 'Alabama',
    under5: 300000,
    age5to14: 615000,
    age15to24: 655000,
    age25to44: 1245000,
    age45to64: 1300000,
    age65plus: 735000,
  ),
  _StateAgePop(
    code: 'AK',
    name: 'Alaska',
    under5: 54000,
    age5to14: 103000,
    age15to24: 105000,
    age25to44: 208000,
    age45to64: 193000,
    age65plus: 74000,
  ),
  _StateAgePop(
    code: 'AZ',
    name: 'Arizona',
    under5: 445000,
    age5to14: 915000,
    age15to24: 940000,
    age25to44: 1765000,
    age45to64: 1680000,
    age65plus: 1085000,
  ),
  _StateAgePop(
    code: 'AR',
    name: 'Arkansas',
    under5: 192000,
    age5to14: 396000,
    age15to24: 405000,
    age25to44: 755000,
    age45to64: 765000,
    age65plus: 465000,
  ),
  _StateAgePop(
    code: 'CA',
    name: 'California',
    under5: 2510000,
    age5to14: 5050000,
    age15to24: 5490000,
    age25to44: 11100000,
    age45to64: 9750000,
    age65plus: 5050000,
  ),
  _StateAgePop(
    code: 'CO',
    name: 'Colorado',
    under5: 342000,
    age5to14: 710000,
    age15to24: 735000,
    age25to44: 1580000,
    age45to64: 1410000,
    age65plus: 710000,
  ),
  _StateAgePop(
    code: 'CT',
    name: 'Connecticut',
    under5: 186000,
    age5to14: 425000,
    age15to24: 488000,
    age25to44: 880000,
    age45to64: 1035000,
    age65plus: 575000,
  ),
  _StateAgePop(
    code: 'DE',
    name: 'Delaware',
    under5: 56000,
    age5to14: 113000,
    age15to24: 124000,
    age25to44: 235000,
    age45to64: 255000,
    age65plus: 162000,
  ),
  _StateAgePop(
    code: 'DC',
    name: 'District of Columbia',
    under5: 44000,
    age5to14: 58000,
    age15to24: 102000,
    age25to44: 252000,
    age45to64: 145000,
    age65plus: 78000,
  ),
  _StateAgePop(
    code: 'FL',
    name: 'Florida',
    under5: 1115000,
    age5to14: 2290000,
    age15to24: 2470000,
    age25to44: 5110000,
    age45to64: 5430000,
    age65plus: 3855000,
  ),
  _StateAgePop(
    code: 'GA',
    name: 'Georgia',
    under5: 665000,
    age5to14: 1405000,
    age15to24: 1440000,
    age25to44: 2800000,
    age45to64: 2645000,
    age65plus: 1265000,
  ),
  _StateAgePop(
    code: 'HI',
    name: 'Hawaii',
    under5: 91000,
    age5to14: 170000,
    age15to24: 182000,
    age25to44: 382000,
    age45to64: 368000,
    age65plus: 235000,
  ),
  _StateAgePop(
    code: 'ID',
    name: 'Idaho',
    under5: 116000,
    age5to14: 248000,
    age15to24: 235000,
    age25to44: 425000,
    age45to64: 405000,
    age65plus: 240000,
  ),
  _StateAgePop(
    code: 'IL',
    name: 'Illinois',
    under5: 785000,
    age5to14: 1640000,
    age15to24: 1750000,
    age25to44: 3485000,
    age45to64: 3395000,
    age65plus: 1805000,
  ),
  _StateAgePop(
    code: 'IN',
    name: 'Indiana',
    under5: 420000,
    age5to14: 880000,
    age15to24: 935000,
    age25to44: 1680000,
    age45to64: 1735000,
    age65plus: 960000,
  ),
  _StateAgePop(
    code: 'IA',
    name: 'Iowa',
    under5: 198000,
    age5to14: 405000,
    age15to24: 438000,
    age25to44: 775000,
    age45to64: 815000,
    age65plus: 495000,
  ),
  _StateAgePop(
    code: 'KS',
    name: 'Kansas',
    under5: 199000,
    age5to14: 402000,
    age15to24: 418000,
    age25to44: 745000,
    age45to64: 725000,
    age65plus: 425000,
  ),
  _StateAgePop(
    code: 'KY',
    name: 'Kentucky',
    under5: 276000,
    age5to14: 565000,
    age15to24: 595000,
    age25to44: 1130000,
    age45to64: 1190000,
    age65plus: 665000,
  ),
  _StateAgePop(
    code: 'LA',
    name: 'Louisiana',
    under5: 309000,
    age5to14: 625000,
    age15to24: 650000,
    age25to44: 1245000,
    age45to64: 1195000,
    age65plus: 645000,
  ),
  _StateAgePop(
    code: 'ME',
    name: 'Maine',
    under5: 64000,
    age5to14: 145000,
    age15to24: 160000,
    age25to44: 315000,
    age45to64: 398000,
    age65plus: 248000,
  ),
  _StateAgePop(
    code: 'MD',
    name: 'Maryland',
    under5: 368000,
    age5to14: 750000,
    age15to24: 795000,
    age25to44: 1625000,
    age45to64: 1630000,
    age65plus: 840000,
  ),
  _StateAgePop(
    code: 'MA',
    name: 'Massachusetts',
    under5: 365000,
    age5to14: 775000,
    age15to24: 960000,
    age25to44: 1810000,
    age45to64: 1855000,
    age65plus: 1030000,
  ),
  _StateAgePop(
    code: 'MI',
    name: 'Michigan',
    under5: 575000,
    age5to14: 1235000,
    age15to24: 1385000,
    age25to44: 2445000,
    age45to64: 2740000,
    age65plus: 1545000,
  ),
  _StateAgePop(
    code: 'MN',
    name: 'Minnesota',
    under5: 350000,
    age5to14: 720000,
    age15to24: 730000,
    age25to44: 1450000,
    age45to64: 1465000,
    age65plus: 795000,
  ),
  _StateAgePop(
    code: 'MS',
    name: 'Mississippi',
    under5: 194000,
    age5to14: 410000,
    age15to24: 430000,
    age25to44: 760000,
    age45to64: 765000,
    age65plus: 435000,
  ),
  _StateAgePop(
    code: 'MO',
    name: 'Missouri',
    under5: 375000,
    age5to14: 775000,
    age15to24: 830000,
    age25to44: 1545000,
    age45to64: 1620000,
    age65plus: 940000,
  ),
  _StateAgePop(
    code: 'MT',
    name: 'Montana',
    under5: 62000,
    age5to14: 126000,
    age15to24: 138000,
    age25to44: 252000,
    age45to64: 280000,
    age65plus: 175000,
  ),
  _StateAgePop(
    code: 'NE',
    name: 'Nebraska',
    under5: 132000,
    age5to14: 262000,
    age15to24: 266000,
    age25to44: 485000,
    age45to64: 475000,
    age65plus: 275000,
  ),
  _StateAgePop(
    code: 'NV',
    name: 'Nevada',
    under5: 180000,
    age5to14: 375000,
    age15to24: 370000,
    age25to44: 810000,
    age45to64: 740000,
    age65plus: 415000,
  ),
  _StateAgePop(
    code: 'NH',
    name: 'New Hampshire',
    under5: 64000,
    age5to14: 148000,
    age15to24: 178000,
    age25to44: 325000,
    age45to64: 402000,
    age65plus: 215000,
  ),
  _StateAgePop(
    code: 'NJ',
    name: 'New Jersey',
    under5: 525000,
    age5to14: 1115000,
    age15to24: 1140000,
    age25to44: 2355000,
    age45to64: 2480000,
    age65plus: 1345000,
  ),
  _StateAgePop(
    code: 'NM',
    name: 'New Mexico',
    under5: 135000,
    age5to14: 282000,
    age15to24: 292000,
    age25to44: 525000,
    age45to64: 530000,
    age65plus: 320000,
  ),
  _StateAgePop(
    code: 'NY',
    name: 'New York',
    under5: 1175000,
    age5to14: 2320000,
    age15to24: 2690000,
    age25to44: 5475000,
    age45to64: 5250000,
    age65plus: 2910000,
  ),
  _StateAgePop(
    code: 'NC',
    name: 'North Carolina',
    under5: 608000,
    age5to14: 1300000,
    age15to24: 1375000,
    age25to44: 2640000,
    age45to64: 2620000,
    age65plus: 1495000,
  ),
  _StateAgePop(
    code: 'ND',
    name: 'North Dakota',
    under5: 53000,
    age5to14: 94000,
    age15to24: 120000,
    age25to44: 198000,
    age45to64: 185000,
    age65plus: 108000,
  ),
  _StateAgePop(
    code: 'OH',
    name: 'Ohio',
    under5: 695000,
    age5to14: 1475000,
    age15to24: 1570000,
    age25to44: 2925000,
    age45to64: 3150000,
    age65plus: 1810000,
  ),
  _StateAgePop(
    code: 'OK',
    name: 'Oklahoma',
    under5: 268000,
    age5to14: 535000,
    age15to24: 550000,
    age25to44: 1015000,
    age45to64: 970000,
    age65plus: 570000,
  ),
  _StateAgePop(
    code: 'OR',
    name: 'Oregon',
    under5: 232000,
    age5to14: 482000,
    age15to24: 518000,
    age25to44: 1115000,
    age45to64: 1055000,
    age65plus: 645000,
  ),
  _StateAgePop(
    code: 'PA',
    name: 'Pennsylvania',
    under5: 715000,
    age5to14: 1500000,
    age15to24: 1705000,
    age25to44: 3180000,
    age45to64: 3550000,
    age65plus: 2150000,
  ),
  _StateAgePop(
    code: 'RI',
    name: 'Rhode Island',
    under5: 55000,
    age5to14: 118000,
    age15to24: 155000,
    age25to44: 270000,
    age45to64: 290000,
    age65plus: 168000,
  ),
  _StateAgePop(
    code: 'SC',
    name: 'South Carolina',
    under5: 292000,
    age5to14: 612000,
    age15to24: 668000,
    age25to44: 1245000,
    age45to64: 1290000,
    age65plus: 785000,
  ),
  _StateAgePop(
    code: 'SD',
    name: 'South Dakota',
    under5: 62000,
    age5to14: 118000,
    age15to24: 118000,
    age25to44: 212000,
    age45to64: 218000,
    age65plus: 132000,
  ),
  _StateAgePop(
    code: 'TN',
    name: 'Tennessee',
    under5: 405000,
    age5to14: 845000,
    age15to24: 885000,
    age25to44: 1730000,
    age45to64: 1745000,
    age65plus: 995000,
  ),
  _StateAgePop(
    code: 'TX',
    name: 'Texas',
    under5: 1975000,
    age5to14: 4050000,
    age15to24: 3940000,
    age25to44: 7750000,
    age45to64: 6550000,
    age65plus: 3200000,
  ),
  _StateAgePop(
    code: 'UT',
    name: 'Utah',
    under5: 256000,
    age5to14: 520000,
    age15to24: 495000,
    age25to44: 830000,
    age45to64: 590000,
    age65plus: 305000,
  ),
  _StateAgePop(
    code: 'VT',
    name: 'Vermont',
    under5: 31000,
    age5to14: 68000,
    age15to24: 88000,
    age25to44: 150000,
    age45to64: 180000,
    age65plus: 109000,
  ),
  _StateAgePop(
    code: 'VA',
    name: 'Virginia',
    under5: 515000,
    age5to14: 1045000,
    age15to24: 1140000,
    age25to44: 2295000,
    age45to64: 2215000,
    age65plus: 1175000,
  ),
  _StateAgePop(
    code: 'WA',
    name: 'Washington',
    under5: 452000,
    age5to14: 905000,
    age15to24: 945000,
    age25to44: 2040000,
    age45to64: 1865000,
    age65plus: 1020000,
  ),
  _StateAgePop(
    code: 'WV',
    name: 'West Virginia',
    under5: 102000,
    age5to14: 215000,
    age15to24: 235000,
    age25to44: 448000,
    age45to64: 512000,
    age65plus: 332000,
  ),
  _StateAgePop(
    code: 'WI',
    name: 'Wisconsin',
    under5: 338000,
    age5to14: 730000,
    age15to24: 785000,
    age25to44: 1465000,
    age45to64: 1585000,
    age65plus: 885000,
  ),
  _StateAgePop(
    code: 'WY',
    name: 'Wyoming',
    under5: 38000,
    age5to14: 78000,
    age15to24: 80000,
    age25to44: 152000,
    age45to64: 153000,
    age65plus: 84000,
  ),
];

final double _maxStateTotal = _usStates.fold<double>(
  0,
  (m, d) => math.max(m, d.total.toDouble()),
);

List<Color> _ageColors() {
  final interp = interpolateSpectral.toUiColorInterpolator();
  return List<Color>.generate(
    _ageKeys.length,
    (i) => interp(0.08 + 0.84 * (i / (_ageKeys.length - 1))),
    growable: false,
  );
}

List<StackSeries<_StateAgePop, String>> _computeStack() {
  final gen = stack<_StateAgePop, String>()
    ..keysConst(_ageKeys)
    ..value = ((d, key, _, _) => d.valueFor(key));
  return gen(_usStates);
}

final Map<(double, double, double), List<List<Path?>>> _wedgePathCache = {};

/// The wedge of each state in each age group (null for a state off the band
/// scale), for one outer radius, inner ratio and pad angle.
List<List<Path?>> _wedgePaths(
  List<StackSeries<_StateAgePop, String>> series, {
  required double outerR,
  required double innerRatio,
  required double padAngle,
}) {
  final key = (outerR, innerRatio, padAngle);
  final cached = _wedgePathCache[key];
  if (cached != null) return cached;
  final innerR = outerR * innerRatio;
  final x = scaleBand<String>(
    domain: [for (final s in _usStates) s.code],
    range: [0, math.pi * 2],
  )..align = 0;
  final y = scaleRadial(domain: [0, _maxStateTotal], range: [innerR, outerR]);
  final arcGen = arc<StackPoint<_StateAgePop>>()
    ..padAngleConst(padAngle)
    ..padRadiusConst(innerR);
  final bw = x.bandwidth;
  final wedges = <List<Path?>>[
    for (final s in series)
      [
        for (final pt in s.points)
          if (x(pt.data.code) case final startAngle?)
            (arcGen
                  ..innerRadiusConst(y(pt.y0))
                  ..outerRadiusConst(y(pt.y1))
                  ..startAngleConst(startAngle)
                  ..endAngleConst(startAngle + bw))
                .toUiPath(pt)
          else
            null,
      ],
  ];
  if (_wedgePathCache.length >= 8) {
    _wedgePathCache.remove(_wedgePathCache.keys.first);
  }
  return _wedgePathCache[key] = wedges;
}

final Map<(double, double, double), List<Path>> _seriesPathCache = {};

/// The wedges of each age group merged into one path (wedges of one group
/// never overlap), for one outer radius, inner ratio and pad angle.
List<Path> _seriesPaths(
  List<StackSeries<_StateAgePop, String>> series, {
  required double outerR,
  required double innerRatio,
  required double padAngle,
}) {
  final key = (outerR, innerRatio, padAngle);
  final cached = _seriesPathCache[key];
  if (cached != null) return cached;
  final wedges = _wedgePaths(
    series,
    outerR: outerR,
    innerRatio: innerRatio,
    padAngle: padAngle,
  );
  final paths = <Path>[];
  for (final group in wedges) {
    final merged = Path();
    for (final wedge in group) {
      if (wedge != null) merged.addPath(wedge, Offset.zero);
    }
    paths.add(merged);
  }
  if (_seriesPathCache.length >= 8) {
    _seriesPathCache.remove(_seriesPathCache.keys.first);
  }
  return _seriesPathCache[key] = paths;
}

/// Live miniature thumbnail for the Radial Stacked Bar gallery card.
class const RadialStackedBarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RadialStackedBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RadialStackedBarThumbnailPainter(
        ringColor: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    );
  }
}

class _RadialStackedBarThumbnailPainter({required final Color ringColor})
    extends CustomPainter {
  static final List<Color> _colors = _ageColors();
  static final List<StackSeries<_StateAgePop, String>> _series =
      _computeStack();

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.45;
    final innerR = outerR * 0.28;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..drawCircle(
        Offset.zero,
        innerR,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = ringColor
          ..strokeWidth = 0.8,
      );

    // One path per age group.
    final paths = _seriesPaths(
      _series,
      outerR: outerR,
      innerRatio: 0.28,
      padAngle: 0.01,
    );
    final paint = Paint()..style = PaintingStyle.fill;
    for (var sIdx = 0; sIdx < _series.length; sIdx++) {
      paint.color = _colors[sIdx];
      canvas.drawPath(paths[sIdx], paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialStackedBarThumbnailPainter oldDelegate) =>
      ringColor != oldDelegate.ringColor;
}

/// Interactive Radial Stacked Bar chart (`@d3/radial-stacked-bar-chart/2`).
class const RadialStackedBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RadialStackedBarPage].
  this;

  @override
  State<RadialStackedBarPage> createState() => _RadialStackedBarPageState();
}

class _RadialStackedBarPageState() extends State<RadialStackedBarPage> {
  static final List<Color> _colors = _ageColors();
  static final List<StackSeries<_StateAgePop, String>> _series =
      _computeStack();

  bool _showStateLabels = true;
  final ValueNotifier<int?> _hoveredState = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _popFmt = d3fmt.format(',');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('State labels'),
            selected: _showStateLabels,
            onSelected: (v) => setState(() => _showStateLabels = v),
          ),
          for (var i = 0; i < _ageKeys.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: _colors[i],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _ageKeys[i],
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredState,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover or tap any state wedge (A–Z) to inspect its age-group '
              'population breakdown.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final st = _usStates[idx];
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${st.name} (${st.code})',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Total ${_popFmt(st.total)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '<15: ${_pctFmt((st.under5 + st.age5to14) / st.total)}  ·  '
                '65+: ${_pctFmt(st.age65plus / st.total)}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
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

          void hitTest(Offset local) {
            final cx = size.width / 2;
            final cy = size.height / 2;
            final dx = local.dx - cx;
            final dy = local.dy - cy;
            final r = math.sqrt(dx * dx + dy * dy);
            final outerR = math.min(size.width, size.height) * 0.45;
            final innerR = outerR * 0.30;
            if (r < innerR * 0.65 || r > outerR + 12) {
              _hoveredState.value = null;
              return;
            }
            var angle = math.atan2(dy, dx) + math.pi / 2;
            if (angle < 0) angle += math.pi * 2;
            final idx = ((angle / (math.pi * 2)) * _usStates.length)
                .floor()
                .clamp(0, _usStates.length - 1);
            _hoveredState.value = idx;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredState.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _RadialStackedBarPainter(
                  series: _series,
                  colors: _colors,
                  showStateLabels: _showStateLabels,
                  hoveredState: _hoveredState,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (stack, arc, ArcUiPath.toUiPath), '
          'flutter_d3_scale_port (scaleBand, scaleRadial), '
          'flutter_d3_scale_chromatic_port (interpolateSpectral), and '
          'flutter_d3_format_port.',
    );
  }
}

class _RadialStackedBarPainter({
  required final List<StackSeries<_StateAgePop, String>> series,
  required final List<Color> colors,
  required final bool showStateLabels,
  required final ValueNotifier<int?> hoveredState,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredState);

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('.2s');

  /// Laid-out state codes in the plain style, by state, kept while the text
  /// color holds: a hover lays out only the hovered code.
  static final List<TextPainter?> _codeLabels = List<TextPainter?>.filled(
    _usStates.length,
    null,
  );
  static Color? _codeLabelColor;

  static TextPainter _codeLabel(int i, Color color) {
    if (_codeLabelColor != color) {
      _codeLabelColor = color;
      _codeLabels.fillRange(0, _codeLabels.length, null);
    }
    return _codeLabels[i] ??= TextPainter(
      text: TextSpan(
        text: _usStates[i].code,
        style: TextStyle(
          color: color,
          fontSize: 8.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.45;
    final innerR = outerR * 0.30;

    final x = scaleBand<String>(
      domain: [for (final s in _usStates) s.code],
      range: [0, math.pi * 2],
    )..align = 0;

    final y = scaleRadial(domain: [0, _maxStateTotal], range: [innerR, outerR]);

    final hovered = hoveredState.value;
    final bw = x.bandwidth;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Concentric circular tick rings.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 0.85;
    final ticks = y.ticks(5).where((t) => t > 0).toList(growable: false);
    for (final tick in ticks) {
      canvas.drawCircle(Offset.zero, y(tick), ringPaint);
    }

    // Stacked radial arcs, one wedge at a time (cached geometry); the
    // hovered wedge is opaque and 3 px longer.
    final arcGen = arc<StackPoint<_StateAgePop>>()
      ..padAngleConst(0.012)
      ..padRadiusConst(innerR);
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final wedges = _wedgePaths(
      series,
      outerR: outerR,
      innerRatio: 0.30,
      padAngle: 0.012,
    );

    for (var sIdx = 0; sIdx < series.length; sIdx++) {
      final baseColor = colors[sIdx];
      final points = series[sIdx].points;
      final group = wedges[sIdx];
      for (var i = 0; i < points.length; i++) {
        final wedge = group[i];
        if (wedge == null) continue;
        final isHovered = hovered == i;
        fillPaint.color = hovered != null && !isHovered
            ? baseColor.withValues(alpha: 0.38)
            : baseColor;
        if (isHovered) {
          final pt = points[i];
          final startAngle = x(pt.data.code)!;
          arcGen
            ..innerRadiusConst(y(pt.y0))
            ..outerRadiusConst(y(pt.y1) + 3.0)
            ..startAngleConst(startAngle)
            ..endAngleConst(startAngle + bw);
          canvas.drawPath(arcGen.toUiPath(pt), fillPaint);
        } else {
          canvas.drawPath(wedge, fillPaint);
        }
      }
    }

    // State labels arranged radially around the inner ring.
    if (showStateLabels && innerR > 36) {
      for (var i = 0; i < _usStates.length; i++) {
        final st = _usStates[i];
        final start = x(st.code);
        if (start == null) continue;
        final midAngle = start + bw / 2;
        final isLeftHalf = midAngle >= math.pi;
        final isHovered = hovered == i;

        canvas
          ..save()
          ..rotate(midAngle - math.pi / 2)
          ..translate(innerR - 4, 0);

        if (isLeftHalf) {
          canvas.rotate(math.pi);
        }

        final tp = isHovered
            ? (TextPainter(
                text: TextSpan(
                  text: st.code,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                textDirection: TextDirection.ltr,
              )..layout())
            : _codeLabel(i, colorScheme.onSurface.withValues(alpha: 0.78));

        final dx = isLeftHalf ? 2.0 : -tp.width - 2.0;
        tp.paint(canvas, Offset(dx, -tp.height / 2));
        canvas.restore();
      }
    }

    // Circular ring tick labels along 12 o'clock with halo.
    for (final tick in ticks) {
      final r = y(tick);
      final tp = TextPainter(
        text: TextSpan(
          text: _tickFmt(tick),
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.8),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(-tp.width / 2, -r - tp.height / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(pos.dx - 3, pos.dy - 1, tp.width + 6, tp.height + 2),
          const Radius.circular(3),
        ),
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.85),
      );
      tp.paint(canvas, pos);
    }

    // Center title.
    if (innerR > 48) {
      final centerTitle = hovered == null
          ? 'U.S. States'
          : _usStates[hovered].code;
      final centerSub = hovered == null
          ? 'Population'
          : _tickFmt(_usStates[hovered].total);
      final titleTp = TextPainter(
        text: TextSpan(
          text: centerTitle,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final subTp = TextPainter(
        text: TextSpan(
          text: centerSub,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      titleTp.paint(canvas, Offset(-titleTp.width / 2, -13));
      subTp.paint(canvas, Offset(-subTp.width / 2, 3));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RadialStackedBarPainter oldDelegate) =>
      series != oldDelegate.series ||
      showStateLabels != oldDelegate.showStateLabels ||
      colorScheme != oldDelegate.colorScheme;
}
