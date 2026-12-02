// Original code, not ported from D3: World choropleth (@d3/world-choropleth/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as d3c;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _CountrySeed({
  required final String name,
  required final double hale,
  required final double gdpPerCapita,
  required final double forestCover,
  required final List<List<d3g.GeoPosition>> rings,
});

/// 44 stylized world countries (clockwise spherical winding for `d3-geo`)
/// with WHO healthy life expectancy (years), World Bank GDP per capita ($k),
/// and forest cover (% of land area).
const List<_CountrySeed> _countrySeeds = <_CountrySeed>[
  _CountrySeed(
    name: 'Canada',
    hale: 71.3,
    gdpPerCapita: 54.9,
    forestCover: 38.7,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-141, 69),
        (-120, 70),
        (-95, 68),
        (-80, 65),
        (-62, 60),
        (-55, 52),
        (-60, 46),
        (-67, 45),
        (-75, 45),
        (-83, 46),
        (-95, 49),
        (-123, 49),
        (-131, 54),
        (-141, 60),
        (-141, 69),
      ],
    ],
  ),
  _CountrySeed(
    name: 'United States',
    hale: 66.1,
    gdpPerCapita: 81.6,
    forestCover: 33.9,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124, 49),
        (-95, 49),
        (-83, 46),
        (-75, 45),
        (-67, 45),
        (-70, 41),
        (-75, 36),
        (-81, 25),
        (-84, 30),
        (-97, 26),
        (-104, 29),
        (-117, 32),
        (-124, 42),
        (-124, 49),
      ],
      <d3g.GeoPosition>[
        (-166, 60),
        (-162, 70),
        (-141, 69),
        (-141, 60),
        (-152, 58),
        (-166, 60),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Mexico',
    hale: 65.8,
    gdpPerCapita: 13.8,
    forestCover: 33.8,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-117, 32),
        (-104, 29),
        (-97, 26),
        (-96, 19),
        (-87, 21),
        (-88, 18),
        (-92, 15),
        (-105, 19),
        (-110, 24),
        (-117, 32),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Central America',
    hale: 66.4,
    gdpPerCapita: 9.2,
    forestCover: 46.5,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-92, 15),
        (-88, 18),
        (-83, 15),
        (-82, 9),
        (-77, 8),
        (-80, 7),
        (-85, 10),
        (-92, 15),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Greenland',
    hale: 63.4,
    gdpPerCapita: 57.1,
    forestCover: 0.2,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-44, 60),
        (-55, 68),
        (-68, 77),
        (-52, 82),
        (-22, 81),
        (-20, 72),
        (-36, 64),
        (-44, 60),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Colombia',
    hale: 69,
    gdpPerCapita: 7,
    forestCover: 53.3,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-78, 9),
        (-72, 12),
        (-69, 7),
        (-67, 2),
        (-70, -4),
        (-76, 0),
        (-79, 2),
        (-78, 9),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Venezuela',
    hale: 64.4,
    gdpPerCapita: 3.7,
    forestCover: 52.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-72, 12),
        (-61, 10),
        (-60, 5),
        (-65, 1),
        (-67, 2),
        (-69, 7),
        (-72, 12),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Peru',
    hale: 69.5,
    gdpPerCapita: 7.8,
    forestCover: 56.5,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-81, -4),
        (-76, 0),
        (-70, -4),
        (-69, -14),
        (-70, -18),
        (-77, -12),
        (-81, -4),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Brazil',
    hale: 65.4,
    gdpPerCapita: 10.4,
    forestCover: 59.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-67, 2),
        (-60, 5),
        (-50, 2),
        (-35, -6),
        (-39, -15),
        (-42, -23),
        (-53, -33),
        (-58, -28),
        (-58, -19),
        (-65, -11),
        (-70, -4),
        (-67, 2),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Bolivia',
    hale: 63.3,
    gdpPerCapita: 3.7,
    forestCover: 46.9,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-69, -11),
        (-65, -11),
        (-58, -19),
        (-62, -22),
        (-68, -22),
        (-69, -14),
        (-69, -11),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Chile',
    hale: 70,
    gdpPerCapita: 17.1,
    forestCover: 24.5,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-70, -18),
        (-68, -22),
        (-70, -35),
        (-72, -52),
        (-75, -48),
        (-73, -35),
        (-71, -24),
        (-70, -18),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Argentina',
    hale: 67.1,
    gdpPerCapita: 13.7,
    forestCover: 10.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-68, -22),
        (-62, -22),
        (-58, -28),
        (-53, -33),
        (-58, -38),
        (-65, -43),
        (-68, -55),
        (-72, -52),
        (-70, -35),
        (-68, -22),
      ],
    ],
  ),
  _CountrySeed(
    name: 'United Kingdom',
    hale: 70.1,
    gdpPerCapita: 49.4,
    forestCover: 13.2,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-6, 50),
        (-5, 58),
        (-1, 58),
        (2, 52),
        (-2, 50),
        (-6, 50),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Spain',
    hale: 72.1,
    gdpPerCapita: 33.5,
    forestCover: 37.2,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-9, 43),
        (-2, 43),
        (3, 42),
        (0, 38),
        (-6, 36),
        (-9, 38),
        (-9, 43),
      ],
    ],
  ),
  _CountrySeed(
    name: 'France',
    hale: 72.1,
    gdpPerCapita: 44.7,
    forestCover: 31.5,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-4, 48),
        (2, 51),
        (8, 49),
        (7, 44),
        (3, 42),
        (-2, 43),
        (-4, 48),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Germany',
    hale: 70.9,
    gdpPerCapita: 52.8,
    forestCover: 32.7,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(6, 54), (14, 54), (15, 48), (8, 47), (6, 50), (6, 54)],
    ],
  ),
  _CountrySeed(
    name: 'Italy',
    hale: 71.9,
    gdpPerCapita: 38.4,
    forestCover: 32.5,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (7, 46),
        (14, 46),
        (18, 40),
        (15, 38),
        (12, 42),
        (7, 44),
        (7, 46),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Poland',
    hale: 68.7,
    gdpPerCapita: 22.1,
    forestCover: 30.9,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(14, 54), (24, 54), (24, 49), (15, 49), (14, 54)],
    ],
  ),
  _CountrySeed(
    name: 'Ukraine',
    hale: 64.3,
    gdpPerCapita: 5.2,
    forestCover: 16.7,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (24, 52),
        (38, 52),
        (40, 47),
        (34, 45),
        (29, 46),
        (24, 48),
        (24, 52),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Norway',
    hale: 71.4,
    gdpPerCapita: 87.9,
    forestCover: 33.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (5, 61),
        (15, 69),
        (29, 71),
        (22, 68),
        (13, 62),
        (10, 58),
        (5, 61),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Sweden',
    hale: 71.9,
    gdpPerCapita: 56.3,
    forestCover: 68.7,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (11, 58),
        (14, 64),
        (21, 69),
        (24, 66),
        (19, 60),
        (14, 56),
        (11, 58),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Finland',
    hale: 71,
    gdpPerCapita: 53.7,
    forestCover: 73.7,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(21, 69), (29, 70), (30, 61), (22, 60), (21, 69)],
    ],
  ),
  _CountrySeed(
    name: 'Turkey',
    hale: 68.4,
    gdpPerCapita: 13.1,
    forestCover: 28.9,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (26, 41),
        (42, 41),
        (44, 37),
        (36, 36),
        (27, 37),
        (26, 41),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Morocco',
    hale: 63.7,
    gdpPerCapita: 3.7,
    forestCover: 12.9,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-13, 28),
        (-6, 36),
        (-2, 35),
        (-4, 30),
        (-11, 27),
        (-13, 28),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Algeria',
    hale: 66.4,
    gdpPerCapita: 5.3,
    forestCover: 0.8,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-4, 35),
        (9, 37),
        (11, 24),
        (5, 19),
        (-5, 25),
        (-4, 35),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Libya',
    hale: 65.2,
    gdpPerCapita: 7.3,
    forestCover: 0.1,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (10, 33),
        (25, 32),
        (25, 20),
        (15, 22),
        (10, 24),
        (10, 33),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Egypt',
    hale: 63,
    gdpPerCapita: 3.5,
    forestCover: 0.1,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(25, 32), (34, 31), (37, 22), (25, 22), (25, 32)],
    ],
  ),
  _CountrySeed(
    name: 'Mali',
    hale: 54.6,
    gdpPerCapita: 0.9,
    forestCover: 10.9,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-12, 15),
        (-5, 25),
        (4, 20),
        (3, 15),
        (-6, 11),
        (-12, 15),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Nigeria',
    hale: 54.4,
    gdpPerCapita: 1.6,
    forestCover: 23.7,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(3, 13), (14, 13), (13, 6), (8, 4), (3, 6), (3, 13)],
    ],
  ),
  _CountrySeed(
    name: 'Sudan',
    hale: 59.9,
    gdpPerCapita: 0.7,
    forestCover: 10.3,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (22, 22),
        (37, 22),
        (38, 13),
        (32, 9),
        (24, 10),
        (22, 22),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Ethiopia',
    hale: 59.9,
    gdpPerCapita: 1.3,
    forestCover: 15.1,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (34, 14),
        (43, 12),
        (48, 8),
        (42, 4),
        (35, 5),
        (34, 14),
      ],
    ],
  ),
  _CountrySeed(
    name: 'DR Congo',
    hale: 54.1,
    gdpPerCapita: 0.7,
    forestCover: 55.6,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (13, 4),
        (30, 5),
        (31, -8),
        (24, -12),
        (16, -7),
        (12, -5),
        (13, 4),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Kenya',
    hale: 57.7,
    gdpPerCapita: 2,
    forestCover: 6.3,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(34, 4), (41, 4), (41, -4), (34, -1), (34, 4)],
    ],
  ),
  _CountrySeed(
    name: 'Tanzania',
    hale: 58.5,
    gdpPerCapita: 1.2,
    forestCover: 51.6,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(31, -2), (40, -4), (40, -11), (30, -9), (31, -2)],
    ],
  ),
  _CountrySeed(
    name: 'Angola',
    hale: 54.8,
    gdpPerCapita: 2.3,
    forestCover: 53.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(12, -6), (24, -10), (23, -18), (12, -17), (12, -6)],
    ],
  ),
  _CountrySeed(
    name: 'South Africa',
    hale: 56.2,
    gdpPerCapita: 6.3,
    forestCover: 14.1,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (16, -23),
        (32, -22),
        (33, -27),
        (28, -33),
        (18, -34),
        (16, -28),
        (16, -23),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Madagascar',
    hale: 57.3,
    gdpPerCapita: 0.5,
    forestCover: 21.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (49, -12),
        (50, -17),
        (47, -25),
        (44, -25),
        (44, -17),
        (49, -12),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Saudi Arabia',
    hale: 64,
    gdpPerCapita: 32.1,
    forestCover: 0.5,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (35, 29),
        (48, 30),
        (56, 24),
        (52, 16),
        (43, 13),
        (35, 29),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Iran',
    hale: 66.3,
    gdpPerCapita: 4.5,
    forestCover: 6.6,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (44, 39),
        (60, 38),
        (62, 26),
        (52, 26),
        (48, 30),
        (44, 39),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Russia',
    hale: 64.2,
    gdpPerCapita: 13.8,
    forestCover: 49.8,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (30, 68),
        (55, 70),
        (95, 75),
        (140, 72),
        (176, 66),
        (166, 58),
        (142, 53),
        (134, 44),
        (118, 50),
        (86, 50),
        (60, 55),
        (40, 47),
        (32, 56),
        (30, 68),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Kazakhstan',
    hale: 65,
    gdpPerCapita: 13.1,
    forestCover: 1.3,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(48, 50), (86, 50), (82, 42), (55, 41), (48, 50)],
    ],
  ),
  _CountrySeed(
    name: 'India',
    hale: 60.3,
    gdpPerCapita: 2.5,
    forestCover: 24.3,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (69, 24),
        (76, 33),
        (88, 27),
        (96, 28),
        (91, 22),
        (86, 20),
        (80, 8),
        (74, 16),
        (69, 24),
      ],
    ],
  ),
  _CountrySeed(
    name: 'China',
    hale: 68.5,
    gdpPerCapita: 12.6,
    forestCover: 23.3,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (76, 40),
        (90, 48),
        (120, 50),
        (134, 44),
        (124, 39),
        (121, 31),
        (114, 22),
        (104, 22),
        (96, 28),
        (86, 28),
        (76, 35),
        (76, 40),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Japan',
    hale: 74.1,
    gdpPerCapita: 33.8,
    forestCover: 68.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (130, 31),
        (136, 36),
        (141, 44),
        (145, 43),
        (141, 36),
        (134, 33),
        (130, 31),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Southeast Asia',
    hale: 65.5,
    gdpPerCapita: 6.1,
    forestCover: 46.2,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (96, 24),
        (106, 22),
        (109, 13),
        (104, 9),
        (100, 12),
        (103, 2),
        (98, 9),
        (96, 24),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Indonesia',
    hale: 62.8,
    gdpPerCapita: 4.9,
    forestCover: 49.1,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (96, 5),
        (106, -4),
        (118, -8),
        (138, -5),
        (134, -2),
        (116, 2),
        (104, 1),
        (96, 5),
      ],
    ],
  ),
  _CountrySeed(
    name: 'Australia',
    hale: 70.9,
    gdpPerCapita: 64.7,
    forestCover: 17.4,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (114, -22),
        (122, -18),
        (131, -12),
        (142, -11),
        (153, -28),
        (150, -37),
        (138, -36),
        (129, -32),
        (115, -34),
        (114, -22),
      ],
    ],
  ),
  _CountrySeed(
    name: 'New Zealand',
    hale: 70.2,
    gdpPerCapita: 48.5,
    forestCover: 37.6,
    rings: <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (173, -35),
        (178, -38),
        (173, -44),
        (167, -46),
        (171, -40),
        (173, -35),
      ],
    ],
  ),
];

