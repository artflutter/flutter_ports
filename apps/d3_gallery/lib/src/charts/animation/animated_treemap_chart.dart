// Original code, not ported from D3: Animated Treemap (@d3/animated-treemap).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const int _startYear = 1790;
const int _decadeCount = 22; // 1790..2000 in 10-year steps.

enum _CensusRegion(final String label, final int colorIndex) {
  northeast('Northeast', 0),
  midwest('Midwest', 1),
  south('South', 2),
  west('West', 3),
}

final class const _StateCensus(
  final String code,
  final String name,
  final _CensusRegion region,
  final List<int> popThousands,
);

/// Historical US Census state populations (thousands, 1790–2000) across the
/// four Census regions.
const List<_StateCensus> _states = [
  // Northeast
  _StateCensus('NY', 'New York', _CensusRegion.northeast, [
    340,
    589,
    959,
    1373,
    1919,
    2429,
    3097,
    3881,
    4383,
    5083,
    6003,
    7269,
    9114,
    10385,
    12588,
    13479,
    14830,
    16782,
    18237,
    17558,
    17990,
    18976,
  ]),
  _StateCensus('PA', 'Pennsylvania', _CensusRegion.northeast, [
    434,
    602,
    810,
    1049,
    1348,
    1724,
    2312,
    2906,
    3522,
    4283,
    5258,
    6302,
    7665,
    8720,
    9631,
    9900,
    10498,
    11319,
    11794,
    11864,
    11882,
    12281,
  ]),
  _StateCensus('NJ', 'New Jersey', _CensusRegion.northeast, [
    184,
    211,
    246,
    278,
    321,
    373,
    490,
    672,
    906,
    1131,
    1445,
    1884,
    2537,
    3156,
    4041,
    4160,
    4835,
    6067,
    7168,
    7365,
    7730,
    8414,
  ]),
  _StateCensus('MA', 'Massachusetts', _CensusRegion.northeast, [
    379,
    423,
    472,
    523,
    610,
    738,
    995,
    1231,
    1457,
    1783,
    2239,
    2805,
    3366,
    3852,
    4250,
    4317,
    4691,
    5149,
    5689,
    5737,
    6016,
    6349,
  ]),
  _StateCensus('CT', 'Connecticut', _CensusRegion.northeast, [
    238,
    251,
    262,
    275,
    298,
    310,
    371,
    460,
    537,
    623,
    746,
    908,
    1115,
    1381,
    1607,
    1709,
    2007,
    2535,
    3032,
    3108,
    3287,
    3406,
  ]),
  _StateCensus('ME', 'Maine', _CensusRegion.northeast, [
    97,
    152,
    229,
    298,
    399,
    502,
    583,
    628,
    627,
    649,
    661,
    694,
    742,
    768,
    797,
    847,
    914,
    969,
    992,
    1125,
    1228,
    1275,
  ]),
  _StateCensus('NH', 'New Hampshire', _CensusRegion.northeast, [
    142,
    184,
    214,
    244,
    269,
    285,
    318,
    326,
    318,
    347,
    377,
    412,
    431,
    443,
    465,
    492,
    533,
    607,
    738,
    921,
    1109,
    1236,
  ]),
  _StateCensus('RI', 'Rhode Island', _CensusRegion.northeast, [
    69,
    69,
    77,
    83,
    97,
    109,
    148,
    175,
    217,
    277,
    346,
    429,
    543,
    604,
    687,
    713,
    792,
    859,
    947,
    947,
    1003,
    1048,
  ]),
  // Midwest
  _StateCensus('IL', 'Illinois', _CensusRegion.midwest, [
    0,
    0,
    12,
    55,
    157,
    476,
    851,
    1712,
    2540,
    3078,
    3826,
    4822,
    5639,
    6485,
    7631,
    7897,
    8712,
    10081,
    11114,
    11427,
    11431,
    12419,
  ]),
  _StateCensus('OH', 'Ohio', _CensusRegion.midwest, [
    0,
    45,
    231,
    581,
    938,
    1519,
    1980,
    2340,
    2665,
    3198,
    3672,
    4158,
    4767,
    5759,
    6647,
    6908,
    7947,
    9706,
    10652,
    10798,
    10847,
    11353,
  ]),
  _StateCensus('MI', 'Michigan', _CensusRegion.midwest, [
    0,
    0,
    5,
    9,
    32,
    212,
    398,
    749,
    1184,
    1637,
    2094,
    2421,
    2810,
    3668,
    4842,
    5256,
    6372,
    7823,
    8875,
    9262,
    9295,
    9938,
  ]),
  _StateCensus('IN', 'Indiana', _CensusRegion.midwest, [
    0,
    6,
    25,
    147,
    343,
    686,
    988,
    1350,
    1681,
    1978,
    2192,
    2516,
    2701,
    2930,
    3239,
    3428,
    3934,
    4662,
    5194,
    5490,
    5544,
    6080,
  ]),
  _StateCensus('MO', 'Missouri', _CensusRegion.midwest, [
    0,
    0,
    20,
    67,
    140,
    384,
    682,
    1182,
    1721,
    2168,
    2679,
    3107,
    3293,
    3404,
    3629,
    3785,
    3955,
    4320,
    4677,
    4917,
    5117,
    5595,
  ]),
  _StateCensus('WI', 'Wisconsin', _CensusRegion.midwest, [
    0,
    0,
    0,
    0,
    0,
    31,
    305,
    776,
    1055,
    1315,
    1693,
    2069,
    2334,
    2632,
    2939,
    3138,
    3435,
    3952,
    4418,
    4706,
    4892,
    5364,
  ]),
  _StateCensus('MN', 'Minnesota', _CensusRegion.midwest, [
    0,
    0,
    0,
    0,
    0,
    0,
    6,
    172,
    440,
    781,
    1310,
    1751,
    2076,
    2387,
    2564,
    2792,
    2982,
    3414,
    3805,
    4076,
    4375,
    4919,
  ]),
  _StateCensus('IA', 'Iowa', _CensusRegion.midwest, [
    0,
    0,
    0,
    0,
    0,
    43,
    192,
    675,
    1194,
    1625,
    1912,
    2232,
    2225,
    2404,
    2471,
    2538,
    2621,
    2758,
    2824,
    2914,
    2777,
    2926,
  ]),
  _StateCensus('KS', 'Kansas', _CensusRegion.midwest, [
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    107,
    364,
    996,
    1428,
    1470,
    1691,
    1769,
    1881,
    1801,
    1905,
    2179,
    2247,
    2364,
    2478,
    2688,
  ]),
  // South
  _StateCensus('TX', 'Texas', _CensusRegion.south, [
    0,
    0,
    0,
    0,
    0,
    0,
    213,
    604,
    819,
    1592,
    2236,
    3049,
    3897,
    4663,
    5825,
    6415,
    7711,
    9580,
    11197,
    14229,
    16987,
    20852,
  ]),
  _StateCensus('FL', 'Florida', _CensusRegion.south, [
    0,
    0,
    0,
    0,
    35,
    54,
    87,
    140,
    188,
    269,
    391,
    529,
    753,
    968,
    1468,
    1897,
    2771,
    4952,
    6789,
    9746,
    12938,
    15982,
  ]),
  _StateCensus('GA', 'Georgia', _CensusRegion.south, [
    83,
    163,
    252,
    341,
    517,
    691,
    906,
    1057,
    1184,
    1542,
    1837,
    2216,
    2609,
    2896,
    2909,
    3124,
    3445,
    3943,
    4590,
    5463,
    6478,
    8186,
  ]),
  _StateCensus('NC', 'North Carolina', _CensusRegion.south, [
    394,
    478,
    556,
    639,
    738,
    753,
    869,
    993,
    1071,
    1400,
    1618,
    1894,
    2206,
    2559,
    3170,
    3572,
    4062,
    4556,
    5082,
    5882,
    6629,
    8049,
  ]),
  _StateCensus('VA', 'Virginia', _CensusRegion.south, [
    692,
    808,
    878,
    938,
    1044,
    1025,
    1119,
    1220,
    1225,
    1513,
    1656,
    1854,
    2062,
    2309,
    2422,
    2678,
    3319,
    3967,
    4648,
    5347,
    6187,
    7079,
  ]),
  _StateCensus('TN', 'Tennessee', _CensusRegion.south, [
    36,
    106,
    262,
    423,
    682,
    829,
    1003,
    1110,
    1259,
    1542,
    1768,
    2021,
    2185,
    2338,
    2617,
    2916,
    3292,
    3567,
    3924,
    4591,
    4877,
    5689,
  ]),
  _StateCensus('MD', 'Maryland', _CensusRegion.south, [
    320,
    342,
    381,
    407,
    447,
    470,
    583,
    687,
    781,
    935,
    1042,
    1188,
    1295,
    1450,
    1632,
    1821,
    2343,
    3101,
    3922,
    4217,
    4781,
    5296,
  ]),
  _StateCensus('LA', 'Louisiana', _CensusRegion.south, [
    0,
    0,
    77,
    153,
    216,
    352,
    518,
    708,
    727,
    940,
    1119,
    1382,
    1656,
    1799,
    2102,
    2364,
    2684,
    3257,
    3641,
    4206,
    4220,
    4469,
  ]),
  _StateCensus('AL', 'Alabama', _CensusRegion.south, [
    0,
    1,
    9,
    128,
    310,
    591,
    772,
    964,
    997,
    1263,
    1513,
    1829,
    2138,
    2348,
    2646,
    2833,
    3062,
    3267,
    3444,
    3894,
    4041,
    4447,
  ]),
  _StateCensus('KY', 'Kentucky', _CensusRegion.south, [
    74,
    221,
    407,
    564,
    688,
    780,
    982,
    1156,
    1321,
    1649,
    1859,
    2147,
    2290,
    2417,
    2615,
    2846,
    2945,
    3038,
    3219,
    3661,
    3685,
    4042,
  ]),
  _StateCensus('SC', 'South Carolina', _CensusRegion.south, [
    249,
    346,
    415,
    503,
    581,
    594,
    669,
    704,
    706,
    996,
    1151,
    1340,
    1515,
    1684,
    1739,
    1900,
    2117,
    2383,
    2591,
    3122,
    3487,
    4012,
  ]),
  // West
  _StateCensus('CA', 'California', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    93,
    380,
    560,
    865,
    1213,
    1485,
    2378,
    3427,
    5677,
    6907,
    10586,
    15717,
    19953,
    23668,
    29760,
    33872,
  ]),
  _StateCensus('WA', 'Washington', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    1,
    12,
    24,
    75,
    357,
    518,
    1142,
    1357,
    1563,
    1736,
    2379,
    2853,
    3409,
    4132,
    4867,
    5894,
  ]),
  _StateCensus('AZ', 'Arizona', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    10,
    40,
    88,
    123,
    204,
    334,
    436,
    499,
    750,
    1302,
    1771,
    2718,
    3665,
    5131,
  ]),
  _StateCensus('CO', 'Colorado', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    34,
    40,
    194,
    413,
    540,
    799,
    940,
    1036,
    1123,
    1325,
    1754,
    2207,
    2890,
    3294,
    4301,
  ]),
  _StateCensus('OR', 'Oregon', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    12,
    52,
    91,
    175,
    318,
    414,
    673,
    783,
    954,
    1090,
    1521,
    1769,
    2091,
    2633,
    2842,
    3421,
  ]),
  _StateCensus('UT', 'Utah', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    11,
    40,
    87,
    144,
    211,
    277,
    373,
    449,
    508,
    550,
    689,
    891,
    1059,
    1461,
    1723,
    2233,
  ]),
  _StateCensus('NV', 'Nevada', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    7,
    42,
    62,
    47,
    42,
    82,
    77,
    91,
    110,
    160,
    285,
    489,
    800,
    1202,
    1998,
  ]),
  _StateCensus('NM', 'New Mexico', _CensusRegion.west, [
    0,
    0,
    0,
    0,
    0,
    0,
    62,
    94,
    92,
    120,
    160,
    195,
    327,
    360,
    423,
    532,
    681,
    951,
    1016,
    1303,
    1515,
    1819,
  ]),
];