List<d3g.GeoPosition> _ensureClockwise(List<d3g.GeoPosition> ring) {
  final open = ring.length > 1 && ring.first == ring.last
      ? ring.sublist(0, ring.length - 1)
      : ring;
  var area = 0.0;
  for (var i = 0; i < open.length; ++i) {
    final a = open[i];
    final b = open[(i + 1) % open.length];
    area += a.$1 * b.$2 - b.$1 * a.$2;
  }
  final ordered = area > 0 ? open.reversed.toList() : open;
  return <d3g.GeoPosition>[...ordered, ordered.first];
}

final class _WorldCountry({
  required final String name,
  required final double hale,
  required final double gdpPerCapita,
  required final double forestCover,
  required final d3g.GeoMultiPolygon geometry,
});

final List<_WorldCountry> _countries = <_WorldCountry>[
  for (final s in _countrySeeds)
    _WorldCountry(
      name: s.name,
      hale: s.hale,
      gdpPerCapita: s.gdpPerCapita,
      forestCover: s.forestCover,
      geometry: d3g.GeoMultiPolygon(<List<List<d3g.GeoPosition>>>[
        for (final r in s.rings) <List<d3g.GeoPosition>>[_ensureClockwise(r)],
      ]),
    ),
];

const d3g.GeoSphere _sphere = d3g.GeoSphere();
final d3g.GeoMultiLineString _graticule10 = d3g.geoGraticule10();
const d3g.GeoPolygon _mercatorBox = d3g.GeoPolygon(<List<d3g.GeoPosition>>[
  <d3g.GeoPosition>[
    (-179, 80),
    (0, 80),
    (179, 80),
    (179, -62),
    (0, -62),
    (-179, -62),
    (-179, 80),
  ],
]);