final class const _CensusNode(
  final String name, {
  final _StateCensus? state,
  final _CensusRegion? region,
  final List<_CensusNode> children = const [],
});

final _CensusNode _rootData = _CensusNode(
  'US',
  children: [
    for (final region in _CensusRegion.values)
      _CensusNode(
        region.label,
        region: region,
        children: [
          for (final st in _states)
            if (st.region == region)
              _CensusNode(st.name, state: st, region: region),
        ],
      ),
  ],
);

final class const _CellRect(
  final _StateCensus state,
  final double x0,
  final double y0,
  final double x1,
  final double y1,
  final double pop,
);

/// Computes all 22 decade treemap snapshots using `treemapResquarify` so tile
/// row partitions remain stable across decades.
List<List<_CellRect>> _computeDecadeLayouts(Size size) {
  final layout = treemap<_CensusNode>(
    tile: treemapResquarify.call<_CensusNode>,
    size: (size.width, size.height),
    paddingInnerConst: 1.5,
    paddingOuterConst: 2,
  );

  // Establish stable row partitions on total historical population, then
  // resquarify each decade in place so tiles glide smoothly without flipping.
  final hRoot =
      hierarchy<_CensusNode>(
          _rootData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) {
          final st = d.state;
          if (st == null) return 0;
          var total = 0.0;
          for (final p in st.popThousands) {
            total += p;
          }
          return total;
        })
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));

  final rectRoot = layout(hRoot);
  final decades = <List<_CellRect>>[];

  for (var di = 0; di < _decadeCount; di++) {
    rectRoot.sum((d) => d.state?.popThousands[di].toDouble() ?? 0);
    layout(rectRoot);
    final leaves = rectRoot.leaves();
    decades.add([
      for (final leaf in leaves)
        if (leaf.data.state case final st?)
          _CellRect(st, leaf.x0, leaf.y0, leaf.x1, leaf.y1, leaf.value ?? 0),
    ]);
  }
  return decades;
}