enum _WorldProjMode(final String label) {
  equalEarth('Equal Earth'),
  naturalEarth1('Natural Earth'),
  mercator('Mercator'),
}

enum _WorldMetric(
  final String label,
  final String legendTitle,
  final double minDomain,
  final double maxDomain,
) {
  hale('Healthy Life Expectancy', 'Healthy life expectancy (years)', 52, 75),
  gdpPerCapita('GDP per Capita', r'GDP per capita ($k USD)', 0, 85),
  forestCover('Forest Cover', 'Forest area (% of land)', 0, 75),
}

extension on _WorldMetric {
  double valueOf(_WorldCountry c) => switch (this) {
    _WorldMetric.hale => c.hale,
    _WorldMetric.gdpPerCapita => c.gdpPerCapita,
    _WorldMetric.forestCover => c.forestCover,
  };

  String format(double v) => switch (this) {
    _WorldMetric.hale => '${v.toStringAsFixed(1)} yrs',
    _WorldMetric.gdpPerCapita => '\$${v.toStringAsFixed(1)}k',
    _WorldMetric.forestCover => '${v.toStringAsFixed(1)}%',
  };

  Color Function(double t) get interpolator => switch (this) {
    _WorldMetric.hale => d3c.interpolateYlGnBu.toUiColorInterpolator(),
    _WorldMetric.gdpPerCapita => d3c.interpolateYlGnBu.toUiColorInterpolator(),
    _WorldMetric.forestCover => d3c.interpolateGreens.toUiColorInterpolator(),
  };
}

final class _ProjectedCountry({
  required final _WorldCountry country,
  required final Path path,
});

final class _WorldChoroplethLayout({
  required final List<_ProjectedCountry> countries,
  required final Path spherePath,
  required final Path? graticulePath,
  required final Rect clipRect,
  required final Size size,
});

_WorldChoroplethLayout _buildWorldLayout(
  Size size,
  _WorldProjMode mode, {
  required bool compact,
}) {
  final padH = compact ? 6.0 : 18.0;
  final padTop = compact ? 6.0 : 48.0;
  final padBottom = compact ? 6.0 : 16.0;
  final w = math.max<double>(20, size.width - padH * 2);
  final h = math.max<double>(20, size.height - padTop - padBottom);
  final clipRect = Rect.fromLTWH(padH, padTop, w, h);

  final d3g.GeoProjection proj;
  switch (mode) {
    case _WorldProjMode.equalEarth:
      proj = d3g.geoEqualEarth()
        ..fitExtent(((padH, padTop), (padH + w, padTop + h)), _sphere);
    case _WorldProjMode.naturalEarth1:
      proj = d3g.geoNaturalEarth1()
        ..fitExtent(((padH, padTop), (padH + w, padTop + h)), _sphere);
    case _WorldProjMode.mercator:
      proj = d3g.geoMercator()
        ..fitExtent(((padH, padTop), (padH + w, padTop + h)), _mercatorBox)
        ..clipExtent = ((padH, padTop), (padH + w, padTop + h));
  }

  final geoPath = d3g.geoPath(proj);
  final spherePath = mode == _WorldProjMode.mercator
      ? (Path()..addRect(clipRect))
      : geoPath.toUiPath(_sphere);

  return _WorldChoroplethLayout(
    countries: <_ProjectedCountry>[
      for (final c in _countries)
        _ProjectedCountry(country: c, path: geoPath.toUiPath(c.geometry)),
    ],
    spherePath: spherePath,
    // The thumbnail drops the faint sub-pixel graticule.
    graticulePath: compact ? null : geoPath.toUiPath(_graticule10),
    clipRect: clipRect,
    size: size,
  );
}