/// The 22 decade layouts for each size, computed once per size and shared by
/// the page and the thumbnail (inputs other than the size are fixed).
final Map<Size, List<List<_CellRect>>> _decadeLayoutCache =
    <Size, List<List<_CellRect>>>{};

List<List<_CellRect>> _decadeLayoutsFor(Size size) {
  final cached = _decadeLayoutCache[size];
  if (cached != null) return cached;
  if (_decadeLayoutCache.length > 6) _decadeLayoutCache.clear();
  return _decadeLayoutCache[size] = _computeDecadeLayouts(size);
}

List<_CellRect> _interpolateDecades(
  List<List<_CellRect>> layouts,
  double progress,
) {
  final clamped = progress.clamp(0.0, (_decadeCount - 1).toDouble());
  final idx0 = clamped.floor().clamp(0, _decadeCount - 2);
  final idx1 = idx0 + 1;
  final frac = easeCubicInOut(clamped - idx0);
  final a = layouts[idx0];
  final b = layouts[idx1];

  return [
    for (var i = 0; i < a.length; i++)
      _CellRect(
        a[i].state,
        interpolateNumber(a[i].x0, b[i].x0)(frac),
        interpolateNumber(a[i].y0, b[i].y0)(frac),
        interpolateNumber(a[i].x1, b[i].x1)(frac),
        interpolateNumber(a[i].y1, b[i].y1)(frac),
        interpolateNumber(a[i].pop, b[i].pop)(frac),
      ),
  ];
}

Color _contrastText(Color bg) =>
    bg.computeLuminance() > 0.45 ? const Color(0xFF14171F) : Colors.white;

/// Static miniature thumbnail for the Animated Treemap gallery card.
class const AnimatedTreemapThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [AnimatedTreemapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _AnimatedTreemapThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _AnimatedTreemapThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    final inner = Size(
      math.max(24, size.width - pad * 2),
      math.max(24, size.height - pad * 2),
    );
    final cells = _decadeLayoutsFor(inner).last;

    canvas
      ..save()
      ..translate(pad, pad);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = colorScheme.surface.withValues(alpha: 0.75);

    for (final c in cells) {
      final w = c.x1 - c.x0;
      final h = c.y1 - c.y0;
      if (w <= 1 || h <= 1) continue;
      fillPaint.color = _palette[c.state.region.colorIndex % _palette.length]
          .withValues(alpha: 0.88);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(c.x0, c.y0, w, h),
        const Radius.circular(2),
      );
      canvas
        ..drawRRect(rrect, fillPaint)
        ..drawRRect(rrect, strokePaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AnimatedTreemapThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Animated Treemap visualization (`@d3/animated-treemap`).
class const AnimatedTreemapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [AnimatedTreemapPage].
  this;

  @override
  State<AnimatedTreemapPage> createState() => _AnimatedTreemapPageState();
}

class _AnimatedTreemapPageState()
    extends State<AnimatedTreemapPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..addListener(_onTick);

  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final ValueNotifier<String?> _hoveredCode = ValueNotifier<String?>(null);
  bool _playing = false;

  Size _cachedSize = Size.zero;
  List<List<_CellRect>> _cachedLayouts = const [];

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _popFmt = d3fmt.format(',.0f');

  void _onTick() {
    _progress.value = _controller.value * (_decadeCount - 1);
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

  List<List<_CellRect>> _layoutsFor(Size size) {
    if (_cachedSize != size || _cachedLayouts.isEmpty) {
      _cachedSize = size;
      _cachedLayouts = _decadeLayoutsFor(size);
    }
    return _cachedLayouts;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _progress.dispose();
    _hoveredCode.dispose();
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
            valueListenable: _progress,
            builder: (context, value, _) {
              final year = _startYear + (value * 10).round();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Decade',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: Slider(
                      value: value,
                      max: (_decadeCount - 1).toDouble(),
                      onChanged: (v) {
                        _controller.stop();
                        if (_playing) setState(() => _playing = false);
                        _controller.value = v / (_decadeCount - 1);
                        _progress.value = v;
                      },
                    ),
                  ),
                  Text(
                    '$year',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
            },
          ),
          for (final region in _CensusRegion.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _palette[region.colorIndex % _palette.length],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  region.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge([_progress, _hoveredCode]),
        builder: (context, _) {
          final progress = _progress.value;
          final year = _startYear + (progress * 10).round();
          final hovered = _hoveredCode.value;
          final layouts = _cachedLayouts;
          if (layouts.isEmpty) {
            return Text(
              'Census year $year · Hover any state tile for population share.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          final cells = _interpolateDecades(layouts, progress);
          var totalPop = 0.0;
          _CellRect? found;
          for (final c in cells) {
            totalPop += c.pop;
            if (c.state.code == hovered) found = c;
          }
          if (found == null) {
            return Text(
              'Year $year · Total (36 states): '
              '${_popFmt(totalPop * 1000)} · '
              'Hover a state tile to inspect.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          final share = totalPop > 0 ? found.pop / totalPop * 100 : 0.0;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${found.state.name} (${found.state.code})',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                found.state.region.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '$year: ${_popFmt(found.pop * 1000)} '
                '(${share.toStringAsFixed(1)}%)',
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
          const pad = 12.0;
          final inner = Size(
            math.max(60, size.width - pad * 2),
            math.max(60, size.height - pad * 2),
          );
          final layouts = _layoutsFor(inner);

          void hitTest(Offset local) {
            final lx = local.dx - pad;
            final ly = local.dy - pad;
            final cells = _interpolateDecades(layouts, _progress.value);
            for (final c in cells) {
              if (c.pop <= 0) continue;
              if (lx >= c.x0 && lx <= c.x1 && ly >= c.y0 && ly <= c.y1) {
                _hoveredCode.value = c.state.code;
                return;
              }
            }
            _hoveredCode.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredCode.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _AnimatedTreemapPainter(
                  layouts: layouts,
                  padding: pad,
                  progress: _progress,
                  hoveredCode: _hoveredCode,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, treemap, '
          'treemapResquarify), flutter_d3_ease_port (easeCubicInOut), '
          'flutter_d3_interpolate_port (interpolateNumber), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _AnimatedTreemapPainter({
  required final List<List<_CellRect>> layouts,
  required final double padding,
  required final ValueNotifier<double> progress,
  required final ValueNotifier<String?> hoveredCode,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([progress, hoveredCode]));

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _shortFmt = d3fmt.format('.2s');

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final hovered = hoveredCode.value;
    final cells = _interpolateDecades(layouts, p);

    canvas
      ..save()
      ..translate(padding, padding);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colorScheme.surface.withValues(alpha: 0.85);
    final hoverPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = colorScheme.onSurface;

    for (final c in cells) {
      final w = c.x1 - c.x0;
      final h = c.y1 - c.y0;
      if (w < 1.2 || h < 1.2 || c.pop <= 0.1) continue;

      final base = _palette[c.state.region.colorIndex % _palette.length];
      final isHovered = hovered == c.state.code;
      final dimmed = hovered != null && !isHovered;

      fillPaint.color = dimmed
          ? base.withValues(alpha: 0.42)
          : base.withValues(alpha: 0.88);

      final rect = Rect.fromLTWH(c.x0, c.y0, w, h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      canvas
        ..drawRRect(rrect, fillPaint)
        ..drawRRect(rrect, borderPaint);

      if (isHovered) {
        canvas.drawRRect(rrect, hoverPaint);
      }

      final fg = _contrastText(base);
      if (w > 26 && h > 16) {
        final label = w > 72 ? c.state.name : c.state.code;
        TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: fg.withValues(alpha: dimmed ? 0.6 : 0.95),
                fontSize: w > 72 ? 11.5 : 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: w - 8)
          ..paint(canvas, Offset(c.x0 + 5, c.y0 + 4));

        if (w > 44 && h > 32) {
          TextPainter(
              text: TextSpan(
                text: _shortFmt(c.pop * 1000),
                style: TextStyle(
                  color: fg.withValues(alpha: dimmed ? 0.45 : 0.78),
                  fontSize: 9.5,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
              maxLines: 1,
            )
            ..layout(maxWidth: w - 8)
            ..paint(canvas, Offset(c.x0 + 5, c.y0 + 18));
        }
      }
    }

    canvas.restore();

    // Subtle decade watermark in bottom-right corner.
    final year = _startYear + (p * 10).round();
    final yearTp = TextPainter(
      text: TextSpan(
        text: '$year',
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.14),
          fontSize: 54,
          fontWeight: FontWeight.w900,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    yearTp.paint(
      canvas,
      Offset(size.width - yearTp.width - 20, size.height - yearTp.height - 14),
    );
  }

  @override
  bool shouldRepaint(covariant _AnimatedTreemapPainter oldDelegate) =>
      layouts != oldDelegate.layouts || colorScheme != oldDelegate.colorScheme;
}