Size? _compactLayoutSize;
_WorldChoroplethLayout? _compactLayout;

/// The thumbnail layout, computed once for each size.
_WorldChoroplethLayout _compactLayoutFor(Size size) {
  final cached = _compactLayout;
  if (cached != null && _compactLayoutSize == size) return cached;
  _compactLayoutSize = size;
  return _compactLayout = _buildWorldLayout(
    size,
    _WorldProjMode.equalEarth,
    compact: true,
  );
}

/// Live miniature thumbnail for the World choropleth gallery card.
class const WorldChoroplethThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WorldChoroplethThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = _compactLayoutFor(size);
        return CustomPaint(
          size: size,
          painter: _WorldChoroplethPainter(
            layout: layout,
            metric: _WorldMetric.hale,
            hoveredName: null,
            colorScheme: scheme,
            compact: true,
            devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          ),
        );
      },
    );
  }
}

/// Interactive world country choropleth (`@d3/world-choropleth/2`).
class const WorldChoroplethPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WorldChoroplethPage].
  this;

  @override
  State<WorldChoroplethPage> createState() => _WorldChoroplethPageState();
}

class _WorldChoroplethPageState() extends State<WorldChoroplethPage> {
  _WorldProjMode _projMode = _WorldProjMode.equalEarth;
  _WorldMetric _metric = _WorldMetric.hale;
  String? _hoveredName;
  Size _cachedSize = Size.zero;
  _WorldProjMode? _cachedProj;
  _WorldChoroplethLayout? _cachedLayout;

  _WorldChoroplethLayout _layoutFor(Size size) {
    if (_cachedLayout != null &&
        _cachedSize == size &&
        _cachedProj == _projMode) {
      return _cachedLayout!;
    }
    _cachedSize = size;
    _cachedProj = _projMode;
    _cachedLayout = _buildWorldLayout(size, _projMode, compact: false);
    return _cachedLayout!;
  }

  _WorldCountry? _hitTest(Offset pt, _WorldChoroplethLayout layout) {
    for (var i = layout.countries.length - 1; i >= 0; --i) {
      if (layout.countries[i].path.contains(pt)) {
        return layout.countries[i].country;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hovered = _hoveredName == null
        ? null
        : _countries.where((c) => c.name == _hoveredName).firstOrNull;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Metric',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final m in _WorldMetric.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _metric == m,
              onSelected: (_) => setState(() => _metric = m),
            ),
          const SizedBox(width: 4),
          Text(
            'Projection',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final p in _WorldProjMode.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _projMode == p,
              onSelected: (_) => setState(() => _projMode = p),
            ),
        ],
      ),
      readout: Text(
        hovered == null
            ? 'Hover any country to inspect ${_metric.label.toLowerCase()} · '
                  '${_projMode.label}'
            : '${hovered.name} · ${_metric.label}: '
                  '${_metric.format(_metric.valueOf(hovered))}',
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          color: scheme.onSurfaceVariant,
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _layoutFor(size);
          return MouseRegion(
            onHover: (e) {
              final hit = _hitTest(e.localPosition, layout);
              final name = hit?.name;
              if (name != _hoveredName) {
                setState(() => _hoveredName = name);
              }
            },
            onExit: (_) {
              if (_hoveredName != null) {
                setState(() => _hoveredName = null);
              }
            },
            child: ClipRect(
              child: CustomPaint(
                size: size,
                painter: _WorldChoroplethPainter(
                  layout: layout,
                  metric: _metric,
                  hoveredName: _hoveredName,
                  colorScheme: scheme,
                  compact: false,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoEqualEarth, geoNaturalEarth1, '
          'geoMercator, geoGraticule10, geoPath), flutter_d3_scale_port '
          '(scaleSequential), and flutter_d3_scale_chromatic_port '
          '(interpolateYlGnBu, interpolateGreens).',
    );
  }
}

class _WorldChoroplethPainter({
  required final _WorldChoroplethLayout layout,
  required final _WorldMetric metric,
  required final String? hoveredName,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the graticule and the thumbnail
  /// sphere outline are hairlines whose alpha keeps the ink of their logical
  /// width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final interp = metric.interpolator;
    final scale = d3s.scaleSequential<Color>(interp)
      ..domain = <double>[metric.minDomain, metric.maxDomain]
      ..clamp = true;

    final oceanColor = dark ? const Color(0xFF101E30) : const Color(0xFFF1F5F9);
    // The graticule and the thumbnail sphere outline are hairlines (width 0,
    // one device pixel), the cheapest stroke on the web renderer; the alpha
    // scaled by width * devicePixelRatio keeps the ink of the old width.
    double ink(double alpha, double width) =>
        (alpha * width * devicePixelRatio).clamp(0.0, 1.0);
    final gratColor = dark
        ? Colors.white.withValues(alpha: ink(0.1, 0.6))
        : const Color(0xFF94A3B8).withValues(alpha: ink(0.28, 0.6));

    // The projection already clips each country to the sphere; the
    // thumbnail skips the path clip, which only trims sub-pixel stroke
    // overhangs.
    if (!compact) {
      canvas
        ..save()
        ..clipPath(layout.spherePath);
    }
    canvas.drawPath(layout.spherePath, Paint()..color = oceanColor);
    if (layout.graticulePath case final graticulePath?) {
      canvas.drawPath(
        graticulePath,
        Paint()
          ..color = gratColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0,
      );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = dark ? const Color(0xFF0F172A) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 0.85;

    _ProjectedCountry? hoveredItem;
    for (final item in layout.countries) {
      if (item.country.name == hoveredName) hoveredItem = item;
      fillPaint.color = scale(metric.valueOf(item.country));
      canvas.drawPath(item.path, fillPaint);
      // The thumbnail drops the sub-pixel country borders.
      if (!compact) canvas.drawPath(item.path, strokePaint);
    }

    if (hoveredItem != null) {
      canvas.drawPath(
        hoveredItem.path,
        Paint()
          ..color = colorScheme.onSurface
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.9,
      );
    }

    if (!compact) canvas.restore();
    canvas.drawPath(
      layout.spherePath,
      Paint()
        ..color = colorScheme.onSurface.withValues(
          alpha: compact ? ink(0.35, 0.8) : 0.35,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 1.1,
    );

    if (!compact) {
      _paintLegend(canvas, size, dark, interp);
    }
  }

  void _paintLegend(
    Canvas canvas,
    Size size,
    bool dark,
    Color Function(double t) interp,
  ) {
    final legendW = math.min<double>(
      260,
      math.max<double>(150, size.width - 32),
    );
    const x0 = 20.0;
    const y0 = 24.0;
    const barH = 10.0;

    TextPainter(
        text: TextSpan(
          text: metric.legendTitle,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(x0, y0 - 16));

    final rect = Rect.fromLTWH(x0, y0, legendW, barH);
    final stops = <Color>[for (var i = 0; i <= 16; ++i) interp(i / 16)];
    canvas
      ..drawRect(
        rect,
        Paint()..shader = LinearGradient(colors: stops).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..color = (dark ? Colors.white : Colors.black).withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );

    final tickPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    const ticks = 5;
    for (var i = 0; i < ticks; ++i) {
      final f = i / (ticks - 1);
      final val = metric.minDomain + f * (metric.maxDomain - metric.minDomain);
      final tx = x0 + f * legendW;
      canvas.drawLine(
        Offset(tx, y0 + barH),
        Offset(tx, y0 + barH + 4),
        tickPaint,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: val.round().toString(),
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 9.5,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(tx - tp.width * 0.5, y0 + barH + 5));
    }
  }

  @override
  bool shouldRepaint(covariant _WorldChoroplethPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      metric != oldDelegate.metric ||
      hoveredName != oldDelegate.hoveredName ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
